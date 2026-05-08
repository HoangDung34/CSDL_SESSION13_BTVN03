/* 
Phân tích & Giải pháp:
	Tạo bảng Price_Changes_Log để lưu: Mã log, Mã thuốc, Giá cũ, Giá mới, Trạng thái (TĂNG GIÁ / GIẢM GIÁ), Số tiền chênh lệch, Thời gian thay đổi
Xác định thời điểm kích hoạt Trigger: BEFORE UPDATE
luồng logic xử lý
	Nếu giá nhập <= 0 báo lỗi
    nếu giá mới khác giá cũ kiểm tra
		giá mới > giá cũ 'TĂNG GIÁ'
		giá mới < giá cũ 'GIẢM GIÁ'		
*/

USE RikkeiClinicDB;
-- Tạo bảng Price_Changes_Log
CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    price_difference DECIMAL(18,2) NOT NULL,
    create_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);
-- Tạo TRIGGER 
DELIMITER //
CREATE TRIGGER TRIGGER_Price_Changes
BEFORE UPDATE ON Medicines
FOR EACH ROW 
BEGIN
	IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;
    
    IF NEW.price <> OLD.price THEN
		IF NEW.price > OLD.price THEN
			INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, price_difference)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'Tăng giá', NEW.price - OLD.price);
		ELSE 
			INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, price_difference)
			VALUES (OLD.medicine_id, OLD.price, NEW.price, 'Giảm giá', OLD.price - NEW.price);
		END IF;
	END IF; 
END //
DELIMITER ;
-- KIỂM TRA
-- TĂNG
UPDATE Medicines
SET price = 30000
WHERE medicine_id = 1;
-- GIẢM 
UPDATE Medicines
SET price = 3000
WHERE medicine_id = 2;
-- TRUY VẤN
SELECT * FROM Price_Changes_Log;
