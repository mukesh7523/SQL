-- Question 6 :


-- Step 1: Create the Database
 CREATE DATABASE ECommerceDB;
 USE ECommerceDB; 

-- Step 2: Create Tables with Proper Data Types and Constraints
-- 1. Categories Table

  CREATE TABLE Categories (
  CategoryID INT PRIMARY KEY,
  CategoryName VARCHAR(50) NOT NULL UNIQUE
); 

-- 2. Products Table

CREATE TABLE Products (
  ProductID INT PRIMARY KEY,
  ProductName VARCHAR(100) NOT NULL UNIQUE,
  CategoryID INT,
  Price DECIMAL(10,2) NOT NULL,
  StockQuantity INT,
  FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

-- 3. Customers Table

CREATE TABLE Customers (
  CustomerID INT PRIMARY KEY,
  CustomerName VARCHAR(100) NOT NULL,
  Email VARCHAR(100) UNIQUE,
  JoinDate DATE
);

-- 4. Orders Table

CREATE TABLE Orders (
  OrderID INT PRIMARY KEY,
  CustomerID INT,
  OrderDate DATE NOT NULL,
  TotalAmount DECIMAL(10,2),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);


-- Step 3: Insert Records

-- Insert Data into Categories 

INSERT INTO Categories (CategoryID, CategoryName) VALUES
(1, 'Electronics'),
(2, 'Books'),
(3, 'Home Goods'),
(4, 'Apparel');

-- Insert Data into Products

INSERT INTO Products (ProductID, ProductName, CategoryID, Price, StockQuantity) VALUES
(101, 'Laptop Pro', 1, 1200.00, 50),
(102, 'SQL Handbook', 2, 45.50, 200),
(103, 'Smart Speaker', 1, 99.99, 150),
(104, 'Coffee Maker', 3, 75.00, 80),
(105, 'Novel : The Great SQL', 2, 25.00, 120),
(106, 'Wireless Earbuds', 1, 150.00, 100),
(107, 'Blender X', 3, 120.00, 60),
(108, 'T-Shirt Casual', 4, 20.00, 300);

-- Insert Data into Customers

INSERT INTO Customers (CustomerID, CustomerName, Email, JoinDate) VALUES
(1, 'Alice Wonderland', 'alice@example.com', '2023-01-10'),
(2, 'Bob the Builder', 'bob@example.com', '2022-11-25'),
(3, 'Charlie Chaplin', 'charlie@example.com', '2023-03-01'),
(4, 'Diana Prince', 'diana@example.com', '2021-04-26');

-- Insert Data into Orders

INSERT INTO Orders (OrderID, CustomerID, OrderDate, TotalAmount) VALUES
(1001, 1, '2023-04-26', 1245.50),
(1002, 2, '2023-10-12', 99.99),
(1003, 1, '2023-07-01', 145.00),
(1004, 3, '2023-01-14', 150.00),
(1005, 2, '2023-09-24', 120.00),
(1006, 1, '2023-06-19', 20.00);

-- Step 4: Verify the Data

SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Orders;


-- Question 7 :

USE ECommerceDB;

SELECT 
    c.CustomerName,
    c.Email,
    COUNT(o.OrderID) AS TotalNumberOfOrders
FROM Customers c
LEFT JOIN Orders o 
    ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerName, c.Email
ORDER BY c.CustomerName;


Explanation:

1.LEFT JOIN → Ensures all customers appear, even if they have not placed any orders.
2. COUNT(o.OrderID) → Counts the number of orders each customer made.
3. If no orders exist, the count will be 0 automatically.
4. GROUP BY → Groups results by each customer.
5. ORDER BY CustomerName → Sorts the output alphabetically by the customer’s name.
*/

-- Question 8 :
-- Answer 

SELECT 
    p.ProductName,
    p.Price,
    p.StockQuantity,
    c.CategoryName
FROM Products p
JOIN Categories c 
    ON p.CategoryID = c.CategoryID
ORDER BY 
    c.CategoryName ASC,
    p.ProductName ASC;

/*
Explanation:

1. JOIN Categories c ON p.CategoryID = c.CategoryID
→ This connects each product to its corresponding category using the foreign key CategoryID.
2. SELECT p.ProductName, p.Price, p.StockQuantity, c.CategoryName
→ This retrieves only the required columns for the report.
3.ORDER BY c.CategoryName, p.ProductName
→ Results are sorted first by category name (A → Z), and then product name (A → Z). 
*/

-- Questio 9 :
-- Answer -

WITH RankedProducts AS (
    SELECT 
        c.CategoryName,
        p.ProductName,
        p.Price,
        ROW_NUMBER() OVER (
            PARTITION BY c.CategoryName
            ORDER BY p.Price DESC
        ) AS RankNumber
    FROM Products p
    JOIN Categories c 
        ON p.CategoryID = c.CategoryID
)
SELECT 
    CategoryName,
    ProductName,
    Price
FROM RankedProducts
WHERE RankNumber <= 2
ORDER BY CategoryName, Price DESC;

/* 
Explanation:

1. WITH RankedProducts AS (...)
→ Creates a temporary result (CTE) that assigns a ranking to each product inside its category.
2. ROW_NUMBER() OVER (PARTITION BY c.CategoryName ORDER BY p.Price DESC)
→ Gives a unique rank starting from 1 for the most expensive product in each category.
3. WHERE RankNumber <= 2
→ Filters only the top 2 ranked (most expensive) products in each category.
4. ORDER BY CategoryName, Price DESC
→ Displays results grouped by category and sorted by price.
*/

-- Question 10
-- Answer 

-- Identify the top 5 customers based on the total amount they’ve spent.

SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS CustomerName,
    c.email,
    SUM(p.amount) AS TotalAmountSpent
FROM payment p
JOIN customer c 
    ON p.customer_id = c.customer_id
GROUP BY c.customer_id
ORDER BY TotalAmountSpent DESC
LIMIT 5;

/*
Explanation:
The query joins payment and customer tables.
It sums up the total payments made by each customer.
Orders them from highest to lowest and shows only the top 5. 
*/

-- 2️ Which 3 movie categories have the highest rental counts

SELECT 
    cat.name AS CategoryName,
    COUNT(*) AS RentalCount
FROM rental r
JOIN inventory i 
    ON r.inventory_id = i.inventory_id
JOIN film_category fc 
    ON i.film_id = fc.film_id
JOIN category cat 
    ON fc.category_id = cat.category_id
GROUP BY cat.name
ORDER BY RentalCount DESC
LIMIT 3;

/* 
Explanation:
Joins rental, inventory, film_category, and category tables.
Counts how many rentals belong to each category.
Returns only the top 3 categories.
*/

-- Calculate how many films are available at each store and how many of those have never been rented.

SELECT 
    s.store_id,
    COUNT(i.inventory_id) AS TotalFilms,
    SUM(CASE WHEN r.rental_id IS NULL THEN 1 ELSE 0 END) AS NeverRented
FROM inventory i
JOIN store s 
    ON i.store_id = s.store_id
LEFT JOIN rental r 
    ON i.inventory_id = r.inventory_id
GROUP BY s.store_id;

/* 
Explanation:
Counts total films (TotalFilms) in each store.
Uses a LEFT JOIN with rental to identify which inventory items were never rented.
Uses CASE WHEN to count them separately
*/

-- 4 Show the total revenue per month for the year 2023 to analyze business seasonality.

SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS Month,
    SUM(p.amount) AS TotalRevenue
FROM payment p
WHERE YEAR(p.payment_date) = 2023
GROUP BY Month
ORDER BY Month;

/* 
Explanation:
Extracts year and month from the payment_date.
Filters only records from the year 2023.
Groups by month and calculates total revenue per month.
*/

-- Identify customers who have rented more than 10 times in the last 6 months.

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS CustomerName,
    COUNT(r.rental_id) AS TotalRentals
FROM rental r
JOIN customer c 
    ON r.customer_id = c.customer_id
WHERE r.rental_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
GROUP BY c.customer_id
HAVING COUNT(r.rental_id) > 10
ORDER BY TotalRentals DESC;

/* 
Explanation:
Filters rentals from the last 6 months using DATE_SUB(CURDATE(), INTERVAL 6 MONTH).
Counts how many rentals each customer made.
Only shows customers with more than 10 rentals.
*/









