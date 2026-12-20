CREATE DATABASE retail_order_fulfilment;

USE retail_order_fulfilment;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    city VARCHAR(40));

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    selling_price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    supplier_name VARCHAR(50),
    stock_quantity INT);
    
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(20) DEFAULT 'Pending',
    total_amount DECIMAL(10,2),

FOREIGN KEY (customer_id) REFERENCES customers(customer_id));

CREATE TABLE order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    line_total DECIMAL(10,2),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
    
    REFERENCES products(product_id));
    
    CREATE TABLE order_followup (
    followup_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    followup_date DATE,
    remarks VARCHAR(100),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id));
    
    SHOW TABLES;
    
INSERT INTO customers VALUES
(1, 'Arun', 'Chennai'),
(2, 'Priya', 'Salem'),
(3, 'Karthik', 'Coimbatore'),
(4, 'Divya', 'Madurai');

SELECT * FROM customers;

INSERT INTO products VALUES
(101, 'Laptop', 50000, 40000, 'HP Supplier', 5),
(102, 'Mouse', 500, 300, 'Dell Supplier', 25),
(103, 'Keyboard', 1000, 700, 'Logitech Supplier', 8),
(104, 'Monitor', 12000, 9000, 'Samsung Supplier', 15),
(105, 'Printer', 8000, 6000, 'Canon Supplier', 3);

SELECT * FROM products;

INSERT INTO orders
(customer_id, order_date, order_status, total_amount)
VALUES
(1, DATE_SUB(CURRENT_DATE, INTERVAL 5 DAY), 'Pending', 5000),
(2, DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY), 'Pending', 3000),
(3, DATE_SUB(CURRENT_DATE, INTERVAL 2 DAY), 'Pending', 2000),
(4, CURRENT_DATE, 'Completed', 8000);

SELECT * FROM orders;

INSERT INTO order_items
(order_id, product_id, quantity, unit_price, line_total)
VALUES
(1, 102, 10, 500, 5000),
(2, 103, 3, 1000, 3000),
(3, 102, 4, 500, 2000),
(4, 104, 1, 8000, 8000);

SELECT * FROM order_items;

CREATE VIEW vw_order_summary AS
SELECT
    o.order_id,
    c.customer_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.line_total,
    o.order_date,
    o.order_status
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
JOIN products p
ON oi.product_id = p.product_id;

SELECT * FROM vw_order_summary;

CREATE VIEW vw_low_stock AS
SELECT
    product_id,
    product_name,
    stock_quantity
FROM products
WHERE stock_quantity < 10
WITH CHECK OPTION;

SELECT * FROM vw_low_stock;

UPDATE vw_low_stock
SET stock_quantity = 6
WHERE product_id = 101;

UPDATE vw_low_stock
SET stock_quantity = 20
WHERE product_id = 101;

SELECT * FROM vw_low_stock;

DELIMITER //

CREATE PROCEDURE sp_place_order(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_order_id INT
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid quantity';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM products
    WHERE product_id = p_product_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product not found';
    END IF;

    SELECT stock_quantity, selling_price
    INTO v_stock, v_price
    FROM products
    WHERE product_id = p_product_id;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock';
    END IF;

    INSERT INTO orders
    (customer_id, order_date, order_status, total_amount)
    VALUES
    (p_customer_id, CURRENT_DATE, 'Pending', 0);

    SET p_order_id = LAST_INSERT_ID();

    INSERT INTO order_items
    (order_id, product_id, quantity, unit_price, line_total)
    VALUES
    (p_order_id, p_product_id, p_quantity,
     v_price, p_quantity * v_price);

    UPDATE products
    SET stock_quantity = stock_quantity - p_quantity
    WHERE product_id = p_product_id;

    UPDATE orders
    SET total_amount = p_quantity * v_price
    WHERE order_id = p_order_id;
    COMMIT;
END //
DELIMITER ;

SELECT * FROM products
WHERE product_id = 102;

CALL sp_place_order(1, 102, 5, @order_no);
SELECT @order_no;
SELECT * FROM order_items;
SELECT * FROM products
WHERE product_id = 102;

DELIMITER //
CREATE FUNCTION fn_order_total_with_tax(
    p_amount DECIMAL(10,2),
    p_tax DECIMAL(5,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(10,2);
    SET v_total = p_amount +
                  (p_amount * p_tax / 100);
    RETURN v_total;
END //
DELIMITER ;

SELECT fn_order_total_with_tax(1000, 18)
AS total_with_tax;

SELECT order_id,total_amount,fn_order_total_with_tax(total_amount, 18)
    AS amount_with_tax
FROM orders;


DELIMITER //
CREATE PROCEDURE sp_order_followup()
BEGIN
    DECLARE v_order_id INT;
    DECLARE done INT DEFAULT 0;
    DECLARE order_cursor CURSOR FOR
        SELECT order_id
        FROM orders
        WHERE order_status = 'Pending'
        AND order_date < CURRENT_DATE - INTERVAL 3 DAY;
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;
    OPEN order_cursor;
    order_loop: LOOP
        FETCH order_cursor INTO v_order_id;
        IF done = 1 THEN LEAVE order_loop;
        END IF;
        INSERT INTO order_followup
        (order_id, followup_date, remarks)
        VALUES
        (v_order_id, CURRENT_DATE, 'Pending order follow-up');
    END LOOP;
    CLOSE order_cursor;
END //
DELIMITER ;

CALL sp_order_followup();
SELECT * FROM order_followup;

DELETE FROM order_followup
WHERE followup_date = CURRENT_DATE;

SET SQL_SAFE_UPDATES = 0;
SET SQL_SAFE_UPDATES = 1;
