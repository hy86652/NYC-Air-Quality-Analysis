# Load libraries ------------------------------------------------
library(shiny)
library(bslib)
library(bsicons)
library(tidyverse)
library(plotly)
library(DT)
library(lubridate)
library(scales)
library(viridis)
library(markdown)
library(sf)

# Import data -------------------------------------------------
# Load NAAQS standards
source("data/naaqs_standards.r")
# possible to use

# Read cleaned air quality data
air_data <- read_csv("data/air_cleaned.csv", show_col_types = FALSE) |>
  mutate(
    start_date = as.Date(start_date),
    end_date = as.Date(end_date),
    year = year(start_date)
  )

# Map Update
map_uhf42 <- st_read("data/UHF42.geo.json", quiet = TRUE)
map_uhf34 <- st_read("data/UHF34.geo.json", quiet = TRUE)
map_borough <- st_read("data/borough.geo.json", quiet = TRUE)
map_citywide <- map_borough |>
  st_union() |>
  st_as_sf() |>
  mutate(
    city_id = "1",
    city_name = "New York City"
  )
map_cd <- st_read("data/CD.geo.json", quiet = TRUE)

# Get unique values for filters
indicator_names <- air_data |>
  filter(name_type == "data/air_pollution") |>
  pull(name) |>
  unique() |>
  sort()

raw_geo_types <- air_data |>
  pull(geo_type_name) |>
  unique() |>
  sort()
geo_types <- raw_geo_types
names(geo_types) <- str_to_title(str_replace_all(raw_geo_types, "_", " "))

raw_neighborhoods <- air_data |>
  pull(geo_place_name) |>
  unique() |>
  sort()
neighborhoods <- raw_neighborhoods
names(neighborhoods) <- str_to_title(str_replace_all(
  raw_neighborhoods,
  "_",
  " "
))

# Create readable labels for pollutants
pollutant_labels <- c(
  "PM 2.5" = "fine_particles_(pm_2.5)",
  "NO₂" = "nitrogen_dioxide_(no2)",
  "O₃" = "ozone_(o3)"
)

format_pollutant_label <- function(x) {
  case_match(
    x,
    "fine_particles_(pm_2.5)" ~ "Fine Particles (PM₂.₅)",
    "nitrogen_dioxide_(no2)" ~ "Nitrogen Dioxide (NO₂)",
    "ozone_(o3)" ~ "Ozone (O₃)",
    .default = x
  )
}
# Define UI ---------------------------------------------------------------
ui <- page_navbar(
  title = "NYC Air Quality Analysis",

  # global font
  theme = bs_theme(
    version = 5,
    preset = "minty",
    base_font = font_google("Nunito")
  ),

  tags$head(
    # Add icon
    tags$link(
      rel = "icon",
      href = "data:image/svg+xml,<svg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 100 100%22><text y=%22.9em%22 font-size=%2290%22>☁️</text></svg>"
    ),
    # Load global CSS file
    tags$link(rel = "stylesheet", type = "text/css", href = "styles.css")
  ),

  # About Page
  nav_panel(
    title = "About",
    icon = bs_icon("info-circle"),

    # Use the unified dark panel (NO extra padding here)
    div(
      class = "panel-dark",
      style = "margin-top: 20px;",
      includeMarkdown("about.md")
    )
  ),

  # ---- OVERVIEW TAB ----
  nav_panel(
    title = "Overview",
    icon = bs_icon("globe"),
    # ---------- PAGE LAYOUT ----------
    layout_sidebar(
      sidebar = sidebar(
        class = "sidebar-dark",

        # Pollutant filter
        tags$label("Select Pollutant"),
        tags$div(
          class = "fema-select pm25",
          selectInput(
            "overview_pollutant",
            NULL,
            choices = pollutant_labels,
            selected = "fine_particles_(pm_2.5)",
            width = "100%"
          )
        ),

        # Geo Type filter
        tags$label("Geography Type"),
        tags$div(
          class = "fema-select geo-type",
          selectInput(
            "overview_geo_type",
            NULL,
            choices = geo_types,
            selected = "Uhf34",
            width = "100%"
          )
        ),

        actionButton("reset_overview", "Reset Filters", width = "100%")
      ),

      # ----- MAIN BLACK PANEL -----
      div(
        id = "black_panel",

        div(class = "panel-title", "Geographic Distribution Map"),
        plotlyOutput("overview_map", height = "420px"),

        br(),

        fluidRow(
          column(
            width = 6,
            div(class = "panel-title", "Temporal Trend"),
            plotlyOutput("overview_temporal", height = "280px")
          ),
          column(
            width = 6,
            div(class = "panel-title", "Top Neighborhoods"),
            plotlyOutput("overview_spatial", height = "280px")
          )
        )
      )
    )
  ),

  # Neighborhood Analysis ------------------------------------------------------
  nav_panel(
    title = "Neighborhood Analysis",
    icon = bs_icon("house"),

    layout_sidebar(
      sidebar = sidebar(
        class = "sidebar-dark",

        selectInput(
          "neighborhood_select",
          "Select Neighborhood",
          choices = neighborhoods,
          selected = neighborhoods[1]
        ),

        checkboxGroupInput(
          "pollutants_compare",
          "Pollutants to Compare",
          choices = pollutant_labels,
          selected = unname(pollutant_labels)
        ),

        actionButton("reset_neighborhood", "Reset Filters")
      ),

      # MAIN PANEL
      div(
        id = "neighborhood_panel",
        class = "panel-dark",

        #VALUE BOX ROW

        div(
          class = "value-box-row",

          div(
            class = "pollutant-wrapper",
            uiOutput("neighborhood_pm25_card")
          ),

          div(
            class = "pollutant-wrapper",
            uiOutput("neighborhood_no2_card")
          ),

          div(
            class = "pollutant-wrapper",
            uiOutput("neighborhood_o3_card")
          )
        ),

        #  MAP + TREND ROW
        div(
          class = "map-trend-row",

          div(
            class = "map-left",
            h3("Neighborhood Map"),
            tags$span(
              "You can also choose neighborhood by clicking on map",
              style = "font-size:14px; color:#cccccc; display:block; margin-bottom:8px;"
            ),
            plotlyOutput("neighborhood_map", height = "420px")
          ),

          div(
            class = "trend-right",
            h3("Pollutant Trends"),
            plotlyOutput("neighborhood_trend_plot", height = "420px")
          )
        )
      ),

      card = FALSE
    )
  ),

  # Health Impact Page
  nav_panel(
    title = "Health Impact",
    icon = bs_icon("heart-pulse"),
    class = "health-impact-page",

    layout_sidebar(
      sidebar = sidebar(
        class = "sidebar-dark",
        selectInput(
          inputId = "health_indicator",
          label = "Select Health Indicator",
          choices = NULL
        ),
        selectInput(
          inputId = "health_geo_type",
          label = "Geography Type",
          choices = c("All" = "", geo_types),
          selected = ""
        ),
        actionButton(
          inputId = "reset_health",
          label = "Reset Filters"
        )
      ),

      # Add wrapper class so the main panel turns grey too
      div(
        class = "health-impact-content",
        card(
          card_header("Health Impact Trends"),
          plotlyOutput(outputId = "health_trend_plot", height = "400px")
        ),
        card(
          card_header("Geographic Distribution"),
          plotlyOutput(outputId = "health_geo_plot", height = "400px")
        )
      )
    )
  ),

  # Data Explorer Page
  nav_panel(
    title = "Data Explorer",
    icon = bs_icon("table"),
    layout_sidebar(
      sidebar = sidebar(
        class = "sidebar-dark",
        selectInput(
          inputId = "data_name_type",
          label = "Category",
          choices = c("All" = "", unique(air_data$name_type)),
          selected = ""
        ),
        selectInput(
          inputId = "data_geo_type",
          label = "Geography Type",
          choices = c("All" = "", geo_types),
          selected = ""
        ),
        dateRangeInput(
          inputId = "data_date_range",
          label = "Date Range",
          start = min(air_data$start_date, na.rm = TRUE),
          end = max(air_data$start_date, na.rm = TRUE),
          min = min(air_data$start_date, na.rm = TRUE),
          max = max(air_data$start_date, na.rm = TRUE)
        ),
        actionButton(
          inputId = "reset_data",
          label = "Reset Filters"
        )
      ),
      card(
        card_header("Air Quality Dataset"),
        DTOutput("data_table")
      )
    )
  )
)

# Server function
server <- function(input, output, session) {
  # Populate health indicator choices on startup
  observe({
    health_indicators <- air_data |>
      filter(name_type == "symptoms") |>
      pull(name) |>
      unique() |>
      sort()

    # Create human-readable labels from the raw data
    health_indicator_labels <- str_to_title(str_replace_all(
      health_indicators,
      "_",
      " "
    ))
    names(health_indicators) <- health_indicator_labels

    updateSelectInput(
      session,
      "health_indicator",
      choices = health_indicators,
      selected = health_indicators[1]
    )
  })

  # Overview Page: Reset filters
  observeEvent(input$reset_overview, {
    updateSelectInput(
      session,
      "overview_pollutant",
      selected = pollutant_labels[1]
    )
    updateSelectInput(session, "overview_geo_type", selected = geo_types[3])
  })

  # Overview: Temporal trend plot
  observeEvent(input$reset_overview, {
    updateSelectInput(
      session,
      "overview_pollutant",
      selected = pollutant_labels[1]
    )
    updateSelectInput(session, "overview_geo_type", selected = "uhf34")
    updateSelectInput(session, "overview_region", selected = "")
  })

  # RAW DATA FOR TEMPORAL + SPATIAL PLOTS

  overview_raw_data <- reactive({
    req(input$overview_pollutant)

    air_data %>%
      filter(
        name == input$overview_pollutant,
        geo_type_name == input$overview_geo_type
      )
  })

  # MAP DATA (AGGREGATED)

  overview_map_data <- reactive({
    req(input$overview_pollutant)

    air_data %>%
      filter(
        name == input$overview_pollutant,
        geo_type_name == input$overview_geo_type
      ) %>%
      group_by(geo_join_id) %>%
      summarise(mean_value = mean(data_value, na.rm = TRUE))
  })

  # OUTPUT: MAP
  output$overview_map <- renderPlotly({
    df_map <- overview_map_data()

    # Create lookup table for labels
    name_lookup <- air_data %>%
      distinct(geo_join_id, geo_place_name) %>%
      mutate(geo_join_id = as.character(geo_join_id))

    # Select correct shapefile + ID column
    map_config <- switch(
      input$overview_geo_type,
      "borough" = list(sf = map_borough, id_col = "BoroCode"),
      "cd" = list(sf = map_cd, id_col = "GEOCODE"),
      "uhf34" = list(sf = map_uhf34, id_col = "GEOCODE"),
      "uhf42" = list(sf = map_uhf42, id_col = "GEOCODE"),
      "citywide" = list(sf = map_citywide, id_col = "city_id")
    )

    current_map <- map_config$sf
    id_col <- map_config$id_col

    # Prepare SF for join
    sf_ready <- current_map %>%
      mutate(join_id = as.character(.data[[id_col]]))

    df_ready <- df_map %>%
      mutate(join_id = as.character(geo_join_id))

    # FULL JOIN → now includes geo_place_name
    plot_sf <- sf_ready %>%
      left_join(df_ready, by = "join_id") %>%
      left_join(name_lookup, by = c("join_id" = "geo_join_id")) %>%
      mutate(
        tooltip = paste0(
          "<b>",
          geo_place_name %||% "Unknown",
          "</b><br>",
          "Mean Value: ",
          round(mean_value, 2)
        )
      )

    # Build map
    p <- ggplot(plot_sf) +
      geom_sf(
        aes(
          fill = mean_value,
          text = tooltip
        ),
        color = "white",
        size = 0.15
      ) +
      scale_fill_viridis_c(
        option = "plasma",
        name = "Mean Concentration Level"
      ) +
      theme_void() +
      theme(
        panel.background = element_rect(fill = "#0F0F0F", color = NA),
        plot.background = element_rect(fill = "#0F0F0F", color = NA),
        legend.text = element_text(color = "white"),
        legend.title = element_text(color = "white")
      )

    ggplotly(p, tooltip = "text") %>%
      layout(
        paper_bgcolor = "#0F0F0F",
        plot_bgcolor = "#0F0F0F",
        margin = list(l = 0, r = 0, t = 10, b = 0)
      )
  })

  # OUTPUT: TEMPORAL TREND
  output$overview_temporal <- renderPlotly({
    df <- overview_raw_data()

    validate(need(nrow(df) > 0, "No data available."))

    # Add NAAQS Standards
    pollutant_mapping <- c(
      "fine_particles_(pm_2.5)" = "PM2.5",
      "nitrogen_dioxide_(no2)" = "NO2",
      "ozone_(o3)" = "O3"
    )
    selected_code <- pollutant_mapping[input$overview_pollutant]

    standard_to_plot <- naaqs_standards |>
      filter(
        (pollutant_code == "PM2.5" &
          averaging_time == "1 year" &
          primary_secondary == "primary") |
          (pollutant_code == "NO2" & averaging_time == "1 year") |
          (pollutant_code == "O3" & averaging_time == "8 hours")
      ) |>
      filter(pollutant_code == selected_code)

    p <- ggplot(df, aes(x = start_date, y = data_value)) +
      geom_line(color = "#bc51ff", linewidth = 0.7) +
      geom_point(color = "#bc51ff", size = 1.0)

    # Add standard line if it exists for the pollutant
    if (nrow(standard_to_plot) > 0) {
      p <- p +
        geom_hline(
          data = standard_to_plot,
          aes(yintercept = level),
          linetype = "dashed",
          color = "red",
          linewidth = 1
        ) +
        geom_label(
          data = standard_to_plot,
          aes(
            x = min(df$start_date),
            y = level,
            label = paste(pollutant_name, "Standard")
          ),
          hjust = 0,
          vjust = -0.5,
          color = "white",
          fill = "red",
          fontface = "bold"
        )
    }

    p <- p +
      labs(
        x = "Date",
        y = "Concentration"
      ) +
      theme_minimal(base_size = 14) +
      theme(
        text = element_text(color = "white"),
        plot.background = element_rect(fill = "#0F0F0F", color = NA),
        panel.background = element_rect(fill = "#0F0F0F", color = NA),
        axis.text = element_text(color = "white"),
        axis.title = element_text(color = "white")
      )

    ggplotly(p) %>%
      layout(
        paper_bgcolor = "#0F0F0F",
        plot_bgcolor = "#0F0F0F",
        hovermode = "x unified"
      )
  })

  # OUTPUT: TOP NEIGHBORHOODS
  output$overview_spatial <- renderPlotly({
    df <- overview_raw_data()

    validate(need(nrow(df) > 0, "No data available."))

    top10 <- df %>%
      group_by(geo_place_name) %>%
      summarise(mean_value = mean(data_value, na.rm = TRUE)) %>%
      arrange(desc(mean_value)) %>%
      slice_head(n = 10) %>%
      mutate(
        name_clean = names(neighborhoods)[match(geo_place_name, neighborhoods)]
      )

    p <- ggplot(
      top10,
      aes(
        x = reorder(name_clean, mean_value),
        y = mean_value,
        fill = mean_value,
        text = paste0(
          "<b>",
          name_clean,
          "</b><br>",
          "Concentration Mean Value: ",
          round(mean_value, 2)
        )
      )
    ) +
      geom_col() +
      coord_flip() +
      scale_fill_viridis_c(option = "plasma") +
      labs(
        x = "Neighborhood",
        y = "Avg Level"
      ) +
      theme_minimal(base_size = 14) +
      theme(
        legend.position = "none",
        plot.background = element_rect(fill = "#0F0F0F", color = NA),
        panel.background = element_rect(fill = "#0F0F0F", color = NA),
        axis.text = element_text(color = "white"),
        axis.title = element_text(color = "white"),
        plot.title = element_text(color = "white")
      )

    ggplotly(p, tooltip = "text") %>%
      layout(
        paper_bgcolor = "#0F0F0F",
        plot_bgcolor = "#0F0F0F"
      )
  })

  # Neighborhood: Value boxes ----------------------------------------------

  # --- Helper: Get the latest value for a pollutant in the selected neighborhood ---
  latest_value <- function(pollutant_name) {
    air_data %>%
      filter(
        name == pollutant_name,
        geo_place_name == input$neighborhood_select
      ) %>%
      arrange(desc(start_date)) %>%
      slice_head(n = 1)
  }

  # --- Pull standards (NAAQS) for each pollutant ---
  pm25_standard <- naaqs_standards %>%
    filter(
      pollutant_code == "PM2.5",
      averaging_time == "1 year",
      primary_secondary == "primary"
    )

  no2_standard <- naaqs_standards %>%
    filter(
      pollutant_code == "NO2",
      averaging_time == "1 year"
    )

  o3_standard <- naaqs_standards %>%
    filter(
      pollutant_code == "O3",
      averaging_time == "8 hours"
    )

  # card UI fix
  render_pollutant_card_ui <- function(
    data,
    standard_info,
    title,
    base_class,
    unit_digits = 2
  ) {
    if (nrow(data) == 0 || is.na(data$data_value[1])) {
      return(div(
        class = paste("pollutant-card", base_class),
        "No data available"
      ))
    }

    value <- round(data$data_value[1], unit_digits)
    std <- standard_info$level[1]
    unit <- standard_info$unit[1]
    avg <- standard_info$averaging_time[1]

    color_class <- "value-neutral" # Default class
    if (!is.na(std) && !is.null(std)) {
      if (value > std) {
        color_class <- "value-high" # Red
      } else {
        color_class <- "value-low" # Green
      }
    }

    div(
      class = paste("pollutant-card", base_class, color_class),
      strong(title),
      br(),
      HTML(paste(value, unit)),
      br(),
      em(paste(avg, "Standard:", std, unit))
    )
  }

  # --- PM2.5 Card ---
  output$neighborhood_pm25_card <- renderUI({
    render_pollutant_card_ui(
      latest_value("fine_particles_(pm_2.5)"),
      pm25_standard,
      "Fine Particles (PM₂.₅)",
      "pm25-card"
    )
  })

  # --- NO2 Card ---
  output$neighborhood_no2_card <- renderUI({
    render_pollutant_card_ui(
      latest_value("nitrogen_dioxide_(no2)"),
      no2_standard,
      "Nitrogen Dioxide (NO₂)",
      "no2-card"
    )
  })

  # --- Ozone Card ---
  output$neighborhood_o3_card <- renderUI({
    render_pollutant_card_ui(
      latest_value("ozone_(o3)"),
      o3_standard,
      "Ozone (O₃)",
      "o3-card",
      unit_digits = 3
    )
  })

  # Neighborhood: Trend plot
  output$neighborhood_trend_plot <- renderPlotly({
    validate(
      need(input$neighborhood_select, "Select a neighborhood"),
      need(
        length(input$pollutants_compare) > 0,
        "Select at least one pollutant"
      )
    )

    plot_data <- air_data |>
      filter(
        name %in% input$pollutants_compare,
        geo_place_name == input$neighborhood_select,
        !is.na(data_value),
        !is.na(start_date)
      )

    validate(
      need(
        nrow(plot_data) > 0,
        "No data available for selected neighborhood and pollutants"
      )
    )

    # Create readable pollutant names
    plot_data <- plot_data |>
      mutate(
        pollutant = format_pollutant_label(name)
      )

    # Add NAAQS Standards
    pollutant_mapping <- c(
      "fine_particles_(pm_2.5)" = "PM2.5",
      "nitrogen_dioxide_(no2)" = "NO2",
      "ozone_(o3)" = "O3"
    )

    selected_codes <- pollutant_mapping[input$pollutants_compare]

    standards_to_plot <- naaqs_standards |>
      filter(
        (pollutant_code == "PM2.5" &
          averaging_time == "1 year" &
          primary_secondary == "primary") |
          (pollutant_code == "NO2" & averaging_time == "1 year") |
          (pollutant_code == "O3" & averaging_time == "8 hours")
      ) |>
      filter(pollutant_code %in% selected_codes) |>
      # Add the formatted pollutant name for joining with plot data
      mutate(
        pollutant = format_pollutant_label(
          names(pollutant_mapping)[match(pollutant_code, pollutant_mapping)]
        )
      )

    p <- ggplot(
      plot_data,
      aes(x = start_date, y = data_value, color = pollutant, group = pollutant)
    ) +
      geom_line(linewidth = 0.5) +
      geom_point(size = 1) +

      # Standard dashed lines
      geom_hline(
        data = standards_to_plot,
        aes(yintercept = level, color = pollutant),
        linetype = "dashed",
        linewidth = 1
      ) +

      # Label for standard
      geom_label(
        data = standards_to_plot,
        aes(
          x = min(plot_data$start_date),
          y = level,
          label = paste(pollutant_name, "Standard")
        ),
        hjust = 0,
        vjust = -0.5,
        fill = "#000000",
        color = "white",
        fontface = "bold"
      ) +

      labs(
        x = "Date",
        y = "Concentration",
        color = "Pollutant",
        title = paste(
          "Pollutant Trends in",
          names(neighborhoods)[match(input$neighborhood_select, neighborhoods)]
        )
      ) +
      scale_color_manual(
        values = c(
          "Fine Particles (PM₂.₅)" = "#FFA07A", # soft light peach instead of black
          "Nitrogen Dioxide (NO₂)" = "#DA70D6", # your purple
          "Ozone (O₃)" = "#FFFACD" # soft yellow
        )
      ) +

      theme_minimal(base_size = 14) +
      theme(
        plot.background = element_rect(fill = "#0F0F0F", color = NA),
        panel.background = element_rect(fill = "#0F0F0F", color = NA),
        legend.background = element_rect(fill = "#0F0F0F", color = NA),
        legend.key = element_rect(fill = "#0F0F0F", color = NA),

        text = element_text(color = "white"),
        axis.text = element_text(color = "white"),
        axis.title = element_text(color = "white"),
        plot.title = element_text(color = "white", face = "bold"),

        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),

        legend.position = "bottom"
      )
  })

  #Neighborhood Map ------------------------------------------------------------
  output$neighborhood_map <- renderPlotly({
    req(input$neighborhood_select)

    # 1. Selected neighborhood → join_id
    selected_join <- air_data %>%
      filter(geo_place_name == input$neighborhood_select) %>%
      pull(geo_join_id) %>%
      unique() %>%
      as.character()

    # 2. Build lookup table
    name_lookup <- air_data %>%
      distinct(geo_join_id, geo_place_name) %>%
      mutate(geo_join_id = as.character(geo_join_id))

    # 3. Prepare UHF34 shapefile
    map_clean <- map_uhf34 %>%
      mutate(join_id = as.character(GEOCODE)) %>%
      left_join(name_lookup, by = c("join_id" = "geo_join_id")) %>%
      mutate(
        label = str_to_title(str_replace_all(geo_place_name, "_", " ")),
        key = geo_place_name, # used for clicking
        selected = join_id == selected_join # highlight selected region
      )

    # 4. Build ggplot map
    gp <- ggplot(map_clean) +
      geom_sf(
        aes(
          fill = selected,
          text = label,
          key = key
        ),
        color = "#777777",
        size = 0.25
      ) +
      scale_fill_manual(
        values = c("TRUE" = "#BC51FF", "FALSE" = "#2E2E2E"),
        guide = "none"
      ) +
      theme_void() +
      theme(
        plot.background = element_rect(fill = "#0F0F0F", color = NA),
        panel.background = element_rect(fill = "#0F0F0F", color = NA)
      )

    # 5. Convert to Plotly + register click
    p <- ggplotly(
      gp,
      tooltip = "text",
      source = "neighborhood_map"
    )

    event_register(p, "plotly_click")

    p %>%
      config(displayModeBar = FALSE) %>%
      layout(
        paper_bgcolor = "#0F0F0F",
        plot_bgcolor = "#0F0F0F",
        margin = list(l = 0, r = 0, t = 0, b = 0)
      )
  })

  # CLICK → updates dropdown ---------------------------------------------------
  observeEvent(event_data("plotly_click", source = "neighborhood_map"), {
    click <- event_data("plotly_click", source = "neighborhood_map")

    if (!is.null(click$key) && click$key != "") {
      updateSelectInput(session, "neighborhood_select", selected = click$key)
    }
  })

  # Health Impact: Trend plot
  output$health_trend_plot <- renderPlotly({
    validate(
      need(input$health_indicator, "Select a health indicator")
    )

    data_filtered <- air_data |>
      filter(
        name == input$health_indicator,
        !is.na(data_value),
        !is.na(start_date)
      )

    if (input$health_geo_type != "") {
      data_filtered <- data_filtered |>
        filter(geo_type_name == input$health_geo_type)
    }

    plot_data <- data_filtered |>
      group_by(start_date) |>
      summarise(
        mean_value = mean(data_value, na.rm = TRUE),
        .groups = "drop"
      ) |>
      filter(!is.na(mean_value), !is.infinite(mean_value))

    validate(
      need(
        nrow(plot_data) > 0,
        "No data available for selected health indicator"
      )
    )
    p <- ggplot(plot_data, aes(x = start_date, y = mean_value)) +

      # Soft colored line (app accent color)
      geom_line(
        color = "#BC51FF",
        linewidth = 1.3
      ) +

      # Larger, styled points
      geom_point(
        color = "white",
        fill = "#BC51FF",
        size = 3,
        shape = 21,
        stroke = 1
      ) +

      labs(
        x = "Date",
        y = "Mean Value",
        title = str_to_title(str_replace_all(input$health_indicator, "_", " "))
      ) +

      theme_minimal(base_size = 16) +
      theme(
        text = element_text(family = "Nunito"),
        plot.title = element_text(
          size = 13,
          face = "bold",
          hjust = 0.5
        ),

        axis.title = element_text(size = 10, face = "bold", color = "#555555"),
        axis.text = element_text(size = 10, face = "bold", color = "#555555"),

        panel.grid.major = element_line(color = "#DDDDDD", linewidth = 0.3),
        panel.grid.minor = element_blank(),

        plot.background = element_rect(fill = "#ffffffff", color = NA),
        panel.background = element_rect(fill = "#ffffffff", color = NA)
      )

    ggplotly(p) |>
      layout(
        hovermode = "x unified",
        paper_bgcolor = "#ffffffff",
        plot_bgcolor = "#F7F7F7"
      )
  })

  # Health Impact: Geographic distribution
  output$health_geo_plot <- renderPlotly({
    validate(
      need(input$health_indicator, "Select a health indicator")
    )

    data_filtered <- air_data |>
      filter(name == input$health_indicator)

    if (input$health_geo_type != "") {
      data_filtered <- data_filtered |>
        filter(geo_type_name == input$health_geo_type)
    }

    plot_data <- data_filtered |>
      group_by(geo_place_name) |>
      summarise(
        mean_value = mean(data_value, na.rm = TRUE),
        .groups = "drop"
      ) |>
      arrange(desc(mean_value)) |>
      slice_head(n = 15) |>
      mutate(
        geo_place_name = names(neighborhoods)[match(
          geo_place_name,
          neighborhoods
        )]
      )

    p <- ggplot(
      plot_data,
      aes(
        x = reorder(geo_place_name, mean_value),
        y = mean_value,
        fill = mean_value
      )
    ) +
      geom_col() +
      coord_flip() +
      scale_fill_viridis_c(option = "B") +
      labs(
        x = "Neighborhood",
        y = "Mean Value",
        title = "Top 15 Neighborhoods by Health Impact"
      ) +
      theme_minimal(base_size = 14) +
      theme(legend.position = "none") +
      theme(
        text = element_text(family = "Nunito"),
        plot.title = element_text(
          size = 13,
          face = "bold",
          hjust = 0.5
        ),

        axis.title = element_text(size = 10, face = "bold", color = "#555555"),
        axis.text = element_text(size = 10, face = "bold", color = "#555555"),

        panel.grid.major = element_line(color = "#DDDDDD", linewidth = 0.3),
        panel.grid.minor = element_blank(),

        plot.background = element_rect(fill = "#ffffffff", color = NA),
        panel.background = element_rect(fill = "#ffffffff", color = NA)
      )

    ggplotly(p)
  })

  # Data Explorer: Reset filters
  observeEvent(input$reset_data, {
    updateSelectInput(session, "data_name_type", selected = "")
    updateSelectInput(session, "data_geo_type", selected = "")
    updateDateRangeInput(
      session,
      "data_date_range",
      start = min(air_data$start_date, na.rm = TRUE),
      end = max(air_data$start_date, na.rm = TRUE)
    )
  })

  # Data Explorer: Filtered data table
  filtered_data <- reactive({
    data <- air_data

    if (input$data_name_type != "") {
      data <- data |> filter(name_type == input$data_name_type)
    }

    if (input$data_geo_type != "") {
      data <- data |> filter(geo_type_name == input$data_geo_type)
    }

    data <- data |>
      filter(
        start_date >= input$data_date_range[1],
        start_date <= input$data_date_range[2]
      )

    return(data)
  })

  output$data_table <- renderDT({
    validate(
      need(nrow(filtered_data()) > 0, "No data matches the selected filters.")
    )

    filtered_data() |>
      select(
        unique_id,
        name,
        name_type,
        measure,
        measure_info,
        geo_type_name,
        geo_place_name,
        data_value,
        start_date,
        end_date,
        duration_days
      ) |>
      datatable(
        options = list(
          pageLength = 15,
          scrollX = TRUE,
          dom = 'Bfrtip',
          buttons = c('copy', 'csv', 'excel')
        ),
        rownames = FALSE,
        filter = 'top'
      )
  })
}

# Run the app -------------------------------------------------------------
shinyApp(ui = ui, server = server)
