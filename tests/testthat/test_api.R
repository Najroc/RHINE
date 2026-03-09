library(httr2)
library(jsonlite)
library(lubridate)
library(xts)

# Source R/ files relative to project root
root <- rprojroot::find_root(rprojroot::has_file("CLAUDE.md"))
for (f in list.files(file.path(root, "R"), pattern = "\\.R$", full.names = TRUE)) {
  source(f)
}

test_that("po_stations returns Rhine stations", {
  skip_if_offline()
  result <- po_stations()
  expect_s3_class(result, "data.frame")
  expect_true(nrow(result) > 20)
  expect_true(all(c("uuid", "name", "km", "latitude", "longitude") %in% names(result)))
})

test_that("po_current returns valid measurement", {
  skip_if_offline()
  stations <- po_stations()
  result <- po_current(stations$uuid[1])
  expect_s3_class(result, "data.frame")
  expect_true(result$value_cm > 0 && result$value_cm < 2000)
})

test_that("po_history returns time series", {
  skip_if_offline()
  stations <- po_stations()
  result <- po_history(stations$uuid[1], days = 1)
  expect_s3_class(result, "data.frame")
  expect_true(nrow(result) > 50)
})

test_that("basel_current returns measurement", {
  skip_if_offline()
  result <- basel_current()
  expect_s3_class(result, "data.frame")
  expect_true(result$value_cm > 0)
})

test_that("build_station_registry includes all sources", {
  skip_if_offline()
  reg <- build_station_registry()
  expect_s3_class(reg, "data.frame")
  expect_true(all(c("pegelonline", "rws", "basel") %in% reg$source))
})

test_that("build_xts converts to xts object", {
  df <- data.frame(
    timestamp = as.POSIXct(c("2026-01-01 10:00", "2026-01-01 10:15"), tz = "UTC"),
    value_cm  = c(300, 305)
  )
  result <- build_xts(df)
  expect_s3_class(result, "xts")
  expect_equal(nrow(result), 2)
})

test_that("standardize_measurement normalizes to UTC", {
  df <- data.frame(
    timestamp = as.POSIXct("2026-03-09 10:00:00", tz = "CET"),
    value_cm  = 350
  )
  result <- standardize_measurement(df, "TEST", "pegelonline")
  expect_equal(names(result), c("timestamp", "value_cm", "station", "source"))
  expect_equal(result$station, "TEST")
  expect_equal(attr(result$timestamp, "tzone"), "UTC")
})
