# Texas K-12 Exclusionary Discipline Project
# Member 3: Dashboard Data Preparation

library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)

# Load original datasets

discipline <- read_csv(
  "data/tea_discipline_long.csv.gz",
  col_types = cols(district = col_character()),
  show_col_types = FALSE
)

district_year <- read_csv(
  "data/tea_district_year.csv",
  col_types = cols(district = col_character()),
  show_col_types = FALSE
)

estimates <- read_csv(
  "data/h1_estimates.csv",
  show_col_types = FALSE
)

simulations <- read_csv(
  "data/h1_simulated_rr.csv",
  show_col_types = FALSE
)

# Define research scope

selected_groups <- c("Black", "Hispanic", "White")

selected_actions <- c("ISS", "OSS", "DAEP")

# Filter disciplinary records

discipline_filtered <- discipline %>%
  filter(
    group %in% selected_groups,
    action %in% selected_actions
  )

# Filter district-level records

district_filtered <- district_year %>%
  filter(action %in% selected_actions)

# Verify filtered datasets

dim(discipline_filtered)

dim(district_filtered)

table(discipline_filtered$group)

table(discipline_filtered$action)

glimpse(discipline_filtered)

# Examine missing values

colSums(is.na(discipline_filtered))