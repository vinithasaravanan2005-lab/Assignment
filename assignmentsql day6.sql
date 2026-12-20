create database insurance;
USE insurance;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    dob DATE);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100));
    
CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100));
    
    show tables;
    
CREATE TABLE policies (
    policy_id INT PRIMARY KEY,policy_number VARCHAR(30) UNIQUE,customer_id INT,
    product_id INT,agent_id INT,start_date DATE,end_date DATE,status VARCHAR(30),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
FOREIGN KEY (product_id) REFERENCES products(product_id),
FOREIGN KEY (agent_id) REFERENCES agents(agent_id));

CREATE TABLE premiums (premium_id INT PRIMARY KEY,
policy_id INT,premium_amount DECIMAL(10,2),payment_date DATE,
FOREIGN KEY (policy_id) REFERENCES policies(policy_id));

CREATE TABLE claims (claim_id INT PRIMARY KEY,policy_id INT,claim_amount DECIMAL(10,2),
claim_date DATE,claim_status VARCHAR(30),
FOREIGN KEY (policy_id) REFERENCES policies(policy_id));
desc customers;
desc products;
desc agents;
desc policies;
desc premiums;
desc claims;

INSERT INTO customers VALUES
(1, 'Arun', '1990-05-12'),
(2, 'Bala', '1985-08-20'),
(3, 'Charan', '2000-02-15'),
(4, 'Divya', '1975-11-10'),
(5, 'Priya', '1998-06-25'),
(6, 'Kumar', '1965-03-18');

select*from customers;

INSERT INTO products VALUES
(1, 'Health Insurance'),
(2, 'Life Insurance'),
(3, 'Vehicle Insurance');

select*from products;

INSERT INTO agents VALUES
(1, 'Ravi'),
(2, 'Karthik'),
(3, 'Meena'),
(4, 'Suresh'),
(5, 'Priya');

select*from agents;

INSERT INTO policies VALUES
(101, 'POL10001', 1, 1, 1, '2026-01-01', '2026-12-25', 'Active'),
(102, 'POL10002', 1, 2, 2, '2026-02-01', '2027-02-01', 'Active'),
(103, 'POL10003', 2, 1, 1, '2026-03-01', '2027-01-10', 'Active'),
(104, 'POL10004', 3, 3, 3, '2026-04-01', '2026-12-30', 'Active'),
(105, 'POL10005', 4, 2, 4, '2026-05-01', '2027-05-01', 'Active'),
(106, 'POL10006', 5, 1, 5, '2026-06-01', '2027-06-01', 'Active'),
(107, 'POL10007', 6, 3, 2, '2026-07-01', '2027-07-01', 'Expired'),
(108, 'POL10008', 2, 2, 3, '2026-08-01', '2027-08-01', 'Active');

select*from policies;

INSERT INTO premiums VALUES
(1, 101, 12000, '2026-01-01'),
(2, 102, 20000, '2026-02-01'),
(3, 103, 15000, '2026-03-01'),
(4, 104, 10000, '2026-04-01'),
(5, 105, 25000, '2026-05-01'),
(6, 106, 18000, '2026-06-01'),
(7, 107, 8000, '2026-07-01'),
(8, 108, 22000, '2026-08-01');

select*from premiums;

INSERT INTO claims VALUES
(1, 101, 8000, '2026-02-10', 'Approved'),
(2, 102, 5000, '2026-03-10', 'Approved'),
(3, 103, 10000, '2026-04-10', 'Approved'),
(4, 104, 9000, '2026-05-10', 'Approved'),
(5, 106, 4000, '2026-07-10', 'Pending'),
(6, 107, 7000, '2026-08-10', 'Approved');

select*from claims;


SELECT
    p.policy_id,
    CONCAT(
        SUBSTRING(p.policy_number, 1, 3),
        'XXXXX',
        SUBSTRING(p.policy_number, -3)
    ) AS masked_policy_number,
    c.customer_name,
    p.end_date,
    DATEDIFF(p.end_date, CURDATE()) AS days_remaining
FROM policies p
INNER JOIN customers c
ON p.customer_id = c.customer_id
WHERE p.end_date BETWEEN CURDATE()
AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
AND p.status = 'Active';

SELECT
    pr.product_name,
    SUM(pm.premium_amount) AS total_premium
FROM products pr
INNER JOIN policies p
ON pr.product_id = p.product_id
INNER JOIN premiums pm
ON p.policy_id = pm.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY total_premium DESC;


SELECT
    c.customer_id,
    c.customer_name,
    COUNT(p.policy_id) AS active_policy_count
FROM customers c
INNER JOIN policies p
ON c.customer_id = p.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1;



WITH premium_summary AS (
    SELECT
        p.product_id,
        SUM(pm.premium_amount) AS total_premium
    FROM policies p
    INNER JOIN premiums pm
    ON p.policy_id = pm.policy_id
    GROUP BY p.product_id
),

claim_summary AS (
    SELECT
        p.product_id,
        SUM(c.claim_amount) AS total_claim
    FROM policies p
    INNER JOIN claims c
    ON p.policy_id = c.policy_id
    GROUP BY p.product_id )

SELECT
    pr.product_name,
    ps.total_premium,
    COALESCE(cs.total_claim, 0) AS total_claim,
    ROUND(
        COALESCE(cs.total_claim, 0) /
        ps.total_premium * 100, 2
    ) AS claim_ratio
FROM products pr
INNER JOIN premium_summary ps
ON pr.product_id = ps.product_id
LEFT JOIN claim_summary cs
ON pr.product_id = cs.product_id
ORDER BY claim_ratio DESC;



SELECT p.policy_id,p.policy_number,c.customer_name,pr.product_name
FROM policies p
INNER JOIN customers c
ON p.customer_id = c.customer_id
INNER JOIN products pr
ON p.product_id = pr.product_id
LEFT JOIN claims cl
ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;


SELECT CASE
WHEN TIMESTAMPDIFF(YEAR, c.dob, CURDATE()) < 30
THEN 'Below 30'
WHEN TIMESTAMPDIFF(YEAR, c.dob, CURDATE()) BETWEEN 30 AND 45        
THEN '30-45'
WHEN TIMESTAMPDIFF(YEAR, c.dob, CURDATE()) BETWEEN 46 AND 60
THEN '46-60' ELSE 'Above 60'
END AS age_band,
ROUND(AVG(pm.premium_amount), 2) AS average_premium
FROM customers c
INNER JOIN policies p
ON c.customer_id = p.customer_id
INNER JOIN premiums pm
ON p.policy_id = pm.policy_id
GROUP BY age_band
ORDER BY average_premium DESC;