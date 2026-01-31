library(shiny)
library(DT)
library(DBI)

products_ui <- fluidPage(
  h3("Produkty"),

  fluidRow(
    column(4,
      textInput("product_name", "Nazwa produktu"),
      selectInput("product_type", "Typ produktu", choices = NULL),
      numericInput("kcal", "Kalorie (kcal)", value = 0, min = 0),
      numericInput("fat", "Tłuszcz (g)", value = 0, min = 0),
      numericInput("carbons", "Węglowodany (g)", value = 0, min = 0),
      numericInput("sugar", "Cukry (g)", value = 0, min = 0),
      numericInput("proteins", "Białko (g)", value = 0, min = 0),
      numericInput("salt", "Sól (g)", value = 0, min = 0),
      numericInput("fiber", "Błonnik (g)", value = 0, min = 0),
      hr(),
      checkboxGroupInput("product_categories", "Kategorie produktu", choices = NULL),
      actionButton("add_product", "➕ Dodaj produkt")
    ),

    column(8,
      DTOutput("products_table")
    )
  )
)

products_server <- function(input, output, session, con) {

  products_data <- reactiveVal(
    dbGetQuery(con, "
      SELECT
        p.product_id,
        p.name,
        p.product_type_name,
        p.kcal,
        p.fat,
        p.carbons,
        p.sugar,
        p.proteins,
        p.salt,
        p.fiber,
        CASE
          WHEN COUNT(c.category_name) = 0 THEN '—'
          ELSE
            '<details><summary>Pokaż (' || COUNT(c.category_name) || ')</summary>' ||
            string_agg('<div>• ' || c.category_name || '</div>', '' ORDER BY c.category_name) ||
            '</details>'
        END AS categories
      FROM product p
      LEFT JOIN productincategory pic ON pic.product_id = p.product_id
      LEFT JOIN category c ON c.category_id = pic.category_id
      GROUP BY p.product_id
      ORDER BY p.product_id
    ")
  )

  observe({
    types <- dbGetQuery(con, "SELECT product_type_name FROM ProductType ORDER BY product_type_name")
    updateSelectInput(session, "product_type", choices = types$product_type_name)
  })

  observe({
    categories <- dbGetQuery(con, "SELECT category_id, category_name FROM Category ORDER BY category_name")
    updateCheckboxGroupInput(
      session,
      "product_categories",
      choices = setNames(categories$category_id, categories$category_name)
    )
  })

  observeEvent(input$add_product, {
    req(input$product_name, input$product_type)

    dbExecute(con,
      "
      INSERT INTO Product
        (product_type_name, name, kcal, fat, carbons, sugar, proteins, salt, fiber)
      VALUES
        ($1,$2,$3,$4,$5,$6,$7,$8,$9)
      ",
      params = list(
        input$product_type,
        input$product_name,
        as.numeric(input$kcal),
        as.numeric(input$fat),
        as.numeric(input$carbons),
        as.numeric(input$sugar),
        as.numeric(input$proteins),
        as.numeric(input$salt),
        as.numeric(input$fiber)
      )
    )

    product_id <- dbGetQuery(con, "SELECT currval(pg_get_serial_sequence('product','product_id'))")$currval

    if (!is.null(input$product_categories)) {
      for (cat_id in input$product_categories) {
        dbExecute(con,
          "INSERT INTO ProductInCategory (product_id, category_id) VALUES ($1, $2)",
          params = list(product_id, as.integer(cat_id))
        )
      }
    }

    products_data(
      dbGetQuery(con, "
        SELECT
          p.product_id,
          p.name,
          p.product_type_name,
          p.kcal,
          p.fat,
          p.carbons,
          p.sugar,
          p.proteins,
          p.salt,
          p.fiber,
          CASE
            WHEN COUNT(c.category_name) = 0 THEN '—'
            ELSE
              '<details><summary>Pokaż (' || COUNT(c.category_name) || ')</summary>' ||
              string_agg('<div>• ' || c.category_name || '</div>', '' ORDER BY c.category_name) ||
              '</details>'
          END AS categories
        FROM product p
        LEFT JOIN productincategory pic ON pic.product_id = p.product_id
        LEFT JOIN category c ON c.category_id = pic.category_id
        GROUP BY p.product_id
        ORDER BY p.product_id
      ")
    )

    updateTextInput(session, "product_name", value = "")
    updateCheckboxGroupInput(session, "product_categories", selected = character(0))
    updateNumericInput(session, "kcal", value = 0)
    updateNumericInput(session, "fat", value = 0)
    updateNumericInput(session, "carbons", value = 0)
    updateNumericInput(session, "sugar", value = 0)
    updateNumericInput(session, "proteins", value = 0)
    updateNumericInput(session, "salt", value = 0)
    updateNumericInput(session, "fiber", value = 0)
  })

  output$products_table <- renderDT({
    DT::datatable(
      products_data(),
      selection = "single",
      rownames = FALSE,
      escape = FALSE,
      editable = list(target = "cell")
    )
  })

  observeEvent(input$products_table_cell_edit, {
    info <- input$products_table_cell_edit
    col <- names(products_data())[info$col + 1]

    if (col == "categories") return()

    dbExecute(con,
      sprintf("UPDATE Product SET %s = $1 WHERE product_id = $2", col),
      params = list(info$value, products_data()$product_id[info$row])
    )

    products_data(
      dbGetQuery(con, "
        SELECT
          p.product_id,
          p.name,
          p.product_type_name,
          p.kcal,
          p.fat,
          p.carbons,
          p.sugar,
          p.proteins,
          p.salt,
          p.fiber,
          CASE
            WHEN COUNT(c.category_name) = 0 THEN '—'
            ELSE
              '<details><summary>Pokaż (' || COUNT(c.category_name) || ')</summary>' ||
              string_agg('<div>• ' || c.category_name || '</div>', '' ORDER BY c.category_name) ||
              '</details>'
          END AS categories
        FROM product p
        LEFT JOIN productincategory pic ON pic.product_id = p.product_id
        LEFT JOIN category c ON c.category_id = pic.category_id
        GROUP BY p.product_id
        ORDER BY p.product_id
      ")
    )
  })
}
