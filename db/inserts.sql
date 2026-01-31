INSERT INTO ProductType (product_type_name) VALUES
  ('kefir'),
  ('mleko'),
  ('jogurt'),
  ('bulka'),
  ('chleb'),
  ('ryz'),
  ('banan'),
  ('soda'),
  ('herbata'),
  ('truskawka'),
  ('marchew'),
  ('maslo'),
  ('jablko'),
  ('czekolada'),
  ('zelki'),
  ('ogorek'),
  ('napoj'),
  ('chipsy'),
  ('sok'),
  ('pomidor'),
  ('woda')
ON CONFLICT DO NOTHING;



INSERT INTO Category (category_name) VALUES
  ('Warzywa'),
  ('Owoce'),
  ('Mięso'),
  ('Ryby'),
  ('Nabiał'),
  ('Pieczywo'),
  ('Produkty zbożowe'),
  ('Słodycze'),
  ('Przekąski'),
  ('Napoje'),
  ('Napoje bezalkoholowe'),
  ('Alkohol'),
  ('Mrożonki'),
  ('Przyprawy'),
  ('Sosy'),
  ('Produkty śniadaniowe'),
  ('Produkty wegańskie'),
  ('Produkty wegetariańskie'),
  ('Fit / Dietetyczne'),
  ('Bio / Ekologiczne');


INSERT INTO Product (
  product_type_name, name, kcal, fat, carbons, sugar, proteins, salt, fiber
) VALUES
('jablko', 'Jabłko Gala Biedronka', 52, 0.2, 14, 10, 0.3, 0.0, 2.4),
('banan', 'Banan Bio', 89, 0.3, 23, 12, 1.1, 0.0, 2.6),
('pomidor', 'Pomidor malinowy', 18, 0.2, 3.9, 2.6, 0.9, 0.0, 1.2),
('ogorek', 'Ogórek gruntowy', 16, 0.1, 3.6, 1.5, 0.5, 0.0, 0.5),
('kefir', 'Kefir 2% Biedronka', 50, 2.0, 5.0, 5.0, 3.4, 0.1, 0.0),
('mleko', 'Mleko 3.2% Mlekovita', 64, 3.2, 5.0, 5.0, 3.3, 0.1, 0.0),
('jogurt', 'Jogurt naturalny 0%', 59, 3.3, 4.7, 4.7, 10.0, 0.1, 0.0),
('chleb', 'Chleb pszenny pełnoziarnisty', 265, 3.2, 49, 5.0, 9.0, 1.2, 2.7),
('bulka', 'Bułka grahamka', 150, 2, 28, 2, 5, 0.5, 4),
('ryz', 'Ryż biały parboiled', 130, 0.3, 28, 0.1, 2.7, 0.0, 0.4),
('woda', 'Woda mineralna Cisowianka', 0, 0, 0, 0, 0, 0, 0),
('sok', 'Sok pomarańczowy 100%', 45, 0.2, 10.4, 8.4, 0.7, 0.0, 0.2),
('czekolada', 'Czekolada mleczna Wedel', 535, 30, 59, 52, 7.6, 0.2, 2.3),
('zelki', 'Żelki Haribo', 350, 0.5, 80, 60, 5, 0, 1),
('chipsy', 'Chipsy ziemniaczane Lays', 536, 35, 53, 0.5, 6.6, 1.3, 4.8),
('soda', 'Cola 0.5l', 210, 0, 53, 53, 0, 0.05, 0),
('herbata', 'Herbata zielona', 1, 0, 0, 0, 0, 0, 0),
('truskawka', 'Truskawka świeża', 32, 0.3, 7.7, 4.9, 0.7, 0.0, 2.0),
('marchew', 'Marchew świeża', 41, 0.2, 10, 4.7, 0.9, 0.06, 2.8),
('maslo', 'Masło ekstra 82%', 748, 82, 0.1, 0.1, 0.5, 1.5, 0),
('bulka', 'Bułka kajzerka', 160, 1.2, 31, 1.2, 5, 0.3, 2);


INSERT INTO ProductInCategory (product_id, category_id)
SELECT p.product_id, c.category_id
FROM Product p, Category c
WHERE
  (p.name = 'Jabłko Gala Biedronka' AND c.category_name = 'Owoce') OR
  (p.name = 'Banan Bio' AND c.category_name = 'Owoce') OR
  (p.name = 'Truskawka świeża' AND c.category_name = 'Owoce') OR

  (p.name = 'Pomidor malinowy' AND c.category_name = 'Warzywa') OR
  (p.name = 'Ogórek gruntowy' AND c.category_name = 'Warzywa') OR
  (p.name = 'Marchew świeża' AND c.category_name = 'Warzywa') OR

  (p.name = 'Kefir 2% Biedronka' AND c.category_name = 'Nabiał') OR
  (p.name = 'Mleko 3.2% Mlekovita' AND c.category_name = 'Nabiał') OR
  (p.name = 'Jogurt naturalny 0%' AND c.category_name = 'Nabiał') OR
  (p.name = 'Masło ekstra 82%' AND c.category_name = 'Nabiał') OR

  (p.name = 'Chleb pszenny pełnoziarnisty' AND c.category_name = 'Pieczywo') OR
  (p.name = 'Bułka grahamka' AND c.category_name = 'Pieczywo') OR
  (p.name = 'Bułka kajzerka' AND c.category_name = 'Pieczywo') OR
  (p.name = 'Ryż biały parboiled' AND c.category_name = 'Produkty zbożowe') OR

  (p.name = 'Woda mineralna Cisowianka' AND c.category_name = 'Napoje bezalkoholowe') OR
  (p.name = 'Sok pomarańczowy 100%' AND c.category_name = 'Napoje') OR
  (p.name = 'Cola 0.5l' AND c.category_name = 'Napoje') OR
  (p.name = 'Herbata zielona' AND c.category_name = 'Napoje') OR
  (p.name = 'Woda mineralna Cisowianka' AND c.category_name = 'Napoje') OR

  (p.name = 'Czekolada mleczna Wedel' AND c.category_name = 'Słodycze') OR
  (p.name = 'Żelki Haribo' AND c.category_name = 'Słodycze') OR
  (p.name = 'Chipsy ziemniaczane Lays' AND c.category_name = 'Przekąski');



INSERT INTO Shop (shop_name) VALUES
  ('Lidl'),
  ('Biedronka'),
  ('Auchan')
ON CONFLICT DO NOTHING;

INSERT INTO ProductInShop (shop_id, product_id, price)
SELECT s.shop_id, p.product_id, v.price
FROM Shop s
JOIN (
    VALUES
    ('Mleko 2%', 2.49),
    ('Jogurt naturalny 0%', 1.89)
) AS v(name, price) ON TRUE
JOIN Product p ON p.name = v.name
WHERE s.shop_name = 'Lidl'
ON CONFLICT (shop_id, product_id) DO UPDATE SET price = EXCLUDED.price;

INSERT INTO ProductInShop (shop_id, product_id, price)
SELECT s.shop_id, p.product_id, v.price
FROM Shop s
JOIN (
    VALUES
    ('Chleb pszenny pełnoziarnisty', 3.50),
    ('Bułka grahamka', 1.10)
) AS v(name, price) ON TRUE
JOIN Product p ON p.name = v.name
WHERE s.shop_name = 'Biedronka'
ON CONFLICT (shop_id, product_id) DO UPDATE SET price = EXCLUDED.price;

INSERT INTO ProductInShop (shop_id, product_id, price)
SELECT s.shop_id, p.product_id, v.price
FROM Shop s
JOIN (
    VALUES
    ('Ryż biały parboiled', 4.99),
    ('Sok pomarańczowy 100%', 3.20)
) AS v(name, price) ON TRUE
JOIN Product p ON p.name = v.name
WHERE s.shop_name = 'Auchan'
ON CONFLICT (shop_id, product_id) DO UPDATE SET price = EXCLUDED.price;


INSERT INTO Cart (cart_name) VALUES
  ('Zakupy tygodniowe'),
  ('Impreza'),
  ('Grill domowy')
ON CONFLICT DO NOTHING;

INSERT INTO ProductInCart (cart_id, product_id, count, unit)
SELECT c.cart_id, p.product_id, v.count, v.unit
FROM Cart c
JOIN (
    VALUES
    ('Chleb pszenny pełnoziarnisty', 2, 'szt'),
    ('Mleko 3.2% Mlekovita', 2, 'l')
) AS v(name, count, unit) ON TRUE
JOIN Product p ON p.name = v.name
WHERE c.cart_name = 'Zakupy tygodniowe'
ON CONFLICT (cart_id, product_id) DO UPDATE
  SET count = ProductInCart.count + EXCLUDED.count,
      unit = EXCLUDED.unit;

INSERT INTO ProductInCart (cart_id, product_id, count, unit)
SELECT c.cart_id, p.product_id, v.count, v.unit
FROM Cart c
JOIN (
    VALUES
    ('Czekolada mleczna Wedel', 6, 'tab')
) AS v(name, count, unit) ON TRUE
JOIN Product p ON p.name = v.name
WHERE c.cart_name = 'Impreza'
ON CONFLICT (cart_id, product_id) DO UPDATE
  SET count = ProductInCart.count + EXCLUDED.count,
      unit = EXCLUDED.unit;

INSERT INTO ProductInCart (cart_id, product_id, count, unit)
SELECT c.cart_id, p.product_id, v.count, v.unit
FROM Cart c
JOIN (
    VALUES
    ('Chipsy ziemniaczane Lays', 3, 'opak')
) AS v(name, count, unit) ON TRUE
JOIN Product p ON p.name = v.name
WHERE c.cart_name = 'Grill domowy'
ON CONFLICT (cart_id, product_id) DO UPDATE
  SET count = ProductInCart.count + EXCLUDED.count,
      unit = EXCLUDED.unit;


INSERT INTO Recipe (recipe_name, content) VALUES
  ('Koktajl kefir-banan', 'Zmiksuj kefir z bananem i podawaj schłodzone.'),
  ('Kanapka klasyczna', 'Posmaruj chleb masłem, dodaj ser i warzywa.'),
  ('Szybka sałatka', 'Pokrój warzywa, dodaj oliwę, sól, pieprz.')
ON CONFLICT DO NOTHING;

INSERT INTO ProductsInRecipe (recipe_id, product_type_name, amount, unit)
VALUES
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Koktajl kefir-banan'), 'kefir', 200, 'ml'),
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Koktajl kefir-banan'), 'banan', 1, 'szt')
ON CONFLICT (recipe_id, product_type_name) DO UPDATE
  SET amount = EXCLUDED.amount, unit = EXCLUDED.unit;

INSERT INTO ProductsInRecipe (recipe_id, product_type_name, amount, unit)
VALUES
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Kanapka klasyczna'), 'chleb', 50, 'g'),
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Kanapka klasyczna'), 'maslo', 10, 'g'),
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Kanapka klasyczna'), 'marchew', 30, 'g')
ON CONFLICT (recipe_id, product_type_name) DO UPDATE
  SET amount = EXCLUDED.amount, unit = EXCLUDED.unit;

INSERT INTO ProductsInRecipe (recipe_id, product_type_name, amount, unit)
VALUES
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Szybka sałatka'), 'pomidor', 100, 'g'),
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Szybka sałatka'), 'ogorek', 50, 'g'),
  ((SELECT recipe_id FROM Recipe WHERE recipe_name='Szybka sałatka'), 'ryz', 30, 'g')  
ON CONFLICT (recipe_id, product_type_name) DO UPDATE
  SET amount = EXCLUDED.amount, unit = EXCLUDED.unit;


INSERT INTO ProductInCategory (product_id, category_id)
SELECT p.product_id, c.category_id
FROM Product p, Category c
WHERE
  (p.name = 'Czekolada mleczna' AND c.category_name = 'Słodycze')
  OR (p.name = 'Chipsy ziemniaczane' AND c.category_name = 'Przekąski')
ON CONFLICT DO NOTHING;

