USE QLTHUVIEN;
GO
-- Tăng tốc truy vấn chi tiết mượn theo sách
CREATE INDEX IDX_CHITIETMUON_MaSach ON CHITIETMUON(MaSach);

GO
-- Tăng tốc truy vấn từ Sách sang Tác Giả
CREATE INDEX IDX_SACH_MaTacGia ON SACH(MaTacGia);
GO

-- Tăng tốc truy vấn từ Sách sang Thể Loại
CREATE INDEX IDX_SACH_MaTheLoai ON SACH(MaTheLoai);
GO

-- Tăng tốc truy vấn từ Mượn Sách sang Độc Giả
CREATE INDEX IDX_MUONSACH_MaDocGia ON MUONSACH(MaDocGia);
GO

-- Tăng tốc truy vấn từ Mượn Sách sang Thủ Thư
CREATE INDEX IDX_MUONSACH_MaThuThu ON MUONSACH(MaThuThu);
GO