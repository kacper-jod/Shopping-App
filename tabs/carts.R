library(shiny)
library(DBI)

carts_ui <- fluidPage(
  h3("Koszyki"),

  fluidRow(
    column(4,
      textInput("new_cart_name", "Nazwa koszyka"),
      actionButton("add_cart", "➕ Dodaj koszyk"),
      actionButton("refresh_carts", "🔄 Odśwież", class="btn btn-sm btn-secondary"),  
      hr()
    ),
    column(8,
      uiOutput("cart_list")
    )
  )
)


carts_server <- function(input, output, session, con) {

output$cart_table <- renderDT({
  req(input$cart_select)
  dbGetQuery(con, "
    SELECT product_name, count, unit
    FROM CartContents
    WHERE cart_id = $1
  ", params = list(input$cart_select))
})


observeEvent(input$refresh_carts, {
  carts_data(dbGetQuery(con, "SELECT cart_id, cart_name FROM cart ORDER BY cart_id"))
})


  carts_data <- reactiveVal(
    dbGetQuery(con, "SELECT cart_id, cart_name FROM cart ORDER BY cart_id")
  )

  products_data <- reactive({
    dbGetQuery(con, "SELECT product_id, name FROM product ORDER BY name")
  })

  observeEvent(input$add_cart, {
    req(input$new_cart_name)
    dbExecute(con, "INSERT INTO cart(cart_name) VALUES ($1)", params = list(input$new_cart_name))
    carts_data(dbGetQuery(con, "SELECT cart_id, cart_name FROM cart ORDER BY cart_id"))
    updateTextInput(session, "new_cart_name", value = "")
  })

  output$cart_list <- renderUI({
    carts <- carts_data()
    if(nrow(carts) == 0) return("Brak koszyków")

    lapply(1:nrow(carts), function(i) {
      cart_id <- carts$cart_id[i]
      cart_name <- carts$cart_name[i]

      products <- dbGetQuery(con, sprintf("
        SELECT p.product_id, p.name, pc.count, pc.unit
        FROM ProductInCart pc
        JOIN Product p ON pc.product_id = p.product_id
        WHERE pc.cart_id = %d
        ORDER BY p.name
      ", cart_id))

      tags$div(
        tags$h5(cart_name),
        tags$details(
          tags$summary("Pokaż produkty"),
          if(nrow(products) == 0) "Brak produktów"
          else tags$ul(
            lapply(1:nrow(products), function(j) {
              tags$li(paste0(products$name[j], " – ", products$count[j], " ", products$unit[j]))
            })
          )
        ),
        actionButton(paste0("edit_cart_", cart_id), "✏️ Edytuj", class = "btn btn-sm btn-primary"),
        hr()
      )
    })
  })

  observe({
    carts <- carts_data()
    lapply(carts$cart_id, function(cart_id) {
      observeEvent(input[[paste0("edit_cart_", cart_id)]], {

        cart <- carts[carts$cart_id == cart_id, ]

        cart_products_rv <- reactiveVal(
          dbGetQuery(con, sprintf("
            SELECT p.product_id, p.name, pc.count, pc.unit
            FROM ProductInCart pc
            JOIN Product p ON pc.product_id = p.product_id
            WHERE pc.cart_id = %d
            ORDER BY p.name
          ", cart_id))
        )

        render_cart_products <- function() {
          cart_products <- cart_products_rv()
          if(nrow(cart_products) == 0) return("Brak produktów")
          tags$ul(
            lapply(1:nrow(cart_products), function(j) {
              prod_id <- cart_products$product_id[j]
              local({
                this_prod <- prod_id
                remove_id <- paste0("remove_product_", cart_id, "_", this_prod)
                observeEvent(input[[remove_id]], {
                  dbExecute(con, "DELETE FROM ProductInCart WHERE cart_id=$1 AND product_id=$2",
                            params=list(cart_id, this_prod))
                  cart_products_rv(
                    dbGetQuery(con, sprintf("
                      SELECT p.product_id, p.name, pc.count, pc.unit
                      FROM ProductInCart pc
                      JOIN Product p ON pc.product_id = p.product_id
                      WHERE pc.cart_id = %d
                      ORDER BY p.name
                    ", cart_id))
                  )
                  carts_data(dbGetQuery(con, "SELECT cart_id, cart_name FROM cart ORDER BY cart_id"))
                }, ignoreInit=TRUE)
              })
              tags$li(
                paste0(cart_products$name[j], " – ", cart_products$count[j], " ", cart_products$unit[j]),
                actionButton(paste0("remove_product_", cart_id, "_", prod_id), "🗑", class="btn btn-xs btn-danger")
              )
            })
          )
        }

        showModal(modalDialog(
          title = paste("Edytuj koszyk:", cart$cart_name),
          textInput("edit_cart_name", "Nazwa koszyka", value = cart$cart_name),

          h5("Dodaj produkt do koszyka"),
          selectInput(paste0("edit_cart_product_", cart_id), "Produkt",
                      choices = setNames(products_data()$product_id, products_data()$name)),
          numericInput(paste0("edit_cart_count_", cart_id), "Ilość", value = 1, min = 1),
          textInput(paste0("edit_cart_unit_", cart_id), "Jednostka", value = "szt."),
          actionButton(paste0("add_product_", cart_id), "➕ Dodaj produkt", class="btn btn-sm btn-success"),

          hr(),
          h5("Produkty w koszyku"),
          uiOutput(paste0("edit_cart_products_list_", cart_id)),

          footer = tagList(
            modalButton("Anuluj"),
            actionButton(paste0("save_cart_edit_", cart_id), "Zapisz zmiany")
          ),
          size = "l"
        ))

        output[[paste0("edit_cart_products_list_", cart_id)]] <- renderUI({ render_cart_products() })

        observeEvent(input[[paste0("add_product_", cart_id)]], {
          prod_id <- input[[paste0("edit_cart_product_", cart_id)]]
          count <- input[[paste0("edit_cart_count_", cart_id)]]
          unit <- input[[paste0("edit_cart_unit_", cart_id)]]
          req(prod_id, count > 0)

          dbExecute(con, "
            INSERT INTO ProductInCart(cart_id, product_id, count, unit)
            VALUES($1,$2,$3,$4)
            ON CONFLICT (cart_id, product_id) DO UPDATE
              SET count = EXCLUDED.count, unit = EXCLUDED.unit
          ", params = list(cart_id, prod_id, count, unit))

          cart_products_rv(
            dbGetQuery(con, sprintf("
              SELECT p.product_id, p.name, pc.count, pc.unit
              FROM ProductInCart pc
              JOIN Product p ON pc.product_id = p.product_id
              WHERE pc.cart_id = %d
              ORDER BY p.name
            ", cart_id))
          )
          carts_data(dbGetQuery(con, "SELECT cart_id, cart_name FROM cart ORDER BY cart_id"))
        })

        observeEvent(input[[paste0("save_cart_edit_", cart_id)]], {
          dbExecute(con, "UPDATE Cart SET cart_name=$1 WHERE cart_id=$2",
                    params=list(input[[paste0("edit_cart_name")]], cart_id))
          removeModal()
          carts_data(dbGetQuery(con, "SELECT cart_id, cart_name FROM cart ORDER BY cart_id"))
        })

      })
    })
  })

}
