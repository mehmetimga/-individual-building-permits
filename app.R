library(shiny)
library(bslib)
library(dplyr)
library(readr)
library(ggplot2)
library(lubridate)
library(scales)

# ── Data loading ─────────────────────────────────────────────────────────────
permits_df <- read_delim(
  "data/raw/issued-building-permits.csv",
  delim = ";",
  show_col_types = FALSE
) |>
  mutate(
    IssueDate = as.Date(IssueDate),
    PermitNumberCreatedDate = as.Date(PermitNumberCreatedDate),
    TypeOfWork = trimws(as.character(TypeOfWork))
  )

earliest_date <- min(permits_df$IssueDate, na.rm = TRUE)
latest_date   <- max(permits_df$IssueDate, na.rm = TRUE)

area_choices  <- c("All", sort(unique(na.omit(permits_df$GeoLocalArea))))
type_choices  <- sort(unique(na.omit(permits_df$TypeOfWork)))

# ── UI ───────────────────────────────────────────────────────────────────────
ui <- page_sidebar(
  title = "Vancouver Building Permits",
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly",
    primary = "#6C5CE7"
  ),

  sidebar = sidebar(
    width = 280,
    dateRangeInput(
      "date_range", "Date Range",
      start = earliest_date, end = latest_date,
      min = earliest_date,   max = latest_date
    ),
    checkboxGroupInput(
      "work_type", "Type of Work",
      choices  = type_choices,
      selected = type_choices
    ),
    selectizeInput(
      "area", "Neighbourhood",
      choices  = area_choices,
      selected = "All"
    ),
    actionButton("reset", "Reset Filters", class = "btn-primary w-100")
  ),

  layout_column_wrap(
    width = 1 / 2,
    value_box(
      title = "Permits Issued",
      value = textOutput("permits_count"),
      showcase = bsicons::bs_icon("file-earmark-text"),
      theme = "primary"
    ),
    value_box(
      title = "Avg Processing Time",
      value = textOutput("avg_days"),
      showcase = bsicons::bs_icon("clock"),
      theme = "secondary"
    )
  ),

  card(
    card_header("Permit Volume Over Time"),
    plotOutput("volume_plot", height = "300px"),
    full_screen = TRUE
  ),

  card(
    card_header("Top Neighbourhoods"),
    plotOutput("top_neighbourhoods_plot", height = "350px"),
    full_screen = TRUE
  )
)

# ── Server ───────────────────────────────────────────────────────────────────
server <- function(input, output, session) {

  # Reset filters

  observeEvent(input$reset, {
    updateDateRangeInput(session, "date_range",
                         start = earliest_date, end = latest_date)
    updateCheckboxGroupInput(session, "work_type", selected = type_choices)
    updateSelectizeInput(session, "area", selected = "All")
  })

  # Reactive filtered dataset

  filtered_data <- reactive({
    df <- permits_df

    df <- df |>
      filter(
        IssueDate >= input$date_range[1],
        IssueDate <= input$date_range[2]
      )

    if (length(input$work_type) > 0) {
      df <- df |> filter(TypeOfWork %in% input$work_type)
    } else {
      df <- df |> slice(0)
    }

    if (input$area != "All") {
      df <- df |> filter(GeoLocalArea == input$area)
    }

    df
  })

  # Value box: total permits

  output$permits_count <- renderText({
    format(nrow(filtered_data()), big.mark = ",")
  })

  # Value box: average processing days
  output$avg_days <- renderText({
    df <- filtered_data()
    if (nrow(df) == 0) return("0 Days")

    days <- as.numeric(
      difftime(df$IssueDate, df$PermitNumberCreatedDate, units = "days")
    )
    days <- days[!is.na(days)]
    if (length(days) == 0) return("0 Days")

    paste0(round(mean(days), 1), " Days")
  })

  # Line chart: permit volume over time
  output$volume_plot <- renderPlot({
    df <- filtered_data()
    if (nrow(df) == 0) {
      return(
        ggplot() +
          annotate("text", x = 0.5, y = 0.5, label = "No data", size = 6,
                   colour = "grey60") +
          theme_void()
      )
    }

    monthly <- df |>
      mutate(month = floor_date(IssueDate, "month")) |>
      count(month)

    ggplot(monthly, aes(month, n)) +
      geom_line(colour = "#6C5CE7", linewidth = 1) +
      scale_x_date(date_labels = "%Y", date_breaks = "2 years") +
      scale_y_continuous(labels = comma) +
      labs(x = "Year", y = "Permits Issued") +
      theme_minimal(base_size = 14) +
      theme(
        plot.background  = element_rect(fill = "transparent", colour = NA),
        panel.background = element_rect(fill = "transparent", colour = NA),
        panel.grid.minor = element_blank()
      )
  }, bg = "transparent")

  # Bar chart: top neighbourhoods
  output$top_neighbourhoods_plot <- renderPlot({
    df <- filtered_data()
    if (nrow(df) == 0) {
      return(
        ggplot() +
          annotate("text", x = 0.5, y = 0.5, label = "No data", size = 6,
                   colour = "grey60") +
          theme_void()
      )
    }

    top <- df |>
      count(GeoLocalArea, name = "permits") |>
      slice_max(permits, n = 10) |>
      mutate(GeoLocalArea = reorder(GeoLocalArea, permits))

    ggplot(top, aes(permits, GeoLocalArea)) +
      geom_col(fill = "#6C5CE7") +
      scale_x_continuous(labels = comma) +
      labs(x = "Permit Count", y = "Neighbourhood") +
      theme_minimal(base_size = 14) +
      theme(
        plot.background  = element_rect(fill = "transparent", colour = NA),
        panel.background = element_rect(fill = "transparent", colour = NA),
        panel.grid.minor = element_blank()
      )
  }, bg = "transparent")
}

shinyApp(ui, server)
