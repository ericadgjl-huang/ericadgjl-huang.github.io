# Member 3: Independent Visualization Development
# Visualization 1: Raw Counts vs Standardized Rates
# Theoretical foundation: Cairo - Denominator Neglect

source("scripts/02_dashboard_data.R")

# Select OSS for the 2023-24 academic year
# Exclude suppressed and invalid observations

chart_data <- discipline_filtered %>%
  filter(
    year_start == 2023,
    action == "OSS",
    enrolled_masked == FALSE,
    count_masked == FALSE,
    !is.na(students),
    !is.na(enrolled),
    enrolled > 0
  ) %>%
  group_by(group) %>%
  summarise(
    students_disciplined = sum(students),
    total_enrolled = sum(enrolled),
    districts_included = n_distinct(district),
    .groups = "drop"
  ) %>%
  mutate(
    discipline_rate =
      (students_disciplined / total_enrolled) * 100,
    group = factor(
      group,
      levels = c("Black", "Hispanic", "White")
    )
  )

# Inspect the calculated results

print(chart_data)

# Define winter navy color

winter_navy <- "#243B55"

# Chart 1: Raw disciplinary counts

p1 <- ggplot(
  chart_data,
  aes(x = group, y = students_disciplined)
) +
  geom_col(
    fill = winter_navy,
    width = 0.6
  ) +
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
    subtitle = "Out-of-school suspension | 2023-24",
    x = NULL,
    y = "Students disciplined",
    caption = "Source: TEA Discipline Action Group Summary Reports"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )

# Chart 2: Enrollment-standardized rates

p2 <- ggplot(
  chart_data,
  aes(x = group, y = discipline_rate)
) +
  geom_col(
    fill = winter_navy,
    width = 0.6
  ) +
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
    subtitle = "Out-of-school suspension | 2023-24",
    x = NULL,
    y = "Students disciplined (%)",
    caption = "Source: TEA Discipline Action Group Summary Reports"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )

# Display both charts

print(p1)
print(p2)

# Save both charts

ggsave(
  "figures/01_raw_counts.png",
  plot = p1,
  width = 8,
  height = 5,
  dpi = 300
)

ggsave(
  "figures/02_standardized_rates.png",
  plot = p2,
  width = 8,
  height = 5,
  dpi = 300
)