-- CSDL QUẢN LÝ ĐỊA ĐIỂM ĂN UỐNG - BẢN ĐỐI CHIẾU BÁO CÁO
-- Chỉ chạy một lần trên cơ sở dữ liệu mới, chưa tồn tại.
-- Nếu QUANLYDIADIEMANUONG đã tồn tại, hãy sao lưu và dùng môi trường mới.
-- Không tự động xóa cơ sở dữ liệu cũ.
-- PHẦN 1: KHAI BÁO DỮ LIỆU
USE master;
GO

CREATE DATABASE QUANLYDIADIEMANUONG;
GO

USE QUANLYDIADIEMANUONG;
GO
SET NOCOUNT ON;
GO

-- 1. Bảng KhuVuc
CREATE TABLE KhuVuc (
    MaKV VARCHAR(10) PRIMARY KEY,
    TenKV NVARCHAR(100) NOT NULL UNIQUE,
    VungMien NVARCHAR(50) NOT NULL
);

-- 2. Bảng LoaiHinh
CREATE TABLE LoaiHinh (
    MaLH VARCHAR(10) PRIMARY KEY,
    TenLH NVARCHAR(100) NOT NULL UNIQUE,
    MoTa NVARCHAR(255) NULL
);

-- 3. Bảng NguoiDung
CREATE TABLE NguoiDung (
    MaND VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    SoDienThoai VARCHAR(15) NULL,
    NgayThamGia DATE NULL DEFAULT GETDATE()
);

-- 4. Bảng DiaDiem
CREATE TABLE DiaDiem (
    MaDD VARCHAR(10) PRIMARY KEY,
    TenDD NVARCHAR(150) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL,
    DienThoai VARCHAR(15) NULL,
    GiaThapNhat DECIMAL(12, 0) NOT NULL CHECK (GiaThapNhat >= 0),
    GiaCaoNhat DECIMAL(12, 0) NOT NULL,
    TrangThai NVARCHAR(50) NULL DEFAULT N'Đang hoạt động',
    MaKV VARCHAR(10) NOT NULL,
    MaLH VARCHAR(10) NOT NULL,
    CONSTRAINT CK_DiaDiem_Gia CHECK (GiaCaoNhat >= GiaThapNhat),
    CONSTRAINT FK_DiaDiem_KhuVuc FOREIGN KEY (MaKV) REFERENCES KhuVuc(MaKV),
    CONSTRAINT FK_DiaDiem_LoaiHinh FOREIGN KEY (MaLH) REFERENCES LoaiHinh(MaLH)
);

-- 5. Bảng DanhMucMon
CREATE TABLE DanhMucMon (
    MaDM VARCHAR(10) PRIMARY KEY,
    TenDM NVARCHAR(100) NOT NULL UNIQUE
);

-- 6. Bảng MonAn
CREATE TABLE MonAn (
    MaMon VARCHAR(10) PRIMARY KEY,
    TenMon NVARCHAR(150) NOT NULL,
    DonGia DECIMAL(12, 0) NOT NULL CHECK (DonGia > 0),
    DonViTinh NVARCHAR(30) NULL DEFAULT N'Phần',
    TrangThaiMon NVARCHAR(50) NULL DEFAULT N'Còn món',
    MaDD VARCHAR(10) NOT NULL,
    MaDM VARCHAR(10) NOT NULL,
    CONSTRAINT UQ_MonAn_DiaDiem_TenMon UNIQUE (MaDD, TenMon),
    CONSTRAINT FK_MonAn_DiaDiem FOREIGN KEY (MaDD) REFERENCES DiaDiem(MaDD),
    CONSTRAINT FK_MonAn_DanhMucMon FOREIGN KEY (MaDM) REFERENCES DanhMucMon(MaDM)
);

-- 7. Bảng DanhGia
CREATE TABLE DanhGia (
    MaDG INT IDENTITY(1,1) PRIMARY KEY,
    DiemSo TINYINT NOT NULL CHECK (DiemSo BETWEEN 1 AND 5),
    NoiDung NVARCHAR(500) NULL,
    NgayDanhGia DATETIME NULL DEFAULT GETDATE(),
    MaND VARCHAR(10) NOT NULL,
    MaDD VARCHAR(10) NOT NULL,
    CONSTRAINT FK_DanhGia_NguoiDung FOREIGN KEY (MaND) REFERENCES NguoiDung(MaND),
    CONSTRAINT FK_DanhGia_DiaDiem FOREIGN KEY (MaDD) REFERENCES DiaDiem(MaDD)
);

-- 8. Bảng TienIch
CREATE TABLE TienIch (
    MaTI VARCHAR(10) PRIMARY KEY,
    TenTI NVARCHAR(100) NOT NULL UNIQUE
);

-- 9. Bảng DiaDiem_TienIch
CREATE TABLE DiaDiem_TienIch (
    MaDD VARCHAR(10) NOT NULL,
    MaTI VARCHAR(10) NOT NULL,
    CONSTRAINT PK_DiaDiem_TienIch PRIMARY KEY (MaDD, MaTI),
    CONSTRAINT FK_DDTI_DiaDiem FOREIGN KEY (MaDD) REFERENCES DiaDiem(MaDD),
    CONSTRAINT FK_DDTI_TienIch FOREIGN KEY (MaTI) REFERENCES TienIch(MaTI)
);

-- 10. Bảng GioMoCua
CREATE TABLE GioMoCua (
    MaDD VARCHAR(10) NOT NULL,
    NgayTrongTuan TINYINT NOT NULL CHECK (NgayTrongTuan BETWEEN 2 AND 8),
    GioMoCua TIME NOT NULL,
    GioDongCua TIME NOT NULL,
    CONSTRAINT PK_GioMoCua PRIMARY KEY (MaDD, NgayTrongTuan),
    CONSTRAINT FK_GioMoCua_DiaDiem FOREIGN KEY (MaDD) REFERENCES DiaDiem(MaDD),
    CONSTRAINT CK_GioMoCua_Gio CHECK (GioDongCua > GioMoCua)
);
GO

INSERT INTO KhuVuc (MaKV, TenKV, VungMien) VALUES
('KV01', N'Trà Vinh', N'Miền Nam'),
('KV02', N'Cần Thơ', N'Miền Nam'),
('KV03', N'TP. Hồ Chí Minh', N'Miền Nam'),
('KV04', N'Vĩnh Long', N'Miền Nam'),
('KV05', N'Đà Lạt', N'Miền Trung'),
('KV06', N'Hà Nội', N'Miền Bắc');

INSERT INTO LoaiHinh (MaLH, TenLH, MoTa) VALUES
('LH01', N'Quán ăn đặc sản', N'Các quán phục vụ món ăn truyền thống, đặc sản địa phương'),
('LH02', N'Nhà hàng', N'Không gian sang trọng, phục vụ tiệc và gia đình'),
('LH03', N'Cà phê - Trà sữa', N'Không gian thư giãn, học tập, phục vụ thức uống'),
('LH04', N'Lẩu & Nướng', N'Chuyên các món lẩu và nướng tại bàn'),
('LH05', N'Ăn vặt - Đường phố', N'Các món ăn nhẹ, giá bình dân dành cho học sinh, sinh viên');

INSERT INTO NguoiDung (MaND, HoTen, Email, SoDienThoai, NgayThamGia) VALUES
('ND01', N'Trần Thị Ngọc Yến', 'ngocyentran19102006@gmail.com', '0702895612', '2026-01-15'),
('ND02', N'Nguyễn Minh Khang', 'minhkhang.tv@gmail.com', '0912345678', '2026-02-10'),
('ND03', N'Lê Hoàng Nam', 'hoangnam.ct@gmail.com', '0987654321', '2026-03-05'),
('ND04', N'Phạm Thảo Vy', 'thaovy.hcm@gmail.com', '0909112233', '2026-04-12'),
('ND05', N'Đặng Quốc Bảo', 'quocbao.vl@gmail.com', '0933445566', '2026-05-20'),
('ND06', N'Võ Thị Kim Ngân', 'kimngan.tv@gmail.com', '0944556677', '2026-06-18'),
('ND07', N'Huỳnh Tấn Phát', 'tanphat.dl@gmail.com', '0977889900', '2026-07-09'),
('ND08', N'Bùi Thanh Trúc', 'thanhtruc.hn@gmail.com', '0966123456', '2026-08-22');

INSERT INTO DiaDiem (MaDD, TenDD, DiaChi, DienThoai, GiaThapNhat, GiaCaoNhat, TrangThai, MaKV, MaLH) VALUES
('DD01', N'Bún Nước Lèo Cây Sung', N'12 Nguyễn Đáng, Phường 7, TP. Trà Vinh', '02943851234', 30000, 55000, N'Đang hoạt động', 'KV01', 'LH01'),
('DD02', N'Lẩu Bò Ba Toa Trà Vinh', N'88 Phạm Ngũ Lão, Phường 1, TP. Trà Vinh', '02943862222', 150000, 350000, N'Đang hoạt động', 'KV01', 'LH04'),
('DD03', N'The Coffee House Trà Vinh', N'45 Điện Biên Phủ, Phường 6, TP. Trà Vinh', '02943889999', 25000, 65000, N'Đang hoạt động', 'KV01', 'LH03'),
('DD04', N'Nhà Hàng Lúa Nếp Cần Thơ', N'Khu Bãi Cát, Cồn Khương, Ninh Kiều, Cần Thơ', '02923891111', 120000, 500000, N'Đang hoạt động', 'KV02', 'LH02'),
('DD05', N'Bánh Xèo Mười Xiềm', N'13/3 Đường 917, Trà Nóc, Bình Thủy, Cần Thơ', '02923842222', 40000, 90000, N'Đang hoạt động', 'KV02', 'LH01'),
('DD06', N'Trà Sữa Phúc Long Ninh Kiều', N'102 Trần Hưng Đạo, Ninh Kiều, Cần Thơ', '02923778899', 35000, 70000, N'Đang hoạt động', 'KV02', 'LH03'),
('DD07', N'Cơm Tấm Ba Ghiền', N'84 Đặng Văn Ngữ, Quận Phú Nhuận, TP. HCM', '02838460123', 55000, 110000, N'Đang hoạt động', 'KV03', 'LH01'),
('DD08', N'Kichi-Kichi Lẩu Băng Chuyền', N'190 Quang Trung, Gò Vấp, TP. HCM', '02873001999', 229000, 329000, N'Đang hoạt động', 'KV03', 'LH04'),
('DD09', N'Ăn Vặt Cô Ba Sinh Viên', N'210 Nguyễn Thiện Thành, Phường 5, TP. Trà Vinh', '0703112233', 10000, 35000, N'Đang hoạt động', 'KV01', 'LH05'),
('DD10', N'Nhà Hàng Hương Sen Vĩnh Long', N'56 Trưng Nữ Vương, Phường 1, TP. Vĩnh Long', '02703824567', 100000, 450000, N'Đang hoạt động', 'KV04', 'LH02'),
('DD11', N'Tiệm Cà Phê Túi Mơ To', N'Hẻm 31 Sào Nam, Phường 11, TP. Đà Lạt', '0938622234', 45000, 85000, N'Đang hoạt động', 'KV05', 'LH03'),
('DD12', N'Quán Nướng Ngói Tây Nguyên', N'15 Lê Lợi, Phường 2, TP. Trà Vinh', '0919887766', 60000, 200000, N'Tạm ngưng', 'KV01', 'LH04');

INSERT INTO DanhMucMon (MaDM, TenDM) VALUES
('DM01', N'Món chính'),
('DM02', N'Món khai vị'),
('DM03', N'Lẩu & Nướng'),
('DM04', N'Đồ uống'),
('DM05', N'Tráng miệng & Ăn vặt');

INSERT INTO MonAn (MaMon, TenMon, DonGia, DonViTinh, TrangThaiMon, MaDD, MaDM) VALUES
('M01', N'Bún nước lèo đặc biệt', 45000, N'Tô', N'Còn món', 'DD01', 'DM01'),
('M02', N'Bún nước lèo chả giò', 35000, N'Tô', N'Còn món', 'DD01', 'DM01'),
('M03', N'Trà đá đường thốt nốt', 10000, N'Ly', N'Còn món', 'DD01', 'DM04'),
('M04', N'Lẩu bò thập cẩm lớn', 280000, N'Nồi', N'Còn món', 'DD02', 'DM03'),
('M05', N'Bò nướng sa tế', 120000, N'Đĩa', N'Còn món', 'DD02', 'DM03'),
('M06', N'Trà đào cam sả', 45000, N'Ly', N'Còn món', 'DD03', 'DM04'),
('M07', N'Cà phê sữa đá', 29000, N'Ly', N'Còn món', 'DD03', 'DM04'),
('M08', N'Bánh Tiramisu', 39000, N'Phần', N'Còn món', 'DD03', 'DM05'),
('M09', N'Cá lóc nướng trui', 180000, N'Con', N'Còn món', 'DD04', 'DM01'),
('M10', N'Gỏi củ hủ dừa tôm thịt', 95000, N'Đĩa', N'Còn món', 'DD04', 'DM02'),
('M11', N'Lẩu mắm miền Tây', 250000, N'Nồi', N'Còn món', 'DD04', 'DM03'),
('M12', N'Bánh xèo củ hủ dừa', 55000, N'Cái', N'Còn món', 'DD05', 'DM01'),
('M13', N'Nước sâm hạt chia', 15000, N'Ly', N'Còn món', 'DD05', 'DM04'),
('M14', N'Trà sữa Oolong nướng', 50000, N'Ly', N'Còn món', 'DD06', 'DM04'),
('M15', N'Trà vải lài', 55000, N'Ly', N'Còn món', 'DD06', 'DM04'),
('M16', N'Cơm tấm sườn bì chả đặc biệt', 85000, N'Đĩa', N'Còn món', 'DD07', 'DM01'),
('M17', N'Canh chua cá lóc', 40000, N'Tô', N'Còn món', 'DD07', 'DM02'),
('M18', N'Buffet lẩu băng chuyền tối', 299000, N'Suất', N'Còn món', 'DD08', 'DM03'),
('M19', N'Bánh tráng trộn bò khô', 20000, N'Phần', N'Còn món', 'DD09', 'DM05'),
('M20', N'Cá viên chiên thập cẩm', 25000, N'Phần', N'Còn món', 'DD09', 'DM05'),
('M21', N'Trà tắc khổng lồ', 12000, N'Ly', N'Còn món', 'DD09', 'DM04'),
('M22', N'Lẩu cua đồng hải sản', 260000, N'Nồi', N'Còn món', 'DD10', 'DM03'),
('M23', N'Cà phê kem muối Đà Lạt', 55000, N'Ly', N'Còn món', 'DD11', 'DM04');

INSERT INTO DanhGia (DiemSo, NoiDung, NgayDanhGia, MaND, MaDD) VALUES
(5, N'Nước lèo đậm đà chuẩn vị Trà Vinh, thịt quay giòn rụm rất ngon.', '2026-10-05 08:30:00', 'ND01', 'DD01'),
(5, N'Quán sạch sẽ, phục vụ nhanh, giá cả hợp lý.', '2026-10-12 09:15:00', 'ND02', 'DD01'),
(4, N'Lẩu bò nhiều thịt, nước dùng ngọt thanh nhưng buổi tối hơi đông.', '2026-10-18 19:45:00', 'ND01', 'DD02'),
(5, N'Không gian mát mẻ, phù hợp ngồi học bài và làm việc nhóm.', '2026-10-20 15:00:00', 'ND01', 'DD03'),
(4, N'Trà đào ngon, nhân viên thân thiện.', '2026-10-22 16:20:00', 'ND06', 'DD03'),
(5, N'View sông Hậu cực đẹp, đồ ăn miền Tây chuẩn vị.', '2026-11-01 12:30:00', 'ND03', 'DD04'),
(4, N'Món ăn lên hơi chậm vào cuối tuần nhưng chất lượng rất tốt.', '2026-11-03 18:50:00', 'ND04', 'DD04'),
(5, N'Bánh xèo giòn rụm, rau sống tươi xanh rất nhiều.', '2026-11-05 11:20:00', 'ND03', 'DD05'),
(4, N'Trà sữa đậm vị trà, không bị quá ngọt.', '2026-11-08 14:10:00', 'ND02', 'DD06'),
(5, N'Miếng sườn nướng siêu to, ướp đậm đà đáng đồng tiền.', '2026-11-10 12:00:00', 'ND04', 'DD07'),
(4, N'Quán đông nhưng phục vụ chuyên nghiệp.', '2026-11-12 13:15:00', 'ND05', 'DD07'),
(5, N'Hải sản tươi, nước lẩu Tomyum chua cay vừa miệng.', '2026-11-15 19:00:00', 'ND04', 'DD08'),
(5, N'Đồ ăn vặt rẻ, ngon, ngay gần trường đại học nên rất tiện.', '2026-11-18 17:30:00', 'ND01', 'DD09'),
(5, N'Bánh tráng trộn siêu ngon, chủ quán vui tính.', '2026-11-20 16:45:00', 'ND06', 'DD09'),
(4, N'Lẩu cua đồng ngon, không gian rộng rãi thoáng mát.', '2026-11-22 18:00:00', 'ND05', 'DD10'),
(5, N'View ngắm thung lũng săn mây tuyệt vời, nước uống ngon.', '2026-11-25 08:45:00', 'ND07', 'DD11'),
(5, N'Góc nào chụp hình cũng đẹp, rất đáng trải nghiệm khi đến Đà Lạt.', '2026-11-28 09:30:00', 'ND01', 'DD11');

INSERT INTO TienIch (MaTI, TenTI) VALUES
('TI01', N'Wifi miễn phí'),
('TI02', N'Chỗ đậu xe máy'),
('TI03', N'Chỗ đậu ô tô'),
('TI04', N'Máy lạnh'),
('TI05', N'Giao hàng tận nơi');

INSERT INTO DiaDiem_TienIch (MaDD, MaTI) VALUES
('DD01', 'TI02'),
('DD01', 'TI05'),
('DD02', 'TI02'),
('DD03', 'TI01'),
('DD03', 'TI02'),
('DD03', 'TI04'),
('DD04', 'TI01'),
('DD04', 'TI03'),
('DD04', 'TI04'),
('DD06', 'TI01'),
('DD06', 'TI04'),
('DD06', 'TI05'),
('DD07', 'TI02'),
('DD07', 'TI05'),
('DD08', 'TI01'),
('DD08', 'TI03'),
('DD08', 'TI04'),
('DD09', 'TI02'),
('DD09', 'TI05'),
('DD11', 'TI01'),
('DD11', 'TI02');

INSERT INTO GioMoCua (MaDD, NgayTrongTuan, GioMoCua, GioDongCua) VALUES
('DD01', 2, '06:00:00', '21:00:00'),
('DD01', 8, '06:00:00', '21:30:00'),
('DD02', 2, '10:00:00', '23:00:00'),
('DD03', 2, '07:00:00', '22:30:00'),
('DD04', 2, '09:00:00', '22:30:00'),
('DD05', 2, '08:00:00', '21:00:00'),
('DD06', 2, '07:30:00', '22:30:00'),
('DD07', 2, '07:00:00', '21:30:00'),
('DD08', 2, '10:00:00', '22:00:00'),
('DD09', 2, '14:00:00', '22:00:00'),
('DD10', 2, '09:30:00', '22:00:00'),
('DD11', 2, '07:30:00', '21:30:00'),
('DD12', 2, '16:00:00', '23:30:00');
GO

-- PHẦN 2: TẠO FUNCTION, VIEW VÀ STORED PROCEDURE
CREATE FUNCTION dbo.fn_XepLoaiDiaDiem (@DiemTB DECIMAL(4,2))
RETURNS NVARCHAR(30)
AS
BEGIN
    RETURN CASE
        WHEN @DiemTB IS NULL OR @DiemTB = 0 THEN N'Chưa được đánh giá'
        WHEN @DiemTB >= 4.5 THEN N'Rất tốt'
        WHEN @DiemTB >= 4 THEN N'Tốt'
        WHEN @DiemTB >= 3 THEN N'Khá'
        WHEN @DiemTB >= 2 THEN N'Trung bình'
        ELSE N'Chưa tốt'
    END;
END;
GO

CREATE VIEW vw_ThongTinTongHopDiaDiem AS
SELECT dd.MaDD, dd.TenDD, kv.TenKV, lh.TenLH, dd.DiaChi,
       dd.GiaThapNhat, dd.GiaCaoNhat, dd.TrangThai,
       COUNT(DISTINCT m.MaMon) AS SoLuongMon,
       COUNT(DISTINCT ddt.MaTI) AS SoLuongTienIch,
       ISNULL(CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2)), 0) AS DiemDanhGiaTB
FROM DiaDiem dd
INNER JOIN KhuVuc kv ON dd.MaKV = kv.MaKV
INNER JOIN LoaiHinh lh ON dd.MaLH = lh.MaLH
LEFT JOIN MonAn m ON dd.MaDD = m.MaDD
LEFT JOIN DiaDiem_TienIch ddt ON dd.MaDD = ddt.MaDD
LEFT JOIN DanhGia dg ON dd.MaDD = dg.MaDD
GROUP BY dd.MaDD, dd.TenDD, kv.TenKV, lh.TenLH, dd.DiaChi, dd.GiaThapNhat, dd.GiaCaoNhat, dd.TrangThai;
GO

CREATE VIEW vw_TopDiaDiemUyTin AS
SELECT dd.MaDD, dd.TenDD, kv.TenKV,
       COUNT(dg.MaDG) AS TongLuotDanhGia,
       CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS DiemTrungBinh
FROM DiaDiem dd
INNER JOIN KhuVuc kv ON dd.MaKV = kv.MaKV
INNER JOIN DanhGia dg ON dd.MaDD = dg.MaDD
GROUP BY dd.MaDD, dd.TenDD, kv.TenKV
HAVING AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) >= 4.5 AND COUNT(dg.MaDG) >= 2;
GO

CREATE PROCEDURE sp_TimKiemDiaDiemTheoKhuVucVaGia
    @TenKhuVuc NVARCHAR(100),
    @GiaToiDa DECIMAL(12, 0)
AS
BEGIN
    SELECT dd.MaDD, dd.TenDD, dd.DiaChi, lh.TenLH, dd.GiaThapNhat, dd.GiaCaoNhat
    FROM DiaDiem dd
    INNER JOIN KhuVuc kv ON dd.MaKV = kv.MaKV
    INNER JOIN LoaiHinh lh ON dd.MaLH = lh.MaLH
    WHERE kv.TenKV LIKE N'%' + @TenKhuVuc + N'%'
      AND dd.GiaThapNhat <= @GiaToiDa
      AND dd.TrangThai = N'Đang hoạt động'
    ORDER BY dd.GiaThapNhat ASC;
END;
GO

CREATE PROCEDURE sp_XemThucDonTheoDiaDiem
    @MaDD VARCHAR(10)
AS
BEGIN
    SELECT dd.TenDD, dm.TenDM AS DanhMuc, m.MaMon, m.TenMon, m.DonGia, m.DonViTinh, m.TrangThaiMon
    FROM MonAn m
    INNER JOIN DiaDiem dd ON m.MaDD = dd.MaDD
    INNER JOIN DanhMucMon dm ON m.MaDM = dm.MaDM
    WHERE m.MaDD = @MaDD
    ORDER BY dm.TenDM, m.DonGia ASC;
END;
GO

CREATE PROCEDURE sp_ThemDanhGiaMoi
    @MaND VARCHAR(10),
    @MaDD VARCHAR(10),
    @DiemSo TINYINT,
    @NoiDung NVARCHAR(500)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaND)
    BEGIN
        PRINT N'Lỗi: Mã người dùng không tồn tại!';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM DiaDiem WHERE MaDD = @MaDD)
    BEGIN
        PRINT N'Lỗi: Mã địa điểm không tồn tại!';
        RETURN;
    END

    IF @DiemSo IS NULL OR @DiemSo < 1 OR @DiemSo > 5
    BEGIN
        PRINT N'Lỗi: Điểm đánh giá phải nằm trong khoảng từ 1 đến 5 sao!';
        RETURN;
    END

    INSERT INTO DanhGia (DiemSo, NoiDung, NgayDanhGia, MaND, MaDD)
    VALUES (@DiemSo, @NoiDung, GETDATE(), @MaND, @MaDD);

    PRINT N'Thêm đánh giá thành công!';
END;
GO

-- PHẦN 3: KẾT QUẢ MINH HỌA THEO THỨ TỰ HÌNH TRONG BÁO CÁO
-- Hình 4.1 và 4.2: xem Object Explorer và Database Diagram trong SSMS.
-- Hình 4.3: 12 dòng
SELECT * FROM DiaDiem ORDER BY MaDD;
-- Hình 4.4: 23 dòng
SELECT * FROM MonAn ORDER BY MaMon;
-- Hình 4.5: 17 dòng trước khi thêm đánh giá mới
SELECT * FROM DanhGia ORDER BY MaDG;

-- Hình 4.6: 8 dòng (truy vấn 02/20)
SELECT dd.MaDD, dd.TenDD, dd.DiaChi, kv.TenKV
FROM DiaDiem dd
INNER JOIN KhuVuc kv ON dd.MaKV = kv.MaKV
WHERE kv.TenKV IN (N'Trà Vinh', N'Cần Thơ')
ORDER BY dd.TenDD ASC;

-- Hình 4.7: 6 dòng (truy vấn 06/20)
SELECT kv.MaKV, kv.TenKV,
COUNT(dd.MaDD) AS SoLuongDiaDiem
FROM KhuVuc kv
LEFT JOIN DiaDiem dd ON kv.MaKV = dd.MaKV
GROUP BY kv.MaKV, kv.TenKV
ORDER BY SoLuongDiaDiem DESC, kv.MaKV ASC;

-- Hình 4.8: 12 dòng (truy vấn 14/20)
WITH DiemDiaDiem AS (
    SELECT dd.MaDD, dd.TenDD, kv.TenKV,
           ISNULL(CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2)), 0) AS DiemTB
    FROM DiaDiem dd
    INNER JOIN KhuVuc kv ON dd.MaKV = kv.MaKV
    LEFT JOIN DanhGia dg ON dd.MaDD = dg.MaDD
    GROUP BY dd.MaDD, dd.TenDD, kv.TenKV
)
SELECT TenKV, TenDD, DiemTB,
       DENSE_RANK() OVER (PARTITION BY TenKV ORDER BY DiemTB DESC) AS XepHangKhuVuc
FROM DiemDiaDiem
ORDER BY TenKV ASC, XepHangKhuVuc ASC, MaDD ASC;

-- Hình 4.9: kết quả tìm kiếm qua thủ tục lưu trữ (3 dòng)
EXEC sp_TimKiemDiaDiemTheoKhuVucVaGia @TenKhuVuc = N'Trà Vinh', @GiaToiDa = 50000;
GO

-- PHẦN 4: CÁC TRUY VẤN MINH HỌA CÒN LẠI (tổng cộng 20 truy vấn, gồm 3 truy vấn trên)
-- Truy vấn 01/20: Danh sách địa điểm đang hoạt động
SELECT dd.MaDD, dd.TenDD, dd.DiaChi, dd.GiaThapNhat, dd.GiaCaoNhat
FROM DiaDiem dd
WHERE dd.TrangThai = N'Đang hoạt động';

-- Truy vấn 03/20: Tìm quán cà phê - trà sữa theo giá
SELECT dd.MaDD, dd.TenDD, dd.DiaChi, dd.GiaThapNhat, lh.TenLH
FROM DiaDiem dd
INNER JOIN LoaiHinh lh ON dd.MaLH = lh.MaLH
WHERE lh.TenLH = N'Cà phê - Trà sữa' AND dd.GiaThapNhat <= 25000;

-- Truy vấn 04/20: Tìm địa điểm đóng cửa sau 22 giờ
SELECT DISTINCT dd.MaDD, dd.TenDD, dd.DiaChi, gm.GioMoCua, gm.GioDongCua
FROM DiaDiem dd
INNER JOIN GioMoCua gm ON dd.MaDD = gm.MaDD
WHERE gm.GioDongCua > '22:00:00' AND dd.TrangThai = N'Đang hoạt động';

-- Truy vấn 05/20: Tìm món bún và lẩu
SELECT m.MaMon, m.TenMon, m.DonGia, m.DonViTinh, dd.TenDD
FROM MonAn m
INNER JOIN DiaDiem dd ON m.MaDD = dd.MaDD
WHERE m.TenMon LIKE N'%Lẩu%' OR m.TenMon LIKE N'%Bún%';

-- Truy vấn 07/20: Đếm món tại các địa điểm có ít nhất 2 món
SELECT dd.MaDD, dd.TenDD, COUNT(m.MaMon) AS TongSoMon
FROM DiaDiem dd
INNER JOIN MonAn m ON dd.MaDD = m.MaDD
GROUP BY dd.MaDD, dd.TenDD
HAVING COUNT(m.MaMon) >= 2
ORDER BY TongSoMon DESC;

-- Truy vấn 08/20: Thống kê đánh giá theo địa điểm
SELECT dd.MaDD, dd.TenDD,
       COUNT(dg.MaDG) AS SoLuotDanhGia,
       ISNULL(CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2)), 0) AS DiemTrungBinh
FROM DiaDiem dd
LEFT JOIN DanhGia dg ON dd.MaDD = dg.MaDD
GROUP BY dd.MaDD, dd.TenDD
ORDER BY DiemTrungBinh DESC, SoLuotDanhGia DESC;

-- Truy vấn 09/20: Thống kê giá món theo danh mục
SELECT dm.MaDM, dm.TenDM,
       COUNT(m.MaMon) AS SoMon,
       MIN(m.DonGia) AS GiaThapNhat,
       MAX(m.DonGia) AS GiaCaoNhat,
       CAST(AVG(m.DonGia) AS DECIMAL(12,0)) AS GiaTrungBinh
FROM DanhMucMon dm
INNER JOIN MonAn m ON dm.MaDM = m.MaDM
GROUP BY dm.MaDM, dm.TenDM;

-- Truy vấn 10/20: Đếm lượt bình luận theo người dùng
SELECT nd.MaND, nd.HoTen, nd.Email, COUNT(dg.MaDG) AS SoLuotBinhLuan
FROM NguoiDung nd
LEFT JOIN DanhGia dg ON nd.MaND = dg.MaND
GROUP BY nd.MaND, nd.HoTen, nd.Email
ORDER BY SoLuotBinhLuan DESC;

-- Truy vấn 11/20: Tìm địa điểm có điểm cao hơn trung bình chung
SELECT dd.MaDD, dd.TenDD,
       CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS DiemTB
FROM DiaDiem dd
INNER JOIN DanhGia dg ON dd.MaDD = dg.MaDD
GROUP BY dd.MaDD, dd.TenDD
HAVING AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) > (
    SELECT AVG(CAST(DiemSo AS DECIMAL(4,2))) FROM DanhGia
);

-- Truy vấn 12/20: Tìm địa điểm chưa có đánh giá
SELECT MaDD, TenDD, DiaChi, TrangThai
FROM DiaDiem
WHERE MaDD NOT IN (SELECT DISTINCT MaDD FROM DanhGia);

-- Truy vấn 13/20: Tìm món có giá cao nhất theo địa điểm
WITH MonDatNhat_CTE AS (
    SELECT m.MaDD, dd.TenDD, m.TenMon, m.DonGia,
           RANK() OVER (PARTITION BY m.MaDD ORDER BY m.DonGia DESC) AS ThuHangGia
    FROM MonAn m
    INNER JOIN DiaDiem dd ON m.MaDD = dd.MaDD
)
SELECT MaDD, TenDD, TenMon AS MonGiaCaoNhat, DonGia
FROM MonDatNhat_CTE
WHERE ThuHangGia = 1;

-- Truy vấn 15/20: Tìm địa điểm có món chính và đồ uống
SELECT dd.MaDD, dd.TenDD, dd.DiaChi
FROM DiaDiem dd
WHERE dd.MaDD IN (
    SELECT m.MaDD FROM MonAn m JOIN DanhMucMon dm ON m.MaDM = dm.MaDM WHERE dm.TenDM = N'Món chính'
    INTERSECT
    SELECT m.MaDD FROM MonAn m JOIN DanhMucMon dm ON m.MaDM = dm.MaDM WHERE dm.TenDM = N'Đồ uống'
);

-- Truy vấn 16/20: Tổng hợp tiện ích
SELECT dd.MaDD, dd.TenDD, STRING_AGG(ti.TenTI, N', ') AS DanhSachTienIch
FROM DiaDiem dd
INNER JOIN DiaDiem_TienIch ddt ON dd.MaDD = ddt.MaDD
INNER JOIN TienIch ti ON ddt.MaTI = ti.MaTI
GROUP BY dd.MaDD, dd.TenDD;

-- Truy vấn 17/20: Tìm địa điểm theo tên
SELECT MaDD, TenDD, DiaChi, GiaThapNhat, GiaCaoNhat
FROM DiaDiem
WHERE TenDD LIKE N'%Trà Vinh%'
ORDER BY TenDD;

-- Truy vấn 18/20: Thống kê địa điểm theo loại hình
SELECT lh.MaLH, lh.TenLH, COUNT(dd.MaDD) AS SoLuongDiaDiem
FROM LoaiHinh lh
LEFT JOIN DiaDiem dd ON dd.MaLH = lh.MaLH
GROUP BY lh.MaLH, lh.TenLH
ORDER BY SoLuongDiaDiem DESC, lh.MaLH;

-- Truy vấn 19/20: Tìm địa điểm theo giá và điểm đánh giá
SELECT dd.MaDD, dd.TenDD, dd.GiaThapNhat,
       CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS DiemTB
FROM DiaDiem dd
INNER JOIN DanhGia dg ON dg.MaDD = dd.MaDD
WHERE dd.GiaThapNhat <= 50000 AND dd.TrangThai = N'Đang hoạt động'
GROUP BY dd.MaDD, dd.TenDD, dd.GiaThapNhat
HAVING AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) >= 4.5
ORDER BY DiemTB DESC, dd.GiaThapNhat ASC, dd.MaDD;

-- Truy vấn 20/20: Xếp loại địa điểm theo Function
SELECT dd.MaDD, dd.TenDD,
       COUNT(dg.MaDG) AS SoLuotDanhGia,
       ISNULL(CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2)), 0) AS DiemTB,
       dbo.fn_XepLoaiDiaDiem(CAST(AVG(CAST(dg.DiemSo AS DECIMAL(4,2))) AS DECIMAL(4,2))) AS XepLoai
FROM DiaDiem dd
LEFT JOIN DanhGia dg ON dd.MaDD = dg.MaDD
GROUP BY dd.MaDD, dd.TenDD
ORDER BY DiemTB DESC, SoLuotDanhGia DESC, dd.MaDD;

GO

-- PHẦN 5: KHAI THÁC VIEW, PROCEDURE VÀ KIỂM TRA
SELECT * FROM vw_ThongTinTongHopDiaDiem ORDER BY MaDD;
SELECT * FROM vw_TopDiaDiemUyTin ORDER BY DiemTrungBinh DESC, MaDD;
EXEC sp_XemThucDonTheoDiaDiem @MaDD = 'DD03';

-- Kiểm tra số dòng mẫu trước khi thêm đánh giá mới: tổng 115
SELECT N'KhuVuc' AS TenBang, COUNT(*) AS SoBanGhi FROM KhuVuc
UNION ALL SELECT N'LoaiHinh', COUNT(*) FROM LoaiHinh
UNION ALL SELECT N'NguoiDung', COUNT(*) FROM NguoiDung
UNION ALL SELECT N'DiaDiem', COUNT(*) FROM DiaDiem
UNION ALL SELECT N'DanhMucMon', COUNT(*) FROM DanhMucMon
UNION ALL SELECT N'MonAn', COUNT(*) FROM MonAn
UNION ALL SELECT N'DanhGia', COUNT(*) FROM DanhGia
UNION ALL SELECT N'TienIch', COUNT(*) FROM TienIch
UNION ALL SELECT N'DiaDiem_TienIch', COUNT(*) FROM DiaDiem_TienIch
UNION ALL SELECT N'GioMoCua', COUNT(*) FROM GioMoCua;

-- Kiểm tra đúng 6 đối tượng do đề tài xây dựng, không tính đối tượng Database Diagram.
SELECT name, type_desc
FROM sys.objects
WHERE name IN (
    'fn_XepLoaiDiaDiem', 'vw_ThongTinTongHopDiaDiem', 'vw_TopDiaDiemUyTin',
    'sp_TimKiemDiaDiemTheoKhuVucVaGia', 'sp_XemThucDonTheoDiaDiem', 'sp_ThemDanhGiaMoi'
)
ORDER BY type_desc, name;
GO

-- PHẦN 6: MINH HỌA THÊM MỚI ĐÁNH GIÁ SAU KHI XEM KẾT QUẢ HÌNH
-- Chạy thủ tục này một lần; tổng dữ liệu tăng từ 115 lên 116 bản ghi.
EXEC sp_ThemDanhGiaMoi @MaND = 'ND08', @MaDD = 'DD01', @DiemSo = 5,
    @NoiDung = N'Món đặc sản rất ngon, sẽ quay lại!';
GO
