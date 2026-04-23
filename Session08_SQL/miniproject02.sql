CREATE DATABASE salesManagementSystem; -- tạo cơ sở dữ liệu 
USE salesManagementSystem;

-- Tạo bảng người dùng 
CREATE TABLE Customer(
	customer_id INT PRIMARY KEY , 
    customer_name VARCHAR(255) NOT NULL , 
    customer_gender VARCHAR(255) NOT NULL , 
    customer_email VARCHAR(255) NOT NULL UNIQUE , 
    date_of_birth DATE NOT NULL 
);
-- Tạo bảng danh mục 
CREATE TABLE Category(
	category_id  INT PRIMARY KEY, 
    category_name VARCHAR(255) NOT NULL 
);
-- Tạo bảng sản phẩm 
CREATE TABLE Product(
	product_id INT PRIMARY KEY , 
    product_name VARCHAR(255) NOT NULL , 
    price DECIMAL (10,2) CHECK( price>0 ) , 
    category_id INT , 
    FOREIGN KEY (category_id) REFERENCES Category(category_id) 
);
-- Tạo bảng đơn hàng 
CREATE TABLE Orders(
	order_id INT PRIMARY KEY ,
    order_date DATE NOT NULL ,
    customer_id INT , 
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) 
);
-- Tạo bảng chi tiết đơn hàng 
CREATE TABLE Order_Detail(
    order_id INT,
    product_id INT,
    quantity INT CHECK(quantity >= 0),
    order_price DECIMAL(10,2) CHECK(order_price > 0),
    PRIMARY KEY(order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer(customer_id,customer_name,customer_gender,customer_email, date_of_birth)
VALUES
	(1,'Tạ Thành Long','Nam','long@gmail.com','2007-03-04'),
	(2,'Nguyễn Văn An','Nam','an@gmail.com','2000-05-12'),
	(3,'Trần Thị Mai','Nữ','mai@gmail.com','1999-08-23'),
	(4,'Lê Hoàng Nam','Nam','nam@gmail.com','2001-11-30'),
	(5,'Phạm Thu Trang','Nữ','trang@gmail.com','2002-02-14'),
	(6,'Đỗ Minh Tuấn','Nam','tuan@gmail.com','1998-07-09'),
	(7,'Nguyễn Văn B','Nam','b@gmail.com','2003-01-01');

INSERT INTO Category(category_id ,category_name)
VALUES 
	(1, 'Điện tử'),
	(2, 'Thời trang'),
	(3, 'Đồ gia dụng'),
	(4, 'Sách'),
	(5, 'Thể thao');
INSERT INTO Product(product_id, product_name, price, category_id)
VALUES
(1, 'Điện thoại Samsung', 8000000, 1),
(2, 'Laptop Dell', 15000000, 1),
(3, 'Áo thun nam', 200000, 2),
(4, 'Quần jeans', 500000, 2),
(5, 'Nồi cơm điện', 1500000, 3),
(6, 'Sách lập trình', 120000, 4),
(7, 'Sách tiếng Anh', 90000, 4),
(8, 'Giày thể thao', 900000, 5);

INSERT INTO Orders(order_id, order_date, customer_id)
VALUES
(1, '2024-01-10', 1),
(2, '2024-01-12', 2),
(3, '2024-01-15', 3),
(4, '2024-01-18', 4),
(5, '2024-01-20', 5),
(6, '2024-01-22', 1);

INSERT INTO Order_Detail(order_id, product_id, quantity, order_price)
VALUES
(1, 1, 1, 8000000),
(1, 3, 2, 400000),
(2, 2, 1, 15000000),
(3, 5, 1, 1500000),
(4, 6, 3, 360000),
(5, 8, 1, 900000),
(6, 2, 1, 15000000),
(6, 4, 1, 500000);

UPDATE Product 
SET price = 100000 
WHERE product_id = 1 ; 

UPDATE Customer 
SET customer_email = 'longbeo@gmail.com' 
WHERE customer_id = 1 ; 

DELETE FROM Order_Detail WHERE order_id = 3 ; 

SELECT customer_name AS 'tên người dùng' , customer_email AS 'email người dùng',
	CASE 
		WHEN customer_gender ='Nam' THEN 'Nam'
        WHEN customer_gender ='Nữ' THEN 'Nữ'
        ELSE 'Khác'
	END AS 'Giới tính'
FROM Customer ; 

SELECT customer_id , customer_name, date_of_birth, YEAR(NOW())-YEAR(date_of_birth) AS 'Tuổi'
FROM Customer 
ORDER BY  YEAR(NOW())-YEAR(date_of_birth) ASC 
LIMIT 3 ; 

SELECT o.order_id , o.order_date , c.customer_name 
FROM Orders o   
INNER JOIN Customer c
ON o.customer_id = c.customer_id ; 


SELECT 
	c.category_id , 
    c.category_name, 
    COUNT(p.product_id) as total_product
FROM Category c 
INNER JOIN Product p 
ON c.category_id = p.category_id 
GROUP BY category_id , category_name 
HAVING total_product >= 2 ; 
    


SELECT product_name 
FROM Product 
WHERE price > (SELECT AVG(price)
		FROM product ); 
        

SELECT c.customer_name 
FROM Customer c
INNER JOIN Orders o
ON  c.customer_id = o.customer_id
WHERE order_id NOT IN  (SELECT  order_id
			FROM Orders); 
            
SELECT 
	p.product_id , 
    p.product_name , 
    p.price , 
    p.category_id 
FROM Product p 
WHERE p.price = (SELECT MAX(p2.price)
					FROM Product p2 
                    WHERE p2.category_id = p.category_id
                    
                    );
                    
SELECT 
    c.category_id,
    c.category_name,
    SUM(od.quantity * od.order_price) AS total_revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.quantity * od.order_price) > (
    SELECT AVG(category_revenue) * 1.2
    FROM (
        SELECT 
            SUM(od2.quantity * od2.order_price) AS category_revenue
        FROM Product p2
        JOIN Order_Detail od2 ON p2.product_id = od2.product_id
        GROUP BY p2.category_id
    ) AS temp
);

SELECT customer_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id = (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện tử'
            )
        )
    )
);




