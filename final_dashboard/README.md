# Unequal Discipline: Racial Disparities in Texas K-12 Public Schools

**Course:** EPPS 6356 – Data Visualisation  
**Component:** Member 3 – Visualization Development, Dashboard and Accessibility  
**Study Period:** 2018–19 to 2023–24

## 1. Project Overview

This project examines racial and ethnic disparities in disciplinary outcomes across Texas public school districts using Texas Education Agency (TEA) data and the group's analytical datasets.

The dashboard focuses on three disciplinary actions:

- In-school suspension (ISS)
- Out-of-school suspension (OSS)
- Disciplinary Alternative Education Program (DAEP) placements

## 2. Software Requirements

- R (development version: 4.5.1)
- RStudio
- Quarto (development version: 1.8.24)
- Google Chrome or another modern web browser

Required R packages:

shiny, ggplot2, dplyr, readr, tidyr, scales, DT, bslib, knitr and rmarkdown.

## 3. Running the Dashboard

1. Extract the project ZIP file.
2. Open texas-discipline-dashboard.Rproj in RStudio.
3. Install any missing R packages.
4. Open the Terminal within RStudio.
5. Run the command: `quarto preview dashboard.qmd`
6. Open the local dashboard in the browser.

The dashboard uses a Shiny server. Opening the HTML file directly will not provide the full interactive functionality.

## 4. Project Folder Structure

| File or folder | Purpose |
|---|---|
| dashboard.qmd | Main interactive dashboard source |
| dashboard_styles.html | Embedded styling and accessibility corrections |
| styles.css | Custom winter navy stylesheet |
| dashboard.html | Generated dashboard output |
| dashboard_files/ | Generated supporting resources |
| data/ | Four analytical datasets |
| scripts/ | Nine R scripts |
| figures/ | Nine exported PNG visualizations |
| images/ | Dashboard image resources |
| accessibility/ | Fourteen accessibility audit reports |
| report/ | Reserved for academic documentation |
| Backup files | Previous development versions |

## 5. Completed Visualizations

1. Raw disciplinary counts
2. Enrollment-standardized disciplinary rates
3. Matched-district disciplinary counts
4. Matched-district disciplinary rates
5. District-level discipline rates
6. Relative risk ratios
7. Adjusted versus unadjusted risk estimates
8. Adjusted risk ratios with 95% confidence intervals
9. Economic disadvantage and simulated disciplinary risk

## 6. Dashboard Components

The dashboard contains six pages:

- Overview
- District Explorer
- Model Findings
- Economic Disadvantage
- Visual Perception
- Methodology

The District Explorer includes interactive filters for school district, academic year, disciplinary action and racial group.

## 7. Accessibility Testing Results

Automated accessibility testing was conducted using axe-core 4.10.2 through Chrome Developer Tools.

| Dashboard page | Earlier violations | Final violations | Manual review flags |
|---|---:|---:|---:|
| Overview | 3 | 0 | 0 |
| District Explorer | 1 | 0 | 0 |
| Model Findings | 1 | 0 | 0 |
| Economic Disadvantage | 1 | 0 | 1 |
| Visual Perception | 1 | 0 | 0 |
| Methodology | 0 | 0 | 0 |

The earlier Overview result comes from its original baseline audit, while the other earlier results come from the first round of page-level testing.

Implemented corrections include:

- Main content landmarks
- Semantic heading hierarchy
- Interactive table header structure
- Caption color contrast
- Pagination styling
- Keyboard focus styling

All six pages returned zero detected violations during their final automated scans. One color-contrast rule involving eight elements on the Economic Disadvantage page remains flagged for manual review.

Fourteen JSON audit reports are preserved in the accessibility folder.

Automated testing alone does not establish full WCAG compliance.

## 8. Remaining Tasks for Handover

- Manually verify pagination color contrast.
- Complete keyboard navigation testing.
- Complete responsive layout testing.
- Verify accessibility across additional interactive filter selections.
- Prepare the accessibility documentation.
- Complete the visualization theory and design justification.
- Complete the dashboard methodology write-up.
- Integrate the dashboard with the other group members' findings.
- Complete final publishing and submission.

## 9. Visualization Design Principles

The dashboard incorporates principles associated with:

- Cleveland and McGill: graphical perception and common-scale comparisons.
- Edward Tufte: reduction of unnecessary visual clutter.
- Alberto Cairo: truthful representation and denominator awareness.
- Jessica Hullman: communication of statistical uncertainty.
- Hadley Wickham: grammar of graphics and reproducible visualization.

## 10. Research Limitations

- Missing and suppressed observations limit data coverage.
- Economic disadvantage is measured at the district level.
- DAEP includes mandatory and discretionary placements.
- District-level descriptive comparisons differ from adjusted regression estimates.
- Observed disparities do not establish causation or discriminatory intent.
- Unexpected zero values for Dallas ISD require source verification.

## 11. Handover Notes

The dashboard is operational in the original development environment. The receiving team member should verify that it runs correctly on their computer before continuing development.

The existing backup files have been retained to support recovery if subsequent modifications introduce errors.
## 12. Changes after handover (December 8, integration)

- New page **Where and When** with Member 2's spatial and longitudinal outputs: risk ratio map, proportional symbol map, trend by year and ratio by locale (`images/10`–`13`).
- **Visual Perception** page: new section with Member 2's H2a (counts vs. risk ratios) and H2b (point estimates vs. intervals) figures (`images/14`–`15`).
- **Dallas ISD**: the zero out-of-school suspensions from 2021-22 onward are not a data error. Dallas ISD replaced most out-of-school suspensions with campus Reset Centers in 2021-22; in-school suspensions are still reported. The Methodology text and the District Explorer note (shown for OSS only) now say this.
- **Credits**: "Member 1" and "Member 2" were replaced by team members' names.
- **Accessibility**: `accessibility/final/where_and_when_accessibility_final.json` adds the axe-core result for the new Where and When page.
- **Economic Disadvantage** interpretation aligned with the model: Hispanic-White ratios narrow clearly; Black-White ratios decline only slightly and stay near or above 2 (not statistically clear for OSS and DAEP).
- **Accessibility**: `a11y_selectize_fix.html` gives the dropdown search boxes the same accessible name as their labels (axe rule `label`). axe-core 4.10.2 (WCAG 2 A/AA rules) reports zero violations on all seven pages after the change.
- Folder lives at `final_dashboard/` in the project repository and is deployed separately on Posit Connect Cloud (`manifest.json` written with `rsconnect::writeManifest()`).
