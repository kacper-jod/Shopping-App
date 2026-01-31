library(shiny)
library(DT)
library(DBI)

crud_ui <- fluidPage(
  h3("Koszyki i Przepisy"),

  fluidRow(
    column(6,
      h4("Koszyki"),
      uiOutput("cart_list")  
    ),
    column(6,
      h4("Przepisy"),
      uiOutput("recipe_list")  
    )
  ),

  hr(),

  fluidRow(
    column(6,
      h4("Sklepy"),
      uiOutput("shop_list")  
    )
  )
)

crud_server <- function(input, output, session, con) {

  carts_data <- reactive({
    dbGetQuery(con, "SELECT cart_id, cart_name FROM Cart ORDER BY cart_id")
  })

  recipes_data <- reactive({
    dbGetQuery(con, "SELECT recipe_id, recipe_name FROM Recipe ORDER BY recipe_id")
  })

  shops_data <- reactive({
    dbGetQuery(con, "SELECT shop_id, shop_name FROM Shop ORDER BY shop_id")
  })

  output$cart_list <- renderUI({
    carts <- carts_data()
    if(nrow(carts) == 0) return("Brak koszyków")

    lapply(1:nrow(carts), function(i) {
      cart_id <- carts$cart_id[i]
      cart_name <- carts$cart_name[i]

      products <- dbGetQuery(con,
        sprintf("SELECT p.name, pic.count, pic.unit 
                 FROM ProductInCart pic
                 JOIN Product p ON pic.product_id = p.product_id
                 WHERE pic.cart_id = %d", cart_id)
      )

      tagList(
        tags$div(
          tags$h5(cart_name),
          tags$details(
            tags$summary("Pokaż produkty"),
            if(nrow(products) == 0) "Brak produktów"
            else tags$ul(lapply(1:nrow(products), function(j) {
              tags$li(paste0(products$name[j], " – ", products$count[j], " ", products$unit[j]))
            }))
          ),
          actionButton(paste0("edit_cart_", cart_id), "✏️ Edytuj", class="btn btn-sm btn-primary"),
          hr()
        )
      )
    })
  })

  output$recipe_list <- renderUI({
    recipes <- recipes_data()
    if(nrow(recipes) == 0) return("Brak przepisów")

    lapply(1:nrow(recipes), function(i) {
      recipe_id <- recipes$recipe_id[i]
      recipe_name <- recipes$recipe_name[i]

      products <- dbGetQuery(con,
        sprintf("SELECT pt.product_type_name 
                 FROM ProductsInRecipe pr
                 JOIN ProductType pt ON pt.product_type_name = pr.product_type_name
                 WHERE pr.recipe_id = %d", recipe_id)
      )

      tagList(
        tags$div(
          tags$h5(recipe_name),
          tags$details(
            tags$summary("Pokaż produkty"),
            if(nrow(products) == 0) "Brak produktów"
            else tags$ul(lapply(1:nrow(products), function(j) {
              tags$li(products$product_type_name[j])
            }))
          ),
          actionButton(paste0("edit_recipe_", recipe_id), "✏️ Edytuj", class="btn btn-sm btn-success"),
          hr()
        )
      )
    })
  })

  output$shop_list <- renderUI({
    shops <- shops_data()
    if(nrow(shops) == 0) return("Brak sklepów")

    lapply(1:nrow(shops), function(i) {
      shop_id <- shops$shop_id[i]
      shop_name <- shops$shop_name[i]

      products <- dbGetQuery(con,
        sprintf("SELECT p.name, pis.price 
                 FROM ProductInShop pis
                 JOIN Product p ON pis.product_id = p.product_id
                 WHERE pis.shop_id = %d", shop_id)
      )

      tagList(
        tags$div(
          tags$h5(shop_name),
          tags$details(
            tags$summary("Pokaż produkty"),
            if(nrow(products) == 0) "Brak produktów"
            else tags$ul(lapply(1:nrow(products), function(j) {
              tags$li(paste0(products$name[j], " – ", products$price[j], " PLN"))
            }))
          ),
          actionButton(paste0("edit_shop_", shop_id), "✏️ Edytuj", class="btn btn-sm btn-warning"),
          hr()
        )
      )
    })
  })

  observe({
    carts <- carts_data()
    lapply(carts$cart_id, function(cart_id) {
      observeEvent(input[[paste0("edit_cart_", cart_id)]], {
        showModal(modalDialog(
          title = paste("Edytuj koszyk:", carts$cart_name[carts$cart_id==cart_id]),
          textInput("cart_name_edit", "Nazwa koszyka", value = carts$cart_name[carts$cart_id==cart_id]),
          footer = tagList(
            modalButton("Anuluj"),
            actionButton("save_cart_edit", "Zapisz zmiany")
          )
        ))
      })
    })
  })

}
