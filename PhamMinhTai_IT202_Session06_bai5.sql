-- Bảng giả định:
-- rooms(room_id, room_name, hotel_id, ...)
-- bookings(booking_id, room_id, status, ...)

-- =========================================================
-- 1. BẪY LOGIC: NOT IN + NULL
-- =========================================================

--  CÁCH NGUY HIỂM:
-- SELECT room_id, room_name
-- FROM rooms
-- WHERE room_id NOT IN (
--     SELECT room_id FROM bookings
-- );

--  Vấn đề:
-- Nếu trong bookings có 1 dòng room_id = NULL
-- → tập so sánh sẽ có NULL

-- Ví dụ:
-- rooms.room_id = 'R1'
-- bookings.room_id = ('R2', NULL)

-- So sánh:
-- 'R1' NOT IN ('R2', NULL)

-- = ('R1' != 'R2') AND ('R1' != NULL)

-- Nhưng:
-- 'R1' != NULL = UNKNOWN (không phải TRUE)

-- → TRUE AND UNKNOWN = UNKNOWN
-- → WHERE chỉ lấy TRUE → kết quả bị loại hết

--  => Có thể trả về 0 dòng (thảm họa logic)

-- =========================================================
-- 2. CÁCH SỬA 1 (FIX NOT IN)
-- =========================================================

--  Loại NULL trong subquery
SELECT 
    room_id,
    room_name
FROM rooms
WHERE room_id NOT IN (
    SELECT room_id 
    FROM bookings
    WHERE room_id IS NOT NULL   -- fix NULL
);

-- =========================================================
-- 3. CÁCH TỐT NHẤT (LEFT JOIN + IS NULL)
-- =========================================================

--  Chuẩn nhất (khuyên dùng)
SELECT 
    r.room_id,
    r.room_name
FROM rooms r
LEFT JOIN bookings b 
    ON r.room_id = b.room_id
WHERE b.room_id IS NULL;

--  Ý nghĩa:
-- - LEFT JOIN: giữ toàn bộ rooms
-- - Nếu không có booking → b.room_id = NULL
-- - Lọc ra những phòng chưa từng được đặt

-- =========================================================
-- 4. CÁCH XỊN (NOT EXISTS)
-- =========================================================

--  Cũng an toàn với NULL
SELECT 
    r.room_id,
    r.room_name
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.room_id
);

-- =========================================================
-- 5. SO SÁNH
-- =========================================================

-- NOT IN:
--  dễ lỗi với NULL
--  phải xử lý thêm

-- LEFT JOIN:
--  dễ hiểu
--  phổ biến

-- NOT EXISTS:
-- chuẩn SQL
-- tối ưu tốt khi có index

-- =========================================================
-- 6. PERFORMANCE (THỰC TẾ)
-- =========================================================

-- Gợi ý index:
CREATE INDEX idx_bookings_room_id ON bookings(room_id);

--  giúp:
-- - JOIN nhanh hơn
-- - EXISTS check nhanh hơn

-- =========================================================
-- 7. KẾT LUẬN
-- =========================================================
--  Tránh NOT IN khi có khả năng NULL
--  Dùng LEFT JOIN + IS NULL hoặc NOT EXISTS
--  Đây là pattern rất hay gặp (thi + backend thật)
-- =========================================================