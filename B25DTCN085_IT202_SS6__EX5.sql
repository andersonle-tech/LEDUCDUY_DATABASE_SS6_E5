
CREATE TABLE Rooms (
    room_id INT PRIMARY KEY,
    room_name VARCHAR(100)
);

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY,
    room_id INT, 
    guest_name VARCHAR(100)
);

INSERT INTO Rooms (room_id, room_name) VALUES 
(101, 'Phòng Đơn Tiêu Chuẩn'),
(102, 'Phòng Đôi View Biển'),
(103, 'Phòng Gia Đình'),      
(104, 'Phòng Tổng Thống');   

INSERT INTO Bookings (booking_id, room_id, guest_name) VALUES 
(1, 101, 'Nguyen Van A'),
(2, 102, 'Tran Thi B'),
(3, 101, 'Le Van C'),
(4, NULL, 'Khach Vang Lai');  -- BẪY DỮ LIỆU: Một booking bị lỗi hệ thống, không map được mã phòng

-- Truy vấn này sẽ TRẢ VỀ 0 KẾT QUẢ do có 1 dòng room_id = NULL trong bảng Bookings.
-- Logic: 103 != 101 (True) AND 103 != NULL (Unknown). Kết quả cuối cùng là Unknown -> Bị loại bỏ.
/*
SELECT room_id, room_name 
FROM Rooms 
WHERE room_id NOT IN (SELECT room_id FROM Bookings);
*/
-- -------------------------------------------------------------------------
-- PHƯƠNG PHÁP 1: SỬ DỤNG LEFT JOIN 
-- -------------------------------------------------------------------------
/* Phân tích: 
- LEFT JOIN lấy TOÀN BỘ dữ liệu từ bảng bên trái (Rooms), bất kể có khớp với bảng bên phải (Bookings) hay không.
- Đối với những phòng chưa từng được đặt (103, 104), các cột của bảng Bookings (như b.booking_id, b.room_id) sẽ có giá trị NULL.
- Ta dùng mệnh đề WHERE b.room_id IS NULL để lọc ra chính xác các phòng bị "ế" này.
*/
SELECT 
    r.room_id, 
    r.room_name,
    'LEFT JOIN' AS Method_Used
FROM Rooms r
LEFT JOIN Bookings b ON r.room_id = b.room_id
WHERE b.room_id IS NULL;


-- -------------------------------------------------------------------------
-- PHƯƠNG PHÁP 2: SỬ DỤNG NOT EXISTS 
-- -------------------------------------------------------------------------
/* Phân tích:
- Đây là truy vấn lồng tương quan (Correlated Subquery). 
- Với mỗi room_id ở bảng Rooms, hệ thống sẽ chui vào bảng Bookings tìm xem có dòng nào khớp không.
- Chỉ cần tìm thấy 1 dòng khớp đầu tiên, nó sẽ dừng tìm kiếm ngay lập tức (short-circuit) và bỏ qua phòng đó.
- Nếu KHÔNG TỒN TẠI (NOT EXISTS) dòng nào khớp, phòng đó sẽ được chọn.
- Lợi ích: Bỏ qua hoàn toàn giá trị NULL (vì 103 = NULL là False, tính là không tồn tại), chống được thảm họa bẫy NULL.
*/
SELECT 
    r.room_id, 
    r.room_name,
    'NOT EXISTS' AS Method_Used
FROM Rooms r
WHERE NOT EXISTS (
    SELECT 1 -- Dùng số 1 cho nhẹ bộ nhớ, vì EXISTS chỉ quan tâm có dòng tồn tại hay không, không quan tâm giá trị trả về
    FROM Bookings b 
    WHERE b.room_id = r.room_id
);


-- -------------------------------------------------------------------------
-- PHƯƠNG PHÁP 3: DÙNG LẠI NOT IN NHƯNG PHẢI FIX LỖI "IS NOT NULL"
-- -------------------------------------------------------------------------
/* Phân tích:
- Vẫn dùng cơ chế Subquery độc lập, chạy 1 lần.
- Tuy nhiên, ta chủ động dọn dẹp "rác" bằng cách loại bỏ các giá trị NULL ngay từ bên trong truy vấn con.
- Lúc này, tập hợp trả về sẽ sạch sẽ: (101, 102). 
- Khi đó, phép toán 103 NOT IN (101, 102) sẽ là True AND True = True. Kết quả trả về chính xác.
*/
SELECT 
    room_id, 
    room_name,
    'NOT IN (FIXED)' AS Method_Used
FROM Rooms 
WHERE room_id NOT IN (
    SELECT room_id 
    FROM Bookings 
    WHERE room_id IS NOT NULL 
);