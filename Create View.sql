USE QLTHUVIEN;
GO
/*để xem toàn bộ thông tin chi tiết phiếu mượn: ai mượn, ai lập phiếu (thủ thư), sách nào, số lượng, ngày mượn và ngày trả 
tiện lợi,*/
CREATE VIEW vw_ChiTietMuonSach AS
SELECT
    DG.MaDocGia,
    DG.TenDocGia,
    TT.MaThuThu,
    TT.TenThuThu,
    S.MaSach,
    S.TenSach,
    CTM.SoLuongMuon,
    MS.MaMuonSach,
    MS.NgayMuon,
    MS.NgayTra
FROM CHITIETMUON AS CTM
JOIN MUONSACH AS MS ON CTM.MaMuonSach = MS.MaMuonSach
JOIN DOCGIA AS DG ON MS.MaDocGia = DG.MaDocGia
JOIN SACH AS S ON CTM.MaSach = S.MaSach
JOIN THUTHU AS TT ON MS.MaThuThu = TT.MaThuThu;
GO

 SELECT * FROM vw_ChiTietMuonSach;
 GO
--dễ tìm xem ai còn đang giữ sách mà không cần JOIN nhiều bảng mỗi lần.
CREATE VIEW vw_DocGiaDangMuon AS
SELECT
    DG.TenDocGia,
    DG.SoDienThoai,
    S.TenSach,
    CTM.SoLuongMuon,
    MS.NgayMuon
FROM CHITIETMUON AS CTM
JOIN MUONSACH AS MS ON CTM.MaMuonSach = MS.MaMuonSach
JOIN DOCGIA AS DG ON MS.MaDocGia = DG.MaDocGia
JOIN SACH AS S ON CTM.MaSach = S.MaSach
WHERE
    MS.NgayTra IS NULL; -- Lọc những người chưa trả sách
GO

SELECT * FROM vw_DocGiaDangMuon;
GO 

--những sách quá hạn.
CREATE VIEW Vw_SachQuaHan AS
SELECT
    MS.MaMuonSach,
    DG.TenDocGia,
    DG.SoDienThoai,
    S.TenSach,
    MS.NgayMuon,
    DATEDIFF(DAY, MS.NgayMuon, GETDATE()) AS SoNgayDaMuon,
    DATEDIFF(DAY, DATEADD(DAY, 7, MS.NgayMuon), GETDATE()) AS SoNgayQuaHan
FROM MUONSACH AS MS
JOIN DOCGIA AS DG ON MS.MaDocGia = DG.MaDocGia
JOIN CHITIETMUON AS CTM ON MS.MaMuonSach = CTM.MaMuonSach -- <--- SỬ DỤNG CHITIETMUON
JOIN SACH AS S ON CTM.MaSach = S.MaSach
WHERE 
    MS.NgayTra IS NULL
    AND DATEDIFF(DAY, MS.NgayMuon, GETDATE()) > 7;
GO

SELECT * FROM Vw_SachQuaHan;
GO

--thống kê sách theo thể loại 
CREATE VIEW vw_ThongKeTheoTheLoai AS
SELECT 
    TL.MaTheLoai,
    TL.TenTheLoai,
    COUNT(S.MaSach) AS SoDauSach, -- Đếm xem có bao nhiêu đầu sách (titles)
    ISNULL(SUM(S.SoLuong), 0) AS TongSoLuongBanSao -- Tổng số cuốn sách thực tế trong kho
FROM THELOAI AS TL
LEFT JOIN SACH AS S ON TL.MaTheLoai = S.MaTheLoai
GROUP BY TL.MaTheLoai, TL.TenTheLoai;
GO

SELECT * FROM vw_ThongKeTheoTheLoai;
GO

--Top sách được mượn nhiều nhất
CREATE VIEW vw_SachHotNhat AS
SELECT TOP 100 -- Lấy top danh sách (hoặc bỏ đi nếu muốn xem hết)
    S.MaSach,
    S.TenSach,
    TG.TenTacGia,
    COUNT(CTM.MaMuonSach) AS SoLuotMuon, -- Bao nhiêu lượt mượn
    SUM(CTM.SoLuongMuon) AS TongSachDaDuocMuon -- Tổng số cuốn đã xuất đi
FROM SACH AS S
JOIN CHITIETMUON AS CTM ON S.MaSach = CTM.MaSach
JOIN TACGIA AS TG ON S.MaTacGia = TG.MaTacGia
GROUP BY S.MaSach, S.TenSach, TG.TenTacGia
;
GO

SELECT * FROM vw_SachHotNhat ORDER BY SoLuotMuon DESC;
GO