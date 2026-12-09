# EPPS 6356 Personal Website

This repository contains my personal academic website for EPPS 6356 Data Visualization at the University of Texas at Dallas.

The website is built using Quarto and RStudio and hosted with GitHub Pages.

## Rebuild the Website

1.  Clone or download this repository.

2.  Open `epps6356-website-eric.Rproj` in RStudio.

3.  Edit the `.qmd` files as needed.

4.  Render the website using:

    quarto render

5.  The rendered HTML files will be generated in the `docs/` folder.

6.  Commit and push the updated files to GitHub.

7.  GitHub Pages publishes the site from the `main` branch and `/docs` folder.

## Website

<https://ericadgjl-huang.github.io>

## Final Team Project: *Unequal Discipline*

This repository also holds the code and data of our EPPS 6356 final team project
(Nedret Sen-Cavus, Anugraha Samuel Gloria, and Huang, Shao-Kang). The project files are:

| What | Where |
|---|---|
| Data download, cleaning and models (run in order) | `scripts/tea/01_download_tea.R` … `10_maps_for_report.R` |
| Cleaned data and variable descriptions | `data/tea/` (see `data/tea/README.md`) |
| Report figures | `figures/` |
| Final dashboard source code | `final_dashboard/` (see `final_dashboard/README.md`) |
| Team generative AI disclosure | `final_dashboard/AI_DISCLOSURE.md` |
| Live dashboard | <https://01a25958-b886-18fb-3ecf-7edbeafce68d.share.connect.posit.cloud/> |

Everything else in this repository belongs to my personal course website.
