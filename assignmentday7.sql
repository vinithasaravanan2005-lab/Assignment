create database logisticcompany;
use logisticcompany;

create table customers(
customer_name varchar(20) not null,
customer_id int primary key,
location varchar(30) not null,
phone int unique);

create table hubs(
hubs_location varchar(50),
shipped varchar(20) default 'not shipped',
customer_id int,
foreign key (customer_id) 
references customers(customer_id));

alter table hubs add column hubs_id int;
ALTER TABLE hubs
ADD PRIMARY KEY (hubs_id);
 
alter table hubs drop shipped;

alter table hubs add column
 delivery_status varchar (20);
 

create table carriers(
carrier_name varchar(40),
carrier_id int primary key,
hubs_id int,

foreign key (hubs_id )
references hubs(hubs_id ));

create table delivery_events(
product_id int primary key,
product_name varchar(20),
customer_id int,
hubs_id int,
delivery_status varchar (20)  default 'Pending',

foreign key (customer_id) 
references customers(customer_id),

foreign key (hubs_id )
references hubs(hubs_id));

ALTER TABLE delivery_events
add COLUMN carrier_id INT,
add COLUMN delay_days INT DEFAULT 0,
add COLUMN shipping_cost DECIMAL(10,2),
ADD COLUMN destination_hub_id INT,
ADD CONSTRAINT fk_event_carrier
FOREIGN KEY (carrier_id)
REFERENCES carriers(carrier_id),
ADD CONSTRAINT fk_destination_hub
FOREIGN KEY (destination_hub_id)
REFERENCES hubs(hubs_id);

create table manager(
supervisor_id int primary key,
supervisor_name varchar(30),
empid int ,
empName varchar(30));

show tables;

desc carriers;
desc customers;
desc delivery_events;
desc hubs;
desc manager;


insert into customers
(customer_name,customer_id,location,phone)
values
('Arun', 1, 'Chennai', 987654321),
('Priya', 2, 'Bangalore', 987654322),
('Kumar', 3, 'Coimbatore', 987654323),
('Divya', 4, 'Madurai', 987654324),
('Rahul', 5, 'Salem', 987654325);


select*from customers;

desc hubs;

insert into hubs
(hubs_location,customer_id,hubs_id,delivery_status)
values
('Chennai Hub',1,101, 'Active'),
('Bangalore Hub', 2,102, 'Active'),
('Coimbatore Hub', 3,103, 'Active'),
('Madurai Hub', 4,104, 'Active');

select * from hubs;

desc carriers;

insert into carriers
(carrier_name,carrier_id,hubs_id)
values
('BlueDart', 201, 101),
('DTDC', 202, 102),
('Delhivery', 203, 103),
('Professional', 204, 101);

select* from carriers;

desc delivery_events;

insert into delivery_events
(product_id,product_name,customer_id,hubs_id,delivery_status,
carrier_id,delay_days,shipping_cost,destination_hub_id)
values
(1, 'Laptop', 1, 101, 'Delivered', 201, 1, 500, 101),
(2, 'Mobile', 1, 102, 'Delivered', 202, 4, 800, 102),
(3, 'Tablet', 1, 103, 'Delayed', 203, 5, 600, 103),
(4, 'Headphones', 1, 101, 'Delivered', 201, 3, 900, 104),

(5, 'Keyboard', 2, 101, 'Delivered', 201, 2, 700, 101),
(6, 'Mouse', 2, 102, 'Delayed', 202, 1, 400, 102),
(7, 'Monitor', 2, 103, 'Delivered', 203, 6, 1000, 103),

(8, 'Printer', 3, 102, default, 202, 3, 550, 102),
(9, 'Camera', 3, 103, 'Delayed', 203, 7, 1200, 104),

(10, 'Speaker', 4, 101, default, 204, 0, 650, 101),
(11, 'Smartwatch', 4, 102, 'Delivered', 202, 2, 750, 103),
(12, 'Charger', 5, 103, 'Delayed', 203, 8, 450, 104);

select*from delivery_events;

desc manager;

insert into manager
(supervisor_name,supervisor_id,empName,empid)
values
('kumar',1,'arun',5),
('kumar',2,'priya',5),
('ravi',3,'divya',6),
('ravi',4,'rahul',6);

drop table manager;

select * from manager;

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(30),
    supervisor_id INT,
    FOREIGN KEY (supervisor_id)
    REFERENCES employees(employee_id)
);

drop table employees;

INSERT INTO employees
(employee_id, employee_name, supervisor_id)
VALUES
(1, 'Kumar', NULL),
(2, 'Ravi', NULL),
(3, 'Arun', 1),
(4, 'Priya', 1),
(5, 'Divya', 2),
(6, 'Rahul', 2);


show tables;
select*from employees;
select*from customers;
select*from carriers;
select*from delivery_events;
select*from hubs;
select*from manager;


select * from employees e
inner join manager m 
on e.employee_id=m.empid;

select employee_name,supervisor_name from employees e
left join manager m 
on e.employee_id=m.empid;


select employee_name,supervisor_name from employees e
right join manager m 
on e.employee_id=m.empid;


SELECT
    d.product_name,
    c.carrier_name,
    d.delay_days
FROM delivery_events d
INNER JOIN carriers c
ON d.carrier_id = c.carrier_id
WHERE d.delay_days > 2;


SELECT
    h.hubs_id,
    h.hubs_location
FROM hubs h
LEFT JOIN delivery_events d
ON h.hubs_id = d.hubs_id
WHERE d.product_id IS NULL;


SELECT
    c.customer_name,
    d.product_name,
    d.delivery_status
FROM customers c
RIGHT JOIN delivery_events d
ON c.customer_id = d.customer_id;

SELECT
    e.employee_name AS Employee,
    s.employee_name AS Supervisor
FROM employees e
LEFT JOIN employees s
ON e.supervisor_id = s.employee_id;

SELECT
    c.customer_name,
    d.product_name,
    d.delivery_status
FROM customers c
INNER JOIN delivery_events d
ON c.customer_id = d.customer_id;

SELECT
    c.customer_id,
    c.customer_name
FROM customers c
LEFT JOIN delivery_events d
ON c.customer_id = d.customer_id
WHERE d.product_id IS NULL;


SELECT
    c.carrier_name,
    h.hubs_location
FROM carriers c
INNER JOIN hubs h
ON c.hubs_id = h.hubs_id;

SELECT c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM delivery_events d
    WHERE d.customer_id = c.customer_id);

SELECT
    c.customer_id,
    c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM delivery_events d
    WHERE d.customer_id = c.customer_id);

SELECT
    product_name,
    delay_days
FROM delivery_events
WHERE delay_days > ANY (
    SELECT delay_days
    FROM delivery_events
    WHERE carrier_id = 202);
    
SELECT product_name,delay_days
FROM delivery_events
WHERE delay_days > ALL (
    SELECT delay_days
    FROM delivery_events
    WHERE carrier_id = 202);
    
SELECT customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM delivery_events);
    
    
SELECT DISTINCT c.customer_name
FROM customers c
INNER JOIN delivery_events d
ON c.customer_id = d.customer_id;


SELECT carrier_id,
AVG(delay_days) AS average_delay
FROM delivery_events
GROUP BY carrier_id
HAVING AVG(delay_days) > (
    SELECT AVG(delay_days)
    FROM delivery_events);
    
--  AVG(delay_days) calculates the average delay.
--  GROUP BY carrier_id groups shipments by carrier.
--  The inner query calculates the overall average delay.
--  HAVING selects carriers whose average is greater than the overall average.

SELECT h.hubs_location,MAX(d.shipping_cost) AS second_highest_cost
FROM hubs h
INNER JOIN delivery_events d
ON h.hubs_id = d.hubs_id
WHERE d.shipping_cost < (
    SELECT MAX(d2.shipping_cost)
    FROM delivery_events d2
    WHERE d2.hubs_id = d.hubs_id)
GROUP BY h.hubs_id, h.hubs_location;

-- ### Justification for JOIN Selection

-- Different JOIN operations were selected based on the requirements of each logistics business question.

-- **INNER JOIN:** Used when only matching records between related tables are required.
-- **LEFT JOIN:** Used when all records from the left table must be displayed, including records without matching data in the right table.
-- **RIGHT JOIN:** Used when all records from the right table must be displayed, even when matching records are unavailable in the left table.
-- **SELF JOIN:** Used to establish relationships between records within the same table, such as employees and their supervisors.
-- **Multiple INNER JOINs:** Used to combine information from more than two related tables to generate complete shipment reports.

-- The JOIN selection helps retrieve relevant logistics information, identify missing relationships and generate meaningful business reports.