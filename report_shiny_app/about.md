## 📈 Project Overview
**Air pollution remains one of New York City’s most persistent environmental and public-health challenges.**
- Although the city has seen improvements, benefits are not evenly distributed. 
- This interactive platform integrates air pollution, socioeconomic, and health data to investigate these disparities and inform equitable policy decision-making. 
---

## How to Use This Dashboard
This application is organized into four main sections to help you explore the data: 

- **Overview:** View long-term temporal trends for PM2.5, NO₂, and O₃, and identify the top 10 neighborhoods with the highest pollution burdens. 
- **Neighborhood Analysis:** Select specific neighborhoods to explore local pollutant trends and view real-time summary indicators.
- **Health Impact:** Visualize public-health outcomes and see how they correlate with environmental conditions. 
- **Data Explorer:** View interactive tables and download the cleaned datasets used in this analysis. 

---

## Key Findings
- **Temporal Improvements:** Since 2008, **PM2.5** and **NO₂** levels have declined by approximately **35%** and **28%**, respectively. 
- **Ozone Challenges:** Unlike other pollutants, **Ozone (O₃)** levels remain fluctuating and are harder to control. 
- **Socioeconomic Link:** There is a correlation between lower health insurance coverage and higher pollution exposure, highlighting environmental justice issues in areas like the South Bronx. 

---

## Data Dictionary
We combine environmental data with socioeconomic indicators to provide a holistic view. 

| Variable | Description | Source |
| :--- | :--- | :--- |
| **PM2.5** | Fine particulate matter (µg/m³). Primary driver of respiratory issues. | NYC Open Data |
| **NO₂** | Nitrogen Dioxide (ppb). Primarily from vehicle exhaust. | NYC Open Data |
| **O₃** | Ozone (ppb). Formed by chemical reactions in sunlight. | NYC Open Data |
| **Child Poverty** | % of children (under age 5) living in poverty. | NYC EH Data Portal |
| **Health Insurance** | % of adults (18-64) with health insurance coverage. | NYC EH Data Portal |

---

## Methodology & Limitations
- **Data Processing:** Data was cleaned using the `tidyverse` in R. We standardized column names, normalized seasonal time periods, and converted formatted strings into numeric values. 
- **Geographic Aggregation:** Data is aggregated at the **UHF42** neighborhood level. This may mask hyperlocal hotspots near highways or industrial zones.
- **Temporal Resolution:** Indicators are often annual or seasonal averages, which limits the detection of short-term pollution spikes (e.g., from wildfires). 

---

## Data Sources

### Air Quality Data
- **NYC Environment & Health Data Portal**: [https://a816-dohbesp.nyc.gov/IndicatorPublic/](https://a816-dohbesp.nyc.gov/IndicatorPublic/)
- **NYC Open Data - Air Quality**: [https://data.cityofnewyork.us/Environment/Air-Quality/c3uy-2p5r](https://data.cityofnewyork.us/Environment/Air-Quality/c3uy-2p5r)
- **National Ambient Air Quality Standards (NAAQS)**: [https://www.epa.gov/criteria-air-pollutants/naaqs-table](https://www.epa.gov/criteria-air-pollutants/naaqs-table)

### Geospatial Data (Maps)
- **NYC Geography (UHF, Borough, & Community Districts)**: [https://github.com/nycehs/NYC_geography](https://github.com/nycehs/NYC_geography)  
  *Note: Map data provided by NYC Department of Health and Mental Hygiene (Licensed under GNU GPL).*

---

## Team
**Team MildBrie - INFO 5001, Fall 2025**

- Jaclyn Li 
- Simon Yan 
- Xingyi Shen 