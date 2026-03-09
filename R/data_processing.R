# Data processing and standardization across APIs

standardize_measurement <- function(df, station_name, source) {
  if (is.null(df) || nrow(df) == 0) return(NULL)

  result <- data.frame(
    timestamp = lubridate::with_tz(df$timestamp, tzone = "UTC"),
    value_cm  = df$value_cm,
    station   = station_name,
    source    = source,
    stringsAsFactors = FALSE
  )
  result
}

build_station_registry <- function() {
  stations <- po_stations()

  extra <- data.frame(
    uuid      = c("LOBITH_RWS", "BASEL_ODS"),
    name      = c("LOBITH", "BASEL"),
    longname  = c("LOBITH (NL)", "BASEL-RHEINHALLE (CH)"),
    km        = c(862.2, 164.3),
    longitude = c(6.1094, 7.6167),
    latitude  = c(51.8489, 47.5596),
    agency    = c("Rijkswaterstaat", "Basel-Stadt"),
    source    = c("rws", "basel"),
    stringsAsFactors = FALSE
  )

  if (is.null(stations)) {
    fallback <- tryCatch(
      read.csv("data/stations.csv", stringsAsFactors = FALSE),
      error = function(e) NULL
    )
    if (!is.null(fallback)) return(fallback)
    return(extra)
  }

  rbind(stations, extra)
}

build_xts <- function(df) {
  if (is.null(df) || nrow(df) == 0) return(NULL)
  ts_df <- standardize_measurement(df, "tmp", "tmp")
  xts::xts(ts_df$value_cm, order.by = ts_df$timestamp)
}
