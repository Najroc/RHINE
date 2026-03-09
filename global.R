library(jsonlite)
library(httr2)
library(xts)
library(lubridate)
library(leaflet)
library(dygraphs)
library(bslib)
library(shiny)  # Load last so shiny::validate is not masked

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) {
  source(f)
}
