# 06_trend_figure.R
# Static trend chart for the report and slides: median district risk ratio,
# 2018-19 to 2023-24, out-of-school suspension, with the COVID years shaded.
# Same definition as the dashboard's Trends page (reliable districts only).
library(tidyverse)
library(here)

dy <- read_csv(here("data", "tea", "tea_district_year.csv"), col_types = cols(district = col_character()))

tr <- bind_rows(
  dy |> filter(action == "OSS", rrr_black_reliable) |> transmute(school_year, year_start, group = "Black vs. White", v = rrr_black),
  dy |> filter(action == "OSS", rrr_hispanic_reliable) |> transmute(school_year, year_start, group = "Hispanic vs. White", v = rrr_hispanic)
) |>
  summarise(med = median(v), q1 = quantile(v, 0.25), q3 = quantile(v, 0.75), n = n(),
            .by = c(group, school_year, year_start))
print(tr |> arrange(group, year_start))

accent <- "#C8551E"; blue <- "#3A6FB0"
p <- ggplot(tr, aes(year_start, med, colour = group, fill = group)) +
  annotate("rect", xmin = 2018.5, xmax = 2020.5, ymin = -Inf, ymax = Inf, fill = "grey92") +
  annotate("text", x = 2019.5, y = Inf, label = "COVID disruption", vjust = 1.6, colour = "#8C837C", size = 4) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "grey50") +
  geom_ribbon(aes(ymin = q1, ymax = q3), alpha = 0.15, colour = NA) +
  geom_line(linewidth = 1.2) + geom_point(size = 2.6) +
  scale_colour_manual(values = c("Black vs. White" = accent, "Hispanic vs. White" = blue),
                      aesthetics = c("colour", "fill"), name = NULL) +
  scale_x_continuous(breaks = 2018:2023, labels = \(x) sprintf("%d-%02d", x, (x + 1) %% 100)) +
  labs(title = "The Black-White gap in out-of-school suspension barely moved before, during or after COVID",
       subtitle = "Median risk ratio across districts with a reliable ratio; band: middle half of districts (25th to 75th percentile)",
       x = "School year", y = "Risk ratio vs. White students (times as likely)",
       caption = "Source: Texas Education Agency, Discipline Action Group Summary Reports, 2018-19 to 2023-24.") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold", colour = "#2B2622"),
        plot.subtitle = element_text(colour = "#5E5650"),
        plot.caption = element_text(colour = "#8C837C", hjust = 0), plot.caption.position = "plot",
        legend.position = "top", legend.justification = "left")
ggsave(here("figures", "trend_oss_risk_ratio.png"), p, width = 10, height = 6, dpi = 200, bg = "white")
