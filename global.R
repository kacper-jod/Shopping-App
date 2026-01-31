library(DBI)
library(RPostgres)
library(shiny)
library(DT)


con <- dbConnect(
  RPostgres::Postgres(),
  dbname = "shopping",
  host = "localhost",
  port = 5432,
  user = "postgres",
  #password = 
)

product_types <- dbGetQuery(con, "SELECT product_type_name FROM producttype ORDER BY product_type_name")
types_choices <- product_types$product_type_name


onStop(function() {
  dbDisconnect(con)
})