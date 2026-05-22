CREATE DATABASE Management_Logistics;
USE  Management_Logistics;

CREATE TABLE shippers(
	driver_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    phone_number VARCHAR(100) UNIQUE,
    license_type VARCHAR(5),
    rating DECIMAL(2,1) DEFAULT 5.0 CHECK(rating BETWEEN 0.0 AND 5.0)
);

CREATE TABLE vehicle_details(
	vehicle_id INT PRIMARY KEY AUTO_INCREMENT,
    driver_id INT,
    license_plate VARCHAR(100) UNIQUE,
    vehicle_type ENUM('Truck','Motorbike','Container'),
    max_payload INT CHECK(max_payload > 0),
    CONSTRAINT FOREIGN KEY (driver_id) REFERENCES shippers(driver_id)
);

CREATE TABLE shipments(
	shipment_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200),
    actual_weight DECIMAL(4,1) CHECK(actual_weight > 0),
    shipment_value DECIMAL(14,2),
    shipment_status ENUM('In Transit','Delivered','Returned')
);

CREATE TABLE delivery_orders(
	order_id INT PRIMARY KEY AUTO_INCREMENT,
    shipment_id INT,
    driver_id INT,
    vehicle_id INT,
    assigned_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    shipping_fee DECIMAL(14,2),
    order_status ENUM('Pending','Processing','Finished','Cancelled'),
    CONSTRAINT FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id),
    CONSTRAINT FOREIGN KEY (driver_id) REFERENCES shippers(driver_id),
    CONSTRAINT FOREIGN KEY (vehicle_id) REFERENCES vehicle_details(vehicle_id)
);

CREATE TABLE delivery_log(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    current_location VARCHAR(255),
    log_time DATETIME,
    note TEXT,
    CONSTRAINT FOREIGN KEY (order_id) REFERENCES delivery_orders(order_id)
);

INSERT INTO shippers
VALUES (1,'Nguyen Van An','0901234567','C',4.8),
	   (2,'Tran Thi Binh','0912345678','A2',5.0),
       (3,'Le Hoang Nam','0983456789','FC',4.2),
       (4,'Pham Minh Duc','0354567890','B2',4.9),
       (5,'Hoang Quoc Viet','0775678901','C',4.7);
       
INSERT INTO vehicle_details
VALUES (101,1,'29C-123.45','Truck',3500),
	   (102,2,'59A-888.88','Motorbike',500),
       (103,3,'15R-999.99','Container',32000),
       (104,4,'30F-111.22','Truck',1500),
       (105,5,'43C-444.55','Truck',5000);
       
INSERT INTO shipments
VALUES (5001,'Smart TV Samsung 55 inch',25.5,15000000,'In Transit'),
       (5002,'Laptop Dell XPS',2.0,35000000,'Delivered'),
       (5003,'Máy nén khí công nghiệp',450.0,120000000,'In Transit'),
       (5004,'Thùng trái cây nhập khẩu',115.0,2500000,'Returned'),
       (5005,'Máy giặt LG inverter',70.0,9500000,'In Transit');
       
INSERT INTO delivery_orders
VALUES (9001,5001,1,101,'2024-05-20 08:00:00',2000000,'Processing'),
	   (9002,5002,2,102,'2024-05-20 09:30:00',3500000,'Finished'),
       (9003,5003,3,103,'2024-05-20 10:15:00',2500000,'Processing'),
       (9004,5004,5,105,'2024-05-21 07:00:00',1500000,'Finished'),   
       (9005,5005,4,104,'2024-05-21 08:45:00',2500000,'Pending');
       
INSERT INTO delivery_log
VALUES (1,9001,'Kho tổng (Hà Nội)','2024-05-20 08:15:00','Rời kho'),
	   (2,9001,'Trạm thu phí Thủ Lý','2024-05-20 10:00:00','Đang giao'),
       (3,9002,'Quận 1,TP.HCM','2024-05-20 10:30:00','Đã đến điểm đích'),
       (4,9003,'Cảng Hải Phòng','2024-05-21 11:00:00','Rời kho'),
       (5,9004,'Kho hoàn hàng (Đà Nẵng)','2024-05-21 14:00:00','Đã nhập kho trả hàng');

SET SQL_SAFE_UPDATES = 0;
UPDATE delivery_orders
INNER JOIN shipments
ON delivery_orders.shipment_id = shipments.shipment_id
SET shipping_fee =  shipping_fee * 1.1
WHERE order_status = 'Finished' AND actual_weight > 100.0;

DELETE FROM delivery_log WHERE log_time < '2024-05-21 00:00:00';

SELECT license_plate,vehicle_type,max_payload 
FROM vehicle_details
WHERE max_payload > 5000 OR vehicle_type = 'Container';

SELECT full_name,phone_number
FROM shippers
WHERE rating BETWEEN 4.5 AND 5.0
AND phone_number LIKE '090%';

SELECT shipment_id, product_name
FROM shipments
ORDER BY shipment_id DESC
LIMIT 2 OFFSET 2;

SELECT full_name,shipment_id,product_name,shipping_fee,assigned_time
FROM shipments
INNER JOIN delivery_orders
ON shipments.shipment_id = delivery_orders.shipment_id
INNER JOIN shippers
ON shippers.driver_id = delivery_orders.driver_id;

SELECT driver_id,SUM(shipping_fee) as fee_price
FROM shippers
JOIN delivery_orders
ON shippers.driver_id = delivery_orders.driver_id 
WHERE driver_id 
GROUP BY shippment_id
HAVING fee_price = fee_price * shippment_id;


SELECT *
FROM shippers
WHERE rating = (SELECT MAX(rating) FROM shippers);

CREATE INDEX idx_shipment_status_value
ON shipments(shipment_status,shipment_value);

CREATE VIEW vw_driver_performance AS
SELECT full_name,COUNT(shipment_id),SUM(shipping_fee) as total
FROM shippers
JOIN delivery_orders
ON shippers.driver_id = delivery_orders.driver_id
WHERE order_status != 'Cancelled'
GROUP BY shipment_id
HAVING total = SUM(shipping_fee) * COUNT(shipment_id);

DELIMITER //
CREATE TRIGGER trg_after_delivery_finish
AFTER UPDATE ON delivery_log
FOR EACH ROW
BEGIN
	IF order_status = 'Finish' THEN  
	INSERT INTO delivery_log
    VALUES('Destination Point',NEW.log_time,'Delivery Completed Successfully');
    END IF;
END //


DELIMITER ;


DELIMITER //
CREATE TRIGGER trg_update_driver_rating
AFTER UPDATE ON shippers
FOR EACH ROW
BEGIN 
END //
DELIMITER ;