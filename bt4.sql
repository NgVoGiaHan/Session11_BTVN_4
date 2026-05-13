-- Bai tap 
-- SV: Nguyen Vo Gia Han

/* 
Phan phan tich :
- Input: p_id (ma benh nhan), p_sdt (so dien thoai)
- Output: p_no (so tien no), p_thong_bao (ket qua tra cuu)

Giai phap: Em dung cau truc IF ELSE de kiem tra tung truong hop. 
Neu co ID thi tim theo ID truoc, khong co moi tim theo SDT. 
Cach nay giup DB chay nhanh hon vi tan dung duoc Index tren tung cot.
*/

DROP PROCEDURE IF EXISTS GetPatientDebt;

DELIMITER $$

CREATE PROCEDURE GetPatientDebt(
    IN p_id INT,
    IN p_sdt VARCHAR(255),
    OUT p_no DECIMAL(15, 0),
    OUT p_thong_bao VARCHAR(255)
)
BEGIN
    -- Mac dinh ban dau cho no bang 0
    SET p_no = 0;

    -- Kiem tra neu tiep tan khong nhap gi ca
    IF p_id IS NULL AND p_sdt IS NULL THEN
        SET p_thong_bao = 'Loi: Chua nhap thong tin tra cuu';
    
    ELSE
        -- Bat dau tim kiem
        IF p_id IS NOT NULL THEN
            SELECT total_spent INTO p_no FROM users WHERE id = p_id;
        ELSE
            -- Tim theo sdt (trong db mau la cot email)
            SELECT total_spent INTO p_no FROM users WHERE email = p_sdt;
        END IF;

        -- Check xem co tim thay du lieu ko
        IF p_no IS NULL OR ROW_COUNT() = 0 THEN
            SET p_no = 0;
            SET p_thong_bao = 'Khong tim thay benh nhan nay';
        ELSE
            SET p_thong_bao = 'Tra cuu thanh cong';
        END IF;
    END IF;
END $$

DELIMITER ;

-- Phan lenh chay thu de kiem tra
SET @amount = 0;
SET @msg = '';

-- 1. Test tim theo ID
CALL GetPatientDebt(1, NULL, @amount, @msg);
SELECT @amount AS 'So no', @msg AS 'Message';

-- 2. Test tim theo SDT/Email
CALL GetPatientDebt(NULL, 'an01@gmail.com', @amount, @msg);
SELECT @amount AS 'So no', @msg AS 'Message';

-- 3. Test de trong ca 2
CALL GetPatientDebt(NULL, NULL, @amount, @msg);
SELECT @amount AS 'So no', @msg AS 'Message';

-- 4. Test ID khong ton tai
CALL GetPatientDebt(888, NULL, @amount, @msg);
SELECT @amount AS 'So no', @msg AS 'Message';