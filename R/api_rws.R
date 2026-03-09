# Rijkswaterstaat WaterWebServices API (Dutch waterways)
# https://waterwebservices.rijkswaterstaat.nl
# Public, no auth required. Updates every 5 min.
# Uses POST requests with JSON body.

RWS_BASE <- "https://waterwebservices.rijkswaterstaat.nl"

rws_lobith_current <- function() {
  tryCatch({
    now <- Sys.time()
    body <- list(
      AquoMetadataLijst = list(
        list(
          Compartiment = list(Code = "OW"),
          Eenheid      = list(Code = "cm"),
          Grootheid    = list(Code = "WATHTE")
        )
      ),
      LocatieLijst = list(
        list(X = 197464, Y = 429813, Code = "LOBI")
      ),
      Periode = list(
        Begindatumtijd = format(now - 3600, "%Y-%m-%dT%H:%M:%S.000+01:00"),
        Einddatumtijd  = format(now, "%Y-%m-%dT%H:%M:%S.000+01:00")
      )
    )

    resp <- httr2::request(RWS_BASE) |>
      httr2::req_url_path_append(
        "ONLINEWAARNEMINGENSERVICES_DBO", "OphalenWaarnemingen"
      ) |>
      httr2::req_body_json(body) |>
      httr2::req_retry(max_tries = 2) |>
      httr2::req_timeout(15) |>
      httr2::req_perform()

    raw <- httr2::resp_body_json(resp)

    if (!isTRUE(raw$Succesvol) || length(raw$WaarnemingenLijst) == 0) {
      return(NULL)
    }

    metingen <- raw$WaarnemingenLijst[[1]]$MetingenLijst
    latest <- metingen[[length(metingen)]]

    data.frame(
      timestamp = lubridate::ymd_hms(latest$Tijdstip, tz = "CET"),
      value_cm  = latest$Meetwaarde$Waarde_Numeriek,
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    warning("rws_lobith_current failed: ", e$message)
    NULL
  })
}

rws_lobith_history <- function(days = 7) {
  tryCatch({
    now <- Sys.time()
    start <- now - (days * 86400)
    body <- list(
      AquoMetadataLijst = list(
        list(
          Compartiment = list(Code = "OW"),
          Eenheid      = list(Code = "cm"),
          Grootheid    = list(Code = "WATHTE")
        )
      ),
      LocatieLijst = list(
        list(X = 197464, Y = 429813, Code = "LOBI")
      ),
      Periode = list(
        Begindatumtijd = format(start, "%Y-%m-%dT%H:%M:%S.000+01:00"),
        Einddatumtijd  = format(now, "%Y-%m-%dT%H:%M:%S.000+01:00")
      )
    )

    resp <- httr2::request(RWS_BASE) |>
      httr2::req_url_path_append(
        "ONLINEWAARNEMINGENSERVICES_DBO", "OphalenWaarnemingen"
      ) |>
      httr2::req_body_json(body) |>
      httr2::req_retry(max_tries = 2) |>
      httr2::req_timeout(15) |>
      httr2::req_perform()

    raw <- httr2::resp_body_json(resp)

    if (!isTRUE(raw$Succesvol) || length(raw$WaarnemingenLijst) == 0) {
      return(NULL)
    }

    metingen <- raw$WaarnemingenLijst[[1]]$MetingenLijst
    timestamps <- vapply(metingen, function(m) m$Tijdstip, character(1))
    values <- vapply(metingen, function(m) m$Meetwaarde$Waarde_Numeriek, numeric(1))

    data.frame(
      timestamp = lubridate::ymd_hms(timestamps, tz = "CET"),
      value_cm  = values,
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    warning("rws_lobith_history failed: ", e$message)
    NULL
  })
}
