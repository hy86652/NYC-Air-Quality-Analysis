#National Ambient Air Quality Standards (NAAQS)

# Source: https://www.epa.gov/criteria-air-pollutants/naaqs-table

library(tibble)

naaqs_standards <- tribble(
  ~pollutant_code , ~pollutant_name                    , ~primary_secondary      , ~averaging_time           , ~level  , ~unit     , ~form                                                                             ,
  # Carbon Monoxide (CO)
  "CO"            , "Carbon Monoxide"                  , "primary"               , "8 hours"                 ,   9     , "ppm"     , "Not to be exceeded more than once per year"                                      ,
  "CO"            , "Carbon Monoxide"                  , "primary"               , "1 hour"                  ,  35     , "ppm"     , "Not to be exceeded more than once per year"                                      ,

  # Lead (Pb)
  "Pb"            , "Lead"                             , "primary and secondary" , "Rolling 3 month average" ,   0.15  , "μg/m³" , "Not to be exceeded"                                                              ,

  # Nitrogen Dioxide (NO2)
  "NO2"           , "Nitrogen Dioxide"                 , "primary"               , "1 hour"                  , 100     , "ppb"     , "98th percentile of 1-hour daily maximum concentrations, averaged over 3 years"   ,
  "NO2"           , "Nitrogen Dioxide"                 , "primary and secondary" , "1 year"                  ,  53     , "ppb"     , "Annual Mean"                                                                     ,

  # Ozone (O3)
  "O3"            , "Ozone"                            , "primary and secondary" , "8 hours"                 ,   0.070 , "ppm"     , "Annual fourth-highest daily maximum 8-hour concentration, averaged over 3 years" ,

  # Particulate Matter (PM2.5)
  "PM2.5"         , "Particulate Matter (2.5 microns)" , "primary"               , "1 year"                  ,   9.0   , "μg/m³" , "Annual mean, averaged over 3 years"                                              ,
  "PM2.5"         , "Particulate Matter (2.5 microns)" , "secondary"             , "1 year"                  ,  15.0   , "μg/m³" , "Annual mean, averaged over 3 years"                                              ,
  "PM2.5"         , "Particulate Matter (2.5 microns)" , "primary and secondary" , "24 hours"                ,  35     , "μg/m³" , "98th percentile, averaged over 3 years"                                          ,

  # Particulate Matter (PM10)
  "PM10"          , "Particulate Matter (10 microns)"  , "primary and secondary" , "24 hours"                , 150     , "μg/m³" , "Not to be exceeded more than once per year on average over 3 years"              ,

  # Sulfur Dioxide (SO2)
  "SO2"           , "Sulfur Dioxide"                   , "primary"               , "1 hour"                  ,  75     , "ppb"     , "99th percentile of 1-hour daily maximum concentrations, averaged over 3 years"   ,
  "SO2"           , "Sulfur Dioxide"                   , "secondary"             , "3 hours"                 ,   0.5   , "ppm"     , "Not to be exceeded more than once per year"
)

# source this file in other R scripts to access the standards:
# source("data/naaqs_standards.R")
