CREATE OR REPLACE FUNCTION cart_kcal(cid INT)
RETURNS NUMERIC AS $$
SELECT SUM(p.kcal * pic.count)
FROM ProductInCart pic
JOIN Product p ON p.product_id = pic.product_id
WHERE pic.cart_id = cid;
$$ LANGUAGE sql;

CREATE OR REPLACE FUNCTION prevent_delete_product()
RETURNS trigger AS $$
BEGIN
IF EXISTS (
SELECT 1 FROM ProductInCart WHERE product_id = OLD.product_id
) THEN
RAISE EXCEPTION 'Produkt jest w koszyku';
END IF;
RETURN OLD;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_no_delete_product
BEFORE DELETE ON Product
FOR EACH ROW EXECUTE FUNCTION prevent_delete_product();