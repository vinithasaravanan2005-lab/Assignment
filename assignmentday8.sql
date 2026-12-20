create database bank_managerment;
create database bank_management;
use bank_management;

create table account(
account_id int primary key,
account_name varchar(40) not null,
account_balance int ,
account_status varchar(20) default 'ACTIVE');

desc account;

insert into account values
(12309,'siva',30000,'Blocked'),
(12304,'sudharson',20000,'Inactive'),
(12310,'pavi',305000,default),
(12308,'santhiya',0,default),
(12311,'kavi',-300,'Blocked');

select * from account; 

start transaction;

update account 
set account_balance=300
where account_id=12311;
rollback;
commit;

start transaction;

update account
set account_balance=account_balance-3000
where account_id=12310;

select* from account;

update account
set wrong_column=account_balance-3000
where account_id=12310;

rollback;

start transaction;

update account
set account_balance=account_balance+5000
where account_id=12308;

update account
set account_balance=account_balance-5000
where account_id=12309;

select*from account;

savepoint transfer_complete;

update account
set account_balance=account_balance-600
where account_id=12309;

rollback to savepoint transfer_complete;

commit;

create table transaction(
transaction_id int primary key,
account_id int,
 account_balance int ,
transaction_type varchar(30),
transaction_date datetime,

foreign key (account_id)
references account(account_id));


INSERT INTO transaction
(transaction_id, account_id, account_balance, transaction_type, transaction_date)
VALUES
(1, 12310, 305000, 'DEPOSIT', '2026-12-01 09:30:00'),
(2, 12310, 3000, 'WITHDRAWAL', '2026-12-03 10:15:00'),
(3, 12309, 5000, 'DEPOSIT', '2026-12-05 11:00:00'),
(4, 12309, 2000, 'WITHDRAWAL', '2026-12-07 12:30:00'),
(5, 12308, 5000, 'DEPOSIT', '2026-12-10 14:00:00'),
(6, 12308, 1000, 'WITHDRAWAL', '2026-12-12 15:30:00'),
(7, 12304, 20000, 'DEPOSIT', '2026-12-15 16:00:00'),
(8, 12304, 2500, 'WITHDRAWAL', '2026-12-18 17:00:00');

select*from transaction;


WITH monthly_statement AS (
    SELECT *
    FROM transaction
    WHERE MONTH(transaction_date) = 12
)
SELECT * FROM monthly_statement;

SELECT transaction_id,account_id,transaction_type,
    ROW_NUMBER() OVER (
        PARTITION BY account_id
        ORDER BY transaction_date
    ) AS row_num
FROM transaction;

SELECT
    transaction_id,
    account_id,
    account_balance,
    LAG(account_balance) OVER (
        PARTITION BY account_id
        ORDER BY transaction_date
    ) AS previous_amount
FROM transaction;

SELECT @@autocommit;
SET AUTOCOMMIT = 0;
UPDATE account
SET account_balance = account_balance + 1000
WHERE account_id = 12310;
COMMIT;


START TRANSACTION;

UPDATE account
SET account_balance = account_balance - 500
WHERE account_id = 12310;

ROLLBACK;

SELECT * FROM account;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

SELECT * FROM account
WHERE account_id = 12310;