source("global.R")
source("tabs/products.R")
source("tabs/carts.R")
source("tabs/shops.R")
source("tabs/types_categories.R")
source("tabs/recipes.R")



ui <- navbarPage(
  "Shopping App",
  tabPanel("Produkty", products_ui),
  tabPanel("Kategorie i typy", typesCategoriesUI),
  tabPanel("Koszyki", carts_ui),
  tabPanel("Sklepy", shops_ui),
  tabPanel("Przepisy", recipes_ui)   
)



server <- function(input, output, session) {
  products_server(input, output, session, con)
  typesCategoriesServer(input, output, session, con)
  carts_server(input, output, session, con)
  shops_server(input, output, session, con)
  recipes_server(input, output, session, con)  
}



shinyApp(ui, server)