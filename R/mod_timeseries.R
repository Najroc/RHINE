# Dygraphs time series module — shows water level history for selected station

timeseries_ui <- function(id) {
  ns <- shiny::NS(id)
  dygraphs::dygraphOutput(ns("dygraph"), height = "300px")
}

timeseries_server <- function(id, selected_station, history_data) {
  shiny::moduleServer(id, function(input, output, session) {

    output$dygraph <- dygraphs::renderDygraph({
      shiny::req(history_data())
      shiny::req(selected_station())

      st_name <- selected_station()$name

      dygraphs::dygraph(history_data(), main = paste("Water Level \u2014", st_name)) |>
        dygraphs::dyOptions(
          colors      = "#2171b5",
          fillGraph   = TRUE,
          fillAlpha   = 0.15,
          strokeWidth = 1.5
        ) |>
        dygraphs::dyAxis("y", label = "Water Level (cm)") |>
        dygraphs::dyRangeSelector(height = 30)
    })
  })
}
