USE QLTHUVIEN;
GO

-- 1. Test "Tra cứu" 
SELECT * FROM SACH;
GO
SELECT *FROM DOCGIA;
GO 
--Giải Mã Hóa SDT   
SELECT 
    TenDocGia, 
    CONVERT(VARCHAR(15), DECRYPTBYPASSPHRASE('KeyBaoMatCuaThuVien', SoDienThoai_Encrypted)) AS SDT_GiaiMa
FROM DOCGIA;
GO
SELECT 

-- 2. Test "Thêm khách hàng" 
PRINT N'2. Đang test thêm khách hàng DG_TEST...';
INSERT INTO DOCGIA (MaDocGia, TenDocGia, SoDienThoai)
VALUES ('kien ', N'Khách Hàng Test', '0999939999');
GO
-- 3 xóa khách hàng (Delete) 
DELETE FROM DOCGIA
WHERE MaDocGia = 'kien '; 
GO
-- 4. Test "Sửa (UPDATE) sách" ( ko đc cấp quyền)
UPDATE SACH SET TenSach = N'Sách Bị Hack' WHERE MaSach = 'S01';
GO


