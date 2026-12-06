# 08_ratio_by_locale.R
# Section 6 / Hypothesis 1c (exploratory): is the Black/White out-of-school
# suspension (OSS) gap larger in city and suburban districts than in towns
# and rural districts?
#
# Design: one dot per locale on a common log scale, with the middle half of
# districts as a horizontal bar (Cleveland and McGill 1984; Heer and Bostock
# 2010). The number of districts behind each dot is printed, because rural
# districts are masked far more often (Hullman 2020; Gelman and Price 1999).
# This is a descriptive comparison of districts, not a model estimate.
#
# Locale comes from the NCES EDGE boundary file (locale_type).
# Input:  data/tea/tea_district_year.csv, data/tea/tx_districts_web.rds
# Output: figures/ratio_by_locale.svg and .png, figures/ratio_by_locale.csv

library(here)
library(dplyr)
library(readr)
library(ggplot2)
library(scales)
library(sf)

dy <- read_csv(here("data", "tea", "tea_district_year.csv"),
               col_types = cols(district = col_character()), show_col_types = FALSE)
locale <- readRDS(here("data", "tea", "tx_districts_web.rds")) |>
  st_drop_geometry() |>
  select(district, locale_type)

oss <- dy |>
  filter(charter == "Traditional ISD", action == "OSS") |>
  inner_join(locale, by = "district") |>
  mutate(locale_type = factor(locale_type, levels = c("Rural", "Town", "Suburb", "City")))

# One row per locale; all six school years pooled (district-years, not districts)
by_locale <- oss |>
  filter(rrr_black_reliable %in% TRUE) |>
  summarise(median = median(rrr_black), q1 = quantile(rrr_black, 0.25),
            q3 = quantile(rrr_black, 0.75), n_district_years = n(),
            n_districts = n_distinct(district), .by = locale_type) |>
  arrange(locale_type) |>
  # Put the sample size in the axis label, so it is read with each row
  mutate(row_label = factor(sprintf("%s\n%d districts, %d district-years",
                                    locale_type, n_districts, n_district_years),
                            levels = sprintf("%s\n%d districts, %d district-years",
                                             locale_type, n_districts, n_district_years)))

write_csv(by_locale, here("figures", "ratio_by_locale.csv"))
print(by_locale)

p <- ggplot(by_locale, aes(median, row_label)) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "#5E5650") +
  geom_linerange(aes(xmin = q1, xmax = q3), linewidth = 2.2, colour = "#F0C3A6") +
  geom_point(size = 3.6, colour = "#C8551E") +
  geom_text(aes(label = sprintf("%.2fx", median)), vjust = -1.1, size = 3.8) +
  scale_x_log10(breaks = c(1, 1.5, 2, 3, 4), limits = c(0.9, 4.5),
                labels = label_number(accuracy = 0.1, suffix = "x")) +
  labs(title = "The median Black-White suspension ratio is largest in city districts",
       subtitle = "Black/White risk ratio for out-of-school suspension, traditional districts, 2018-19 to 2023-24 pooled",
       x = "Risk ratio (log scale; 1 = parity)", y = NULL,
       caption = paste0(
         "Dot: median across district-years with a reliable ratio. Bar: middle half of district-years ",
         "(25th to 75th percentile), not a confidence interval.\n",
         "Locale: NCES EDGE 2023-24. Source: Texas Education Agency, Discipline Action Group ",
         "Summary Reports, 2018-19 to 2023-24.")) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title = element_text(face = "bold"),
        plot.title.position = "plot",
        plot.caption = element_text(colour = "#5E5650", hjust = 0, size = 8.5),
        plot.caption.position = "plot")

ggsave(here("figures", "ratio_by_locale.svg"), p, width = 9, height = 4.5)
ggsave(here("figures", "ratio_by_locale.png"), p, width = 9, height = 4.5, dpi = 200, bg = "white")
