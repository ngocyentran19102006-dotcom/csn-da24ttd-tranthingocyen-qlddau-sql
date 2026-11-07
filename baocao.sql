USE master;
GO
IF DB_ID(N'QuanLyDiaDiemAnUong') IS NULL
    CREATE DATABASE QuanLyDiaDiemAnUong;
GO
USE QuanLyDiaDiemAnUong;
GO


IF OBJECT_ID('dbo.usp_TimDiaDiemTheoKhuVuc','P') IS NOT NULL DROP PROCEDURE dbo.usp_TimDiaDiemTheoKhuVuc;
IF OBJECT_ID('dbo.vw_ThongTinDiaDiem','V') IS NOT NULL DROP VIEW dbo.vw_ThongTinDiaDiem;
DROP TABLE IF EXISTS dbo.GIO_MO_CUA, dbo.DIA_DIEM_TIEN_ICH, dbo.DANH_GIA, dbo.DIA_DIEM_MON_AN, dbo.TIEN_ICH, dbo.NGUOI_DUNG, dbo.MON_AN, dbo.DIA_DIEM, dbo.KHU_VUC, dbo.LOAI_DIA_DIEM;
GO

CREATE TABLE dbo.LOAI_DIA_DIEM
(
MaLoai VARCHAR(10) PRIMARY KEY,
TenLoai NVARCHAR(100) NOT NULL, 
MoTa NVARCHAR(255)
);

CREATE TABLE dbo.KHU_VUC 
(
MaKhuVuc VARCHAR(10) PRIMARY KEY, 
TenKhuVuc NVARCHAR(100) NOT NULL, 
TinhThanh NVARCHAR(100) NOT NULL,
CONSTRAINT UQ_KhuVuc UNIQUE(TenKhuVuc,TinhThanh)
);


CREATE TABLE dbo.DIA_DIEM 
(
 MaDiaDiem VARCHAR(10) PRIMARY KEY, 
 TenDiaDiem NVARCHAR(150) NOT NULL,
 DiaChi NVARCHAR(255) NOT NULL,
 MaLoai VARCHAR(10) NOT NULL REFERENCES dbo.LOAI_DIA_DIEM(MaLoai),
 MaKhuVuc VARCHAR(10) NOT NULL REFERENCES dbo.KHU_VUC(MaKhuVuc),
 SoDienThoai VARCHAR(15) NULL, 
 GiaThapNhat DECIMAL(12,0) NULL,
 GiaCaoNhat DECIMAL(12,0) NULL,
 MoTa NVARCHAR(500), 
 TrangThai BIT NOT NULL DEFAULT 1,
 CONSTRAINT CK_DiaDiem_Gia CHECK ((GiaThapNhat IS NULL OR GiaThapNhat>=0) AND (GiaCaoNhat IS NULL OR GiaCaoNhat>=0) AND (GiaThapNhat IS NULL OR GiaCaoNhat IS NULL OR GiaCaoNhat>=GiaThapNhat))
);

CREATE TABLE dbo.MON_AN (MaMon VARCHAR(10) PRIMARY KEY, TenMon NVARCHAR(120) NOT NULL, LoaiMon NVARCHAR(50) NOT NULL, MoTa NVARCHAR(255));
CREATE TABLE dbo.DIA_DIEM_MON_AN (
 MaDiaDiem VARCHAR(10) NOT NULL REFERENCES dbo.DIA_DIEM(MaDiaDiem),
 MaMon VARCHAR(10) NOT NULL REFERENCES dbo.MON_AN(MaMon), GiaBan DECIMAL(12,0) NOT NULL CHECK(GiaBan>=0),
 ConBan BIT NOT NULL DEFAULT 1, CONSTRAINT PK_DiaDiemMonAn PRIMARY KEY(MaDiaDiem,MaMon)
);


CREATE TABLE dbo.NGUOI_DUNG (MaNguoiDung VARCHAR(10) PRIMARY KEY, HoTen NVARCHAR(100) NOT NULL, Email VARCHAR(150) NOT NULL UNIQUE, NgayDangKy DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE));

CREATE TABLE dbo.DANH_GIA (
 MaDanhGia VARCHAR(10) PRIMARY KEY, 
 MaNguoiDung VARCHAR(10) NOT NULL REFERENCES dbo.NGUOI_DUNG(MaNguoiDung),
 MaDiaDiem VARCHAR(10) NOT NULL REFERENCES dbo.DIA_DIEM(MaDiaDiem),
 Diem TINYINT NOT NULL CHECK(Diem BETWEEN 1 AND 5),
 NoiDung NVARCHAR(500),
 NgayDanhGia DATE NOT NULL,
 CONSTRAINT UQ_DanhGia_Nguoi_DiaDiem UNIQUE(MaNguoiDung,MaDiaDiem)
);


CREATE TABLE dbo.TIEN_ICH (MaTienIch VARCHAR(10) PRIMARY KEY, TenTienIch NVARCHAR(100) NOT NULL UNIQUE);
CREATE TABLE dbo.DIA_DIEM_TIEN_ICH (
 MaDiaDiem VARCHAR(10) NOT NULL REFERENCES dbo.DIA_DIEM(MaDiaDiem),
 MaTienIch VARCHAR(10) NOT NULL REFERENCES dbo.TIEN_ICH(MaTienIch),
 CONSTRAINT PK_DiaDiemTienIch PRIMARY KEY(MaDiaDiem,MaTienIch)
);


CREATE TABLE dbo.GIO_MO_CUA (
 MaDiaDiem VARCHAR(10) NOT NULL REFERENCES dbo.DIA_DIEM(MaDiaDiem),
 Thu TINYINT NOT NULL CHECK(Thu BETWEEN 2 AND 8), -- 2=thu hai,...,8=chu nhat
 GioMo TIME(0) NOT NULL, GioDong TIME(0) NOT NULL,
 CONSTRAINT PK_GioMoCua PRIMARY KEY(MaDiaDiem,Thu), CONSTRAINT CK_Gio CHECK(GioMo<>GioDong)
);

GO
-- Du lieu minh hoa (gia va danh gia gia dinh, khong phai du lieu thuc te)
INSERT dbo.LOAI_DIA_DIEM VALUES
('L01',N'Quán ăn',N'Phục vụ các món ăn'),('L02',N'Nhà hàng',N'Phục vụ ăn uống tại chỗ'),('L03',N'Quán cà phê',N'Đồ uống'),('L04',N'Trà sữa',N'Đồ uống và ăn vặt'),('L05',N'Tiệm bánh',N'Bánh và thức uống');

INSERT dbo.KHU_VUC VALUES
('KV01',N'Khu vực trung tâm',N'Trà Vinh'),('KV02',N'Khu vực phía Bắc',N'Trà Vinh'),('KV03',N'Khu vực phía Nam',N'Trà Vinh'),('KV04',N'Khu vực phía Đông',N'Trà Vinh');

INSERT dbo.DIA_DIEM(MaDiaDiem,TenDiaDiem,DiaChi,MaLoai,MaKhuVuc,SoDienThoai,GiaThapNhat,GiaCaoNhat,MoTa) VALUES
('DD01',N'Quán Phở An',N'Đường A, Trà Vinh','L01','KV01','0900000001',30000,60000,N'Quán phở mẫu'),
('DD02',N'Cà phê Mộc',N'Đường B, Trà Vinh','L03','KV02','0900000002',20000,55000,N'Quán cà phê mẫu'),
('DD03',N'Nhà hàng Sen',N'Đường C, Trà Vinh','L02','KV01','0900000003',50000,250000,N'Nhà hàng mẫu'),
('DD04',N'Trà sữa Nắng',N'Đường D, Trà Vinh','L04','KV03','0900000004',22000,49000,N'Trà sữa mẫu'),
('DD05',N'Tiệm bánh Ngọt',N'Đường E, Trà Vinh','L05','KV04','0900000005',15000,80000,N'Tiệm bánh mẫu'),
('DD06',N'Quán Cơm Nhà',N'Đường F, Trà Vinh','L01','KV02','0900000006',25000,65000,N'Quán cơm mẫu'),
('DD07',N'Cà phê Sân Vườn',N'Đường G, Trà Vinh','L03','KV03','0900000007',25000,70000,N'Quán cà phê mẫu'),
('DD08',N'Nhà hàng Hương Quê',N'Đường H, Trà Vinh','L02','KV04','0900000008',60000,300000,N'Nhà hàng mẫu');

INSERT dbo.MON_AN VALUES
('M01',N'Phở bò',N'Món chính',NULL),('M02',N'Cơm sườn',N'Món chính',NULL),('M03',N'Trà đào',N'Thức uống',NULL),
('M04',N'Trà sữa trân châu',N'Thức uống',NULL),('M05',N'Bánh tiramisu',N'Bánh',NULL),('M06',N'Cà phê sữa',N'Thức uống',NULL),
('M07',N'Bún bò',N'Món chính',NULL),('M08',N'Bánh mì',N'Món chính',NULL);

INSERT dbo.DIA_DIEM_MON_AN(MaDiaDiem,MaMon,GiaBan) VALUES
('DD01','M01',40000),('DD01','M07',45000),('DD02','M03',30000),('DD02','M06',28000),
('DD03','M01',55000),('DD03','M02',60000),('DD04','M04',35000),('DD04','M03',29000),
('DD05','M05',48000),('DD05','M08',25000),('DD06','M02',35000),('DD06','M07',40000),
('DD07','M06',32000),('DD07','M03',35000),('DD08','M01',65000),('DD08','M02',75000);

INSERT dbo.NGUOI_DUNG(MaNguoiDung,HoTen,Email,NgayDangKy) VALUES
('ND01',N'Nguyễn Văn An','an@example.com','2026-09-01'),('ND02',N'Trần Thị Bình','binh@example.com','2026-09-02'),
('ND03',N'Lê Minh Châu','chau@example.com','2026-09-03'),('ND04',N'Phạm Ngọc Dung','dung@example.com','2026-09-04'),
('ND05',N'Võ Quốc Huy','huy@example.com','2026-09-05');

INSERT dbo.DANH_GIA VALUES
('DG01','ND01','DD01',5,N'Ngon','2026-10-01'),('DG02','ND02','DD01',4,N'Phục vụ tốt','2026-10-02'),
('DG03','ND03','DD02',5,N'Không gian đẹp','2026-10-03'),('DG04','ND04','DD02',4,N'Đồ uống ổn','2026-10-04'),
('DG05','ND01','DD03',4,N'Món ăn ngon','2026-10-05'),('DG06','ND02','DD03',3,N'Giá hơi cao','2026-10-06'),
('DG07','ND03','DD04',5,N'Trà sữa ngon','2026-10-07'),('DG08','ND05','DD05',4,N'Bánh ngon','2026-10-08'),
('DG09','ND04','DD06',3,N'Bình thường','2026-10-09'),('DG10','ND01','DD07',5,N'Yên tĩnh','2026-10-10'),
('DG11','ND02','DD07',4,N'Thoáng mát','2026-10-11'),('DG12','ND05','DD08',5,N'Phục vụ tốt','2026-10-12');

INSERT dbo.TIEN_ICH VALUES ('TI01',N'Wifi'),('TI02',N'Máy lạnh'),('TI03',N'Chỗ đậu xe'),('TI04',N'Thanh toán QR'),('TI05',N'Phòng riêng');

INSERT dbo.DIA_DIEM_TIEN_ICH VALUES
('DD01','TI01'),('DD01','TI03'),('DD02','TI01'),('DD02','TI02'),('DD03','TI03'),('DD03','TI05'),
('DD04','TI01'),('DD04','TI04'),('DD05','TI02'),('DD06','TI03'),('DD07','TI01'),('DD07','TI03'),('DD08','TI04'),('DD08','TI05');

INSERT dbo.GIO_MO_CUA VALUES
('DD01',2,'06:00','21:00'),('DD01',3,'06:00','21:00'),('DD02',2,'07:00','22:00'),
('DD03',2,'10:00','22:00'),('DD04',2,'09:00','22:00'),('DD05',2,'07:00','20:00'),
('DD06',2,'06:30','20:30'),('DD07',2,'07:00','23:00'),('DD08',2,'10:00','22:30');
GO

-- 20 CAU TRUY VAN MINH HOA
-- 01. Danh sach tat ca dia diem
SELECT * FROM dbo.DIA_DIEM;
-- 02. Dia diem thuoc loai quan ca phe
SELECT D.MaDiaDiem,D.TenDiaDiem
FROM dbo.DIA_DIEM D JOIN dbo.LOAI_DIA_DIEM L
ON D.MaLoai=L.MaLoai 
WHERE L.TenLoai=N'Quán cà phê';
--truy van mon an
SELECT D.MaDiaDiem,M. TenMon, DM.GiaBan 
FROM DIA_DIEM D JOIN DIA_DIEM_MON_AN DM
ON D.MaDiaDiem = DM.MaDiaDiem JOIN MON_AN M
ON DM.MaMon = M.MaMon
Where M.TenMon = N'Phở bò';
--truy van danh gia trung binh
SELECT
    D.TenDiaDiem,
    AVG(DG.Diem) AS DiemTrungBinh
FROM DIA_DIEM D
JOIN DANH_GIA DG
    ON D.MaDiaDiem = DG.MaDiaDiem
GROUP BY D.TenDiaDiem;
--danh gia trung binh >= 4
SELECT
    D.TenDiaDiem,
    AVG(DG.Diem) AS DiemTrungBinh
FROM DIA_DIEM D
JOIN DANH_GIA DG
    ON D.MaDiaDiem = DG.MaDiaDiem
GROUP BY D.TenDiaDiem
HAVING AVG(DG.Diem) >= 4;
--dem so luong theo loai
SELECT
    L.TenLoai,
    COUNT(D.MaDiaDiem) AS SoLuong
FROM LOAI_DIA_DIEM L
LEFT JOIN DIA_DIEM D
    ON L.MaLoai = D.MaLoai
GROUP BY L.TenLoai;

--dia diem co danh gia nhieu nhat
SELECT TOP 1
    D.TenDiaDiem,
    COUNT(DG.MaDanhGia) AS SoLuongDanhGia
FROM DIA_DIEM D
JOIN DANH_GIA DG
    ON D.MaDiaDiem = DG.MaDiaDiem
GROUP BY D.TenDiaDiem
ORDER BY COUNT(DG.MaDanhGia) DESC;

--quan co danh gia tot <=3.5 - 5 sao
SELECT
    D.TenDiaDiem,
    ROUND(AVG(CAST(DG.Diem AS FLOAT)), 1)
        AS SoSao
FROM DIA_DIEM D
JOIN DANH_GIA DG
    ON D.MaDiaDiem = DG.MaDiaDiem
GROUP BY D.MaDiaDiem, D.TenDiaDiem
HAVING AVG(CAST(DG.Diem AS FLOAT)) >= 3.5
ORDER BY SoSao DESC;

