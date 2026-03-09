# Rhine Water Level Dashboard

R Shiny dashboard displaying real-time water levels at stations along the Rhine river.

## Run

```r
shiny::runApp("D:/RHINE")
```

## Test

```r
testthat::test_dir("tests/testthat")
```

## Conventions

- **R style**: tidyverse style guide, base R pipe `|>`, snake_case for all names
- **Package loading**: All `library()` calls in `global.R` only; `R/*.R` files assume packages are loaded
- **Shiny modules**: Separate `*_ui()` / `*_server()` functions, files prefixed `mod_`
- **API wrappers**: Files prefixed `api_`, all HTTP calls wrapped in `tryCatch()` returning `NULL` on failure
- **Layout**: bslib for UI components (`page_sidebar`, `card`, `value_box`)
- **HTTP**: httr2 with `req_retry(max_tries = 2)` on all requests
- **Charts**: dygraphs for time series, leaflet for maps
- **Error display**: `shiny::validate(need(...))` for user-friendly messages
- **Dependencies**: Managed with renv; run `renv::snapshot()` after adding packages

## APIs

All public, no API keys required:
- **Pegelonline** (Germany): `https://pegelonline.wsv.de/webservices/rest-api/v2` — GET, JSON
- **Rijkswaterstaat** (Netherlands): `https://waterwebservices.rijkswaterstaat.nl` — POST, JSON
- **Basel Open Data** (Switzerland): `https://data.bs.ch/api/explore/v2.1/catalog/datasets/100089` — GET, JSON
