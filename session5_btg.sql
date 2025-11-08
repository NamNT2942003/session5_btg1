DROP SCHEMA IF EXISTS btg1 CASCADE;
CREATE SCHEMA btg1;
SET search_path TO btg1;


CREATE TABLE customers (
                           customer_id INT PRIMARY KEY,
                           customer_name VARCHAR(100) NOT NULL,
                           city VARCHAR(100)
);

CREATE TABLE orders (
                        order_id INT PRIMARY KEY,
                        customer_id INT  REFERENCES customers(customer_id),
                        order_date DATE,
                        total_price DECIMAL(12, 2)


);

CREATE TABLE order_items (
                             item_id INT PRIMARY KEY,
                             order_id INT  REFERENCES  orders(order_id),
                             product_id INT,
                             quantity INT,
                             price DECIMAL(10, 2)


);

INSERT INTO customers (customer_id, customer_name, city) VALUES
(1, 'Nguyễn Văn A', 'Hà Nội'),
(2, 'Trần Thị B', 'Đà Nẵng'),
(3, 'Lê Văn C', 'Hồ Chí Minh'),
(4, 'Phạm Thị D', 'Hà Nội');

INSERT INTO orders (order_id, customer_id, order_date, total_price) VALUES
(101, 1, '2024-12-20', 3000),
(102, 2, '2025-01-05', 1500),
(103, 1, '2025-02-10', 2500),
(104, 3, '2025-02-15', 4000),
(105, 4, '2025-03-01', 800);

INSERT INTO order_items (item_id, order_id, product_id, quantity, price) VALUES
(1, 101, 1, 2, 1500),
(2, 102, 2, 1, 1500),
(3, 103, 3, 5, 500),
(4, 104, 2, 4, 1000);

--Viết truy vấn hiển thị tổng doanh thu và tổng số đơn hàng của mỗi khách hàng
SELECT c.customer_id, c.customer_name, count(o.order_id) as order_count, sum(o.total_price) as total_revenue
FROM customers c
         join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having sum(o.total_price) >2000;

--Viết truy vấn con (Subquery) để tìm doanh thu trung bình của tất cả khách hàng
SELECT avg(o.total_price) FROM orders o;

SELECT c.customer_id, c.customer_name, avg(o.total_price) as avg
FROM customers c
         join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having avg(o.total_price) > (SELECT avg(o.total_price) FROM orders o) ;

--Dùng HAVING + GROUP BY để lọc ra thành phố có tổng doanh thu cao nhất
SELECT c.city,sum(o.total_price) as total_city_revenue
FROM customers c join orders o on c.customer_id = o.customer_id
GROUP BY c.city
HAVING sum(o.total_price) >= ALL (SELECT sum(o1.total_price) as total_city_revenue
                                  FROM customers c1 join orders o1 on c1.customer_id = o1.customer_id
                                  GROUP BY c1.city);


SELECT c.city,sum(o.total_price) as total_city_revenue
FROM customers c join orders o on c.customer_id = o.customer_id
GROUP BY c.city
HAVING sum(o.total_price) = (SELECT max(a.total_city_revenue) FROM
(SELECT sum(o1.total_price) as total_city_revenue
FROM customers c1 join orders o1 on c1.customer_id = o1.customer_id
GROUP BY c1.city) a);


INSERT INTO customers (customer_id, customer_name, city) VALUES
    (5, 'Trần Văn E', 'Hà Nội');
INSERT INTO orders (order_id, customer_id, order_date, total_price) VALUES
    (106, 5, '2025-03-05', 1500);
INSERT INTO order_items (item_id, order_id, product_id, quantity, price) VALUES
    (5, 106, 1, 1, 1500);
--dùng INNER JOIN giữa customers, orders, order_items để hiển thị chi tiết:
--Tên khách hàng, tên thành phố, tổng sản phẩm đã mua, tổng chi tiêu
SELECT c.customer_id,c.customer_name,c.city,sum(oi.quantity) as total_products_purchased ,sum(o.total_price) as total_revenue FROM customers c join orders o on c.customer_id = o.customer_id
                        join order_items oi on o.order_id = oi.order_id
GROUP BY c.customer_id,c.customer_name,c.city ;

SELECT

    c.customer_name,
    c.city,
    a.total_item,
    a.total_revenue
FROM
    customers c
        JOIN (
        SELECT
            c.customer_id,
            sum(oi.quantity) AS total_item,
            sum(o.total_price) AS total_revenue
        FROM
            customers c
                JOIN orders o ON c.customer_id = o.customer_id
                JOIN order_items oi ON o.order_id = oi.order_id
        GROUP BY
            c.customer_id
    ) a ON c.customer_id = a.customer_id;



