CREATE DATABASE ClinicEquipmentDB;
USE ClinicEquipmentDB;

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    stock_quantity INT,
    price DECIMAL(18,2)
);

CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2),
    status VARCHAR(20)
);

INSERT INTO Products
VALUES
(1, 'Wheelchair', 10, 500000),
(2, 'Thermometer', 2, 1000000);

INSERT INTO Wallets
VALUES
(1, 5000000, 'Active'),
(2, 200000, 'Active'),
(3, 3000000, 'Inactive');

DROP PROCEDURE IF EXISTS ProcessEquipmentPurchase;

DELIMITER //

CREATE PROCEDURE ProcessEquipmentPurchase(
    IN p_patient_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2);
    DECLARE v_balance DECIMAL(18,2);
    DECLARE v_wallet_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi he thong';
    END;

    START TRANSACTION;

    SELECT stock_quantity, price
    INTO v_stock, v_price
    FROM Products
    WHERE product_id = p_product_id;

    SELECT balance, status
    INTO v_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = p_patient_id;

    SET v_total = p_quantity * v_price;

    IF v_wallet_status = 'Inactive' THEN

        ROLLBACK;
        SET p_message = 'That bai: Vi dang bi khoa';

    ELSEIF p_quantity > v_stock THEN

        ROLLBACK;
        SET p_message = 'That bai: Kho khong du san pham';

    ELSEIF v_total > v_balance THEN

        ROLLBACK;
        SET p_message = 'That bai: So du vi khong du';

    ELSE

        UPDATE Products
        SET stock_quantity = stock_quantity - p_quantity
        WHERE product_id = p_product_id;

        UPDATE Wallets
        SET balance = balance - v_total
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Thanh cong: Da xu ly don hang';

    END IF;

END //

DELIMITER ;