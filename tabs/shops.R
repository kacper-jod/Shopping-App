library(shiny)
library(DBI)

shops_ui <- fluidPage(
  h3("Sklepy"),

  fluidRow(
    column(4,
      textInput("new_shop_name", "Nazwa sklepu"),
      actionButton("add_shop", "➕ Dodaj sklep"),
      hr()
    ),
    column(8,
      uiOutput("shop_list")  
    )
  )
)

shops_server <- function(input, output, session, con) {

  shops_data <- reactiveVal(
    dbGetQuery(con, "SELECT shop_id, shop_name FROM shop ORDER BY shop_id")
  )

  products_data <- reactive({
    dbGetQuery(con, "SELECT product_id, name FROM product ORDER BY name")
  })

  observeEvent(input$add_shop, {
    req(input$new_shop_name)
    dbExecute(con, "INSERT INTO shop(shop_name) VALUES ($1)", params = list(input$new_shop_name))
    shops_data(dbGetQuery(con, "SELECT shop_id, shop_name FROM shop ORDER BY shop_id"))
    updateTextInput(session, "new_shop_name", value = "")
  })

  output$shop_list <- renderUI({
    shops <- shops_data()
    if(nrow(shops) == 0) return("Brak sklepów")

    lapply(1:nrow(shops), function(i) {
      shop_id <- shops$shop_id[i]
      shop_name <- shops$shop_name[i]

      products <- dbGetQuery(con, sprintf("
        SELECT p.product_id, p.name, ps.price
        FROM ProductInShop ps
        JOIN Product p ON ps.product_id = p.product_id
        WHERE ps.shop_id = %d
        ORDER BY p.name
      ", shop_id))

      tags$div(
        tags$h5(shop_name),
        tags$details(
          tags$summary("Pokaż produkty"),
          if(nrow(products) == 0) "Brak produktów"
          else tags$ul(
            lapply(1:nrow(products), function(j) {
              tags$li(paste0(products$name[j], " – ", products$price[j], " zł"))
            })
          )
        ),
        actionButton(paste0("edit_shop_", shop_id), "✏️ Edytuj", class = "btn btn-sm btn-primary"),
        hr()
      )
    })
  })

  observe({
    shops <- shops_data()
    lapply(shops$shop_id, function(shop_id) {
      observeEvent(input[[paste0("edit_shop_", shop_id)]], {

        shop <- shops[shops$shop_id == shop_id, ]

        shop_products_rv <- reactiveVal(
          dbGetQuery(con, sprintf("
            SELECT p.product_id, p.name, ps.price
            FROM ProductInShop ps
            JOIN Product p ON ps.product_id = p.product_id
            WHERE ps.shop_id = %d
            ORDER BY p.name
          ", shop_id))
        )

        render_shop_products <- function() {
          products <- shop_products_rv()
          if(nrow(products) == 0) return("Brak produktów")
          tags$ul(
            lapply(1:nrow(products), function(j) {
              prod_id <- products$product_id[j]
              local({
                this_prod <- prod_id
                remove_id <- paste0("remove_product_", shop_id, "_", this_prod)
                observeEvent(input[[remove_id]], {
                  dbExecute(con, "DELETE FROM ProductInShop WHERE shop_id=$1 AND product_id=$2",
                            params=list(shop_id, this_prod))
                  shop_products_rv(
                    dbGetQuery(con, sprintf("
                      SELECT p.product_id, p.name, ps.price
                      FROM ProductInShop ps
                      JOIN Product p ON ps.product_id = p.product_id
                      WHERE ps.shop_id = %d
                      ORDER BY p.name
                    ", shop_id))
                  )
                  shops_data(dbGetQuery(con, "SELECT shop_id, shop_name FROM shop ORDER BY shop_id"))
                }, ignoreInit=TRUE)
              })
              tags$li(
                paste0(products$name[j], " – ", products$price[j], " zł"),
                actionButton(paste0("remove_product_", shop_id, "_", prod_id), "🗑", class="btn btn-xs btn-danger")
              )
            })
          )
        }

        showModal(modalDialog(
          title = paste("Edytuj sklep:", shop$shop_name),
          textInput("edit_shop_name", "Nazwa sklepu", value = shop$shop_name),

          h5("Dodaj produkt do sklepu"),
          selectInput(paste0("edit_shop_product_", shop_id), "Produkt",
                      choices = setNames(products_data()$product_id, products_data()$name)),
          numericInput(paste0("edit_shop_price_", shop_id), "Cena", value = 1, min = 0.01, step = 0.01),
          actionButton(paste0("add_product_", shop_id), "➕ Dodaj produkt", class="btn btn-sm btn-success"),

          hr(),
          h5("Produkty w sklepie"),
          uiOutput(paste0("edit_shop_products_list_", shop_id)),

          footer = tagList(
            modalButton("Anuluj"),
            actionButton(paste0("save_shop_edit_", shop_id), "Zapisz zmiany")
          ),
          size = "l"
        ))

        output[[paste0("edit_shop_products_list_", shop_id)]] <- renderUI({ render_shop_products() })

        observeEvent(input[[paste0("add_product_", shop_id)]], {
          prod_id <- input[[paste0("edit_shop_product_", shop_id)]]
          price <- input[[paste0("edit_shop_price_", shop_id)]]
          req(prod_id, price > 0)

          dbExecute(con, "
            INSERT INTO ProductInShop(shop_id, product_id, price)
            VALUES($1,$2,$3)
            ON CONFLICT (shop_id, product_id) DO UPDATE
              SET price = EXCLUDED.price
          ", params = list(shop_id, prod_id, price))

          shop_products_rv(
            dbGetQuery(con, sprintf("
              SELECT p.product_id, p.name, ps.price
              FROM ProductInShop ps
              JOIN Product p ON ps.product_id = p.product_id
              WHERE ps.shop_id = %d
              ORDER BY p.name
            ", shop_id))
          )
          shops_data(dbGetQuery(con, "SELECT shop_id, shop_name FROM shop ORDER BY shop_id"))
        })

        observeEvent(input[[paste0("save_shop_edit_", shop_id)]], {
          dbExecute(con, "UPDATE Shop SET shop_name=$1 WHERE shop_id=$2",
                    params=list(input[[paste0("edit_shop_name")]], shop_id))
          removeModal()
          shops_data(dbGetQuery(con, "SELECT shop_id, shop_name FROM shop ORDER BY shop_id"))
        })

      })
    })
  })

}
