# 05_h1_model.R
# H1: Do Black and Hispanic students receive discipline more often than White
# students in the SAME district, and does the gap remain after accounting for
# the district's economic disadvantage?
#
# Model (one per action: ISS, OSS, DAEP)
#   For district d, school year t, group g (Black, Hispanic, White):
#     students[d,t,g] ~ Poisson( enrolled[d,t,g] * exp( a[d,t] + b_g + c_g * econ[d,t] ) )
#   a[d,t]  a separate baseline for every district-year (fixed effect), so groups are
#           compared only within the same district and year; anything about the
#           district (size, wealth, urban/rural, local policy) cancels out.
#   b_g     log risk ratio of group g vs. White students at the median district
#           economic disadvantage (White is the reference, b = 0).
#   c_g     how that log risk ratio changes for every 10 points of district
#           economic disadvantage (% of students economically disadvantaged).
# The district-year fixed effects are removed exactly by conditioning on each
# district-year's total, which turns the model into a multinomial likelihood with
# only 4 parameters. Standard errors are clustered by district (robust to
# overdispersion and to the same district appearing in six years).
#
# Quantities of interest (King, Tomz & Wittenberg 2000): the within-district risk
# ratio exp(b_g + c_g * econ), simulated from the estimates and their covariance.
#
# Inputs : data/tea/tea_discipline_long.csv.gz, data/tea/tea_district_year.csv
# Outputs: data/tea/h1_estimates.csv, data/tea/h1_simulated_rr.csv,
#          figures/h1_fig_a_risk_ratios.png, figures/h1_fig_d_econ_simulation.png

library(tidyverse)
library(here)

set.seed(6356)
dir.create(here("figures"), showWarnings = FALSE)

long <- read_csv(here("data", "tea", "tea_discipline_long.csv.gz"),
                 col_types = cols(district = col_character()))
dy   <- read_csv(here("data", "tea", "tea_district_year.csv"),
                 col_types = cols(district = col_character()))

econ <- distinct(dy, district, year_start, pct_econ_dis)
econ_center <- median(econ$pct_econ_dis, na.rm = TRUE)   # statewide median district

# ---- 1. Model data: unmasked counts for Black, Hispanic and White students ----
md <- long |>
  filter(group %in% c("Black", "Hispanic", "White"),
         action %in% c("ISS", "OSS", "DAEP"),
         !is.na(students), !is.na(enrolled), enrolled > 0) |>
  left_join(econ, by = c("district", "year_start")) |>
  filter(!is.na(pct_econ_dis)) |>
  mutate(e = (pct_econ_dis - econ_center) / 10,
         stratum = paste(district, year_start, sep = "_")) |>
  # a district-year counts only if White students and at least one other group are observed
  group_by(action, stratum) |>
  filter("White" %in% group, n() >= 2) |>
  ungroup()

# ---- 2. Conditional (multinomial) likelihood for the fixed-effects Poisson ----
design <- function(d) cbind(
  b_black    = d$group == "Black",
  b_hispanic = d$group == "Hispanic",
  c_black    = (d$group == "Black")    * d$e,
  c_hispanic = (d$group == "Hispanic") * d$e
) * 1

fit_action <- function(d) {
  X <- design(d); y <- d$students; off <- log(d$enrolled); s <- d$stratum
  negll <- function(beta) {
    eta <- off + drop(X %*% beta)
    lse <- ave(eta, s, FUN = \(v) log(sum(exp(v - max(v)))) + max(v))   # log-sum-exp by stratum
    -sum(y * (eta - lse))
  }
  opt  <- optim(rep(0, ncol(X)), negll, method = "BFGS", control = list(maxit = 500, reltol = 1e-12))
  beta <- opt$par; names(beta) <- colnames(X)

  # probabilities within stratum, scores and Hessian
  eta <- off + drop(X %*% beta)
  p   <- ave(eta, s, FUN = \(v) exp(v - max(v)) / sum(exp(v - max(v))))
  Y   <- ave(y, s, FUN = sum)
  xbar <- apply(X, 2, \(col) ave(p * col, s, FUN = sum))          # E[x] within stratum
  score_i <- (y - Y * p) * X                                      # row contributions to the score
  # Hessian of the log-likelihood: -sum_s Y_s * (sum_g p x x' - xbar xbar')
  H <- -crossprod(X * sqrt(Y * p))
  first <- !duplicated(s)
  H <- H + crossprod(xbar[first, , drop = FALSE] * sqrt(Y[first]))
  # cluster-robust (by district) sandwich
  cl <- sub("_.*$", "", s)
  U  <- rowsum(score_i, cl)
  Hinv <- solve(-H)
  V  <- Hinv %*% crossprod(U) %*% Hinv
  dimnames(V) <- list(names(beta), names(beta))
  list(beta = beta, V = V, n_rows = nrow(d), n_strata = length(unique(s)),
       n_districts = length(unique(cl)))
}

fits <- md |> split(md$action) |> map(fit_action)

# ---- 3. Unadjusted statewide ratio (pooled counts), for comparison ----------
naive <- md |>
  group_by(action, group) |>
  summarise(students = sum(students), enrolled = sum(enrolled), .groups = "drop") |>
  mutate(risk = students / enrolled) |>
  group_by(action) |>
  mutate(rr_naive = risk / risk[group == "White"]) |>
  ungroup() |>
  filter(group != "White") |>
  select(action, group, rr_naive)

# ---- 4. Estimates at the median district ------------------------------------
est <- imap(fits, \(f, a) tibble(
  action = a,
  group  = c("Black", "Hispanic"),
  log_rr = f$beta[c("b_black", "b_hispanic")],
  se     = sqrt(diag(f$V))[c("b_black", "b_hispanic")],
  slope_per10 = f$beta[c("c_black", "c_hispanic")],
  slope_se    = sqrt(diag(f$V))[c("c_black", "c_hispanic")],
  n_districts = f$n_districts, n_district_years = f$n_strata
)) |>
  list_rbind() |>
  mutate(rr = exp(log_rr), rr_low = exp(log_rr - 1.96 * se), rr_high = exp(log_rr + 1.96 * se),
         rr_change_per10 = exp(slope_per10)) |>
  left_join(naive, by = c("action", "group"))

write_csv(est, here("data", "tea", "h1_estimates.csv"))
print(est |> select(action, group, rr, rr_low, rr_high, rr_naive, rr_change_per10, slope_se, n_districts))

# ---- 5. Simulated risk ratio across economic disadvantage (King et al.) -----
econ_grid <- seq(20, 90, by = 5)
sim <- imap(fits, \(f, a) {
  draws <- MASS::mvrnorm(1000, mu = f$beta, Sigma = f$V)
  map(econ_grid, \(pe) {
    e <- (pe - econ_center) / 10
    tibble(action = a, pct_econ_dis = pe,
           group = rep(c("Black", "Hispanic"), each = 1000),
           rr = exp(c(draws[, "b_black"] + draws[, "c_black"] * e,
                      draws[, "b_hispanic"] + draws[, "c_hispanic"] * e)))
  }) |> list_rbind()
}) |> list_rbind()

sim_sum <- sim |>
  group_by(action, group, pct_econ_dis) |>
  summarise(median = median(rr), low = quantile(rr, 0.025), high = quantile(rr, 0.975),
            .groups = "drop")
write_csv(sim_sum, here("data", "tea", "h1_simulated_rr.csv"))

# ---- 6. Figures ---------------------------------------------------------------
accent <- "#C8551E"; blue <- "#3A6FB0"; ink <- "#2B2622"
src <- "Source: Texas Education Agency, Discipline Action Group Summary Reports, 2018-19 to 2023-24."
theme_fig <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold", colour = ink),
        plot.subtitle = element_text(colour = "#5E5650"),
        plot.caption = element_text(colour = "#8C837C", hjust = 0), plot.caption.position = "plot",
        legend.position = "top", legend.justification = "left")

oss_black <- est |> filter(action == "OSS", group == "Black")

fig_a <- est |>
  mutate(action = factor(action, levels = c("ISS", "OSS", "DAEP"),
                         labels = c("In-school suspension", "Out-of-school suspension", "DAEP placement")),
         group = factor(group, levels = c("Hispanic", "Black"))) |>
  ggplot(aes(y = group, colour = group)) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50") +
  geom_point(aes(x = rr_naive), shape = 1, size = 3, colour = "grey55") +
  geom_pointrange(aes(x = rr, xmin = rr_low, xmax = rr_high), size = 0.7, linewidth = 1.1) +
  facet_wrap(~ action, ncol = 1) +
  scale_x_log10(breaks = c(1, 1.25, 1.5, 2, 2.5, 3, 3.5), limits = c(0.95, 3.8)) +
  scale_colour_manual(values = c(Black = accent, Hispanic = blue), guide = "none") +
  labs(title = sprintf("In the same district, Black students are %.1f times as likely as White students\nto be suspended out of school",
                       oss_black$rr),
       subtitle = "Within-district risk ratio vs. White students, at the median district's economic disadvantage, with 95% intervals.\nHollow circles: unadjusted statewide ratio. Dashed line: parity (1). Log scale.",
       x = "Risk ratio vs. White students (times as likely)", y = NULL, caption = src) +
  theme_fig + theme(strip.text = element_text(face = "bold", hjust = 0))
ggsave(here("figures", "h1_fig_a_risk_ratios.png"), fig_a, width = 10, height = 7, dpi = 200, bg = "white")

fig_d <- sim_sum |>
  filter(action == "OSS") |>
  ggplot(aes(pct_econ_dis, median, colour = group, fill = group)) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "grey50") +
  geom_ribbon(aes(ymin = low, ymax = high), alpha = 0.18, colour = NA) +
  geom_line(linewidth = 1.2) +
  scale_colour_manual(values = c(Black = accent, Hispanic = blue), name = NULL,
                      aesthetics = c("colour", "fill"),
                      labels = c(Black = "Black vs. White", Hispanic = "Hispanic vs. White")) +
  scale_y_log10(breaks = c(0.8, 1, 1.5, 2, 2.5, 3, 4)) +
  scale_x_continuous(labels = \(x) paste0(x, "%")) +
  labs(title = "The Black-White gap does not disappear in poorer or richer districts",
       subtitle = "Simulated within-district risk ratio for out-of-school suspension by the district's share of economically\ndisadvantaged students: median of 1,000 simulations and 95% interval. Dashed line: parity.",
       x = "Economically disadvantaged students in the district", y = "Risk ratio vs. White students (log scale)",
       caption = src) +
  theme_fig
ggsave(here("figures", "h1_fig_d_econ_simulation.png"), fig_d, width = 10, height = 6, dpi = 200, bg = "white")
