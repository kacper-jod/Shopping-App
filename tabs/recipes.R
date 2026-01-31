library(shiny)
library(DT)
library(DBI)

recipes_ui <- fluidPage(
  h3("Przepisy"),

  fluidRow(
    column(4,
      textInput("new_recipe_name", "Nazwa przepisu"),
      textAreaInput("new_recipe_content", "Opis przepisu", rows = 3),
      actionButton("add_recipe", "➕ Dodaj przepis"),
      hr()
    ),
    column(8,
      uiOutput("recipe_list")  
    )
  )
)

recipes_server <- function(input, output, session, con) {

  recipes_data <- reactiveVal(
    dbGetQuery(con, "SELECT * FROM Recipe ORDER BY recipe_name")
  )

  product_types <- reactive({
    dbGetQuery(con, "SELECT product_type_name FROM ProductType ORDER BY product_type_name")
  })

  observeEvent(input$add_recipe, {
    req(input$new_recipe_name)
    dbExecute(con,
      "INSERT INTO Recipe(recipe_name, content) VALUES ($1,$2)",
      params = list(input$new_recipe_name, input$new_recipe_content)
    )
    recipes_data(dbGetQuery(con, "SELECT * FROM Recipe ORDER BY recipe_name"))
    updateTextInput(session, "new_recipe_name", value = "")
    updateTextAreaInput(session, "new_recipe_content", value = "")
  })

  output$recipe_list <- renderUI({
    recipes <- recipes_data()
    if(nrow(recipes) == 0) return("Brak przepisów")

    lapply(1:nrow(recipes), function(i) {
      recipe_id <- recipes$recipe_id[i]
      recipe_name <- recipes$recipe_name[i]
      recipe_content <- recipes$content[i]

      ingredients <- dbGetQuery(con, sprintf("
        SELECT *
        FROM recipe_ingredients_with_macro
        WHERE recipe_id = %d
        ORDER BY product_type_name
      ", recipe_id))

      tags$div(
        tags$h5(recipe_name),
        tags$p(recipe_content),
        tags$details(
          tags$summary("Pokaż składniki"),
          if(nrow(ingredients) == 0) {
            "Brak składników"
          } else {
            tags$ul(
              lapply(1:nrow(ingredients), function(j) {
                tags$li(paste0(
                  ingredients$product_type_name[j],
                  " – ",
                  ingredients$amount[j], " ",
                  ingredients$unit[j],
                  " – kcal: ", round(ingredients$kcal[j],2)
                ))
              })
            )
          }
        ),
        actionButton(
          paste0("edit_recipe_", recipe_id),
          "✏️ Edytuj składniki",
          class = "btn btn-sm btn-primary"
        ),
        hr()
      )
    })
  })

  observe({
    recipes <- recipes_data()
    lapply(recipes$recipe_id, function(recipe_id) {
      observeEvent(input[[paste0("edit_recipe_", recipe_id)]], {

        ingredients <- dbGetQuery(con, sprintf("
          SELECT *
          FROM ProductsInRecipe
          WHERE recipe_id = %d
          ORDER BY product_type_name
        ", recipe_id))

        showModal(modalDialog(
          title = paste("Edytuj składniki przepisu:", recipes$recipe_name[recipes$recipe_id == recipe_id]),

          h5("Dodaj składnik"),
          selectInput(
            "edit_recipe_product_type",
            "Typ produktu",
            choices = setNames(product_types()$product_type_name, product_types()$product_type_name)
          ),
          numericInput("edit_recipe_amount", "Ilość", value = 100, min = 1),
          textInput("edit_recipe_unit", "Jednostka", value = "g"),
          actionButton("add_recipe_ingredient", "➕ Dodaj składnik", class = "btn btn-sm btn-success"),

          hr(),
          h5("Aktualne składniki"),
          uiOutput("edit_recipe_ingredients_list"),

          footer = tagList(
            modalButton("Zamknij")
          ),
          size = "l"
        ))

        output$edit_recipe_ingredients_list <- renderUI({
          if(nrow(ingredients) == 0) return("Brak składników")
          tags$ul(
            lapply(1:nrow(ingredients), function(j) {
              tags$li(paste0(
                ingredients$product_type_name[j],
                " – ", ingredients$amount[j], " ", ingredients$unit[j]
              ))
            })
          )
        })

        observeEvent(input$add_recipe_ingredient, {
          req(input$edit_recipe_product_type, input$edit_recipe_amount > 0)

          dbExecute(con, "
            INSERT INTO ProductsInRecipe(recipe_id, product_type_name, amount, unit)
            VALUES($1,$2,$3,$4)
            ON CONFLICT (recipe_id, product_type_name) DO UPDATE
              SET amount = EXCLUDED.amount, unit = EXCLUDED.unit
          ",
          params = list(recipe_id, input$edit_recipe_product_type,
                        input$edit_recipe_amount, input$edit_recipe_unit)
          )

          ingredients <<- dbGetQuery(con, sprintf("
            SELECT *
            FROM ProductsInRecipe
            WHERE recipe_id = %d
            ORDER BY product_type_name
          ", recipe_id))

          output$edit_recipe_ingredients_list <- renderUI({
            tags$ul(
              lapply(1:nrow(ingredients), function(j) {
                tags$li(paste0(
                  ingredients$product_type_name[j],
                  " – ", ingredients$amount[j], " ", ingredients$unit[j]
                ))
              })
            )
          })
        })
      })
    })
  })
}
