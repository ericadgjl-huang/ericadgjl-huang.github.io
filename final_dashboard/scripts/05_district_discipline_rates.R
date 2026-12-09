# Member 3: Independent Visualization Development
# Visualization 2: District-Level Discipline Rates
# Theory: Cleveland and McGill - Graphical Perception

source("scripts/02_dashboard_data.R")

# Select a district, year and disciplinary action

selected_district <- "HOUSTON ISD"
selected_year <- "2023-24"
selected_action <- "OSS"

# Prepare district-level data

district_plot_data <- district_filtered %>%
  filter(
    distname == selected_district,
    school_year == selected_year,
    action == selected_action
  ) %>%
  select(
    district,
    distname,
    school_year,
    action,
    risk_black,
    risk_hispanic,
    risk_white
  ) %>%
  pivot_longer(
    cols = c(
      risk_black,
      risk_hispanic,
      risk_white
    ),
    names_to = "group",
    values_to = "discipline_rate"
  ) %>%
  mutate(
    group = recode(
      group,
      risk_black = "Black",
      risk_hispanic = "Hispanic",
      risk_white = "White"
    ),
    group = factor(
      group,
      levels = c("White", "Hispanic", "Black")
    )
  )

# Verify the selected data

print(district_plot_data)

stopifnot(nrow(district_plot_data) == 3)

# Identify available observations

valid_plot_data <- district_plot_data %>%
  filter(!is.na(discipline_rate))

stopifnot(nrow(valid_plot_data) > 0)

# Create the horizontal dot plot

p_district <- ggplot(
  district_plot_data,
  aes(x = discipline_rate, y = group)
) +
  geom_point(
    data = valid_plot_data,
    color = "#243B55",
    size = 5
  ) +
  geom_text(
    data = valid_plot_data,
    aes(label = sprintf("%.2f%%", discipline_rate)),
    hjust = -0.4,
    size = 4
  ) +
  geom_text(
    data = filter(
      district_plot_data,
      is.na(discipline_rate)
    ),
    aes(x = 0, label = "Unavailable"),
    hjust = 0,
    color = "grey40",
    size = 4
  ) +
  scale_x_continuous(
    labels = scales::label_number(suffix = "%"),
    limits = c(0, NA),
    expand = expansion(mult = c(0.02, 0.25))
  ) +
  scale_y_discrete(drop = FALSE) +
  labs(
    title = "Discipline Rates by Racial Group",
    subtitle = paste(
      selected_district,
      selected_action,
      selected_year,
      sep = " | "
    ),
    x = "Students disciplined (%)",
    y = NULL,
    caption = paste(
      "Source: Texas Education Agency.",
      "\nMissing or suppressed rates are not treated as zero."
    )
  ) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold"),
    plot.caption = element_text(
      hjust = 0,
      size = 9
    )
  )

# Display the visualization

print(p_district)

# Save the visualization

ggsave(
  "figures/05_district_discipline_rates.png",
  plot = p_district,
  width = 8,
  height = 5,
  dpi = 300
)