# Basel Open Data API (Swiss Rhine at Basel)
# https://data.bs.ch/api/explore/v2.1/catalog/datasets/100089
# Public, no auth required. Updates every 5 min.

BASEL_BASE <- "https://data.bs.ch/api/explore/v2.1"

basel_current <- function() {
  tryCatch({
    resp <- httr2::request(BASEL_BASE) |>
      httr2::req_url_path_append("catalog", "datasets", "100089", "records") |>
      httr2::req_url_query(limit = 1, order_by = "-timestamp") |>
      httr2::req_retry(max_tries = 2) |>
      httr2::req_timeout(10) |>
      httr2::req_perform()

    raw <- httr2::resp_body_json(resp)
    rec <- raw$results[[1]]

    data.frame(
      timestamp = lubridate::ymd_hms(rec$timestamp, tz = "UTC"),
      value_cm  = rec$pegel,
      discharge = rec$abfluss,
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    warning("basel_current failed: ", e$message)
    NULL
  })
}

basel_history <- function(days = 7) {
  tryCatch({
    since <- format(Sys.time() - days * 86400, "%Y-%m-%dT%H:%M:%S")

    resp <- httr2::request(BASEL_BASE) |>
      httr2::req_url_path_append("catalog", "datasets", "100089", "records") |>
      httr2::req_url_query(
        limit    = 2000,
        order_by = "timestamp",
        where    = paste0("timestamp >= '", since, "'")
      ) |>
      httr2::req_retry(max_tries = 2) |>
      httr2::req_timeout(15) |>
      httr2::req_perform()

    raw <- httr2::resp_body_json(resp)

    if (length(raw$results) == 0) return(NULL)

    timestamps <- vapply(raw$results, function(r) r$timestamp, character(1))
    values     <- vapply(raw$results, function(r) r$pegel %||% NA_real_, numeric(1))
    discharge  <- vapply(raw$results, function(r) r$abfluss %||% NA_real_, numeric(1))

    data.frame(
      timestamp = lubridate::ymd_hms(timestamps, tz = "UTC"),
      value_cm  = values,
      discharge = discharge,
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    warning("basel_history failed: ", e$message)
    NULL
  })
}
