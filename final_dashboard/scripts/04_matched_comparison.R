# Member 3: Matched District Comparison
# Visualization 1 - Final Version

source("scripts/02_dashboard_data.R")

# Select comparable districts

matched_data <- discipline_filtered %>%
  filter(
    year_start == 2023,
    action == "OSS",
    enrolled_masked == FALSE,
    count_masked == FALSE,
    !is.na(students),
    !is.na(enrolled),
    enrolled > 0
  ) %>%
  group_by(district) %>%
  filter(n_distinct(group) == 3) %>%
  ungroup()

matched_summary <- matched_data %>%
  group_by(group) %>%
  summarise(
    students_disciplined = sum(students),
    total_enrolled = sum(enrolled),
    districts_included = n_distinct(district),
    discipline_rate =
      100 * students_disciplined / total_enrolled,
    .groups = "drop"
  ) %>%
  mutate(
    group = factor(
      group,
      levels = c("Black", "Hispanic", "White")
    )
  )

print(matched_summary)

# Consistent visual theme

winter_navy <- "#243B55"

project_theme <- theme_minimal(base_size = 13) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold"),
    plot.caption = element_text(
      hjust = 0,
      size = 9
    )
  )

# Chart 1: Matched raw counts

p_counts_matched <- ggplot(
  matched_summary,
  aes(x = group, y = students_disciplined)
) +
  geom_col(fill = winter_navy, width = 0.6) +
  geom_text(
    aes(label = scales::comma(students_disciplined)),
    vjust = -0.5,
    size = 4
  ) +
  scale_y_continuous(
    labels = scales::comma,
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "Raw Counts of Students Suspended",
    subtitle = "OSS | 2023-24 | 262 matched districts",
    x = NULL,
    y = "Students suspended",
    caption = paste(
      "Source: Texas Education Agency.",
      "\nSuppressed and missing observations excluded."
    )
  ) +
  project_theme

# Chart 2: Matched standardized rates

p_rates_matched <- ggplot(
  matched_summary,
  aes(x = group, y = discipline_rate)
) +
  geom_col(fill = winter_navy, width = 0.6) +
  geom_text(
    aes(label = sprintf("%.2f%%", discipline_rate)),
    vjust = -0.5,
    size = 4
  ) +
  scale_y_continuous(
    labels = scales::label_number(suffix = "%"),
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "Enrollment-Standardized Suspension Rates",
    subtitle = "OSS | 2023-24 | 262 matched districts",
    x = NULL,
    y = "Students suspended (%)",
    caption = paste(
      "Source: Texas Education Agency.",
      "\nSuppressed and missing observations excluded."
    )
  ) +
  project_theme

# Display charts

print(p_counts_matched)
print(p_rates_matched)

# Save final figures

ggsave(
  "figures/03_matched_counts.png",
  plot = p_counts_matched,
  width = 8,
  height = 5,
  dpi = 300
)

ggsave(
  "figures/04_matched_rates.png",
  plot = p_rates_matched,
  width = 8,
  height = 5,
  dpi = 300
)