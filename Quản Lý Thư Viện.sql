USE master;
GO

IF EXISTS (SELECT * FROM sysdatabases WHERE name = 'QLTHUVIEN')
    DROP DATABASE QLTHUVIEN;
GO

CREATE DATABASE QLTHUVIEN;
GO
USE QLTHUVIEN;
GO

-- 1. BẢNG THỂ LOẠI
CREATE TABLE THELOAI (
    MaTheLoai VARCHAR(20) PRIMARY KEY,
    TenTheLoai NVARCHAR(100) NOT NULL
);

-- 2. BẢNG TÁC GIẢ
CREATE TABLE TACGIA (
    MaTacGia VARCHAR(20) PRIMARY KEY,
    TenTacGia NVARCHAR(100) NOT NULL
);

-- 3. BẢNG SÁCH
CREATE TABLE SACH (
    MaSach VARCHAR(20) PRIMARY KEY,
    TenSach NVARCHAR(200) NOT NULL,
    MaTacGia VARCHAR(20) NOT NULL,
    NamXuatBan INT,
    SoLuong INT CHECK (SoLuong >= 0),
    MaTheLoai VARCHAR(20) NOT NULL,
    FOREIGN KEY (MaTacGia) REFERENCES TACGIA(MaTacGia),
    FOREIGN KEY (MaTheLoai) REFERENCES THELOAI(MaTheLoai)
);

-- 4. BẢNG ĐỘC GIẢ
CREATE TABLE DOCGIA (
    MaDocGia VARCHAR(20) PRIMARY KEY,
    TenDocGia NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(200),
    SoDienThoai VARCHAR(15)
);

-- 5. BẢNG THỦ THƯ
CREATE TABLE THUTHU (
    MaThuThu VARCHAR(20) PRIMARY KEY,
    TenThuThu NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15),
    Email VARCHAR(100) UNIQUE,
    TaiKhoan VARCHAR(50) NOT NULL UNIQUE,
    MatKhau NVARCHAR(255) NOT NULL
);

-- 6. BẢNG MƯỢN SÁCH
CREATE TABLE MUONSACH (
    MaMuonSach VARCHAR(20) PRIMARY KEY,
    MaDocGia VARCHAR(20) NOT NULL,
    MaThuThu VARCHAR(20) NOT NULL,
    NgayMuon DATE NOT NULL DEFAULT GETDATE(),
    NgayTra DATE NULL,
    FOREIGN KEY (MaDocGia) REFERENCES DOCGIA(MaDocGia),
    FOREIGN KEY (MaThuThu) REFERENCES THUTHU(MaThuThu),
    CONSTRAINT CK_NgayTra CHECK (NgayTra IS NULL OR NgayTra >= NgayMuon)
);

-- 7. BẢNG CHI TIẾT MƯỢN
CREATE TABLE CHITIETMUON (
    MaMuonSach VARCHAR(20) NOT NULL,
    MaSach VARCHAR(20) NOT NULL,
    SoLuongMuon INT CHECK (SoLuongMuon > 0),
    PRIMARY KEY (MaMuonSach, MaSach),
    FOREIGN KEY (MaMuonSach) REFERENCES MUONSACH(MaMuonSach),
    FOREIGN KEY (MaSach) REFERENCES SACH(MaSach)
);
GO

USE QLTHUVIEN;
GO

-- 1. THELOAI
INSERT INTO THELOAI (MaTheLoai, TenTheLoai)
VALUES
('TL01', N'Truyện'),
('TL02', N'Khoa học'),
('TL03', N'Lịch sử'),
('TL04', N'Thiếu nhi'),
('TL05', N'Văn học');

-- 2. TACGIA
INSERT INTO TACGIA (MaTacGia, TenTacGia)
VALUES
('TG01', N'Nguyễn Nhật Ánh'),
('TG02', N'J.K. Rowling'),
('TG03', N'Tô Hoài'),
('TG04', N'George Orwell'),
('TG05', N'Stephen Hawking');

-- 3. SACH
INSERT INTO SACH (MaSach, TenSach, MaTacGia, NamXuatBan, SoLuong, MaTheLoai)
VALUES
('S01', N'Mắt biếc', 'TG01', 1990, 10, 'TL05'),
('S02', N'Harry Potter', 'TG02', 2001, 15, 'TL01'),
('S03', N'Dế Mèn Phiêu Lưu Ký', 'TG03', 1980, 8, 'TL04'),
('S04', N'1984', 'TG04', 1949, 5, 'TL05'),
('S05', N'Lược sử thời gian', 'TG05', 1988, 7, 'TL02');

-- 4. DOCGIA
INSERT INTO DOCGIA (MaDocGia, TenDocGia, DiaChi, SoDienThoai)
VALUES
('DG01', N'Nguyễn An', N'Hà Nội', '0911223344'),
('DG02', N'Lê Bình', N'Ninh Bình', '0988777666'),
('DG03', N'Trần Cường', N'Hải Phòng', '0901234567'),
('DG04', N'Phạm Dũng', N'Hồ Chí Minh', '0977555333'),
('DG05', N'Hoàng Giang', N'Huế', '0933444555');

-- 5. THUTHU
INSERT INTO THUTHU (MaThuThu, TenThuThu, SoDienThoai, Email, TaiKhoan, MatKhau)
VALUES
('TT01', N'Nguyễn Xuân Kiên', '0912345678', 'quan.nv@thuvien.com', 'admin', 'admin123'),
('TT02', N'Nguyễn Thị Thảo Vân', '0987654321', 'lanh.tt@thuvien.com', 'nhanvien1', 'nhanvien123');

-- 6. MUONSACH
INSERT INTO MUONSACH (MaMuonSach, MaDocGia, MaThuThu, NgayMuon, NgayTra)
VALUES
('MS001', 'DG01', 'TT01', '2025-11-01', '2025-11-10'),
('MS002', 'DG02', 'TT02', '2025-11-02', NULL),
('MS003', 'DG03', 'TT01', '2025-11-03', '2025-11-07'),
('MS004', 'DG04', 'TT02', '2025-11-04', NULL),
('MS005', 'DG05', 'TT01', '2025-11-05', NULL);

-- 7. CHITIETMUON
INSERT INTO CHITIETMUON (MaMuonSach, MaSach, SoLuongMuon)
VALUES
('MS001', 'S01', 1),
('MS001', 'S03', 2),
('MS002', 'S02', 1),
('MS003', 'S05', 1),
('MS004', 'S04', 1),
('MS005', 'S01', 1);
GO

SELECT * FROM THELOAI;
SELECT * FROM TACGIA;
SELECT * FROM SACH;
SELECT * FROM DOCGIA;
SELECT * FROM THUTHU;
SELECT * FROM MUONSACH;
SELECT * FROM CHITIETMUON;
GO

SELECT DG.TenDocGia, TT.TenThuThu, TS.TenSach, CTM.SoLuongMuon, MS.NgayMuon, MS.NgayTra
FROM CHITIETMUON AS CTM
JOIN MUONSACH AS MS ON CTM.MaMuonSach = MS.MaMuonSach
JOIN DOCGIA AS DG ON MS.MaDocGia = DG.MaDocGia
JOIN SACH AS TS ON CTM.MaSach = TS.MaSach
JOIN THUTHU AS TT ON MS.MaThuThu = TT.MaThuThu;
GO
