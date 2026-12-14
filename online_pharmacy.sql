-- Online Pharmacy Management System
-- Name: Tizzil Singla
-- Roll No: 2510993275
-- Course: 24CSE0209 - Database Management System
-- Tool: MySQL Workbench 8.0

DROP DATABASE IF EXISTS online_pharmacy_db;
CREATE DATABASE online_pharmacy_db;
USE online_pharmacy_db;


CREATE TABLE Postal_Location (
    Pin_Code VARCHAR(10) PRIMARY KEY,
    City VARCHAR(100) NOT NULL,
    State VARCHAR(100) NOT NULL
);

CREATE TABLE Customer (
    Customer_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_Name VARCHAR(100) NOT NULL,
    Customer_Email VARCHAR(100) NOT NULL UNIQUE,
    Customer_Phone VARCHAR(15) NOT NULL,
    Street_Address VARCHAR(200) NOT NULL,
    Pin_Code VARCHAR(10) NOT NULL,
    FOREIGN KEY (Pin_Code) REFERENCES Postal_Location(Pin_Code)
);

CREATE TABLE Category (
    Category_ID INT PRIMARY KEY AUTO_INCREMENT,
    Category_Name VARCHAR(100) NOT NULL UNIQUE,
    Category_Description VARCHAR(255)
);

CREATE TABLE Supplier (
    Supplier_ID INT PRIMARY KEY AUTO_INCREMENT,
    Supplier_Name VARCHAR(100) NOT NULL,
    Supplier_Contact VARCHAR(15) NOT NULL,
    Supplier_Email VARCHAR(100) UNIQUE,
    Street_Address VARCHAR(200),
    Pin_Code VARCHAR(10),
    FOREIGN KEY (Pin_Code) REFERENCES Postal_Location(Pin_Code)
);

CREATE TABLE Pharmacy (
    Pharmacy_ID INT PRIMARY KEY AUTO_INCREMENT,
    Pharmacy_Name VARCHAR(100) NOT NULL,
    Pharmacy_Phone VARCHAR(15) NOT NULL,
    Pharmacy_Email VARCHAR(100) NOT NULL UNIQUE,
    Street_Address VARCHAR(200) NOT NULL,
    Pin_Code VARCHAR(10) NOT NULL,
    Operating_Hours VARCHAR(50),
    FOREIGN KEY (Pin_Code) REFERENCES Postal_Location(Pin_Code)
);

CREATE TABLE Medicine (
    Medicine_ID INT PRIMARY KEY AUTO_INCREMENT,
    Medicine_Name VARCHAR(150) NOT NULL,
    Manufacturer VARCHAR(100) NOT NULL,
    Medicine_Description VARCHAR(255),
    Dosage VARCHAR(50),
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    Prescription_Required BOOLEAN NOT NULL DEFAULT FALSE,
    Category_ID INT NOT NULL,
    UNIQUE (Medicine_Name, Manufacturer, Dosage),
    FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID)
);

CREATE TABLE Supplier_Medicine (
    Supplier_ID INT,
    Medicine_ID INT,
    Supply_Date DATE,
    Supply_Price DECIMAL(10,2) NOT NULL CHECK (Supply_Price >= 0),
    Quantity_Supplied INT NOT NULL CHECK (Quantity_Supplied > 0),
    PRIMARY KEY (Supplier_ID, Medicine_ID, Supply_Date),
    FOREIGN KEY (Supplier_ID) REFERENCES Supplier(Supplier_ID),
    FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
);

CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY AUTO_INCREMENT,
    Order_Date DATE NOT NULL,
    Order_Status VARCHAR(15) NOT NULL DEFAULT 'Pending'
        CHECK (Order_Status IN ('Pending', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled')),
    Total_Amount DECIMAL(10,2) NOT NULL CHECK (Total_Amount >= 0),
    Delivery_Street VARCHAR(200) NOT NULL,
    Pin_Code VARCHAR(10) NOT NULL,
    Customer_ID INT NOT NULL,
    Pharmacy_ID INT NOT NULL,
    FOREIGN KEY (Pin_Code) REFERENCES Postal_Location(Pin_Code),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    FOREIGN KEY (Pharmacy_ID) REFERENCES Pharmacy(Pharmacy_ID)
);

CREATE TABLE Order_Item (
    Order_Item_ID INT PRIMARY KEY AUTO_INCREMENT,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    Unit_Price DECIMAL(10,2) NOT NULL CHECK (Unit_Price > 0),
    Discount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Discount >= 0),
    Order_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    UNIQUE (Order_ID, Medicine_ID),
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
);

CREATE TABLE Prescription (
    Prescription_ID INT PRIMARY KEY AUTO_INCREMENT,
    Prescription_Date DATE NOT NULL,
    Doctor_Name VARCHAR(100) NOT NULL,
    Prescription_Status VARCHAR(15) NOT NULL DEFAULT 'Pending'
        CHECK (Prescription_Status IN ('Pending', 'Verified', 'Rejected', 'Expired')),
    Prescription_Document VARCHAR(255) NOT NULL,
    Customer_ID INT NOT NULL,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
);

CREATE TABLE Order_Prescription (
    Order_ID INT,
    Prescription_ID INT,
    PRIMARY KEY (Order_ID, Prescription_ID),
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID),
    FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID)
);

CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY AUTO_INCREMENT,
    Payment_Date DATE NOT NULL,
    Payment_Amount DECIMAL(10,2) NOT NULL CHECK (Payment_Amount >= 0),
    Payment_Method VARCHAR(30) NOT NULL,
    Payment_Status VARCHAR(15) NOT NULL DEFAULT 'Pending'
        CHECK (Payment_Status IN ('Pending', 'Successful', 'Failed', 'Refunded')),
    Transaction_Reference VARCHAR(50) UNIQUE,
    Order_ID INT NOT NULL,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID)
);



INSERT INTO Postal_Location (Pin_Code, City, State) VALUES
    ('141001', 'Ludhiana', 'Punjab'),
    ('160017', 'Chandigarh', 'Chandigarh'),
    ('110001', 'New Delhi', 'Delhi');

INSERT INTO Customer (Customer_Name, Customer_Email, Customer_Phone, Street_Address, Pin_Code) VALUES
    ('Rohan Sharma', 'rohan.sharma@email.com', '9876543210', '42 Model Town', '141001'),
    ('Ananya Verma', 'ananya.verma@email.com', '9811223344', '18 Sector 17', '160017'),
    ('Vikram Mehta', 'vikram.mehta@email.com', '9988776655', '105 Connaught Place', '110001');

INSERT INTO Category (Category_Name, Category_Description) VALUES
    ('Analgesics', 'Pain relief and fever reducers'),
    ('Antibiotics', 'Prescription antibacterial medicines'),
    ('Vitamins & Supplements', 'Daily nutritional supplements');

INSERT INTO Supplier (Supplier_Name, Supplier_Contact, Supplier_Email, Street_Address, Pin_Code) VALUES
    ('MedLife Distributors', '9814011223', 'orders@medlifedist.in', 'Plot 12 Industrial Area', '141001'),
    ('Apex Pharma Supply', '9815099887', 'sales@apexpharma.in', '88 Phase 2 Focal Point', '160017');

INSERT INTO Pharmacy (Pharmacy_Name, Pharmacy_Phone, Pharmacy_Email, Street_Address, Pin_Code, Operating_Hours) VALUES
    ('CarePlus Pharmacy Ludhiana', '0161-2401122', 'ludhiana@careplus.in', '15 Mall Road', '141001', '08:00 AM - 11:00 PM'),
    ('CarePlus Pharmacy Chandigarh', '0172-2703344', 'chandigarh@careplus.in', '22 Sector 17 Market', '160017', '24 Hours');

INSERT INTO Medicine (Medicine_Name, Manufacturer, Medicine_Description, Dosage, Price, Prescription_Required, Category_ID) VALUES
    ('Paracetamol', 'Cipla', 'Fever and mild pain relief tablet', '500mg', 30.00, FALSE, 1),
    ('Amoxicillin', 'Sun Pharma', 'Broad-spectrum antibiotic capsule', '250mg', 120.00, TRUE, 2),
    ('Vitamin D3', 'Abbott', 'Cholecalciferol softgel capsules', '60000 IU', 180.00, FALSE, 3);

INSERT INTO Supplier_Medicine (Supplier_ID, Medicine_ID, Supply_Date, Supply_Price, Quantity_Supplied) VALUES
    (1, 1, '2026-10-01', 18.50, 500),
    (1, 2, '2026-10-05', 82.00, 200),
    (2, 3, '2026-10-10', 125.00, 300);

INSERT INTO Orders (Order_Date, Order_Status, Total_Amount, Delivery_Street, Pin_Code, Customer_ID, Pharmacy_ID) VALUES
    ('2026-11-01', 'Delivered', 285.00, '42 Model Town', '141001', 1, 1),
    ('2026-11-05', 'Confirmed', 180.00, '18 Sector 17', '160017', 2, 2);

INSERT INTO Order_Item (Quantity, Unit_Price, Discount, Order_ID, Medicine_ID) VALUES
    (2, 30.00, 5.00, 1, 1),
    (2, 120.00, 10.00, 1, 2),
    (1, 180.00, 0.00, 2, 3);

INSERT INTO Prescription (Prescription_Date, Doctor_Name, Prescription_Status, Prescription_Document, Customer_ID) VALUES
    ('2026-10-31', 'Dr. Harpreet Gill', 'Verified', 'rx_rohan_20261031.pdf', 1),
    ('2026-11-04', 'Dr. Neha Kapoor', 'Pending', 'rx_ananya_20261104.pdf', 2);

INSERT INTO Order_Prescription (Order_ID, Prescription_ID) VALUES
    (1, 1);

INSERT INTO Payment (Payment_Date, Payment_Amount, Payment_Method, Payment_Status, Transaction_Reference, Order_ID) VALUES
    ('2026-11-01', 285.00, 'UPI', 'Failed', 'TXN9988001', 1),
    ('2026-11-01', 285.00, 'UPI', 'Successful', 'TXN9988002', 1),
    ('2026-11-05', 180.00, 'Card', 'Successful', 'TXN9988015', 2);



DROP PROCEDURE IF EXISTS sp_order_processing_report;
DELIMITER //
CREATE PROCEDURE sp_order_processing_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_order_id INT;
    DECLARE v_customer VARCHAR(100);
    DECLARE v_pharmacy VARCHAR(100);
    DECLARE v_status VARCHAR(15);
    DECLARE v_amount DECIMAL(10,2);

    DECLARE cur_orders CURSOR FOR
        SELECT o.Order_ID,
               c.Customer_Name,
               p.Pharmacy_Name,
               o.Order_Status,
               COALESCE(SUM(oi.Quantity * oi.Unit_Price - oi.Discount), 0)
        FROM Orders o
        JOIN Customer c ON o.Customer_ID = c.Customer_ID
        JOIN Pharmacy p ON o.Pharmacy_ID = p.Pharmacy_ID
        LEFT JOIN Order_Item oi ON o.Order_ID = oi.Order_ID
        GROUP BY o.Order_ID, c.Customer_Name, p.Pharmacy_Name, o.Order_Status
        ORDER BY o.Order_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_order_report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_order_report;
    CREATE TEMPORARY TABLE tmp_order_report (
        Order_ID INT,
        Customer_Name VARCHAR(100),
        Pharmacy_Name VARCHAR(100),
        Order_Status VARCHAR(15),
        Calculated_Amount DECIMAL(10,2)
    );

    OPEN cur_orders;

    order_loop: LOOP
        FETCH cur_orders INTO v_order_id, v_customer, v_pharmacy, v_status, v_amount;
        IF v_done = 1 THEN
            LEAVE order_loop;
        END IF;

        INSERT INTO tmp_order_report
        VALUES (v_order_id, v_customer, v_pharmacy, v_status, v_amount);
    END LOOP;

    CLOSE cur_orders;

    SELECT * FROM tmp_order_report ORDER BY Order_ID;
END //
DELIMITER ;



DROP PROCEDURE IF EXISTS sp_medicine_supply_report;
DELIMITER //
CREATE PROCEDURE sp_medicine_supply_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_medicine_id INT;
    DECLARE v_medicine_name VARCHAR(150);
    DECLARE v_total_qty INT;
    DECLARE v_supplier_count INT;
    DECLARE v_avg_price DECIMAL(10,2);

    DECLARE cur_supply CURSOR FOR
        SELECT m.Medicine_ID,
               m.Medicine_Name,
               COALESCE(SUM(sm.Quantity_Supplied), 0),
               COUNT(DISTINCT sm.Supplier_ID),
               COALESCE(AVG(sm.Supply_Price), 0)
        FROM Medicine m
        LEFT JOIN Supplier_Medicine sm ON m.Medicine_ID = sm.Medicine_ID
        GROUP BY m.Medicine_ID, m.Medicine_Name
        ORDER BY m.Medicine_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_supply_report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_supply_report;
    CREATE TEMPORARY TABLE tmp_supply_report (
        Medicine_ID INT,
        Medicine_Name VARCHAR(150),
        Total_Quantity_Supplied INT,
        Supplier_Count INT,
        Average_Supply_Price DECIMAL(10,2)
    );

    OPEN cur_supply;

    supply_loop: LOOP
        FETCH cur_supply INTO v_medicine_id, v_medicine_name, v_total_qty, v_supplier_count, v_avg_price;
        IF v_done = 1 THEN
            LEAVE supply_loop;
        END IF;

        INSERT INTO tmp_supply_report
        VALUES (v_medicine_id, v_medicine_name, v_total_qty, v_supplier_count, v_avg_price);
    END LOOP;

    CLOSE cur_supply;

    SELECT * FROM tmp_supply_report ORDER BY Medicine_ID;
END //
DELIMITER ;



DROP PROCEDURE IF EXISTS sp_create_pharmacy_order;
DELIMITER //
CREATE PROCEDURE sp_create_pharmacy_order(
    IN p_customer_id INT,
    IN p_pharmacy_id INT,
    IN p_delivery_street VARCHAR(200),
    IN p_pin_code VARCHAR(10),
    IN p_total_amount DECIMAL(10,2),
    OUT p_order_id INT,
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_order_id = NULL;
        SET p_message = 'Order creation failed due to a database error';
    END;

    SET p_order_id = NULL;
    SET p_message = '';

    IF p_total_amount <= 0 OR p_delivery_street IS NULL OR TRIM(p_delivery_street) = '' THEN
        SET p_message = 'Invalid amount or delivery address';
    ELSE
        SELECT COUNT(*) INTO v_count FROM Customer WHERE Customer_ID = p_customer_id;

        IF v_count = 0 THEN
            SET p_message = 'Customer does not exist';
        ELSE
            SELECT COUNT(*) INTO v_count FROM Pharmacy WHERE Pharmacy_ID = p_pharmacy_id;

            IF v_count = 0 THEN
                SET p_message = 'Pharmacy does not exist';
            ELSE
                SELECT COUNT(*) INTO v_count FROM Postal_Location WHERE Pin_Code = p_pin_code;

                IF v_count = 0 THEN
                    SET p_message = 'Invalid delivery PIN code';
                ELSE
                    START TRANSACTION;

                    INSERT INTO Orders (Order_Date, Order_Status, Total_Amount, Delivery_Street, Pin_Code, Customer_ID, Pharmacy_ID)
                    VALUES (CURDATE(), 'Pending', p_total_amount, p_delivery_street, p_pin_code, p_customer_id, p_pharmacy_id);

                    SET p_order_id = LAST_INSERT_ID();
                    SET p_message = 'Order created successfully';
                    COMMIT;
                END IF;
            END IF;
        END IF;
    END IF;
END //
DELIMITER ;



DROP PROCEDURE IF EXISTS sp_record_payment;
DELIMITER //
CREATE PROCEDURE sp_record_payment(
    IN p_order_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_method VARCHAR(30),
    IN p_reference VARCHAR(50),
    OUT p_payment_id INT,
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_payment_id = NULL;
        SET p_message = 'Payment could not be recorded';
    END;

    SET p_payment_id = NULL;
    SET p_message = '';

    SELECT COUNT(*) INTO v_count FROM Orders WHERE Order_ID = p_order_id;

    IF v_count = 0 THEN
        SET p_message = 'Order does not exist';
    ELSEIF p_amount <= 0 THEN
        SET p_message = 'Payment amount must be greater than zero';
    ELSEIF p_method IS NULL OR TRIM(p_method) = '' THEN
        SET p_message = 'Payment method is required';
    ELSE
        START TRANSACTION;

        INSERT INTO Payment (Payment_Date, Payment_Amount, Payment_Method, Payment_Status, Transaction_Reference, Order_ID)
        VALUES (CURDATE(), p_amount, p_method, 'Pending', p_reference, p_order_id);

        SET p_payment_id = LAST_INSERT_ID();
        SET p_message = 'Payment attempt recorded successfully';
        COMMIT;
    END IF;
END //
DELIMITER ;



DROP FUNCTION IF EXISTS fn_order_net_amount;
DELIMITER //
CREATE FUNCTION fn_order_net_amount(p_order_id INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_error INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_error = 1;

    SELECT COUNT(*) INTO v_exists FROM Orders WHERE Order_ID = p_order_id;

    IF v_error = 1 OR v_exists = 0 THEN
        RETURN -1.00;
    END IF;

    SELECT COALESCE(SUM(Quantity * Unit_Price - Discount), 0.00)
    INTO v_total
    FROM Order_Item
    WHERE Order_ID = p_order_id;

    IF v_error = 1 THEN
        RETURN -1.00;
    END IF;

    RETURN v_total;
END //
DELIMITER ;



DROP FUNCTION IF EXISTS fn_customer_successful_payments;
DELIMITER //
CREATE FUNCTION fn_customer_successful_payments(p_customer_id INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_error INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_error = 1;

    SELECT COUNT(*) INTO v_exists FROM Customer WHERE Customer_ID = p_customer_id;

    IF v_error = 1 OR v_exists = 0 THEN
        RETURN -1.00;
    END IF;

    SELECT COALESCE(SUM(pay.Payment_Amount), 0.00)
    INTO v_total
    FROM Orders o
    JOIN Payment pay ON o.Order_ID = pay.Order_ID
    WHERE o.Customer_ID = p_customer_id
      AND pay.Payment_Status = 'Successful';

    IF v_error = 1 THEN
        RETURN -1.00;
    END IF;

    RETURN v_total;
END //
DELIMITER ;



DROP TRIGGER IF EXISTS trg_validate_order_item;
DELIMITER //
CREATE TRIGGER trg_validate_order_item
BEFORE INSERT ON Order_Item
FOR EACH ROW
BEGIN
    IF NEW.Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    ELSEIF NEW.Unit_Price <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unit price must be greater than zero';
    ELSEIF NEW.Discount < 0 OR NEW.Discount > (NEW.Quantity * NEW.Unit_Price) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Discount is outside the allowed range';
    END IF;
END //
DELIMITER ;



CREATE TABLE IF NOT EXISTS Payment_Audit (
    Audit_ID INT PRIMARY KEY AUTO_INCREMENT,
    Payment_ID INT NOT NULL,
    Old_Status VARCHAR(15),
    New_Status VARCHAR(15),
    Old_Amount DECIMAL(10,2),
    New_Amount DECIMAL(10,2),
    Changed_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Payment_ID) REFERENCES Payment(Payment_ID)
);

DROP TRIGGER IF EXISTS trg_payment_update_audit;
DELIMITER //
CREATE TRIGGER trg_payment_update_audit
AFTER UPDATE ON Payment
FOR EACH ROW
BEGIN
    IF NEW.Payment_Amount < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount cannot be negative';
    END IF;

    IF OLD.Payment_Status <> NEW.Payment_Status OR OLD.Payment_Amount <> NEW.Payment_Amount THEN
        INSERT INTO Payment_Audit (Payment_ID, Old_Status, New_Status, Old_Amount, New_Amount)
        VALUES (NEW.Payment_ID, OLD.Payment_Status, NEW.Payment_Status, OLD.Payment_Amount, NEW.Payment_Amount);
    END IF;
END //
DELIMITER ;



SELECT o.Order_ID, c.Customer_Name, p.Pharmacy_Name, pl.City, pl.State,
       o.Order_Date, o.Order_Status, o.Total_Amount
FROM Orders o
JOIN Customer c ON o.Customer_ID = c.Customer_ID
JOIN Pharmacy p ON o.Pharmacy_ID = p.Pharmacy_ID
JOIN Postal_Location pl ON o.Pin_Code = pl.Pin_Code;

SELECT oi.Order_ID, m.Medicine_Name, cat.Category_Name, oi.Quantity,
       oi.Unit_Price, oi.Discount,
       ROUND((oi.Quantity * oi.Unit_Price) - oi.Discount, 2) AS Calculated_Subtotal
FROM Order_Item oi
JOIN Medicine m ON oi.Medicine_ID = m.Medicine_ID
JOIN Category cat ON m.Category_ID = cat.Category_ID;

SELECT o.Order_ID, c.Customer_Name, pr.Doctor_Name, pr.Prescription_Status,
       pay.Payment_Method, pay.Payment_Status, pay.Transaction_Reference
FROM Orders o
JOIN Customer c ON o.Customer_ID = c.Customer_ID
LEFT JOIN Order_Prescription op ON o.Order_ID = op.Order_ID
LEFT JOIN Prescription pr ON op.Prescription_ID = pr.Prescription_ID
JOIN Payment pay ON o.Order_ID = pay.Order_ID;

SELECT s.Supplier_Name, m.Medicine_Name, m.Dosage, sm.Supply_Date,
       sm.Supply_Price, sm.Quantity_Supplied
FROM Supplier_Medicine sm
JOIN Supplier s ON sm.Supplier_ID = s.Supplier_ID
JOIN Medicine m ON sm.Medicine_ID = m.Medicine_ID;


CALL sp_order_processing_report();

CALL sp_medicine_supply_report();

SET @new_order_id = NULL;
SET @msg = '';
CALL sp_create_pharmacy_order(1, 1, '42 Model Town', '141001', 60.00, @new_order_id, @msg);
SELECT @new_order_id AS New_Order_ID, @msg AS Message;

SET @new_payment_id = NULL;
SET @payment_msg = '';
CALL sp_record_payment(2, 180.00, 'UPI', 'PH4-TXN-20261209-001', @new_payment_id, @payment_msg);
SELECT @new_payment_id AS Payment_ID, @payment_msg AS Message;

SELECT fn_order_net_amount(1) AS Order_1_Net_Amount;
SELECT fn_order_net_amount(2) AS Order_2_Net_Amount;

SELECT fn_customer_successful_payments(1) AS Rohan_Successful_Payments;
SELECT fn_customer_successful_payments(2) AS Ananya_Successful_Payments;

INSERT INTO Order_Item (Quantity, Unit_Price, Discount, Order_ID, Medicine_ID)
VALUES (1, 30.00, 0.00, @new_order_id, 1);



SELECT Payment_ID, Payment_Status, Payment_Amount
FROM Payment
WHERE Payment_ID = 1;

UPDATE Payment
SET Payment_Status = 'Refunded'
WHERE Payment_ID = 1;

SELECT * FROM Payment_Audit
WHERE Payment_ID = 1
ORDER BY Audit_ID;
