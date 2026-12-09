# Texas K-12 Exclusionary Discipline Project
# Member 3: Dashboard Development
# Step 1: Data Import and Inspection

library(readr)
library(dplyr)

# Import Member 1's cleaned datasets

discipline <- read_csv(
  "data/tea_discipline_long.csv.gz",
  col_types = cols(district = col_character())
)

district_year <- read_csv(
  "data/tea_district_year.csv",
  col_types = cols(district = col_character())
)

estimates <- read_csv(
  "data/h1_estimates.csv"
)

simulations <- read_csv(
  "data/h1_simulated_rr.csv"
)

# Check dataset dimensions

dim(discipline)
dim(district_year)
dim(estimates)
dim(simulations)

# Inspect variables and data types

glimpse(discipline)
glimpse(district_year)
glimpse(estimates)
glimpse(simulations)

# Check for data parsing issues

problems(discipline)
problems(district_year)
problems(estimates)
problems(simulations)