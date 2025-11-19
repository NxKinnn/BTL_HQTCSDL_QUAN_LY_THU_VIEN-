USE QLTHUVIEN;
GO
-- tự động trừ số lượng sách trong kho 
CREATE TRIGGER trg_CapNhatSoLuongKhiMuon
ON CHITIETMUON
AFTER INSERT -- Chạy khi một bản ghi mới được INSERT vào CHITIETMUON
AS
BEGIN
    SET NOCOUNT ON;

    -- Cập nhật số lượng sách trong bảng SACH
    UPDATE SACH
    SET SoLuong = SACH.SoLuong - I.SoLuongMuon
    FROM SACH
    JOIN inserted AS I ON SACH.MaSach = I.MaSach;
END;
GO

INSERT INTO MUONSACH (MaMuonSach, MaDocGia, MaThuThu, NgayMuon, NgayTra)
VALUES ('MS006', 'DG01', 'TT01', GETDATE(), NULL);
GO
-- Mục đích: Thêm 1 cuốn 'S01' vào phiếu mượn 'MS006'
INSERT INTO CHITIETMUON (MaMuonSach, MaSach, SoLuongMuon)
VALUES ('MS006', 'S01', 1);
GO
SELECT MaSach, TenSach, SoLuong
FROM SACH
WHERE MaSach = 'S01';
GO


--tự động cộng lại số lượng sách vào kho khi xóa một dòng trong CHITIETMUON
CREATE TRIGGER trg_HoanTraSoLuongKhiXoa
ON CHITIETMUON
AFTER DELETE -- Chạy khi một bản ghi bị DELETE khỏi CHITIETMUON
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE SACH
    SET SoLuong = SACH.SoLuong + D.SoLuongMuon
    FROM SACH
    JOIN deleted AS D ON SACH.MaSach = D.MaSach;
    
    PRINT N'Đã hoàn trả số lượng sách vào kho thành công!';
END;
GO

--Kiểm tra kho hiện tại của cuốn S01 (đang là bao nhiêu?)
SELECT MaSach, TenSach, SoLuong AS TonKho_BanDau 
FROM SACH WHERE MaSach = 'S01';

-- Giả bộ xóa dòng chi tiết mượn vừa thêm ở bài trước (trả lại sách S01 của phiếu MS006)
DELETE FROM CHITIETMUON 
WHERE MaMuonSach = 'MS006' AND MaSach = 'S01';

-- Kiểm tra lại kho lần nữa. 
-- Nếu trigger hoạt động đúng, số lượng phải TĂNG lên 1 so với Bước 1.
SELECT MaSach, TenSach, SoLuong AS TonKho_SauKhiXoa
FROM SACH WHERE MaSach = 'S01';
GO