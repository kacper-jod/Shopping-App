library(shiny)
library(DT)
library(DBI)

typesCategoriesUI <- 
  fluidPage(
    h3("Typy produktów"),
    DTOutput("dtProductTypes"),
    textInput("newProductType", "Nowy typ produktu"),
    actionButton("addProductType", "Dodaj typ produktu"),
    hr(),
    
    h3("Kategorie"),
    DTOutput("dtCategories"),
    textInput("newCategory", "Nowa kategoria"),
    actionButton("addCategory", "Dodaj kategorię")
  )


typesCategoriesServer <- function(input, output, session, conn) {

  output$dtProductTypes <- renderDT({
    dbGetQuery(conn, "SELECT product_type_name FROM ProductType ORDER BY product_type_name")
  }, server = FALSE)
  
  output$dtCategories <- renderDT({
    dbGetQuery(conn, "SELECT category_name FROM Category ORDER BY category_name")
  }, server = FALSE)
  
  observeEvent(input$addProductType, {
    req(input$newProductType)
    dbExecute(conn,
      "INSERT INTO ProductType (product_type_name) VALUES ($1) ON CONFLICT (product_type_name) DO NOTHING",
      params = list(input$newProductType)
    )
    output$dtProductTypes <- renderDT({
      dbGetQuery(conn, "SELECT product_type_name FROM ProductType ORDER BY product_type_name")
    }, server = FALSE)
    updateTextInput(session, "newProductType", value = "")
  })
  
  observeEvent(input$addCategory, {
    req(input$newCategory)
    dbExecute(conn,
      "INSERT INTO Category (category_name) VALUES ($1) ON CONFLICT (category_name) DO NOTHING",
      params = list(input$newCategory)
    )
    output$dtCategories <- renderDT({
      dbGetQuery(conn, "SELECT category_name FROM Category ORDER BY category_name")
    }, server = FALSE)
    updateTextInput(session, "newCategory", value = "")
  })
  
}
