# Member 3: Independent Visualization Development
# Visualization 4: Adjusted vs Unadjusted Risk Ratios
# Purpose: Transparent statistical communication

source("scripts/02_dashboard_data.R")

# Prepare statistical estimates

comparison_data <- estimates %>%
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

# Verify the estimates

print(
  comparison_data %>%
    select(action, group, rr_naive, rr)
)

# Create dumbbell plot

p_adjusted <- ggplot(
  comparison_data,
  aes(y = group)
) +
  
  # Equal-risk reference line
  
  geom_vline(
    xintercept = 1,
    linetype = "dashed",
    color = "grey50",
    linewidth = 0.7
  ) +
  
  # Connect unadjusted and adjusted estimates
  
  geom_segment(
    aes(
      x = rr_naive,
      xend = rr,
      yend = group
    ),
    color = "#97A5B5",
    linewidth = 1.2
  ) +
  
  # Unadjusted estimates
  
  geom_point(
    aes(
      x = rr_naive,
      color = "Unadjusted",
      shape = "Unadjusted"
    ),
    size = 3.5
  ) +
  
  # Adjusted estimates
  
  geom_point(
    aes(
      x = rr,
      color = "Adjusted",
      shape = "Adjusted"
    ),
    size = 3.5
  ) +
  
  # Separate disciplinary actions
  
  facet_wrap(
    ~ action,
    ncol = 1
  ) +
  
  # Colors and shapes
  
  scale_color_manual(
    values = c(
      "Unadjusted" = "#97A5B5",
      "Adjusted" = "#243B55"
    ),
    name = NULL
  ) +
  
  scale_shape_manual(
    values = c(
      "Unadjusted" = 17,
      "Adjusted" = 16
    ),
    name = NULL
  ) +
  
  # Common numerical scale
  
  scale_x_continuous(
    limits = c(0, NA),
    breaks = seq(0, 5, 0.5),
    expand = expansion(mult = c(0.02, 0.12))
  ) +
  
  labs(
    title = "Adjusted vs. Unadjusted Disciplinary Risk",
    subtitle = "Texas public schools | 2018-19 to 2023-24",
    x = "Relative risk ratio (White = 1)",
    y = NULL,
    caption = paste(
      "Source: TEA data and project H1 model estimates.",
      "\nAdjusted estimates evaluated at median district economic disadvantage.",
      "\nDAEP includes mandatory and discretionary placements."
    )
  ) +
  
  theme_minimal(base_size = 13) +
  
  theme(
    legend.position = "top",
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

print(p_adjusted)

# Save visualization

ggsave(
  "figures/07_adjusted_vs_unadjusted.png",
  plot = p_adjusted,
  width = 9,
  height = 7,
  dpi = 300
)