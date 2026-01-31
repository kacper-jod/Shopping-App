CREATE or replace VIEW v_cart_summary AS
SELECT
c.cart_id,
c.cart_name,
p.name AS product,
pic.count,
pic.unit,
(p.kcal * pic.count) AS total_kcal
FROM Cart c
JOIN ProductInCart pic ON c.cart_id = pic.cart_id
JOIN Product p ON p.product_id = pic.product_id;

CREATE or replace VIEW v_product_prices AS
SELECT
p.name,
s.shop_name,
ps.price
FROM Product p
JOIN ProductInShop ps ON p.product_id = ps.product_id
JOIN Shop s ON s.shop_id = ps.shop_id;

create or replace view product_type_avg as
select
  product_type_name,
  avg(kcal)     as kcal,
  avg(fat)      as fat,
  avg(carbons)  as carbons,
  avg(sugar)    as sugar,
  avg(proteins) as proteins,
  avg(salt)     as salt,
  avg(fiber)    as fiber
from Product
group by product_type_name;

create or replace view recipe_ingredients_with_macro as
select
  r.recipe_id,
  r.recipe_name,

  pir.product_type_name,
  pir.amount,
  pir.unit,

  (pta.kcal     * pir.amount / case when pir.unit = 'szt' then 1 else 100 end) as kcal,
  (pta.fat      * pir.amount / case when pir.unit = 'szt' then 1 else 100 end) as fat,
  (pta.carbons  * pir.amount / case when pir.unit = 'szt' then 1 else 100 end) as carbons,
  (pta.sugar    * pir.amount / case when pir.unit = 'szt' then 1 else 100 end) as sugar,
  (pta.proteins * pir.amount / case when pir.unit = 'szt' then 1 else 100 end) as proteins,
  (pta.salt     * pir.amount / case when pir.unit = 'szt' then 1 else 100 end) as salt,
  (pta.fiber    * pir.amount / case when pir.unit = 'szt' then 1 else 100 end) as fiber

from ProductsInRecipe pir
join Recipe r on r.recipe_id = pir.recipe_id
join product_type_avg pta
  on pta.product_type_name = pir.product_type_name;


create or replace view recipe_nutrition as
select
  recipe_id,
  recipe_name,

  sum(kcal)     as kcal,
  sum(fat)      as fat,
  sum(carbons)  as carbons,
  sum(sugar)    as sugar,
  sum(proteins) as proteins,
  sum(salt)     as salt,
  sum(fiber)    as fiber

from recipe_ingredients_with_macro
group by recipe_id, recipe_name;




CREATE OR REPLACE VIEW CartContents AS
SELECT
  c.cart_id,
  c.cart_name,
  p.product_id,
  p.name AS product_name,
  pc.count,
  pc.unit
FROM Cart c
LEFT JOIN ProductInCart pc ON c.cart_id = pc.cart_id
LEFT JOIN Product p ON pc.product_id = p.product_id
ORDER BY c.cart_id, p.name;

