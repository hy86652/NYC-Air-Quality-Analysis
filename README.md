# NYC Air Quality Analysis

![Language: R](https://img.shields.io/badge/Language-R-75aadb)
![Framework: Shiny](https://img.shields.io/badge/Framework-Shiny-green)
![Built with: Quarto](https://img.shields.io/badge/built_with-quarto-blue)
![Deployment: Posit Cloud](https://img.shields.io/badge/Deployment-Posit_Cloud-white)

## Project Overview

Air pollution remains one of New York City’s most persistent environmental and public health challenges. While overall air quality has improved, the benefits are not evenly distributed. This project provides an interactive tool to explore the complex interplay between air quality, public health, and social equity in NYC.

This analysis centers on three core questions:

1. **Temporal Dynamics:** How have key pollutant levels (PM2.5, NO₂, and O₃) changed over the past decade?
2. **Spatial Disparities:** Which NYC neighborhoods consistently experience the highest pollution burdens?
3. **Socioeconomic Relationships:** How do pollution levels correlate with indicators like poverty and health outcomes, such as asthma-related hospital visits?

The resulting Shiny application is designed for public health officials, policymakers, environmental advocates, researchers, and residents, empowering them with accessible, data-driven insights. For example, the tool can reveal connections between elevated PM2.5 levels and higher rates of asthma emergency visits in neighborhoods like East Harlem and the South Bronx.

## Live Demo

A live prototype of the Shiny application hosted on Posit Cloud is available here:
[**NYC Air Quality Anlysis App**](https://019ab6aa-10ac-ce1f-12dc-2205acb314fd.share.connect.posit.cloud/)

**Note:** This live demo is hosted on a temporary server and is expected to remain available until about **December 26, 2025**. If the link is expired, please follow the "How to Run Locally" instructions below.

## Key Features

The dashboard is organized into five main components:

*   **About**: Provides project context, methodology, a data dictionary, and user instructions.
*   **Overview**: Visualizes long-term trends for PM2.5, NO₂, and O₃, and highlights the top 10 neighborhoods with the highest pollution burdens.
*   **Neighborhood Analysis**: Allows users to select specific neighborhoods to explore local pollutant trends and view real-time summary indicators.
*   **Health Impact**: Visualizes public health outcomes, specifically examining the correlation between pollution levels and relative health problems.
*   **Data Explorer**: Provides access to the raw and cleaned datasets with interactive tables for further analysis.

## Usage

To run this project locally, you will need R and RStudio.

### 1. Clone the Repository

Open your terminal and run the following command to clone the project repository:

```bash
git clone https://github.com/info5001-fa25/project-mild-brie.git
```

### 2. Restore the R Environment

This project uses `renv` to manage dependencies. First, open an R session in the project's root directory. Then, run the following commands in the R console to install the required packages:

```r
install.packages("renv")
renv::restore()
```

### 3. Run the Shiny Application

You can run the interactive Shiny application from the R console:

```r
shiny::runApp("report_shiny_app")
```


### 4. Render the Quarto Report

The final project report is written in Quarto. To render the qmd documentation files, run the following command in the terminal from the project's root directory:

```bash
quarto render
```
Then, navigate to [`docs/`](./docs/) folder.

## Reports and Documents

This repository contains both the source files and pre-rendered outputs for the project's written reports.

- **Source Files:** The full analysis and report can be reviewed in the Quarto source files (`.qmd`), such as `report.qmd`.
- **PDF Documents:** Pre-rendered PDF versions of the main reports are available in the [`docs/`](./docs/) folder for convenient viewing without needing to run the source code.


## Data Sources

The datasets are provided by the **NYC Department of Health and Mental Hygiene (DOHMH)** and were sourced from the **NYC Open Data** and **NYC Environmental Health Data Portal** platforms. They include citywide air quality surveillance data and neighborhood-level socioeconomic indicators.

### Air Quality Data
- **NYC Environment & Health Data Portal**: [https://a816-dohbesp.nyc.gov/IndicatorPublic/](https://a816-dohbesp.nyc.gov/IndicatorPublic/)
- **NYC Open Data - Air Quality**: [https://data.cityofnewyork.us/Environment/Air-Quality/c3uy-2p5r](https://data.cityofnewyork.us/Environment/Air-Quality/c3uy-2p5r)
- **National Ambient Air Quality Standards (NAAQS)**: [https://www.epa.gov/criteria-air-pollutants/naaqs-table](https://www.epa.gov/criteria-air-pollutants/naaqs-table)

### Geospatial Data (Maps)
- **NYC Geography (UHF, Borough, & Community Districts)**: [https://github.com/nycehs/NYC_geography](https://github.com/nycehs/NYC_geography)  
  *Note: Map data provided by NYC Department of Health and Mental Hygiene (Licensed under GNU GPL).*


## Authors

**Team MildBrie - INFO 5001, Fall 2025**

- Jaclyn Li
- Simon Yan
- Xingyi Shen

## Acknowledgments

*   Thanks for anyone INFO 5001 Fall 2025 course includes instructors and peers for their feedback during the design review process.
