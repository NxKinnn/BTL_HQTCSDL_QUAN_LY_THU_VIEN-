USE QLTHUVIEN;
GO
--dùng để tìm sách theo tên
CREATE PROCEDURE sp_TimKiemSach
    @TenSach NVARCHAR(200) -- Tham số truyền vào là tên sách
AS
BEGIN
    SELECT
        S.MaSach,
        S.TenSach,
        T.TenTacGia,
        S.NamXuatBan,
        S.SoLuong
    FROM SACH AS S
    LEFT JOIN TACGIA AS T ON S.MaTacGia = T.MaTacGia
    WHERE
        S.TenSach LIKE N'%' + @TenSach + '%'; -- Tìm kiếm tương đối
END;
GO

EXEC sp_TimKiemSach N'Harry Potter';
EXEC sp_TimKiemSach N'Mắt';
GO 

-- Thủ tục dùng để thêm mới một cuốn sách vào kho ( INSERT) 
CREATE PROCEDURE sp_ThemSach
    @MaSach VARCHAR(20),
    @TenSach NVARCHAR(200),
    @MaTacGia VARCHAR(20),
    @NamXuatBan INT,
    @SoLuong INT,
    @MaTheLoai VARCHAR(20)
AS
BEGIN

    IF EXISTS (SELECT 1 FROM SACH WHERE MaSach = @MaSach)
    BEGIN
        PRINT N'Lỗi: Mã sách này đã tồn tại trong hệ thống!';
        RETURN; -- Dừng lại, không thêm nữa
    END


    IF NOT EXISTS (SELECT 1 FROM TACGIA WHERE MaTacGia = @MaTacGia)
    BEGIN
        PRINT N'Lỗi: Mã tác giả không tồn tại!';
        RETURN;
    END
    
    IF NOT EXISTS (SELECT 1 FROM THELOAI WHERE MaTheLoai = @MaTheLoai)
    BEGIN
        PRINT N'Lỗi: Mã thể loại không tồn tại!';
        RETURN;
    END


    INSERT INTO SACH (MaSach, TenSach, MaTacGia, NamXuatBan, SoLuong, MaTheLoai)
    VALUES (@MaSach, @TenSach, @MaTacGia, @NamXuatBan, @SoLuong, @MaTheLoai);

    PRINT N'Thêm sách thành công: ' + @TenSach;
END;
GO

EXEC sp_ThemSach 
    @MaSach = 'S01', -- Mã này đã có (Mắt biếc), nên hệ thống phải báo lỗi
    @TenSach = N'Sách Trùng', 
    @MaTacGia = 'TG01',
    @NamXuatBan = 2025,
    @SoLuong = 10,
    @MaTheLoai = 'TL01';
GO

EXEC sp_ThemSach 
    @MaSach = 'S06', 
    @TenSach = N'Lập Trình Cùng Kiên', 
    @MaTacGia = 'TG01', 
    @NamXuatBan = 2025, 
    @SoLuong = 50, 
    @MaTheLoai = 'TL02';
GO

-- THỦ TỤC XÓA SÁCH (DELETE)
CREATE PROCEDURE sp_XoaSach
    @MaSach VARCHAR(20)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM SACH WHERE MaSach = @MaSach)
    BEGIN
        PRINT N'Lỗi: Mã sách ' + @MaSach + N' không tìm thấy để xóa!';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM CHITIETMUON WHERE MaSach = @MaSach)
    BEGIN
        PRINT N'Cảnh báo: Sách này đang nằm trong dữ liệu mượn trả (CHITIETMUON). Không thể xóa!';
        RETURN;
    END

    DELETE FROM SACH WHERE MaSach = @MaSach;
    PRINT N'Đã xóa thành công sách có mã: ' + @MaSach;
END;
GO
-- Trường hợp 1: Xóa sách đang có người mượn (Ví dụ S01 - Mắt biếc) -> Phải báo lỗi
EXEC sp_XoaSach 'S01';

-- Trường hợp 2: Thêm một sách rác rồi xóa nó đi
INSERT INTO SACH(MaSach, TenSach, MaTacGia, NamXuatBan, SoLuong, MaTheLoai)
VALUES ('S99', N'Sách Nháp', 'TG01', 2024, 1, 'TL01');

-- Rồi xóa S99
EXEC sp_XoaSach 'S99';
GO

-- THỦ TỤC CẬP NHẬT SÁCH (UPDATE)
CREATE PROCEDURE sp_CapNhatSach
    @MaSach VARCHAR(20),
    @TenSachMoi NVARCHAR(200),
    @SoLuongMoi INT,
    @NamXuatBanMoi INT
AS
BEGIN
    -- Kiểm tra sách có tồn tại không
    IF NOT EXISTS (SELECT 1 FROM SACH WHERE MaSach = @MaSach)
    BEGIN
        PRINT N'Lỗi: Không tìm thấy mã sách để cập nhật!';
        RETURN;
    END

    -- Thực hiện cập nhật
    UPDATE SACH
    SET 
        TenSach = @TenSachMoi,
        SoLuong = @SoLuongMoi,
        NamXuatBan = @NamXuatBanMoi
    WHERE MaSach = @MaSach;

    PRINT N'Cập nhật thành công thông tin sách: ' + @MaSach;
END;
GO

EXEC sp_CapNhatSach 'S02', N'Harry Potter (Tái bản xịn)', 100, 2022;

-- Kiểm tra lại kết quả
SELECT * FROM SACH WHERE MaSach = 'S02';