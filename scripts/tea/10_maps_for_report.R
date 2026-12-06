# 10_maps_for_report.R
# Section 6 / slides 6-7: saves the two report maps as files and prints the
# numbers quoted in the text. The map designs are Eric's (maps.qmd, Assignment 9);
# this script only reproduces them outside the website so the report can use
# SVG/PNG files (syllabus: SVG or PNG).
#
#   Figure 3  Choropleth of the Black/White OSS risk ratio, 2023-24. A ratio is
#             shown with fill; fixed classes around parity so each colour has a
#             meaning ("two to three times as likely"); districts with no reliable
#             ratio are grey with their own legend entry (Lovelace et al. 2025;
#             Assignment 9).
#   Figure 4  Proportional symbols: students with at least one OSS, 2023-24. A
#             count is shown with circle area, not fill, so large, sparsely
#             populated districts do not dominate (Cairo 2019; Assignment 9).
# Projection: NAD83 / Texas Centric Albers Equal Area (EPSG:3083), so colored
# areas are comparable.
#
# Input:  data/tea/tea_district_year.csv, data/tea/tea_discipline_long.csv.gz,
#         data/tea/tx_districts_web.rds, scripts/assignment6/eric_theme.R
# Output: figures/map_ratio_2023.(svg|png), figures/map_counts_2023.(svg|png),
#         figures/map_numbers_2023.csv

library(here)
library(dplyr)
library(readr)
library(stringr)
library(ggplot2)
library(scales)
library(sf)
source(here("scripts", "assignment6", "eric_theme.R"))   # eric_col

tea      <- read_csv(here("data", "tea", "tea_district_year.csv"),
                     col_types = cols(district = col_character()), show_col_types = FALSE)
tea_long <- read_csv(here("data", "tea", "tea_discipline_long.csv.gz"),
                     col_types = cols(district = col_character()), show_col_types = FALSE)
districts <- readRDS(here("data", "tea", "tx_districts_web.rds"))   # EPSG:4326
crs_static <- "EPSG:3083"

theme_map <- function() {
  theme_void(base_size = 11) +
    theme(plot.title = element_text(face = "bold", colour = eric_col$ink, size = rel(1.1),
                                    margin = margin(b = 4)),
          plot.subtitle = element_text(colour = eric_col$ink2, margin = margin(b = 6)),
          plot.caption = element_text(colour = eric_col$ink2, size = rel(0.75), hjust = 0,
                                      margin = margin(t = 8)),
          plot.title.position = "plot", plot.caption.position = "plot",
          legend.title = element_text(colour = eric_col$ink2, size = rel(0.9)),
          legend.text = element_text(colour = eric_col$ink2, size = rel(0.85)),
          plot.margin = margin(8, 8, 8, 8))
}
src_caption <- paste0(
  "Data: Texas Education Agency, Discipline Action Group Summary Reports, 2023-24.\n",
  "Boundaries: NCES EDGE School District Characteristics 2023-24 (Census TIGER/Line 2024).\n",
  "Projection: NAD83 / Texas Centric Albers Equal Area (EPSG:3083). ",
  "Charter networks have no boundary and are not shown.")
wrap <- function(x, width = 80) str_wrap(x, width)

# ---- Figure 3: choropleth of the risk ratio ---------------------------------
oss_2324 <- tea |> filter(year_start == 2023, action == "OSS")
districts_map <- districts |> left_join(oss_2324, by = "district") |> st_transform(crs_static)

rrr_breaks <- c(0, 0.8, 1.25, 2, 3, 5, Inf)
rrr_labels <- c("Under 0.8 (White students more likely)", "0.8 to 1.25 (about equal)",
                "1.25 to 2", "2 to 3", "3 to 5", "5 or more")
rrr_cols   <- c("#7FA6D3", "#F4EFE9", "#F6CDB0", "#E99A68", "#C8551E", "#7A2C0E")
grey_lab   <- "No reliable ratio (masked or < 30 students)"

choro <- districts_map |>
  mutate(rrr_class = if_else(rrr_black_reliable %in% TRUE,
                             as.character(cut(rrr_black, rrr_breaks, labels = rrr_labels, right = FALSE)),
                             grey_lab),
         rrr_class = factor(rrr_class, levels = c(rrr_labels, grey_lab)))

n_shown <- sum(choro$rrr_black_reliable %in% TRUE)
share_2 <- mean(choro$rrr_black[choro$rrr_black_reliable %in% TRUE] >= 2)
cover   <- with(st_drop_geometry(choro),
                sum(n_black[rrr_black_reliable %in% TRUE], na.rm = TRUE) / sum(n_black, na.rm = TRUE))
counts  <- table(choro$rrr_class)

p3 <- ggplot(choro) +
  geom_sf(aes(fill = rrr_class), colour = "white", linewidth = 0.06) +
  scale_fill_manual(values = c(setNames(rrr_cols, rrr_labels), setNames("grey80", grey_lab)),
                    labels = sprintf("%s  (%d)", names(counts), as.integer(counts)), drop = FALSE,
                    name = "Black/White risk ratio, OSS\n(times as likely; number of districts)") +
  labs(title = wrap(sprintf("In %.0f%% of measurable districts, Black students were at least twice as likely as White students to be suspended",
                            100 * share_2), 70),
       subtitle = wrap(sprintf("Out-of-school suspension (OSS), 2023-24. %d districts have a reliable ratio; they enroll %.0f%% of the Black students in the districts on this map.",
                               n_shown, 100 * cover), 90),
       caption = src_caption) +
  theme_map() +
  # Legend inside the map, bottom left (ggplot2 3.5+ spells this differently)
  (if (packageVersion("ggplot2") >= "3.5.0")
     theme(legend.position = "inside", legend.position.inside = c(0.02, 0.02))
   else theme(legend.position = c(0.02, 0.02))) +
  theme(legend.justification = c(0, 0), legend.key.size = unit(0.45, "cm"))
ggsave(here("figures", "map_ratio_2023.svg"), p3, width = 8, height = 8)
ggsave(here("figures", "map_ratio_2023.png"), p3, width = 8, height = 8, dpi = 200, bg = "white")

# ---- Figure 4: proportional symbols of the count -----------------------------
oss_counts <- tea_long |>
  filter(year_start == 2023, action == "OSS", group == "All students") |>
  select(district, distname, students, enrolled)
pts <- districts |>
  st_transform(crs_static) |>
  inner_join(oss_counts, by = "district") |>
  filter(!is.na(students), students > 0) |>
  st_point_on_surface() |>
  arrange(desc(students))
tidy_name <- function(x) str_replace(str_to_title(x), "\\bIsd\\b", "ISD")
top <- slice_head(pts, n = 1)
metro_share <- with(st_drop_geometry(pts),
                    sum(students[locale_type %in% c("City", "Suburb")]) / sum(students))
big_labels <- pts |>
  left_join(distinct(tea, district, region), by = "district") |>
  slice_max(students, n = 1, by = region) |>
  slice_max(students, n = 3) |>
  mutate(label = tidy_name(distname))

p4 <- ggplot() +
  geom_sf(data = st_transform(districts, crs_static), fill = "grey92", colour = "white", linewidth = 0.05) +
  geom_sf(data = pts, aes(size = students), shape = 21, fill = eric_col$accent,
          colour = "white", stroke = 0.3, alpha = 0.75) +
  geom_sf_text(data = big_labels, aes(label = label), size = 3, colour = eric_col$ink,
               nudge_y = -32000, fontface = "bold") +
  scale_size_area(max_size = 14, breaks = c(100, 1000, 5000, 10000), labels = label_comma(),
                  name = "Students with at least one out-of-school suspension") +
  labs(title = wrap(sprintf("%.0f%% of suspended students attend city or suburban districts; %s alone suspended %s",
                            100 * metro_share, tidy_name(top$distname), comma(top$students)), 70),
       subtitle = wrap("Students with at least one out-of-school suspension, all student groups, 2023-24. Circle area is proportional to the number of students.", 90),
       caption = paste0(src_caption, "\nDistricts where TEA masked the count are not drawn.")) +
  theme_map() +
  theme(legend.position = "bottom")
ggsave(here("figures", "map_counts_2023.svg"), p4, width = 8, height = 8)
ggsave(here("figures", "map_counts_2023.png"), p4, width = 8, height = 8, dpi = 200, bg = "white")

# ---- Numbers quoted in Section 6 ---------------------------------------------
numbers <- tibble(
  measure = c("districts on map", "districts with reliable Black/White ratio",
              "share of reliable districts with ratio >= 2",
              "share of mapped Black students in reliable districts",
              "share of suspended students in city or suburban districts",
              "district with most students suspended", "students suspended there",
              paste("class:", names(counts))),
  value = c(nrow(choro), n_shown, round(share_2, 3), round(cover, 3), round(metro_share, 3),
            tidy_name(top$distname), top$students, as.integer(counts)))
write_csv(numbers, here("figures", "map_numbers_2023.csv"))
print(numbers, n = Inf)
