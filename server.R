server <- function(input, output, session) {

  # Shared state: which station is selected
  selected_station <- reactiveVal(NULL)

  # Station registry (fetched once at startup)
  stations <- reactive({
    build_station_registry()
  })

  # Map module
  map_server("map", stations = stations, selected_station = selected_station)

  # Fetch history when station or days selector changes
  history_raw <- reactive({
    req(selected_station())
    st   <- selected_station()
    days <- as.integer(input$days)

    if (st$source == "pegelonline") {
      po_history(st$uuid, days = days)
    } else if (st$source == "rws") {
      rws_lobith_history(days = days)
    } else if (st$source == "basel") {
      basel_history(days = days)
    }
  })

  history_xts <- reactive({
    req(history_raw())
    build_xts(history_raw())
  })

  # Time series module
  timeseries_server("ts",
    selected_station = selected_station,
    history_data     = history_xts
  )

  # Current measurement (polled every 5 min)
  current <- reactivePoll(
    intervalMillis = 300000,
    session        = session,
    checkFunc      = function() {
      list(selected_station(), Sys.time())
    },
    valueFunc = function() {
      st <- selected_station()
      if (is.null(st)) return(NULL)

      if (st$source == "pegelonline") {
        po_current(st$uuid)
      } else if (st$source == "rws") {
        rws_lobith_current()
      } else if (st$source == "basel") {
        basel_current()
      }
    }
  )

  # Value box outputs
  output$current_level <- renderText({
    validate(need(current(), "Select a station"))
    paste0(round(current()$value_cm), " cm")
  })

  output$current_status <- renderText({
    validate(need(current(), ""))
    cur <- current()
    if ("state_mnw" %in% names(cur) && !is.na(cur$state_mnw)) {
      cur$state_mnw
    } else {
      "OK"
    }
  })

  output$last_updated <- renderText({
    validate(need(current(), ""))
    paste("Updated:", format(current()$timestamp, "%H:%M %d %b %Y"))
  })

  output$station_info <- renderUI({
    st <- selected_station()
    if (is.null(st)) {
      return(p(class = "text-muted", "No station selected"))
    }
    tagList(
      h5(st$name),
      p(paste("Source:", st$source)),
      p(paste("River km:", st$km))
    )
  })
}
