# 09_display_comparison.R
# Research question 2 (no human participants needed): do common display
# choices change which districts look worst?
#
#   H2a  Ranking by raw counts puts large districts on top; ranking by an
#        enrollment-standardized risk ratio does not (Cairo 2019, denominator
#        neglect).
#   H2b  Ranking by point estimates puts small districts on top; ranking by
#        the lower end of a 95% interval does not (Hullman 2020; Gelman and
#        Price 1999).
#
# Scope: out-of-school suspension (OSS), 2023-24, traditional districts (the
# same sample as the map and the dashboard), Black vs. White students.
# Interval: 95% interval for a ratio of two proportions on the log scale
# (Katz et al. 1978); 0.5 is added to a zero count so the interval exists.
#
# Input:  data/tea/tea_discipline_long.csv.gz, data/tea/tea_district_year.csv
# Output: figures/h2a_counts_vs_rates.(svg|png), figures/h2b_intervals.(svg|png),
#         figures/h2_rankings.csv, figures/h2_summary.csv

library(here)
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(scales)
library(stringr)

long <- read_csv(here("data", "tea", "tea_discipline_long.csv.gz"),
                 col_types = cols(district = col_character()), show_col_types = FALSE)
dy   <- read_csv(here("data", "tea", "tea_district_year.csv"),
                 col_types = cols(district = col_character()), show_col_types = FALSE)

# ---- One row per district: Black and White counts, OSS, 2023-24 -------------
d <- long |>
  filter(year_start == 2023, action == "OSS", charter == "Traditional ISD",
         group %in% c("Black", "White")) |>
  select(district, distname, group, enrolled, students) |>
  pivot_wider(names_from = group, values_from = c(enrolled, students)) |>
  left_join(dy |> filter(year_start == 2023, action == "OSS") |>
              select(district, enrolled_all, rrr_black, rrr_black_reliable),
            by = "district") |>
  mutate(name = str_replace(str_to_title(distname), "\\bIsd\\b", "ISD"))

# ---- H2a: raw counts vs. risk ratios ----------------------------------------
top_count <- d |> filter(!is.na(students_Black)) |>
  slice_max(students_Black, n = 10, with_ties = FALSE) |>
  mutate(ranking = "Most Black students suspended (raw count)")
top_ratio <- d |> filter(rrr_black_reliable %in% TRUE) |>
  slice_max(rrr_black, n = 10, with_ties = FALSE) |>
  mutate(ranking = "Highest Black/White risk ratio (point estimate)")

# ---- H2b: point estimate vs. lower end of the 95% interval ------------------
rel <- d |>
  filter(rrr_black_reliable %in% TRUE) |>
  mutate(a = students_Black, n1 = enrolled_Black, c = students_White, n0 = enrolled_White,
         zero = a == 0 | c == 0,
         a = if_else(zero, a + 0.5, a), c = if_else(zero, c + 0.5, c),
         n1 = if_else(zero, n1 + 0.5, n1), n0 = if_else(zero, n0 + 0.5, n0),
         se = sqrt(1 / a - 1 / n1 + 1 / c - 1 / n0),
         lo = rrr_black * exp(-1.96 * se),
         hi = rrr_black * exp( 1.96 * se))

top_lower <- rel |> slice_max(lo, n = 10, with_ties = FALSE) |>
  mutate(ranking = "Highest lower end of 95% interval")
top_point <- rel |> slice_max(rrr_black, n = 10, with_ties = FALSE)

rankings <- bind_rows(top_count, top_ratio, top_lower) |>
  select(ranking, district, name, enrolled_all, enrolled_Black, students_Black, rrr_black)
write_csv(rankings, here("figures", "h2_rankings.csv"))

summary_tbl <- rankings |>
  summarise(median_district_enrollment = median(enrolled_all),
            median_black_enrollment = median(enrolled_Black),
            min_black_enrollment = min(enrolled_Black), .by = ranking) |>
  mutate(overlap_with_count_top10 = c(10, sum(top_ratio$district %in% top_count$district),
                                      sum(top_lower$district %in% top_count$district)),
         overlap_with_point_top10 = c(sum(top_count$district %in% top_point$district), 10,
                                      sum(top_lower$district %in% top_point$district)))
write_csv(summary_tbl, here("figures", "h2_summary.csv"))
print(summary_tbl, width = Inf)
cat("\nPoint-estimate top 10 with intervals:\n")
print(top_point |> select(name, enrolled_Black, rrr_black, lo, hi), n = 10)
cat("\nReliable districts:", nrow(rel), "\n")

# ---- Figure H2a: counts pick big districts, ratios do not -------------------
n_zero <- sum(d$rrr_black_reliable %in% TRUE & d$rrr_black == 0, na.rm = TRUE)  # cannot sit on a log axis
fa <- d |> filter(rrr_black_reliable %in% TRUE, rrr_black > 0) |>
  mutate(which = case_when(district %in% top_count$district & district %in% top_ratio$district ~ "Both",
                           district %in% top_count$district ~ "Top 10 by raw count",
                           district %in% top_ratio$district ~ "Top 10 by risk ratio",
                           TRUE ~ "Other districts"),
         which = factor(which, levels = c("Other districts", "Top 10 by raw count",
                                          "Top 10 by risk ratio", "Both")))
pa <- ggplot(fa, aes(enrolled_Black, rrr_black)) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "#5E5650") +
  geom_point(data = filter(fa, which == "Other districts"), colour = "grey75", size = 1.6) +
  geom_point(data = filter(fa, which != "Other districts"), aes(colour = which), size = 3) +
  ggrepel::geom_text_repel(data = filter(fa, which != "Other districts"),
                           aes(label = name, colour = which), size = 3, seed = 6356,
                           show.legend = FALSE, max.overlaps = 30) +
  scale_x_log10(labels = label_comma()) +
  scale_y_log10(breaks = c(0.5, 1, 2, 4, 8), labels = label_number(accuracy = 0.1, suffix = "x")) +
  scale_colour_manual(values = c("Top 10 by raw count" = "#C8551E",
                                 "Top 10 by risk ratio" = "#3A6FB0", "Both" = "#2B2622"),
                      name = NULL) +
  labs(title = "Raw counts point to the largest districts; risk ratios point elsewhere",
       subtitle = "Districts with a reliable Black/White ratio, out-of-school suspension, 2023-24",
       x = "Black students enrolled (log scale)", y = "Black/White risk ratio (log scale)",
       caption = paste0("Raw count: Black students with at least one out-of-school suspension. ",
                        n_zero, " districts with a ratio of 0 (no Black student suspended) cannot be shown on a log scale.\n",
                        "Source: Texas Education Agency, Discipline Action Group Summary Reports, 2023-24.")) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top", legend.justification = "left",
        panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.caption = element_text(colour = "#5E5650", hjust = 0, size = 8.5))
ggsave(here("figures", "h2a_counts_vs_rates.svg"), pa, width = 10, height = 6.5)
ggsave(here("figures", "h2a_counts_vs_rates.png"), pa, width = 10, height = 6.5, dpi = 200, bg = "white")

# ---- Figure H2b: the point-estimate top 15 with their intervals -------------
fb <- rel |> slice_max(rrr_black, n = 15, with_ties = FALSE) |>
  mutate(label = sprintf("%s (%s Black students)", name, comma(enrolled_Black)),
         label = reorder(label, rrr_black),
         in_lower_top10 = if_else(district %in% top_lower$district,
                                  "Also top 10 by lower end of interval", "Not top 10 by lower end"))
pb <- ggplot(fb, aes(rrr_black, label)) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "#5E5650") +
  geom_errorbarh(aes(xmin = lo, xmax = hi), height = 0, linewidth = 0.8, colour = "grey55") +
  geom_point(aes(colour = in_lower_top10), size = 3) +
  scale_x_log10(breaks = c(0.5, 1, 2, 4, 8, 16, 32), labels = label_number(accuracy = 0.1, suffix = "x")) +
  scale_colour_manual(values = c("Also top 10 by lower end of interval" = "#C8551E",
                                 "Not top 10 by lower end" = "#8C837C"), name = NULL) +
  labs(title = "Three of the ten 'worst' districts by point estimate drop out once intervals are used",
       subtitle = "15 highest Black/White risk ratios for out-of-school suspension, 2023-24, with 95% intervals",
       x = "Black/White risk ratio (log scale)", y = NULL,
       caption = paste0("Interval: 95% interval for a ratio of two proportions (log method). ",
                        "Districts with a reliable ratio only (both groups 30+ students, no masked count).\n",
                        "Source: Texas Education Agency, Discipline Action Group Summary Reports, 2023-24.")) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top", legend.justification = "left",
        panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
        plot.title = element_text(face = "bold"), plot.title.position = "plot",
        plot.caption.position = "plot",
        plot.caption = element_text(colour = "#5E5650", hjust = 0, size = 8.5))
ggsave(here("figures", "h2b_intervals.svg"), pb, width = 10, height = 6.5)
ggsave(here("figures", "h2b_intervals.png"), pb, width = 10, height = 6.5, dpi = 200, bg = "white")
