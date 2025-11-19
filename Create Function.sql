USE QLTHUVIEN;
GO
--dùng để tính số ngày quá hạn, hoặc trả muộn bao nhiêu ngày 
CREATE FUNCTION fn_TinhSoNgayQuaHan
(
    @MaMuonSach VARCHAR(20),
    @ThoiGianMuonToiDa INT = 6 -- Giả sử quy định là 6 ngày
)
RETURNS INT
AS
BEGIN
    DECLARE @SoNgay INT;
    DECLARE @NgayMuon DATE;
    DECLARE @NgayTra DATE;

    -- Lấy thông tin ngày mượn/trả
    SELECT
        @NgayMuon = NgayMuon,
        @NgayTra = NgayTra
    FROM MUONSACH
    WHERE MaMuonSach = @MaMuonSach;

    -- Nếu đã trả sách, tính ngày quá hạn lúc trả
    IF @NgayTra IS NOT NULL
    BEGIN
        SET @SoNgay = DATEDIFF(DAY, @NgayMuon, @NgayTra);
    END
    -- Nếu chưa trả, tính đến ngày hôm nay
    ELSE
    BEGIN
        SET @SoNgay = DATEDIFF(DAY, @NgayMuon, GETDATE());
    END

    -- Trả về số ngày quá hạn
    IF @SoNgay <= @ThoiGianMuonToiDa
        RETURN 0; -- Chưa quá hạn

    RETURN @SoNgay - @ThoiGianMuonToiDa;
END;
GO

SELECT dbo.fn_TinhSoNgayQuaHan('MS001', 6) AS SoNgayQuaHan;


SELECT dbo.fn_TinhSoNgayQuaHan('MS003', 6) AS SoNgayQuaHan;
GO


-- Function kiểm tra tính hợp lệ cơ bản của một phiếu mượn (chưa trả sách VÀ có chi tiết mượn).
CREATE FUNCTION fn_KiemTraPhieuMuonHopLe
(
    @MaMuonSach VARCHAR(20)
)
RETURNS BIT
AS
BEGIN
    DECLARE @NgayTra DATE;
    DECLARE @SoChiTiet INT;

  
    SELECT 
        @NgayTra = NgayTra
    FROM MUONSACH
    WHERE MaMuonSach = @MaMuonSach;


    SELECT 
        @SoChiTiet = COUNT(*)
    FROM CHITIETMUON
    WHERE MaMuonSach = @MaMuonSach;
    IF @NgayTra IS NULL AND @SoChiTiet > 0 
        RETURN 1; 
        
    RETURN 0; 
END;
GO


SELECT dbo.fn_KiemTraPhieuMuonHopLe('MS002') AS PhieuMuon002HopLe; 

SELECT dbo.fn_KiemTraPhieuMuonHopLe('MS003') AS PhieuMuon003HopLe;
GO

-- *Hàm tính số ngày đã mượn sác
CREATE FUNCTION fn_TinhSoNgayMuon
(
    @MaMuonSach VARCHAR(20)
)
RETURNS INT
AS
BEGIN
    DECLARE @SoNgay INT;
    DECLARE @NgayMuon DATE;
    DECLARE @NgayTra DATE;

    SELECT 
        @NgayMuon = NgayMuon,
        @NgayTra = NgayTra
    FROM MUONSACH
    WHERE MaMuonSach = @MaMuonSach;

    IF @NgayTra IS NOT NULL
        SET @SoNgay = DATEDIFF(DAY, @NgayMuon, @NgayTra);
    ELSE
        SET @SoNgay = DATEDIFF(DAY, @NgayMuon, GETDATE());

    RETURN @SoNgay;
END;
GO

SELECT dbo.fn_TinhSoNgayMuon('MS001') AS SoNgayMuon_MS001;
GO

--Hàm kiểm tra độc giả có vượt quá hạn mức mượn sách không
CREATE FUNCTION fn_KiemTraVuotHanMucMuon
(
    @MaDocGia VARCHAR(20),
    @HanMucToiDa INT = 5 
)
RETURNS BIT
AS
BEGIN
    DECLARE @SoSachDangMuon INT;

    -- Đếm sách dựa trên phiếu mượn chưa trả và chi tiết sách
    SELECT @SoSachDangMuon = COUNT(*)
    FROM MUONSACH ms
    JOIN CHITIETMUON ctm ON ms.MaMuonSach = ctm.MaMuonSach
    WHERE ms.MaDocGia = @MaDocGia 
      AND ms.NgayTra IS NULL;

    IF @SoSachDangMuon >= @HanMucToiDa
        RETURN 1; -- Vượt
    
    RETURN 0; -- Chưa vượt
END;
GO
SELECT dbo.fn_KiemTraVuotHanMucMuon('DG02', 5) AS KiemTra_DG02;