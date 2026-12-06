# 07_trend_by_year.R
# Section 6 / slide 8: how the Black/White and Hispanic/White out-of-school
# suspension (OSS) risk ratios moved from 2018-19 to 2023-24.
#
# Changes from 06_trend_figure.R:
#   - Traditional districts only, the same sample as the map and the dashboard
#     (charter networks have no boundary).
#   - Log scale, so a halving and a doubling sit equally far from parity
#     (Cleveland and McGill 1984: position on a common scale).
#   - The number of districts with a reliable ratio is shown for every year,
#     because that set changes from year to year (Gitelman 2013: data are made,
#     not given).
#   - The band is labelled as the spread of districts, not as a confidence
#     interval, so it is not read as uncertainty (Hullman 2020).
# Time series graphics follow Hyndman and Athanasopoulos (2021, ch. 2).
#
# Input:  data/tea/tea_district_year.csv  (from 02_clean_tea.R)
# Output: figures/trend_oss_by_year.svg and .png, figures/trend_oss_by_year.csv

library(here)
library(dplyr)
library(readr)
library(ggplot2)
library(scales)

dy <- read_csv(here("data", "tea", "tea_district_year.csv"),
               col_types = cols(district = col_character()), show_col_types = FALSE)

# ---- Medians and spread across districts with a reliable ratio -------------
oss <- dy |> filter(charter == "Traditional ISD", action == "OSS")

trend <- bind_rows(
  oss |> filter(rrr_black_reliable %in% TRUE) |>
    transmute(school_year, year_start, group = "Black / White", v = rrr_black),
  oss |> filter(rrr_hispanic_reliable %in% TRUE) |>
    transmute(school_year, year_start, group = "Hispanic / White", v = rrr_hispanic)
) |>
  summarise(median = median(v), q1 = quantile(v, 0.25), q3 = quantile(v, 0.75),
            n_districts = n(), .by = c(group, school_year, year_start)) |>
  arrange(group, year_start)

write_csv(trend, here("figures", "trend_oss_by_year.csv"))   # numbers for the text
print(trend, n = Inf)

# ---- Axis labels carry the number of districts each year --------------------
n_lab <- trend |>
  summarise(lab = sprintf("%s\nBlack n = %d\nHisp. n = %d", first(school_year),
                          n_districts[group == "Black / White"],
                          n_districts[group == "Hispanic / White"]),
            .by = year_start)

last <- trend |> filter(year_start == max(year_start))
cols <- c("Black / White" = "#C8551E", "Hispanic / White" = "#3A6FB0")

p <- ggplot(trend, aes(year_start, median, colour = group, fill = group)) +
  # COVID disruption: 2019-20 (spring closures) and 2020-21 (remote learning)
  annotate("rect", xmin = 2018.5, xmax = 2020.5, ymin = 0.7, ymax = 5, fill = "grey92") +
  annotate("text", x = 2019.5, y = 4.6, label = "COVID disruption",
           colour = "#5E5650", size = 3.8) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "#5E5650") +
  geom_ribbon(aes(ymin = q1, ymax = q3), alpha = 0.15, colour = NA) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2.4) +
  # Direct labels instead of a legend (Tufte 2001: less ink to decode)
  geom_text(data = last, aes(label = sprintf("%s\n%.2fx", sub(" / White", "", group), median)),
            hjust = -0.12, size = 3.9, lineheight = 0.9, show.legend = FALSE) +
  scale_colour_manual(values = cols, aesthetics = c("colour", "fill"), guide = "none") +
  scale_y_log10(breaks = c(0.75, 1, 1.5, 2, 3, 4), limits = c(0.7, 5),
                labels = label_number(accuracy = 0.01, suffix = "x")) +
  scale_x_continuous(breaks = n_lab$year_start, labels = n_lab$lab,
                     expand = expansion(mult = c(0.03, 0.12))) +
  coord_cartesian(clip = "off") +
  labs(title = "The median Black-White suspension ratio stayed between 2.3 and 2.6 from 2018-19 to 2023-24",
       subtitle = "Median within-district risk ratio for out-of-school suspension, traditional districts",
       x = NULL, y = "Risk ratio (log scale; 1 = parity)",
       caption = paste0(
         "Line: median across districts with a reliable ratio (both groups 30+ students, no masked count). ",
         "Band: middle half of districts (25th to 75th percentile), not a confidence interval.\n",
         "n = districts with a reliable ratio that year. Source: Texas Education Agency, ",
         "Discipline Action Group Summary Reports, 2018-19 to 2023-24.")) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        plot.title = element_text(face = "bold"),
        plot.title.position = "plot",
        plot.caption = element_text(colour = "#5E5650", hjust = 0, size = 8.5),
        plot.caption.position = "plot",
        plot.margin = margin(10, 40, 10, 10))

# SVG for the report (syllabus: SVG or PNG), PNG for the slides
ggsave(here("figures", "trend_oss_by_year.svg"), p, width = 10, height = 6)
ggsave(here("figures", "trend_oss_by_year.png"), p, width = 10, height = 6, dpi = 200, bg = "white")
