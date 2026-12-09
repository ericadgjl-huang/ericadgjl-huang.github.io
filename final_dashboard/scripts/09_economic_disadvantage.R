# Member 3: Independent Visualization Development
# Visualization 6: Economic Disadvantage
# Theory: Hullman - Communicating Uncertainty

source("scripts/02_dashboard_data.R")

# Prepare simulation data

econ_data <- simulations %>%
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
      levels = c("Black", "Hispanic")
    )
  ) %>%
  arrange(action, group, pct_econ_dis)

# Inspect simulation data

print(econ_data, n = 10)

# Verify simulation intervals

stopifnot(
  nrow(econ_data) > 0,
  all(is.finite(econ_data$median)),
  all(is.finite(econ_data$low)),
  all(is.finite(econ_data$high)),
  all(econ_data$low <= econ_data$median),
  all(econ_data$high >= econ_data$median)
)

# Define accessible color palette

race_colors <- c(
  "Black" = "#243B55",
  "Hispanic" = "#AE793D"
)

# Create economic disadvantage visualization

p_econ <- ggplot(
  econ_data,
  aes(
    x = pct_econ_dis,
    y = median,
    color = group,
    fill = group,
    group = group
  )
) +
  
  # Equal-risk reference line
  
  geom_hline(
    yintercept = 1,
    linetype = "dashed",
    color = "grey50",
    linewidth = 0.8
  ) +
  
  # Simulation uncertainty intervals
  
  geom_ribbon(
    aes(
      ymin = low,
      ymax = high
    ),
    alpha = 0.18,
    color = NA
  ) +
  
  # Median simulated risk ratios
  
  geom_line(
    aes(linetype = group),
    linewidth = 1.2
  ) +
  
  # Separate discipline categories
  
  facet_wrap(
    ~ action,
    ncol = 1
  ) +
  
  # Consistent colors
  
  scale_color_manual(
    values = race_colors,
    name = "Racial group"
  ) +
  
  scale_fill_manual(
    values = race_colors,
    guide = "none"
  ) +
  
  # Different line styles for accessibility
  
  scale_linetype_manual(
    values = c(
      "Black" = "solid",
      "Hispanic" = "longdash"
    ),
    name = "Racial group"
  ) +
  
  # Format economic disadvantage axis
  
  scale_x_continuous(
    breaks = seq(20, 90, 10),
    labels = scales::label_number(suffix = "%")
  ) +
  
  # Common risk ratio scale
  
  scale_y_continuous(
    limits = c(0, NA),
    expand = expansion(mult = c(0.02, 0.1))
  ) +
  
  labs(
    title = "Economic Disadvantage and Disciplinary Risk",
    subtitle = "Simulated racial risk ratios | 2018-19 to 2023-24",
    x = "Economically disadvantaged students in district (%)",
    y = "Relative risk ratio (White = 1)",
    caption = paste(
      "Source: TEA data and project H1 model simulations.",
      "\nShaded bands represent 95% simulation intervals.",
      "\nEstimates are based on district-level economic disadvantage.",
      "\nDAEP includes mandatory and discretionary placements."
    )
  ) +
  
  theme_minimal(base_size = 13) +
  
  theme(
    legend.position = "top",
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

print(p_econ)

# Save visualization

ggsave(
  "figures/09_economic_disadvantage.png",
  plot = p_econ,
  width = 10,
  height = 9,
  dpi = 300
)