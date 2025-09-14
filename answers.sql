USE salesdb;

-- Disable foreign key checks to avoid issues during table recreation
SET FOREIGN_KEY_CHECKS = 0;

-- Drop tables if they exist to start fresh
DROP TABLE IF EXISTS OrderProducts;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS OrderDetails;
DROP TABLE IF EXISTS ProductDetail_1NF;
DROP TABLE IF EXISTS ProductDetail;

-- Create the original ProductDetail table
CREATE TABLE ProductDetail (
    OrderID INT,
    CustomerName VARCHAR(100),
    Products VARCHAR(255)
);

-- Insert the sample data
INSERT INTO ProductDetail (OrderID, CustomerName, Products) VALUES
(101, 'John Doe', 'Laptop, Mouse'),
(102, 'Jane Smith', 'Tablet, Keyboard, Mouse'),
(103, 'Emily Clark', 'Phone');

-- Create the 1NF table by splitting the multi-valued Products column
CREATE TABLE ProductDetail_1NF AS
SELECT 
    OrderID,
    CustomerName,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(Products, ',', n.digit + 1), ',', -1)) AS Product
FROM 
    ProductDetail
JOIN 
    (SELECT 0 digit UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3) n
    ON LENGTH(Products) - LENGTH(REPLACE(Products, ',', '')) >= n.digit
ORDER BY 
    OrderID;

-- Create the OrderDetails table
CREATE TABLE OrderDetails (
    OrderID INT,
    CustomerName VARCHAR(100),
    Product VARCHAR(100),
    Quantity INT
);

-- Insert sample data into OrderDetails
INSERT INTO OrderDetails (OrderID, CustomerName, Product, Quantity) VALUES
(101, 'John Doe', 'Laptop', 2),
(101, 'John Doe', 'Mouse', 1),
(102, 'Jane Smith', 'Tablet', 3),
(102, 'Jane Smith', 'Keyboard', 1),
(102, 'Jane Smith', 'Mouse', 2),
(103, 'Emily Clark', 'Phone', 1);

-- Create Orders table to remove partial dependency
CREATE TABLE Orders AS
SELECT DISTINCT 
    OrderID, 
    CustomerName 
FROM 
    OrderDetails;

-- Add primary key to Orders table
ALTER TABLE Orders ADD PRIMARY KEY (OrderID);

-- Create OrderProducts table for the many-to-many relationship
CREATE TABLE OrderProducts AS
SELECT 
    OrderID, 
    Product, 
    Quantity 
FROM 
    OrderDetails;

-- Add composite primary key to OrderProducts table
ALTER TABLE OrderProducts ADD PRIMARY KEY (OrderID, Product);

-- Add foreign key constraint
ALTER TABLE OrderProducts 
ADD CONSTRAINT fk_order_id 
FOREIGN KEY (OrderID) REFERENCES Orders(OrderID);

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

-- Display results
SELECT 'ProductDetail table:' AS '';
SELECT * FROM ProductDetail;

SELECT 'ProductDetail_1NF table:' AS '';
SELECT * FROM ProductDetail_1NF;

SELECT 'OrderDetails table:' AS '';
SELECT * FROM OrderDetails;

SELECT 'Orders table:' AS '';
SELECT * FROM Orders;

SELECT 'OrderProducts table:' AS '';
SELECT * FROM OrderProducts;