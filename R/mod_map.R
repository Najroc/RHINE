# Leaflet map module — displays Rhine stations as markers
# Click a marker to select it and update the dashboard

map_ui <- function(id) {
  ns <- shiny::NS(id)
  leaflet::leafletOutput(ns("map"), height = "500px")
}

map_server <- function(id, stations, selected_station) {
  shiny::moduleServer(id, function(input, output, session) {

    source_colors <- c(
      pegelonline = "#2171b5",
      rws         = "#e6550d",
      basel       = "#d62728"
    )

    output$map <- leaflet::renderLeaflet({
      st <- stations()
      shiny::req(st)

      leaflet::leaflet(st) |>
        leaflet::addProviderTiles(leaflet::providers$CartoDB.Positron) |>
        leaflet::setView(lng = 8, lat = 50, zoom = 6) |>
        leaflet::addCircleMarkers(
          lng       = ~longitude,
          lat       = ~latitude,
          radius    = 7,
          color     = ~source_colors[source],
          fillColor = ~source_colors[source],
          fillOpacity = 0.7,
          stroke    = TRUE,
          weight    = 1,
          layerId   = ~uuid,
          label     = ~name,
          popup     = ~paste0(
            "<b>", name, "</b><br>",
            longname, "<br>",
            "km ", km, " | ", agency
          )
        )
    })

    shiny::observeEvent(input$map_marker_click, {
      click <- input$map_marker_click
      if (is.null(click)) return()

      st <- stations()
      row <- st[st$uuid == click$id, ]
      if (nrow(row) == 0) return()

      selected_station(list(
        uuid   = row$uuid,
        name   = row$name,
        source = row$source,
        km     = row$km
      ))

      # Highlight selected marker with a ring
      leaflet::leafletProxy("map", session) |>
        leaflet::removeShape("selection_ring") |>
        leaflet::addCircleMarkers(
          lng         = click$lng,
          lat         = click$lat,
          radius      = 12,
          color       = "#333333",
          fillOpacity = 0,
          weight      = 3,
          layerId     = "selection_ring"
        )
    })
  })
}
