# Member 3: Independent Visualization Development
# Visualization 5: Confidence Intervals
# Theory: Hullman - Communicating Uncertainty

source("scripts/02_dashboard_data.R")

# Prepare confidence interval data

ci_data <- estimates %>%
  filter(
    action %in% c("ISS", "OSS", "DAEP"),
    group %in% c("Black", "Hispanic")
  ) %>%
  mutate(
    action = factor(
      action,
      levels = c("ISS", "OSS", "DAEP")
    ),
    group = factor(
      group,
      levels = c("Hispanic", "Black")
    )
  )

# Verify the estimates and confidence intervals

print(
  ci_data %>%
    select(action, group, rr, rr_low, rr_high)
)

# Verify that confidence intervals are valid

stopifnot(
  all(is.finite(ci_data$rr)),
  all(is.finite(ci_data$rr_low)),
  all(is.finite(ci_data$rr_high)),
  all(ci_data$rr_low <= ci_data$rr),
  all(ci_data$rr_high >= ci_data$rr)
)

# Create the dot-whisker plot

p_ci <- ggplot(
  ci_data,
  aes(x = rr, y = group)
) +
  
  # Equal-risk reference line
  
  geom_vline(
    xintercept = 1,
    linetype = "dashed",
    color = "grey50",
    linewidth = 0.8
  ) +
  
  # Confidence intervals
  
  geom_errorbar(
    aes(
      xmin = rr_low,
      xmax = rr_high
    ),
    orientation = "y",
    width = 0.18,
    linewidth = 1,
    color = "#243B55"
  ) +
  
  # Adjusted estimates
  
  geom_point(
    color = "#243B55",
    size = 4
  ) +
  
  # Numerical labels
  
  geom_text(
    aes(
      x = rr_high,
      label = sprintf("%.2fx", rr)
    ),
    hjust = -0.3,
    size = 3.8
  ) +
  
  # Separate discipline categories
  
  facet_wrap(
    ~ action,
    ncol = 1
  ) +
  
  # Common numerical scale
  
  scale_x_continuous(
    limits = c(0, NA),
    breaks = seq(0, 4, 0.5),
    expand = expansion(mult = c(0.02, 0.20))
  ) +
  
  labs(
    title = "Adjusted Risk Ratios with 95% Confidence Intervals",
    subtitle = "Texas public schools | 2018-19 to 2023-24",
    x = "Relative risk ratio (White = 1)",
    y = NULL,
    caption = paste(
      "Source: TEA data and project H1 model estimates.",
      "\nEstimates evaluated at median district economic disadvantage.",
      "\nHorizontal lines represent 95% confidence intervals.",
      "\nDAEP includes mandatory and discretionary placements."
    )
  ) +
  
  theme_minimal(base_size = 13) +
  
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold"),
    strip.text = element_text(
      face = "bold",
      color = "#243B55"
    ),
    plot.caption = element_text(
      hjust = 0,
      size = 9
    ),
    panel.spacing = grid::unit(1.2, "lines")
  )

# Display visualization

print(p_ci)

# Save visualization

ggsave(
  "figures/08_confidence_intervals.png",
  plot = p_ci,
  width = 9,
  height = 7,
  dpi = 300
)