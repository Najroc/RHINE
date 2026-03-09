# Pegelonline REST API (German Federal Waterways)
# https://pegelonline.wsv.de/webservices/rest-api/v2
# Public, no auth required. Updates every 15 min. Max 31 days history.

PEGELONLINE_BASE <- "https://pegelonline.wsv.de/webservices/rest-api/v2"

po_stations <- function() {
  tryCatch({
    resp <- httr2::request(PEGELONLINE_BASE) |>
      httr2::req_url_path_append("stations.json") |>
      httr2::req_url_query(waters = "RHEIN") |>
      httr2::req_retry(max_tries = 2) |>
      httr2::req_timeout(10) |>
      httr2::req_perform()

    raw <- httr2::resp_body_json(resp, simplifyVector = TRUE)

    data.frame(
      uuid      = raw$uuid,
      name      = raw$shortname,
      longname  = raw$longname,
      km        = raw$km,
      longitude = raw$longitude,
      latitude  = raw$latitude,
      agency    = raw$agency,
      source    = "pegelonline",
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    warning("po_stations failed: ", e$message)
    NULL
  })
}

po_current <- function(uuid) {
  tryCatch({
    resp <- httr2::request(PEGELONLINE_BASE) |>
      httr2::req_url_path_append("stations", uuid, "W", "currentmeasurement.json") |>
      httr2::req_retry(max_tries = 2) |>
      httr2::req_timeout(10) |>
      httr2::req_perform()

    raw <- httr2::resp_body_json(resp)

    data.frame(
      timestamp = lubridate::ymd_hms(raw$timestamp, tz = "CET"),
      value_cm  = raw$value,
      state_mnw = raw$stateMnwMhw %||% NA_character_,
      state_nsw = raw$stateNswHsw %||% NA_character_,
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    warning("po_current failed for ", uuid, ": ", e$message)
    NULL
  })
}

po_history <- function(uuid, days = 15) {
  tryCatch({
    period <- paste0("P", min(days, 31), "D")

    resp <- httr2::request(PEGELONLINE_BASE) |>
      httr2::req_url_path_append("stations", uuid, "W", "measurements.json") |>
      httr2::req_url_query(start = period) |>
      httr2::req_retry(max_tries = 2) |>
      httr2::req_timeout(15) |>
      httr2::req_perform()

    raw <- httr2::resp_body_json(resp, simplifyVector = TRUE)

    data.frame(
      timestamp = lubridate::ymd_hms(raw$timestamp, tz = "CET"),
      value_cm  = raw$value,
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    warning("po_history failed for ", uuid, ": ", e$message)
    NULL
  })
}
