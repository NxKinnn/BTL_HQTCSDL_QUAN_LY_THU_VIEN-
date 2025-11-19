USE QLTHUVIEN;
GO

--ROLE
-- Quyền 1: "tra cứu" (SELECT)
GRANT SELECT ON SACH TO RoleNhanVien;
GRANT SELECT ON DOCGIA TO RoleNhanVien;
GRANT SELECT ON TACGIA TO RoleNhanVien;
GRANT SELECT ON THELOAI TO RoleNhanVien;
GRANT SELECT ON NghiepVu.MUONSACH TO RoleNhanVien;
GRANT SELECT ON NghiepVu.CHITIETMUON TO RoleNhanVien;
PRINT N'- Đã cấp quyền Tra Cứu (SELECT) trên 6 bảng.';

-- Quyền 2: "thêm thông tin khách hàng" (INSERT)
GRANT INSERT ON DOCGIA TO RoleNhanVien;
PRINT N'- Đã cấp quyền Thêm (INSERT) trên DOCGIA.';

-- Quyền 3: "thêm thông tin mượn" (INSERT)
GRANT INSERT ON NghiepVu.MUONSACH TO RoleNhanVien;
GRANT INSERT ON NghiepVu.CHITIETMUON TO RoleNhanVien;
PRINT N'- Đã cấp quyền Thêm (INSERT) trên 2 bảng Mượn Sách.';

-- Quyền 4: "xóa thông tin khách hàng" (DELETE)
GRANT DELETE ON DOCGIA TO RoleNhanVien;
PRINT N'- Đã cấp quyền Xóa (DELETE) trên DOCGIA.';
GO

-- SCHEMA  
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'NghiepVu')
BEGIN
    EXEC('CREATE SCHEMA NghiepVu');
    PRINT N'Đã tạo Schema NghiepVu.';
END
GO

IF EXISTS (SELECT * FROM sys.tables WHERE name = 'MUONSACH' AND schema_id = SCHEMA_ID('dbo'))
BEGIN
    ALTER SCHEMA NghiepVu TRANSFER dbo.MUONSACH;
    PRINT N'- Đã chuyển MUONSACH.';
END

IF EXISTS (SELECT * FROM sys.tables WHERE name = 'CHITIETMUON' AND schema_id = SCHEMA_ID('dbo'))
BEGIN
    ALTER SCHEMA NghiepVu TRANSFER dbo.CHITIETMUON;
    PRINT N'- Đã chuyển CHITIETMUON.';
END
GO

--Cấp Quyền 
GRANT SELECT, INSERT, DELETE ON [NghiepVu].[CHITIETMUON] TO NhanVienThuThu 
GO 
GRANT SELECT, INSERT, DELETE ON DOCGIA TO NhanVienThuThu 
GO 
--Thu hồi quyền 
REVOKE SELECT, INSERT, DELETE ON  DOCGIA TO NhanVienThuThu 
GO 
REVOKE SELECT, INSERT, DELETE ON [NghiepVu].[CHITIETMUON] TO NhanVienThuThu 


--MÃ HÓA
-- Thêm cột mới để lưu dữ liệu mã hóa (dạng nhị phân)
ALTER TABLE DOCGIA
ADD SoDienThoai_Encrypted VARBINARY(256) NULL;
GO
-- Mã hóa dữ liệu từ cột cũ sang cột mới
-- 'KeyBaoMatCuaThuVien' là mật khẩu bí mật để mã hóa/giải mã
UPDATE DOCGIA
SET SoDienThoai_Encrypted = ENCRYPTBYPASSPHRASE('KeyBaoMatCuaThuVien', SoDienThoai)
WHERE SoDienThoai IS NOT NULL;
GO
-- Xóa dữ liệu ở cột văn bản gốc (để bảo mật)
UPDATE DOCGIA
SET SoDienThoai = NULL;
GO