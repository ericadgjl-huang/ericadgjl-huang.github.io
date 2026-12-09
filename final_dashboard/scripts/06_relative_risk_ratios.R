# Member 3: Independent Visualization Development
# Visualization 3: Relative Risk Ratios
# Theory: Cleveland and McGill - Graphical Perception

source("scripts/02_dashboard_data.R")

# Select district, academic year and action

selected_district <- "HOUSTON ISD"
selected_year <- "2023-24"
selected_action <- "OSS"

# Extract district-level risk ratios

rr_data <- district_filtered %>%
  filter(
    distname == selected_district,
    school_year == selected_year,
    action == selected_action
  )

# Verify that one district record is selected

stopifnot(nrow(rr_data) == 1)

# Verify that the reference group has a valid risk

stopifnot(
  !is.na(rr_data$risk_white),
  rr_data$risk_white > 0
)

# Prepare risk ratio data

rr_plot_data <- tibble(
  group = c("Black", "Hispanic", "White"),
  risk_ratio = c(
    rr_data$rrr_black,
    rr_data$rrr_hispanic,
    1
  )
) %>%
  mutate(
    group = factor(
      group,
      levels = c("White", "Hispanic", "Black")
    )
  )

# Inspect the results

print(rr_plot_data)

# Separate available values

valid_rr <- rr_plot_data %>%
  filter(
    !is.na(risk_ratio),
    is.finite(risk_ratio)
  )

# Create relative risk ratio dot plot

p_rr <- ggplot(
  rr_plot_data,
  aes(x = risk_ratio, y = group)
) +
  geom_vline(
    xintercept = 1,
    linetype = "dashed",
    color = "grey50",
    linewidth = 0.8
  ) +
  geom_point(
    data = valid_rr,
    color = "#243B55",
    size = 5
  ) +
  geom_text(
    data = valid_rr,
    aes(label = sprintf("%.2fx", risk_ratio)),
    hjust = -0.4,
    size = 4
  ) +
  geom_text(
    data = filter(
      rr_plot_data,
      is.na(risk_ratio) | !is.finite(risk_ratio)
    ),
    aes(x = 0, label = "Unavailable"),
    hjust = 0,
    color = "grey40",
    size = 4
  ) +
  scale_x_continuous(
    limits = c(0, NA),
    expand = expansion(mult = c(0.02, 0.25))
  ) +
  scale_y_discrete(drop = FALSE) +
  labs(
    title = "Relative Risk of Disciplinary Action",
    subtitle = paste(
      selected_district,
      selected_action,
      selected_year,
      sep = " | "
    ),
    x = "Relative risk ratio (White = 1)",
    y = NULL,
    caption = paste(
      "Source: Texas Education Agency.",
      "\nDashed line indicates equal risk.",
      "\nDescriptive ratios, not adjusted model estimates."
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

# Display visualization

print(p_rr)

# Save visualization

ggsave(
  "figures/06_relative_risk_ratios.png",
  plot = p_rr,
  width = 8,
  height = 5,
  dpi = 300
)