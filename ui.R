ui <- page_sidebar(
  title = "Rhine Water Levels",
  theme = bs_theme(version = 5, bootswatch = "flatly"),

  tags$head(tags$link(rel = "stylesheet", href = "custom.css")),

  sidebar = sidebar(
    title = "Controls",
    width = 300,
    selectInput("days", "History (days)",
      choices  = c(1, 3, 7, 15, 30),
      selected = 7
    ),
    hr(),
    p("Click a station on the map to view its data."),
    uiOutput("station_info")
  ),

  layout_columns(
    col_widths = c(7, 5),
    card(
      card_header("Station Map"),
      card_body(
        padding = 0,
        map_ui("map")
      )
    ),
    card(
      card_header("Current Levels"),
      card_body(
        layout_columns(
          col_widths = 12,
          value_box(
            title = "Water Level",
            value = textOutput("current_level"),
            theme = "primary"
          ),
          value_box(
            title = "Status",
            value = textOutput("current_status"),
            theme = "success"
          )
        )
      )
    )
  ),

  card(
    card_header(
      class = "d-flex justify-content-between",
      "Water Level History",
      span(class = "text-muted small", textOutput("last_updated", inline = TRUE))
    ),
    timeseries_ui("ts")
  )
)
