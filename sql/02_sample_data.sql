-- Made-up sample data. Run once, on a freshly created schema.
INSERT INTO customer (first_name, last_name, email) VALUES
 ('Riya','Sharma','riya@example.com'),
 ('Kabir','Mehta','kabir@example.com'),
 ('Ananya','Rao','ananya@example.com');

INSERT INTO customer_phone VALUES (1,'555-0101'),(1,'555-0102'),(2,'555-0103');

INSERT INTO address VALUES
 (1,1,'12 MG Road','Bengaluru','560001'),
 (1,2,'8 Park Street','Kolkata','700016'),
 (2,1,'45 Linking Road','Mumbai','400050'),
 (3,1,'3 Anna Salai','Chennai','600002');

INSERT INTO category (name, parent_id) VALUES
 ('Electronics',NULL),('Books',NULL),('Mobiles',1),('Audio',1);

INSERT INTO product (name, price, stock_qty, image_key, category_id) VALUES
 ('Phone X',19999.00,25,'products/1.jpg',3),
 ('Wireless Earbuds',2499.00,100,'products/2.jpg',4),
 ('DBMS Textbook',650.00,40,'products/3.jpg',2),
 ('Bluetooth Speaker',1799.00,0,'products/4.jpg',4);

INSERT INTO orders (order_date, status, customer_id, address_no) VALUES
 ('2026-12-01 10:00+05:30','DELIVERED',1,1),
 ('2026-12-10 15:30+05:30','SHIPPED',1,2),
 ('2026-12-12 09:15+05:30','PAID',2,1),
 ('2026-12-20 18:45+05:30','PENDING',2,1);

INSERT INTO order_item VALUES
 (1,1,1,19999.00),(1,2,1,2499.00),
 (2,3,2,650.00),
 (3,2,2,2299.00),
 (4,3,1,650.00);

INSERT INTO payment (order_id, method, amount, paid_at) VALUES
 (1,'CARD',22498.00,'2026-12-01 10:02+05:30'),
 (2,'UPI',1300.00,'2026-12-10 15:31+05:30'),
 (3,'UPI',4598.00,'2026-12-12 09:16+05:30');
