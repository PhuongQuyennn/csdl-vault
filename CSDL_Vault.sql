/*
   CSDL VAULT – TOÀN BỘ PHẦN SQL CỦA VAULT TRONG MỘT FILE (SQL Server / T-SQL)
   Môn IT004 – Cơ sở dữ liệu

   PHẦN 1  Tạo CSDL (bảng, khóa, ràng buộc, trigger, dữ liệu mẫu)
           1A QLBH           Quản lý bán hàng       có dữ liệu mẫu
           1B QLGIAOVU       Quản lý giáo vụ        có dữ liệu mẫu
           1C QLYKHACHHANG   Lab01 – mua sách       chỉ có cấu trúc
           1D QLPT           Quản lý phòng trọ      chỉ có cấu trúc
           1E QLKB           Quản lý khám bệnh      chỉ có cấu trúc
   PHẦN 2  Truy vấn QLBH      (III.1 -> III.45)
   PHẦN 3  Truy vấn QLGIAOVU  (III.1 -> III.35)
   PHẦN 4  Truy vấn đề thi QLPT
   PHẦN 5  Ví dụ thêm trong bài giảng

   CÁCH DÙNG
   - Mở bằng SSMS, bấm F5 để chạy cả file. Sau đó bôi đen từng câu rồi F5 để xem riêng kết quả.
   - CSDL nào đã có trên máy thì phần tạo CSDL đó được BỎ QUA, không xóa hay ghi đè gì.
     Muốn tạo lại từ đầu: tự xóa CSDL đó trước (USE master; DROP DATABASE ...;).
   - Câu chưa có lời giải trong vault chỉ có đề và dòng ">>> Chưa có lời giải".
*/
SET NOCOUNT ON;
GO

/* ==========================================================================
   PHẦN 1A – QLBH: QUẢN LÝ BÁN HÀNG
   ========================================================================== */
-- Chỉ tạo khi máy chưa có QLBH; đã có thì bỏ qua đến hết phần này (SET NOEXEC ON).
IF DB_ID(N'QLBH') IS NULL
BEGIN
    CREATE DATABASE QLBH;
    EXEC sp_set_session_context N'VuaTao', N'QLBH';
END
ELSE EXEC sp_set_session_context N'VuaTao', N'';
GO
USE QLBH;
GO
IF DB_NAME() <> N'QLBH' OR ISNULL(CAST(SESSION_CONTEXT(N'VuaTao') AS nvarchar(128)), N'') <> N'QLBH'
BEGIN
    PRINT N'CSDL QLBH: đã có sẵn hoặc không tạo được -> bỏ qua phần tạo, không thay đổi gì.';
    SET NOEXEC ON;
END
GO

-- I.1  Tạo các quan hệ và khai báo các khóa chính, khóa ngoại của quan hệ.
CREATE TABLE KHACHHANG (
    MAKH char(4), HOTEN varchar(40), DCHI varchar(50), SODT varchar(20),
    NGSINH smalldatetime, DOANHSO money, NGDK smalldatetime,
    CONSTRAINT PK_KH PRIMARY KEY (MAKH)
);
CREATE TABLE NHANVIEN (
    MANV char(4), HOTEN varchar(40), SODT varchar(20), NGVL smalldatetime,
    CONSTRAINT PK_NV PRIMARY KEY (MANV)
);
CREATE TABLE SANPHAM (
    MASP char(4), TENSP varchar(40), DVT varchar(20), NUOCSX varchar(40), GIA money,
    CONSTRAINT PK_SP PRIMARY KEY (MASP)
);
CREATE TABLE HOADON (
    SOHD int, NGHD smalldatetime, MAKH char(4), MANV char(4), TRIGIA money,
    CONSTRAINT PK_HD PRIMARY KEY (SOHD),
    CONSTRAINT FK_HD_KH FOREIGN KEY (MAKH) REFERENCES KHACHHANG(MAKH),
    CONSTRAINT FK_HD_NV FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);
CREATE TABLE CTHD (
    SOHD int, MASP char(4), SL int,
    CONSTRAINT PK_CTHD PRIMARY KEY (SOHD, MASP),
    CONSTRAINT FK_CTHD_HD FOREIGN KEY (SOHD) REFERENCES HOADON(SOHD),
    CONSTRAINT FK_CTHD_SP FOREIGN KEY (MASP) REFERENCES SANPHAM(MASP)
);
GO

-- I.2  Thêm vào thuộc tính GHICHU có kiểu dữ liệu varchar(20) cho quan hệ SANPHAM.
ALTER TABLE SANPHAM ADD GHICHU varchar(20);
GO

-- I.3  Thêm vào thuộc tính LOAIKH có kiểu dữ liệu là tinyint cho quan hệ KHACHHANG.
ALTER TABLE KHACHHANG ADD LOAIKH tinyint;
GO

-- I.4  Sửa kiểu dữ liệu của thuộc tính GHICHU trong quan hệ SANPHAM thành varchar(100).
ALTER TABLE SANPHAM ALTER COLUMN GHICHU varchar(100);
GO

-- I.5  Xóa thuộc tính GHICHU trong quan hệ SANPHAM.
ALTER TABLE SANPHAM DROP COLUMN GHICHU;
GO

-- I.6  Làm thế nào để thuộc tính LOAIKH trong quan hệ KHACHHANG có thể lưu các giá trị là:
--       “Vang lai”, “Thuong xuyen”, “Vip”, …
ALTER TABLE KHACHHANG ALTER COLUMN LOAIKH varchar(20);
GO

-- I.7  Đơn vị tính của sản phẩm chỉ có thể là (“cay”,”hop”,”cai”,”quyen”,”chuc”)
ALTER TABLE SANPHAM ADD CONSTRAINT CK_SP_DVT
    CHECK (DVT IN ('cay', 'hop', 'cai', 'quyen', 'chuc'));
GO

-- I.8  Giá bán của sản phẩm từ 500 đồng trở lên.
ALTER TABLE SANPHAM ADD CONSTRAINT CK_SP_GIA CHECK (GIA >= 500);
GO

-- I.9  Mỗi lần mua hàng, khách hàng phải mua ít nhất 1 sản phẩm.
ALTER TABLE CTHD ADD CONSTRAINT CK_CTHD_SL CHECK (SL >= 1);
GO

-- I.10  Ngày khách hàng đăng ký là khách hàng thành viên phải lớn hơn ngày sinh của người đó.
ALTER TABLE KHACHHANG ADD CONSTRAINT CK_KH_NGDK CHECK (NGDK > NGSINH);
GO

-- II.1  Nhập dữ liệu cho các quan hệ trên.
-- Thứ tự nhập: bảng cha trước, bảng con sau. Ngày viết dạng yyyymmdd để không phụ thuộc DATEFORMAT.
INSERT INTO KHACHHANG (MAKH, HOTEN, DCHI, SODT, NGSINH, DOANHSO, NGDK) VALUES
    ('KH01', 'Nguyen Van A', '731 Tran Hung Dao, Q5, TpHCM', '08823451', '19601022', 13060000, '20060722'),
    ('KH02', 'Tran Ngoc Han', '23/5 Nguyen Trai, Q5, TpHCM', '0908256478', '19740403', 280000, '20060730'),
    ('KH03', 'Tran Ngoc Linh', '45 Nguyen Canh Chan, Q1, TpHCM', '0938776266', '19800612', 3860000, '20060805'),
    ('KH04', 'Tran Minh Long', '50/34 Le Dai Hanh, Q10, TpHCM', '0917325476', '19650309', 250000, '20061002'),
    ('KH05', 'Le Nhat Minh', '34 Truong Dinh, Q3, TpHCM', '08246108', '19500310', 21000, '20061028'),
    ('KH06', 'Le Hoai Thuong', '227 Nguyen Van Cu, Q5, TpHCM', '08631738', '19811231', 915000, '20061124'),
    ('KH07', 'Nguyen Van Tam', '32/3 Tran Binh Trong, Q5, TpHCM', '0916783565', '19710406', 12500, '20061201'),
    ('KH08', 'Phan Thi Thanh', '45/2 An Duong Vuong, Q5, TpHCM', '0938435756', '19710110', 365000, '20061213'),
    ('KH09', 'Le Ha Vinh', '873 Le Hong Phong, Q5, TpHCM', '08654763', '19790903', 70000, '20070114'),
    ('KH10', 'Ha Duy Lap', '34/34B Nguyen Trai, Q1, TpHCM', '08768904', '19830502', 67500, '20070116');
INSERT INTO NHANVIEN (MANV, HOTEN, SODT, NGVL) VALUES
    ('NV01', 'Nguyen Nhu Nhut', '0927345678', '20060413'),
    ('NV02', 'Le Thi Phi Yen', '0987567390', '20060421'),
    ('NV03', 'Nguyen Van B', '0997047382', '20060427'),
    ('NV04', 'Ngo Thanh Tuan', '0913758498', '20060624'),
    ('NV05', 'Nguyen Thi Truc Thanh', '0918590387', '20060720');
INSERT INTO SANPHAM (MASP, TENSP, DVT, NUOCSX, GIA) VALUES
    ('BC01', 'But chi', 'cay', 'Singapore', 3000),
    ('BC02', 'But chi', 'cay', 'Singapore', 5000),
    ('BC03', 'But chi', 'cay', 'Viet Nam', 3500),
    ('BC04', 'But chi', 'hop', 'Viet Nam', 30000),
    ('BB01', 'But bi', 'cay', 'Viet Nam', 5000),
    ('BB02', 'But bi', 'cay', 'Trung Quoc', 7000),
    ('BB03', 'But bi', 'hop', 'Thai Lan', 100000),
    ('TV01', 'Tap 100 giay mong', 'quyen', 'Trung Quoc', 2500),
    ('TV02', 'Tap 200 giay mong', 'quyen', 'Trung Quoc', 4500),
    ('TV03', 'Tap 100 giay tot', 'quyen', 'Viet Nam', 3000),
    ('TV04', 'Tap 200 giay tot', 'quyen', 'Viet Nam', 5500),
    ('TV05', 'Tap 100 trang', 'chuc', 'Viet Nam', 23000),
    ('TV06', 'Tap 200 trang', 'chuc', 'Viet Nam', 53000),
    ('TV07', 'Tap 100 trang', 'chuc', 'Trung Quoc', 34000),
    ('ST01', 'So tay 500 trang', 'quyen', 'Trung Quoc', 40000),
    ('ST02', 'So tay loai 1', 'quyen', 'Viet Nam', 55000),
    ('ST03', 'So tay loai 2', 'quyen', 'Viet Nam', 51000),
    ('ST04', 'So tay', 'quyen', 'Thai Lan', 55000),
    ('ST05', 'So tay mong', 'quyen', 'Thai Lan', 20000),
    ('ST06', 'Phan viet bang', 'hop', 'Viet Nam', 5000),
    ('ST07', 'Phan khong bui', 'hop', 'Viet Nam', 7000),
    ('ST08', 'Bong bang', 'cai', 'Viet Nam', 1000),
    ('ST09', 'But long', 'cay', 'Viet Nam', 5000),
    ('ST10', 'But long', 'cay', 'Trung Quoc', 7000);
INSERT INTO HOADON (SOHD, NGHD, MAKH, MANV, TRIGIA) VALUES
    (1001, '20060723', 'KH01', 'NV01', 320000),
    (1002, '20060812', 'KH01', 'NV02', 840000),
    (1003, '20060823', 'KH02', 'NV01', 100000),
    (1004, '20060901', 'KH02', 'NV01', 180000),
    (1005, '20061020', 'KH01', 'NV02', 3800000),
    (1006, '20061016', 'KH01', 'NV03', 2430000),
    (1007, '20061028', 'KH03', 'NV03', 510000),
    (1008, '20061028', 'KH01', 'NV03', 440000),
    (1009, '20061028', 'KH03', 'NV04', 200000),
    (1010, '20061101', 'KH01', 'NV01', 5200000),
    (1011, '20061104', 'KH04', 'NV03', 250000),
    (1012, '20061130', 'KH05', 'NV03', 21000),
    (1013, '20061212', 'KH06', 'NV01', 5000),
    (1014, '20061231', 'KH03', 'NV02', 3150000),
    (1015, '20070101', 'KH06', 'NV01', 910000),
    (1016, '20070101', 'KH07', 'NV02', 12500),
    (1017, '20070102', 'KH08', 'NV03', 35000),
    (1018, '20070113', 'KH08', 'NV03', 330000),
    (1019, '20070113', 'KH01', 'NV03', 30000),
    (1020, '20070114', 'KH09', 'NV04', 70000),
    (1021, '20070116', 'KH10', 'NV03', 67500),
    (1022, '20070116', NULL, 'NV03', 7000),
    (1023, '20070117', NULL, 'NV01', 330000);
INSERT INTO CTHD (SOHD, MASP, SL) VALUES
    (1001, 'TV02', 10),
    (1001, 'ST01', 5),
    (1001, 'BC01', 5),
    (1001, 'BC02', 10),
    (1001, 'ST08', 10),
    (1002, 'BC04', 20),
    (1002, 'BB01', 20),
    (1002, 'BB02', 20),
    (1003, 'BB03', 10),
    (1004, 'TV01', 20),
    (1004, 'TV02', 10),
    (1004, 'TV03', 10),
    (1004, 'TV04', 10),
    (1005, 'TV05', 50),
    (1005, 'TV06', 50),
    (1006, 'TV07', 20),
    (1006, 'ST01', 30),
    (1006, 'ST02', 10),
    (1007, 'ST03', 10),
    (1008, 'ST04', 8),
    (1009, 'ST05', 10),
    (1010, 'TV07', 50),
    (1010, 'ST07', 50),
    (1010, 'ST08', 100),
    (1010, 'ST04', 50),
    (1010, 'TV03', 100),
    (1011, 'ST06', 50),
    (1012, 'ST07', 3),
    (1013, 'ST08', 5),
    (1014, 'BC02', 80),
    (1014, 'BB02', 100),
    (1014, 'BC04', 60),
    (1014, 'BB01', 50),
    (1015, 'BB02', 30),
    (1015, 'BB03', 7),
    (1016, 'TV01', 5),
    (1017, 'TV02', 1),
    (1017, 'TV03', 1),
    (1017, 'TV04', 5),
    (1018, 'ST04', 6),
    (1019, 'ST05', 1),
    (1019, 'ST06', 2),
    (1020, 'ST07', 10),
    (1021, 'ST08', 5),
    (1021, 'TV01', 7),
    (1021, 'TV02', 10),
    (1022, 'ST07', 1),
    (1023, 'ST04', 6);
GO

-- ---------- Trigger QLBH (tạo sau khi nhập dữ liệu) ----------

-- I.11  Ngày mua hàng (NGHD) của một khách hàng thành viên sẽ lớn hơn hoặc bằng ngày khách hàng
--       đó đăng ký thành viên (NGDK). BẢNG THUỘC TÍNH Quan hệ Thuộc tính Diễn giải Kiểu dữ liệu
--       KHACHHANG MAKH Mã khách hàng char(4) HOTEN Họ tên varchar(40) DCHI Địa chỉ varchar(50)
--       SODT Số điện thọai varchar(20) NGSINH Ngày sinh smalldatetime DOANHSO Tổng trị giá các
--       hóa đơn khách hàng đã mua money NGDK Ngày đăng ký thành viên smalldatetime NHANVIEN
--       MANV Mã nhân viên char(4) HOTEN Họ tên varchar(40) SODT Số điện thoại varchar(20) NGVL
--       Ngày vào làm smalldatetime SANPHAM MASP Mã sản phẩm char(4) TENSP Tên sản phẩm
--       varchar(40) DVT Đơn vị tính varchar(20) NUOCSX Nước sản xuất varchar(40) GIA Giá bán
--       money HOADON SOHD Số hóa đơn int NGHD Ngày mua hàng smalldatetime MAKH Mã khách hàng
--       nào mua char(4) MANV Nhân viên bán hàng char(4) TRIGIA Trị giá hóa đơn money CTHD SOHD
--       Số hóa đơn int MASP Mã sản phẩm char(4) SL Số lượng int
GO
CREATE TRIGGER trg_HOADON_NGHD ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN KHACHHANG kh ON i.MAKH = kh.MAKH
        WHERE i.NGHD < kh.NGDK
    )
    BEGIN
        RAISERROR(N'Ngày mua hàng phải >= ngày đăng ký thành viên', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO
CREATE TRIGGER trg_KHACHHANG_NGDK ON KHACHHANG
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN HOADON hd ON hd.MAKH = i.MAKH
        WHERE hd.NGHD < i.NGDK
    )
    BEGIN
        RAISERROR(N'Khách hàng đã có hóa đơn mua trước ngày đăng ký mới', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- I.12  Ngày bán hàng (NGHD) của một nhân viên phải lớn hơn hoặc bằng ngày nhân viên đó vào
--       làm.
GO
CREATE TRIGGER trg_HOADON_NGHD_NGVL ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN NHANVIEN nv ON i.MANV = nv.MANV
        WHERE i.NGHD < nv.NGVL
    )
    BEGIN
        RAISERROR(N'Ngày bán hàng phải >= ngày vào làm của nhân viên', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO
CREATE TRIGGER trg_NHANVIEN_NGVL ON NHANVIEN
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN HOADON hd ON hd.MANV = i.MANV
        WHERE hd.NGHD < i.NGVL
    )
    BEGIN
        RAISERROR(N'Nhân viên đã lập hóa đơn trước ngày vào làm mới', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- I.13  Mỗi một hóa đơn phải có ít nhất một chi tiết hóa đơn.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.14  Trị giá của một hóa đơn là tổng thành tiền (số lượng*đơn giá) của các chi tiết thuộc
--       hóa đơn đó.
GO
CREATE TRIGGER trg_CTHD_CapNhatTriGia ON CTHD
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE HD
    SET TRIGIA = ISNULL(
        (SELECT SUM(C.SL * S.GIA)
         FROM CTHD C JOIN SANPHAM S ON C.MASP = S.MASP
         WHERE C.SOHD = HD.SOHD),
        0
    )
    FROM HOADON HD
    WHERE HD.SOHD IN (SELECT SOHD FROM inserted UNION SELECT SOHD FROM deleted);
END;
GO

-- I.15  Doanh số của một khách hàng là tổng trị giá các hóa đơn mà khách hàng thành viên đó đã
--       mua.
GO
CREATE TRIGGER trg_HOADON_DoanhSo ON HOADON
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE KH
    SET DOANHSO = ISNULL((SELECT SUM(TRIGIA) FROM HOADON H WHERE H.MAKH = KH.MAKH), 0)
    FROM KHACHHANG KH
    WHERE KH.MAKH IN (SELECT MAKH FROM inserted UNION SELECT MAKH FROM deleted);
END;
GO

-- II.2  Tạo quan hệ SANPHAM1 chứa toàn bộ dữ liệu của quan hệ SANPHAM. Tạo quan hệ KHACHHANG1
--       chứa toàn bộ dữ liệu của quan hệ KHACHHANG.
SELECT * INTO SANPHAM1   FROM SANPHAM;
SELECT * INTO KHACHHANG1 FROM KHACHHANG;
GO

-- II.3  Cập nhật giá tăng 5% đối với những sản phẩm do “Thai Lan” sản xuất (cho quan hệ
--       SANPHAM1)
UPDATE SANPHAM1
SET GIA = GIA * 1.05
WHERE NUOCSX = 'Thai Lan';
GO

-- II.4  Cập nhật giá giảm 5% đối với những sản phẩm do “Trung Quoc” sản xuất có giá từ 10.000
--       trở xuống (cho quan hệ SANPHAM1).
UPDATE SANPHAM1
SET GIA = GIA * 0.95
WHERE NUOCSX = 'Trung Quoc' AND GIA <= 10000;
GO

-- II.5  Cập nhật giá trị LOAIKH là “Vip” đối với những khách hàng đăng ký thành viên trước ngày
--       1/1/2007 có doanh số từ 10.000.000 trở lên hoặc khách hàng đăng ký thành viên từ
--       1/1/2007 trở về sau có doanh số từ 2.000.000 trở lên (cho quan hệ KHACHHANG1).
UPDATE KHACHHANG1
SET LOAIKH = 'Vip'
WHERE (NGDK <  '20070101' AND DOANHSO >= 10000000)
   OR (NGDK >= '20070101' AND DOANHSO >= 2000000);
GO
GO
SET NOEXEC OFF;
GO

/* ==========================================================================
   PHẦN 1B – QLGIAOVU: QUẢN LÝ GIÁO VỤ
   ========================================================================== */
-- Chỉ tạo khi máy chưa có QLGIAOVU; đã có thì bỏ qua đến hết phần này (SET NOEXEC ON).
IF DB_ID(N'QLGIAOVU') IS NULL
BEGIN
    CREATE DATABASE QLGIAOVU;
    EXEC sp_set_session_context N'VuaTao', N'QLGIAOVU';
END
ELSE EXEC sp_set_session_context N'VuaTao', N'';
GO
USE QLGIAOVU;
GO
IF DB_NAME() <> N'QLGIAOVU' OR ISNULL(CAST(SESSION_CONTEXT(N'VuaTao') AS nvarchar(128)), N'') <> N'QLGIAOVU'
BEGIN
    PRINT N'CSDL QLGIAOVU: đã có sẵn hoặc không tạo được -> bỏ qua phần tạo, không thay đổi gì.';
    SET NOEXEC ON;
END
GO

-- I.1  Tạo quan hệ và khai báo tất cả các ràng buộc khóa chính, khóa ngoại. Thêm vào 3 thuộc
--       tính GHICHU, DIEMTB, XEPLOAI cho quan hệ HOCVIEN.
CREATE TABLE KHOA (
    MAKHOA varchar(4) PRIMARY KEY, TENKHOA varchar(40),
    NGTLAP smalldatetime, TRGKHOA char(4));
CREATE TABLE MONHOC (
    MAMH varchar(10) PRIMARY KEY, TENMH varchar(40),
    TCLT tinyint, TCTH tinyint, MAKHOA varchar(4));
CREATE TABLE DIEUKIEN (
    MAMH varchar(10), MAMH_TRUOC varchar(10),
    CONSTRAINT PK_DIEUKIEN PRIMARY KEY (MAMH, MAMH_TRUOC));
CREATE TABLE GIAOVIEN (
    MAGV char(4) PRIMARY KEY, HOTEN varchar(40), HOCVI varchar(10), HOCHAM varchar(10),
    GIOITINH varchar(3), NGSINH smalldatetime, NGVL smalldatetime,
    HESO numeric(4,2), MUCLUONG money, MAKHOA varchar(4));
CREATE TABLE LOP (
    MALOP char(3) PRIMARY KEY, TENLOP varchar(40), TRGLOP char(5),
    SISO tinyint, MAGVCN char(4));
CREATE TABLE HOCVIEN (
    MAHV char(5) PRIMARY KEY, HO varchar(40), TEN varchar(10), NGSINH smalldatetime,
    GIOITINH varchar(3), NOISINH varchar(40), MALOP char(3));
CREATE TABLE GIANGDAY (
    MALOP char(3), MAMH varchar(10), MAGV char(4), HOCKY tinyint, NAM smallint,
    TUNGAY smalldatetime, DENNGAY smalldatetime,
    CONSTRAINT PK_GIANGDAY PRIMARY KEY (MALOP, MAMH));
CREATE TABLE KETQUATHI (
    MAHV char(5), MAMH varchar(10), LANTHI tinyint, NGTHI smalldatetime,
    DIEM numeric(4,2), KQUA varchar(10),
    CONSTRAINT PK_KETQUATHI PRIMARY KEY (MAHV, MAMH, LANTHI));
GO
-- Khóa ngoại thêm sau
ALTER TABLE KHOA      ADD CONSTRAINT FK_KHOA_GV    FOREIGN KEY (TRGKHOA)    REFERENCES GIAOVIEN(MAGV);
ALTER TABLE MONHOC    ADD CONSTRAINT FK_MH_KHOA    FOREIGN KEY (MAKHOA)     REFERENCES KHOA(MAKHOA);
ALTER TABLE DIEUKIEN  ADD CONSTRAINT FK_DK_MH      FOREIGN KEY (MAMH)       REFERENCES MONHOC(MAMH);
ALTER TABLE DIEUKIEN  ADD CONSTRAINT FK_DK_MHTRUOC FOREIGN KEY (MAMH_TRUOC) REFERENCES MONHOC(MAMH);
ALTER TABLE GIAOVIEN  ADD CONSTRAINT FK_GV_KHOA    FOREIGN KEY (MAKHOA)     REFERENCES KHOA(MAKHOA);
ALTER TABLE LOP       ADD CONSTRAINT FK_LOP_HV     FOREIGN KEY (TRGLOP)     REFERENCES HOCVIEN(MAHV);
ALTER TABLE LOP       ADD CONSTRAINT FK_LOP_GV     FOREIGN KEY (MAGVCN)     REFERENCES GIAOVIEN(MAGV);
ALTER TABLE HOCVIEN   ADD CONSTRAINT FK_HV_LOP     FOREIGN KEY (MALOP)      REFERENCES LOP(MALOP);
ALTER TABLE GIANGDAY  ADD CONSTRAINT FK_GD_LOP     FOREIGN KEY (MALOP)      REFERENCES LOP(MALOP);
ALTER TABLE GIANGDAY  ADD CONSTRAINT FK_GD_MH      FOREIGN KEY (MAMH)       REFERENCES MONHOC(MAMH);
ALTER TABLE GIANGDAY  ADD CONSTRAINT FK_GD_GV      FOREIGN KEY (MAGV)       REFERENCES GIAOVIEN(MAGV);
ALTER TABLE KETQUATHI ADD CONSTRAINT FK_KQ_HV      FOREIGN KEY (MAHV)       REFERENCES HOCVIEN(MAHV);
ALTER TABLE KETQUATHI ADD CONSTRAINT FK_KQ_MH      FOREIGN KEY (MAMH)       REFERENCES MONHOC(MAMH);
ALTER TABLE HOCVIEN ADD
    GHICHU  varchar(50),
    DIEMTB  numeric(4, 2),
    XEPLOAI varchar(10);
GO

-- ---------- Dữ liệu mẫu QLGIAOVU ----------
-- Có tham chiếu vòng (KHOA <-> GIAOVIEN, LOP <-> HOCVIEN): nhập TRGKHOA, TRGLOP = NULL trước rồi UPDATE sau.
INSERT INTO KHOA (MAKHOA, TENKHOA, NGTLAP, TRGKHOA) VALUES
    ('KHMT', 'Khoa hoc may tinh', '20050607', NULL),
    ('HTTT', 'He thong thong tin', '20050607', NULL),
    ('CNPM', 'Cong nghe phan mem', '20050607', NULL),
    ('MTT', 'Mang va truyen thong', '20051020', NULL),
    ('KTMT', 'Ky thuat may tinh', '20051220', NULL);
INSERT INTO GIAOVIEN (MAGV, HOTEN, HOCVI, HOCHAM, GIOITINH, NGSINH, NGVL, HESO, MUCLUONG, MAKHOA) VALUES
    ('GV01', 'Ho Thanh Son', 'PTS', 'GS', 'Nam', '19500502', '20040111', 5.00, 2250000, 'KHMT'),
    ('GV02', 'Tran Tam Thanh', 'TS', 'PGS', 'Nam', '19651217', '20040420', 4.50, 2025000, 'HTTT'),
    ('GV03', 'Do Nghiem Phung', 'TS', 'GS', 'Nu', '19500801', '20040923', 4.00, 1800000, 'CNPM'),
    ('GV04', 'Tran Nam Son', 'TS', 'PGS', 'Nam', '19610222', '20050112', 4.50, 2025000, 'KTMT'),
    ('GV05', 'Mai Thanh Danh', 'ThS', 'GV', 'Nam', '19580312', '20050112', 3.00, 1350000, 'HTTT'),
    ('GV06', 'Tran Doan Hung', 'TS', 'GV', 'Nam', '19530311', '20050112', 4.50, 2025000, 'KHMT'),
    ('GV07', 'Nguyen Minh Tien', 'ThS', 'GV', 'Nam', '19711123', '20050301', 4.00, 1800000, 'KHMT'),
    ('GV08', 'Le Thi Tran', 'KS', NULL, 'Nu', '19740326', '20050301', 1.69, 760500, 'KHMT'),
    ('GV09', 'Nguyen To Lan', 'ThS', 'GV', 'Nu', '19661231', '20050301', 4.00, 1800000, 'HTTT'),
    ('GV10', 'Le Tran Anh Loan', 'KS', NULL, 'Nu', '19720717', '20050301', 1.86, 837000, 'CNPM'),
    ('GV11', 'Ho Thanh Tung', 'CN', 'GV', 'Nam', '19800112', '20050515', 2.67, 1201500, 'MTT'),
    ('GV12', 'Tran Van Anh', 'CN', NULL, 'Nu', '19810329', '20050515', 1.69, 760500, 'CNPM'),
    ('GV13', 'Nguyen Linh Dan', 'CN', NULL, 'Nu', '19800523', '20050515', 1.69, 760500, 'KTMT'),
    ('GV14', 'Truong Minh Chau', 'ThS', 'GV', 'Nu', '19761130', '20050515', 3.00, 1350000, 'MTT'),
    ('GV15', 'Le Ha Thanh', 'ThS', 'GV', 'Nam', '19780504', '20050515', 3.00, 1350000, 'KHMT');
UPDATE KHOA SET TRGKHOA = 'GV01' WHERE MAKHOA = 'KHMT';
UPDATE KHOA SET TRGKHOA = 'GV02' WHERE MAKHOA = 'HTTT';
UPDATE KHOA SET TRGKHOA = 'GV04' WHERE MAKHOA = 'CNPM';
UPDATE KHOA SET TRGKHOA = 'GV03' WHERE MAKHOA = 'MTT';
INSERT INTO MONHOC (MAMH, TENMH, TCLT, TCTH, MAKHOA) VALUES
    ('THDC', 'Tin hoc dai cuong', 4, 1, 'KHMT'),
    ('CTRR', 'Cau truc roi rac', 5, 0, 'KHMT'),
    ('CSDL', 'Co so du lieu', 3, 1, 'HTTT'),
    ('CTDLGT', 'Cau truc du lieu va giai thuat', 3, 1, 'KHMT'),
    ('PTTKTT', 'Phan tich thiet ke thuat toan', 3, 0, 'KHMT'),
    ('DHMT', 'Do hoa may tinh', 3, 1, 'KHMT'),
    ('KTMT', 'Kien truc may tinh', 3, 0, 'KTMT'),
    ('TKCSDL', 'Thiet ke co so du lieu', 3, 1, 'HTTT'),
    ('PTTKHTTT', 'Phan tich thiet ke he thong thong tin', 4, 1, 'HTTT'),
    ('HDH', 'He dieu hanh', 4, 0, 'KTMT'),
    ('NMCNPM', 'Nhap mon cong nghe phan mem', 3, 0, 'CNPM'),
    ('LTCFW', 'Lap trinh C for win', 3, 1, 'CNPM'),
    ('LTHDT', 'Lap trinh huong doi tuong', 3, 1, 'CNPM');
INSERT INTO DIEUKIEN (MAMH, MAMH_TRUOC) VALUES
    ('CSDL', 'CTRR'),
    ('CSDL', 'CTDLGT'),
    ('CTDLGT', 'THDC'),
    ('PTTKTT', 'THDC'),
    ('PTTKTT', 'CTDLGT'),
    ('DHMT', 'THDC'),
    ('LTHDT', 'THDC'),
    ('PTTKHTTT', 'CSDL');
INSERT INTO LOP (MALOP, TENLOP, TRGLOP, SISO, MAGVCN) VALUES
    ('K11', 'Lop 1 khoa 1', NULL, 11, 'GV07'),
    ('K12', 'Lop 2 khoa 1', NULL, 12, 'GV09'),
    ('K13', 'Lop 3 khoa 1', NULL, 12, 'GV14');
INSERT INTO HOCVIEN (MAHV, HO, TEN, NGSINH, GIOITINH, NOISINH, MALOP) VALUES
    ('K1101', 'Nguyen Van', 'A', '19860127', 'Nam', 'TpHCM', 'K11'),
    ('K1102', 'Tran Ngoc', 'Han', '19860314', 'Nu', 'Kien Giang', 'K11'),
    ('K1103', 'Ha Duy', 'Lap', '19860418', 'Nam', 'Nghe An', 'K11'),
    ('K1104', 'Tran Ngoc', 'Linh', '19860330', 'Nu', 'Tay Ninh', 'K11'),
    ('K1105', 'Tran Minh', 'Long', '19860227', 'Nam', 'TpHCM', 'K11'),
    ('K1106', 'Le Nhat', 'Minh', '19860124', 'Nam', 'TpHCM', 'K11'),
    ('K1107', 'Nguyen Nhu', 'Nhut', '19860127', 'Nam', 'Ha Noi', 'K11'),
    ('K1108', 'Nguyen Manh', 'Tam', '19860227', 'Nam', 'Kien Giang', 'K11'),
    ('K1109', 'Phan Thi Thanh', 'Tam', '19860127', 'Nu', 'Vinh Long', 'K11'),
    ('K1110', 'Le Hoai', 'Thuong', '19860205', 'Nu', 'Can Tho', 'K11'),
    ('K1111', 'Le Ha', 'Vinh', '19861225', 'Nam', 'Vinh Long', 'K11'),
    ('K1201', 'Nguyen Van', 'B', '19860211', 'Nam', 'TpHCM', 'K12'),
    ('K1202', 'Nguyen Thi Kim', 'Duyen', '19860118', 'Nu', 'TpHCM', 'K12'),
    ('K1203', 'Tran Thi Kim', 'Duyen', '19860917', 'Nu', 'TpHCM', 'K12'),
    ('K1204', 'Truong My', 'Hanh', '19860519', 'Nu', 'Dong Nai', 'K12'),
    ('K1205', 'Nguyen Thanh', 'Nam', '19860417', 'Nam', 'TpHCM', 'K12'),
    ('K1206', 'Nguyen Thi Truc', 'Thanh', '19860304', 'Nu', 'Kien Giang', 'K12'),
    ('K1207', 'Tran Thi Bich', 'Thuy', '19860208', 'Nu', 'Nghe An', 'K12'),
    ('K1208', 'Huynh Thi Kim', 'Trieu', '19860408', 'Nu', 'Tay Ninh', 'K12'),
    ('K1209', 'Pham Thanh', 'Trieu', '19860223', 'Nam', 'TpHCM', 'K12'),
    ('K1210', 'Ngo Thanh', 'Tuan', '19860214', 'Nam', 'TpHCM', 'K12'),
    ('K1211', 'Do Thi', 'Xuan', '19860309', 'Nu', 'Ha Noi', 'K12'),
    ('K1212', 'Le Thi Phi', 'Yen', '19860312', 'Nu', 'TpHCM', 'K12'),
    ('K1301', 'Nguyen Thi Kim', 'Cuc', '19860609', 'Nu', 'Kien Giang', 'K13'),
    ('K1302', 'Truong Thi My', 'Hien', '19860318', 'Nu', 'Nghe An', 'K13'),
    ('K1303', 'Le Duc', 'Hien', '19860321', 'Nam', 'Tay Ninh', 'K13'),
    ('K1304', 'Le Quang', 'Hien', '19860418', 'Nam', 'TpHCM', 'K13'),
    ('K1305', 'Le Thi', 'Huong', '19860327', 'Nu', 'TpHCM', 'K13'),
    ('K1306', 'Nguyen Thai', 'Huu', '19860330', 'Nam', 'Ha Noi', 'K13'),
    ('K1307', 'Tran Minh', 'Man', '19860528', 'Nam', 'TpHCM', 'K13'),
    ('K1308', 'Nguyen Hieu', 'Nghia', '19860408', 'Nam', 'Kien Giang', 'K13'),
    ('K1309', 'Nguyen Trung', 'Nghia', '19870118', 'Nam', 'Nghe An', 'K13'),
    ('K1310', 'Tran Thi Hong', 'Tham', '19860422', 'Nu', 'Tay Ninh', 'K13'),
    ('K1311', 'Tran Minh', 'Thuc', '19860404', 'Nam', 'TpHCM', 'K13'),
    ('K1312', 'Nguyen Thi Kim', 'Yen', '19860907', 'Nu', 'TpHCM', 'K13');
UPDATE LOP SET TRGLOP = 'K1108' WHERE MALOP = 'K11';
UPDATE LOP SET TRGLOP = 'K1205' WHERE MALOP = 'K12';
UPDATE LOP SET TRGLOP = 'K1305' WHERE MALOP = 'K13';
INSERT INTO GIANGDAY (MALOP, MAMH, MAGV, HOCKY, NAM, TUNGAY, DENNGAY) VALUES
    ('K11', 'THDC', 'GV07', 1, 2006, '20060102', '20060512'),
    ('K12', 'THDC', 'GV06', 1, 2006, '20060102', '20060512'),
    ('K13', 'THDC', 'GV15', 1, 2006, '20060102', '20060512'),
    ('K11', 'CTRR', 'GV02', 1, 2006, '20060109', '20060517'),
    ('K12', 'CTRR', 'GV02', 1, 2006, '20060109', '20060517'),
    ('K13', 'CTRR', 'GV08', 1, 2006, '20060109', '20060517'),
    ('K11', 'CSDL', 'GV05', 2, 2006, '20060601', '20060715'),
    ('K12', 'CSDL', 'GV09', 2, 2006, '20060601', '20060715'),
    ('K13', 'CTDLGT', 'GV15', 2, 2006, '20060601', '20060715'),
    ('K13', 'CSDL', 'GV05', 3, 2006, '20060801', '20061215'),
    ('K13', 'DHMT', 'GV07', 3, 2006, '20060801', '20061215'),
    ('K11', 'CTDLGT', 'GV15', 3, 2006, '20060801', '20061215'),
    ('K12', 'CTDLGT', 'GV15', 3, 2006, '20060801', '20061215'),
    ('K11', 'HDH', 'GV04', 1, 2007, '20070102', '20070218'),
    ('K12', 'HDH', 'GV04', 1, 2007, '20070102', '20070320'),
    ('K11', 'DHMT', 'GV07', 1, 2007, '20070218', '20070320');
INSERT INTO KETQUATHI (MAHV, MAMH, LANTHI, NGTHI, DIEM, KQUA) VALUES
    ('K1101', 'CSDL', 1, '20060720', 10.00, 'Dat'),
    ('K1101', 'CTDLGT', 1, '20061228', 9.00, 'Dat'),
    ('K1101', 'THDC', 1, '20060520', 9.00, 'Dat'),
    ('K1101', 'CTRR', 1, '20060513', 9.50, 'Dat'),
    ('K1102', 'CSDL', 1, '20060720', 4.00, 'Khong Dat'),
    ('K1102', 'CSDL', 2, '20060727', 4.25, 'Khong Dat'),
    ('K1102', 'CSDL', 3, '20060810', 4.50, 'Khong Dat'),
    ('K1102', 'CTDLGT', 1, '20061228', 4.50, 'Khong Dat'),
    ('K1102', 'CTDLGT', 2, '20070105', 4.00, 'Khong Dat'),
    ('K1102', 'CTDLGT', 3, '20070115', 6.00, 'Dat'),
    ('K1102', 'THDC', 1, '20060520', 5.00, 'Dat'),
    ('K1102', 'CTRR', 1, '20060513', 7.00, 'Dat'),
    ('K1103', 'CSDL', 1, '20060720', 3.50, 'Khong Dat'),
    ('K1103', 'CSDL', 2, '20060727', 8.25, 'Dat'),
    ('K1103', 'CTDLGT', 1, '20061228', 7.00, 'Dat'),
    ('K1103', 'THDC', 1, '20060520', 8.00, 'Dat'),
    ('K1103', 'CTRR', 1, '20060513', 6.50, 'Dat'),
    ('K1104', 'CSDL', 1, '20060720', 3.75, 'Khong Dat'),
    ('K1104', 'CTDLGT', 1, '20061228', 4.00, 'Khong Dat'),
    ('K1104', 'THDC', 1, '20060520', 4.00, 'Khong Dat'),
    ('K1104', 'CTRR', 1, '20060513', 4.00, 'Khong Dat'),
    ('K1104', 'CTRR', 2, '20060520', 3.50, 'Khong Dat'),
    ('K1104', 'CTRR', 3, '20060630', 4.00, 'Khong Dat'),
    ('K1201', 'CSDL', 1, '20060720', 6.00, 'Dat'),
    ('K1201', 'CTDLGT', 1, '20061228', 5.00, 'Dat'),
    ('K1201', 'THDC', 1, '20060520', 8.50, 'Dat'),
    ('K1201', 'CTRR', 1, '20060513', 9.00, 'Dat'),
    ('K1202', 'CSDL', 1, '20060720', 8.00, 'Dat'),
    ('K1202', 'CTDLGT', 1, '20061228', 4.00, 'Khong Dat'),
    ('K1202', 'CTDLGT', 2, '20070105', 5.00, 'Dat'),
    ('K1202', 'THDC', 1, '20060520', 4.00, 'Khong Dat'),
    ('K1202', 'THDC', 2, '20060527', 4.00, 'Khong Dat'),
    ('K1202', 'CTRR', 1, '20060513', 3.00, 'Khong Dat'),
    ('K1202', 'CTRR', 2, '20060520', 4.00, 'Khong Dat'),
    ('K1202', 'CTRR', 3, '20060630', 6.25, 'Dat'),
    ('K1203', 'CSDL', 1, '20060720', 9.25, 'Dat'),
    ('K1203', 'CTDLGT', 1, '20061228', 9.50, 'Dat'),
    ('K1203', 'THDC', 1, '20060520', 10.00, 'Dat'),
    ('K1203', 'CTRR', 1, '20060513', 10.00, 'Dat'),
    ('K1204', 'CSDL', 1, '20060720', 8.50, 'Dat'),
    ('K1204', 'CTDLGT', 1, '20061228', 6.75, 'Dat'),
    ('K1204', 'THDC', 1, '20060520', 4.00, 'Khong Dat'),
    ('K1204', 'CTRR', 1, '20060513', 6.00, 'Dat'),
    ('K1301', 'CSDL', 1, '20061220', 4.25, 'Khong Dat'),
    ('K1301', 'CTDLGT', 1, '20060725', 8.00, 'Dat'),
    ('K1301', 'THDC', 1, '20060520', 7.75, 'Dat'),
    ('K1301', 'CTRR', 1, '20060513', 8.00, 'Dat'),
    ('K1302', 'CSDL', 1, '20061220', 6.75, 'Dat'),
    ('K1302', 'CTDLGT', 1, '20060725', 5.00, 'Dat'),
    ('K1302', 'THDC', 1, '20060520', 8.00, 'Dat'),
    ('K1302', 'CTRR', 1, '20060513', 8.50, 'Dat'),
    ('K1303', 'CSDL', 1, '20061220', 4.00, 'Khong Dat'),
    ('K1303', 'CTDLGT', 1, '20060725', 4.50, 'Khong Dat'),
    ('K1303', 'CTDLGT', 2, '20060807', 4.00, 'Khong Dat'),
    ('K1303', 'CTDLGT', 3, '20060815', 4.25, 'Khong Dat'),
    ('K1303', 'THDC', 1, '20060520', 4.50, 'Khong Dat'),
    ('K1303', 'CTRR', 1, '20060513', 3.25, 'Khong Dat'),
    ('K1303', 'CTRR', 2, '20060520', 5.00, 'Dat'),
    ('K1304', 'CSDL', 1, '20061220', 7.75, 'Dat'),
    ('K1304', 'CTDLGT', 1, '20060725', 9.75, 'Dat'),
    ('K1304', 'THDC', 1, '20060520', 5.50, 'Dat'),
    ('K1304', 'CTRR', 1, '20060513', 5.00, 'Dat'),
    ('K1305', 'CSDL', 1, '20061220', 9.25, 'Dat'),
    ('K1305', 'CTDLGT', 1, '20060725', 10.00, 'Dat'),
    ('K1305', 'THDC', 1, '20060520', 8.00, 'Dat'),
    ('K1305', 'CTRR', 1, '20060513', 10.00, 'Dat');
GO

-- ---------- Ràng buộc và trigger QLGIAOVU ----------

-- I.2  Mã học viên là một chuỗi 5 ký tự, 3 ký tự đầu là mã lớp, 2 ký tự cuối cùng là số thứ tự
--       học viên trong lớp. VD: “K1101”
ALTER TABLE HOCVIEN ADD CONSTRAINT CK_HV_MAHV
    CHECK (MAHV LIKE '___[0-9][0-9]' AND LEFT(MAHV, 3) = MALOP);
GO

-- I.3  Thuộc tính GIOITINH chỉ có giá trị là “Nam” hoặc “Nu”.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.4  Điểm số của một lần thi có giá trị từ 0 đến 10 và cần lưu đến 2 số lẽ (VD: 6.22).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.5  Kết quả thi là “Dat” nếu điểm từ 5 đến 10 và “Khong dat” nếu điểm nhỏ hơn 5.
ALTER TABLE KETQUATHI ADD CONSTRAINT CK_KQ_KQUA
    CHECK ((DIEM >= 5 AND DIEM <= 10 AND KQUA = 'Dat')
        OR (DIEM < 5 AND KQUA = 'Khong dat'));
GO

-- I.6  Học viên thi một môn tối đa 3 lần.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.7  Học kỳ chỉ có giá trị từ 1 đến 3.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.8  Học vị của giáo viên chỉ có thể là “CN”, “KS”, “Ths”, ”TS”, ”PTS”.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.9  Lớp trưởng của một lớp phải là học viên của lớp đó.
GO
CREATE TRIGGER trg_LOP_TRGLOP ON LOP
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN HOCVIEN hv ON i.TRGLOP = hv.MAHV
        WHERE hv.MALOP <> i.MALOP
    )
    BEGIN
        RAISERROR(N'Lớp trưởng phải là học viên của lớp', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
-- Còn thiếu: trigger trên HOCVIEN (sửa MALOP của học viên đang là lớp trưởng)
GO

-- I.10  Trưởng khoa phải là giáo viên thuộc khoa và có học vị “TS” hoặc “PTS”.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.11  Học viên ít nhất là 18 tuổi.
ALTER TABLE HOCVIEN ADD CONSTRAINT CK_HV_TUOI
    CHECK (YEAR(GETDATE()) - YEAR(NGSINH) >= 18);
GO

-- I.12  Giảng dạy một môn học ngày bắt đầu (TUNGAY) phải nhỏ hơn ngày kết thúc (DENNGAY).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.13  Giáo viên khi vào làm ít nhất là 22 tuổi.
ALTER TABLE GIAOVIEN ADD CONSTRAINT CK_GV_TUOI
    CHECK (YEAR(NGVL) - YEAR(NGSINH) >= 22);
GO

-- I.14  Tất cả các môn học đều có số tín chỉ lý thuyết và tín chỉ thực hành chênh lệch nhau
--       không quá 3.
-- Dữ liệu mẫu của đề có 2 môn vi phạm sẵn: CTRR (5, 0) và HDH (4, 0) -> WITH NOCHECK: chỉ kiểm tra dòng thêm/sửa về sau.
-- CAST sang int vì tinyint không chứa số âm: TCLT < TCTH mà trừ thẳng sẽ báo lỗi arithmetic overflow.
ALTER TABLE MONHOC WITH NOCHECK ADD CONSTRAINT CK_MH_TC
    CHECK (ABS(CAST(TCLT AS int) - CAST(TCTH AS int)) <= 3);
GO

-- I.15  Học viên chỉ được thi một môn học nào đó khi lớp của học viên đã học xong môn học này.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.16  Mỗi học kỳ của một năm học, một lớp chỉ được học tối đa 3 môn.
GO
CREATE TRIGGER trg_GIANGDAY_Max3Mon ON GIANGDAY
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM GIANGDAY gd
        JOIN (SELECT DISTINCT MALOP, HOCKY, NAM FROM inserted) i
          ON gd.MALOP = i.MALOP AND gd.HOCKY = i.HOCKY AND gd.NAM = i.NAM
        GROUP BY gd.MALOP, gd.HOCKY, gd.NAM
        HAVING COUNT(*) > 3
    )
    BEGIN
        RAISERROR(N'Mỗi học kỳ một lớp chỉ học tối đa 3 môn', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- I.17  Sỉ số của một lớp bằng với số lượng học viên thuộc lớp đó.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.18  Trong quan hệ DIEUKIEN giá trị của thuộc tính MAMH và MAMH_TRUOC trong cùng một bộ
--       không được giống nhau (“A”,”A”) và cũng không tồn tại hai bộ (“A”,”B”) và (“B”,”A”).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.19  Các giáo viên có cùng học vị, học hàm, hệ số lương thì mức lương bằng nhau.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.20  Học viên chỉ được thi lại (lần thi >1) khi điểm của lần thi trước đó dưới 5.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.21  Ngày thi của lần thi sau phải lớn hơn ngày thi của lần thi trước (cùng học viên, cùng
--       môn học).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.22  Học viên chỉ được thi những môn mà lớp của học viên đó đã học xong.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.23  Khi phân công giảng dạy một môn học, phải xét đến thứ tự trước sau giữa các môn học
--       (sau khi học xong những môn học phải học trước mới được học những môn liền sau).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:

GO

-- I.24  Giáo viên chỉ được phân công dạy những môn thuộc khoa giáo viên đó phụ trách.
GO
CREATE TRIGGER trg_GIANGDAY_Khoa ON GIANGDAY
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN GIAOVIEN gv ON i.MAGV = gv.MAGV
        JOIN MONHOC   mh ON i.MAMH = mh.MAMH
        WHERE gv.MAKHOA <> mh.MAKHOA
    )
    BEGIN
        RAISERROR(N'Giáo viên chỉ được dạy môn thuộc khoa mình phụ trách', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- II.1  Tăng hệ số lương thêm 0.2 cho những giáo viên là trưởng khoa.
UPDATE GIAOVIEN SET HESO = HESO + 0.2
WHERE MAGV IN (SELECT TRGKHOA FROM KHOA);
GO

-- II.2  Cập nhật giá trị điểm trung bình tất cả các môn học (DIEMTB) của mỗi học viên (tất cả
--       các môn học đều có hệ số 1 và nếu học viên thi một môn nhiều lần, chỉ lấy điểm của lần
--       thi sau cùng).
UPDATE HOCVIEN
SET DIEMTB = (SELECT AVG(KQ.DIEM) FROM KETQUATHI KQ
              WHERE KQ.MAHV = HOCVIEN.MAHV
                AND KQ.LANTHI = (SELECT MAX(K2.LANTHI) FROM KETQUATHI K2
                                 WHERE K2.MAHV = KQ.MAHV AND K2.MAMH = KQ.MAMH));
GO

-- II.3  Cập nhật giá trị cho cột GHICHU là “Cam thi” đối với trường hợp: học viên có một môn
--       bất kỳ thi lần thứ 3 dưới 5 điểm.
UPDATE HOCVIEN SET GHICHU = 'Cam thi'
WHERE MAHV IN (SELECT MAHV FROM KETQUATHI WHERE LANTHI = 3 AND DIEM < 5);
GO

-- II.4  Cập nhật giá trị cho cột XEPLOAI trong quan hệ HOCVIEN như sau: o Nếu DIEMTB  9 thì
--       XEPLOAI =”XS” o Nếu 8  DIEMTB < 9 thì XEPLOAI = “G” o Nếu 6.5  DIEMTB < 8 thì XEPLOAI
--       = “K” o Nếu 5  DIEMTB < 6.5 thì XEPLOAI = “TB” o Nếu DIEMTB < 5 thì XEPLOAI = ”Y”
UPDATE HOCVIEN
SET XEPLOAI = CASE
    WHEN DIEMTB >= 9   THEN 'XS'
    WHEN DIEMTB >= 8   THEN 'G'
    WHEN DIEMTB >= 6.5 THEN 'K'
    WHEN DIEMTB >= 5   THEN 'TB'
    ELSE 'Y' END;
GO
GO
SET NOEXEC OFF;
GO

/* ==========================================================================
   PHẦN 1C – QLYKHACHHANG: LAB01, YÊU CẦU 1 (MUA SÁCH)
   ========================================================================== */
-- Chỉ tạo khi máy chưa có QLYKHACHHANG; đã có thì bỏ qua đến hết phần này (SET NOEXEC ON).
IF DB_ID(N'QLYKHACHHANG') IS NULL
BEGIN
    CREATE DATABASE QLYKHACHHANG;
    EXEC sp_set_session_context N'VuaTao', N'QLYKHACHHANG';
END
ELSE EXEC sp_set_session_context N'VuaTao', N'';
GO
USE QLYKHACHHANG;
GO
IF DB_NAME() <> N'QLYKHACHHANG' OR ISNULL(CAST(SESSION_CONTEXT(N'VuaTao') AS nvarchar(128)), N'') <> N'QLYKHACHHANG'
BEGIN
    PRINT N'CSDL QLYKHACHHANG: đã có sẵn hoặc không tạo được -> bỏ qua phần tạo, không thay đổi gì.';
    SET NOEXEC ON;
END
GO
-- 1. Tạo hai bảng cha trước
CREATE TABLE KHACHHANG
(
    MaKH     char(5),
    HoTen    nvarchar(25),
    NgaySinh smalldatetime,
    DiaChi   nvarchar(50),
    SoDT     varchar(15),
    NgDK     smalldatetime,
    CONSTRAINT PK_KHACHHANG PRIMARY KEY (MaKH)
);

CREATE TABLE SACH
(
    MaSach  char(5),
    TenSach nvarchar(20),
    TheLoai nvarchar(50),
    NXB     nvarchar(20),
    CONSTRAINT PK_SACH PRIMARY KEY (MaSach)
);

-- 2. Tạo bảng PHIEUMUA (phụ thuộc KHACHHANG)
CREATE TABLE PHIEUMUA
(
    MaPM      char(5),
    MaKH      char(5),
    NgayMua   smalldatetime,
    SoSachMua int,
    CONSTRAINT PK_PHIEUMUA PRIMARY KEY (MaPM),
    CONSTRAINT FK_PM_KH    FOREIGN KEY (MaKH) REFERENCES KHACHHANG(MaKH)
);

-- 3. Tạo bảng chi tiết (khóa chính ghép 2 cột, phụ thuộc SACH và PHIEUMUA)
CREATE TABLE CHITIET_PHIEUMUA
(
    MaSach char(5),
    MaPM   char(5),
    CONSTRAINT PK_CTPM      PRIMARY KEY (MaSach, MaPM),
    CONSTRAINT FK_CTPM_SACH FOREIGN KEY (MaSach) REFERENCES SACH(MaSach),
    CONSTRAINT FK_CTPM_PM   FOREIGN KEY (MaPM)   REFERENCES PHIEUMUA(MaPM)
);
GO
SET NOEXEC OFF;
GO

/* ==========================================================================
   PHẦN 1D – QLPT: QUẢN LÝ PHÒNG TRỌ (ĐỀ 101 -> 202)
   ========================================================================== */
-- Chỉ tạo khi máy chưa có QLPT; đã có thì bỏ qua đến hết phần này (SET NOEXEC ON).
IF DB_ID(N'QLPT') IS NULL
BEGIN
    CREATE DATABASE QLPT;
    EXEC sp_set_session_context N'VuaTao', N'QLPT';
END
ELSE EXEC sp_set_session_context N'VuaTao', N'';
GO
USE QLPT;
GO
IF DB_NAME() <> N'QLPT' OR ISNULL(CAST(SESSION_CONTEXT(N'VuaTao') AS nvarchar(128)), N'') <> N'QLPT'
BEGIN
    PRINT N'CSDL QLPT: đã có sẵn hoặc không tạo được -> bỏ qua phần tạo, không thay đổi gì.';
    SET NOEXEC ON;
END
GO
CREATE TABLE PHONGTRO (
    MaPT char(5), TenPT nvarchar(50), DienTich float, LoaiPT nvarchar(50),   -- LoaiPT có ở đề 201/202
    GiaPT money, TinhTrangPT nvarchar(30),
    CONSTRAINT PK_PHONGTRO PRIMARY KEY (MaPT)
);
CREATE TABLE CUDAN (
    MaCD char(5), HoTen nvarchar(50), CCCD varchar(12), DiaChi nvarchar(100),
    SoDT varchar(15), NgayThue smalldatetime, TrangThaiCD nvarchar(30),
    CONSTRAINT PK_CUDAN PRIMARY KEY (MaCD)
);
CREATE TABLE HOPDONG (
    MaHD char(5), MaCD char(5), MaPT char(5), NgayKy smalldatetime,
    NgayHetHan smalldatetime, TrangThaiHD nvarchar(30),
    CONSTRAINT PK_HOPDONG PRIMARY KEY (MaHD),
    CONSTRAINT FK_HD_CD FOREIGN KEY (MaCD) REFERENCES CUDAN(MaCD),
    CONSTRAINT FK_HD_PT FOREIGN KEY (MaPT) REFERENCES PHONGTRO(MaPT)
);
CREATE TABLE DICHVU (
    MaDV char(5), TenDV nvarchar(50), DonGia money,
    CONSTRAINT PK_DICHVU PRIMARY KEY (MaDV)
);
CREATE TABLE PHIEUTINHTIEN (
    MaPTT char(5), MaHD char(5), SoTienDichVu money, SoTienThuePT money, TongTienTT money,
    NgayTinhTien smalldatetime, TinhTrangTT nvarchar(30), PhuongThucTT nvarchar(30),
    CONSTRAINT PK_PHIEUTINHTIEN PRIMARY KEY (MaPTT),
    CONSTRAINT FK_PTT_HD FOREIGN KEY (MaHD) REFERENCES HOPDONG(MaHD)
);
CREATE TABLE CHITIETTTDV (
    MaPTT char(5), MaDV char(5), ChiSoDV float, ThanhTien money,
    CONSTRAINT PK_CHITIETTTDV PRIMARY KEY (MaPTT, MaDV),
    CONSTRAINT FK_CT_PTT FOREIGN KEY (MaPTT) REFERENCES PHIEUTINHTIEN(MaPTT),
    CONSTRAINT FK_CT_DV  FOREIGN KEY (MaDV)  REFERENCES DICHVU(MaDV)
);
GO
-- Đề 101 – Câu 2.1, 2.2
ALTER TABLE PHONGTRO ADD CONSTRAINT CK_PT_DT CHECK (DienTich BETWEEN 10 AND 50);
ALTER TABLE PHIEUTINHTIEN ADD CONSTRAINT CK_PTT_TTTT
    CHECK (TinhTrangTT IN (N'Chưa thanh toán', N'Đã thanh toán'));
-- Đề 202 – Câu 2.1, 2.2
ALTER TABLE HOPDONG ADD CONSTRAINT CK_HD_NGAY CHECK (NgayKy <= NgayHetHan);
ALTER TABLE PHONGTRO ADD CONSTRAINT CK_PT_TINHTRANG
    CHECK (TinhTrangPT IN (N'Trống', N'Đã cho thuê'));
GO
-- Đề 101 – Câu 2.3: ThanhTien = ChiSoDV * DonGia khi thêm chi tiết
CREATE TRIGGER trg_CHITIETTTDV_ThanhTien ON CHITIETTTDV
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN DICHVU dv ON i.MaDV = dv.MaDV
        WHERE i.ThanhTien <> i.ChiSoDV * dv.DonGia
    )
    BEGIN
        RAISERROR(N'Thành tiền phải bằng chỉ số dịch vụ nhân với đơn giá', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
-- Đề 202 – Câu 2.3: SoTienDichVu = SUM(ThanhTien) khi xóa chi tiết
CREATE TRIGGER trg_CHITIETTTDV_SoTienDichVu ON CHITIETTTDV
AFTER DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM PHIEUTINHTIEN ptt
        WHERE ptt.MaPTT IN (SELECT MaPTT FROM deleted)
          AND ptt.SoTienDichVu <> ISNULL(
              (SELECT SUM(ct.ThanhTien) FROM CHITIETTTDV ct WHERE ct.MaPTT = ptt.MaPTT), 0)
    )
    BEGIN
        RAISERROR(N'Số tiền dịch vụ của phiếu phải bằng tổng thành tiền các chi tiết', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
SET NOEXEC OFF;
GO

/* ==========================================================================
   PHẦN 1E – QLKB: QUẢN LÝ KHÁM BỆNH (ĐỀ 301, 302)
   ========================================================================== */
-- Chỉ tạo khi máy chưa có QLKB; đã có thì bỏ qua đến hết phần này (SET NOEXEC ON).
IF DB_ID(N'QLKB') IS NULL
BEGIN
    CREATE DATABASE QLKB;
    EXEC sp_set_session_context N'VuaTao', N'QLKB';
END
ELSE EXEC sp_set_session_context N'VuaTao', N'';
GO
USE QLKB;
GO
IF DB_NAME() <> N'QLKB' OR ISNULL(CAST(SESSION_CONTEXT(N'VuaTao') AS nvarchar(128)), N'') <> N'QLKB'
BEGIN
    PRINT N'CSDL QLKB: đã có sẵn hoặc không tạo được -> bỏ qua phần tạo, không thay đổi gì.';
    SET NOEXEC ON;
END
GO
CREATE TABLE BENHNHAN (
    MaBN char(5), HoTenBN nvarchar(50), NgaySinh smalldatetime, CCCD nvarchar(12),
    SoBHYT nvarchar(15), BHYTChiTra float, DiaChi nvarchar(100),
    CONSTRAINT PK_BENHNHAN PRIMARY KEY (MaBN)
);
CREATE TABLE BACSI (
    MaBS char(5), HoTenBS nvarchar(50), NgayBDLV smalldatetime, ChuyenKhoa nvarchar(50),
    CONSTRAINT PK_BACSI PRIMARY KEY (MaBS)
);
CREATE TABLE KHAMBENH (
    MaKB char(5), MaBN char(5), MaBS char(5), NgayKham smalldatetime,
    TrieuChung nvarchar(255), KetLuan nvarchar(255), TaiKham int,
    CONSTRAINT PK_KHAMBENH PRIMARY KEY (MaKB),
    CONSTRAINT FK_KB_BN FOREIGN KEY (MaBN) REFERENCES BENHNHAN(MaBN),
    CONSTRAINT FK_KB_BS FOREIGN KEY (MaBS) REFERENCES BACSI(MaBS)
);
CREATE TABLE THUOC (
    MaThuoc char(5), TenThuoc nvarchar(50), LoaiThuoc nvarchar(50), DVT nvarchar(20), DonGia money,
    CONSTRAINT PK_THUOC PRIMARY KEY (MaThuoc)
);
CREATE TABLE DONTHUOC (
    MaDT char(5), MaKB char(5), TriGiaDT money, BHYTChiTra float,
    NgayCapThuoc smalldatetime, TongTienTT money, TinhTrangDT nvarchar(30),
    CONSTRAINT PK_DONTHUOC PRIMARY KEY (MaDT),
    CONSTRAINT FK_DT_KB FOREIGN KEY (MaKB) REFERENCES KHAMBENH(MaKB)
);
CREATE TABLE CHITIETDT (
    MaDT char(5), MaThuoc char(5), SoLuong int, ThanhTien money,
    CONSTRAINT PK_CHITIETDT PRIMARY KEY (MaDT, MaThuoc),
    CONSTRAINT FK_CTDT_DT    FOREIGN KEY (MaDT)    REFERENCES DONTHUOC(MaDT),
    CONSTRAINT FK_CTDT_THUOC FOREIGN KEY (MaThuoc) REFERENCES THUOC(MaThuoc)
);
GO
-- Đề 301 – Câu 2.1 (cột BHYTChiTra có ở cả BENHNHAN và DONTHUOC; ghi chú không nói rõ bảng, ở đây đặt trên BENHNHAN)
ALTER TABLE BENHNHAN ADD CONSTRAINT CK_BN_BHYT CHECK (BHYTChiTra BETWEEN 0 AND 0.7);
-- Đề 301 – Câu 2.2
ALTER TABLE DONTHUOC ADD CONSTRAINT CK_DT_TINHTRANG
    CHECK (TinhTrangDT IN (N'Chưa thanh toán', N'Đã thanh toán'));
GO
-- Đề 302 – Câu 2.3: TriGiaDT = SUM(ThanhTien) khi xóa chi tiết
CREATE TRIGGER trg_CHITIETDT_TriGiaDT ON CHITIETDT
AFTER DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM DONTHUOC dt
        WHERE dt.MaDT IN (SELECT MaDT FROM deleted)
          AND dt.TriGiaDT <> ISNULL(
              (SELECT SUM(ct.ThanhTien) FROM CHITIETDT ct WHERE ct.MaDT = dt.MaDT), 0)
    )
    BEGIN
        RAISERROR(N'Trị giá đơn thuốc phải bằng tổng thành tiền các chi tiết', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO
SET NOEXEC OFF;
GO

/* ==========================================================================
   PHẦN 2 – TRUY VẤN QLBH
   ========================================================================== */
USE QLBH;
GO

-- III.1  In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quoc” sản xuất.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.2  In ra danh sách các sản phẩm (MASP, TENSP) có đơn vị tính là “cay”, ”quyen”.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.3  In ra danh sách các sản phẩm (MASP,TENSP) có mã sản phẩm bắt đầu là “B” và kết thúc là
--       “01”.
SELECT MASP, TENSP FROM SANPHAM WHERE MASP LIKE 'B%01';

-- III.4  In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quốc” sản xuất có giá từ 30.000
--       đến 40.000.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.5  In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quoc” hoặc “Thai Lan” sản xuất có
--       giá từ 30.000 đến 40.000.
SELECT MASP, TENSP FROM SANPHAM
WHERE NUOCSX IN ('Trung Quoc', 'Thai Lan')
  AND GIA BETWEEN 30000 AND 40000;

-- III.6  In ra các số hóa đơn, trị giá hóa đơn bán ra trong ngày 1/1/2007 và ngày 2/1/2007.
SELECT SOHD, TRIGIA FROM HOADON WHERE NGHD IN ('20070101', '20070102');

-- III.7  In ra các số hóa đơn, trị giá hóa đơn trong tháng 1/2007, sắp xếp theo ngày (tăng dần)
--       và trị giá của hóa đơn (giảm dần).
SELECT SOHD, TRIGIA
FROM HOADON
WHERE YEAR(NGHD) = 2007 AND MONTH(NGHD) = 1
ORDER BY NGHD ASC, TRIGIA DESC;

-- III.8  In ra danh sách các khách hàng (MAKH, HOTEN) đã mua hàng trong ngày 1/1/2007.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.9  In ra số hóa đơn, trị giá các hóa đơn do nhân viên có tên “Nguyen Van B” lập trong
--       ngày 28/10/2006.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.10  In ra danh sách các sản phẩm (MASP,TENSP) được khách hàng có tên “Nguyen Van A” mua
--       trong tháng 10/2006.
SELECT DISTINCT SP.MASP, SP.TENSP
FROM KHACHHANG KH
JOIN HOADON  HD ON KH.MAKH = HD.MAKH
JOIN CTHD    CT ON HD.SOHD = CT.SOHD
JOIN SANPHAM SP ON CT.MASP = SP.MASP
WHERE KH.HOTEN = 'Nguyen Van A'
  AND MONTH(HD.NGHD) = 10 AND YEAR(HD.NGHD) = 2006;

-- III.11  Tìm các số hóa đơn đã mua sản phẩm có mã số “BB01” hoặc “BB02”.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.12  Tìm các số hóa đơn đã mua sản phẩm có mã số “BB01” hoặc “BB02”, mỗi sản phẩm mua với
--       số lượng từ 10 đến 20.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.13  Tìm các số hóa đơn mua cùng lúc 2 sản phẩm có mã số “BB01” và “BB02”, mỗi sản phẩm
--       mua với số lượng từ 10 đến 20.
SELECT SOHD FROM CTHD WHERE MASP = 'BB01' AND SL BETWEEN 10 AND 20
INTERSECT
SELECT SOHD FROM CTHD WHERE MASP = 'BB02' AND SL BETWEEN 10 AND 20;

-- III.14  In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quoc” sản xuất hoặc các sản phẩm
--       được bán ra trong ngày 1/1/2007.
SELECT MASP, TENSP FROM SANPHAM WHERE NUOCSX = 'Trung Quoc'
UNION
SELECT SP.MASP, SP.TENSP
FROM SANPHAM SP
JOIN CTHD   CT ON SP.MASP = CT.MASP
JOIN HOADON HD ON CT.SOHD = HD.SOHD
WHERE HD.NGHD = '20070101';

-- III.15  In ra danh sách các sản phẩm (MASP,TENSP) không bán được.
-- Cách 1: NOT EXISTS (an toàn với NULL)
SELECT SP.MASP, SP.TENSP
FROM SANPHAM SP
WHERE NOT EXISTS (SELECT 1 FROM CTHD CT WHERE CT.MASP = SP.MASP);
-- Cách 2: EXCEPT
SELECT MASP, TENSP FROM SANPHAM
EXCEPT
SELECT SP.MASP, SP.TENSP FROM SANPHAM SP JOIN CTHD CT ON SP.MASP = CT.MASP;
-- Cách 3: NOT IN (an toàn vì CTHD.MASP thuộc khóa chính nên không có NULL)
SELECT MASP, TENSP FROM SANPHAM
WHERE MASP NOT IN (SELECT MASP FROM CTHD);

-- III.16  In ra danh sách các sản phẩm (MASP,TENSP) không bán được trong năm 2006.
SELECT SP.MASP, SP.TENSP
FROM SANPHAM SP
WHERE NOT EXISTS (
    SELECT 1
    FROM CTHD CT JOIN HOADON HD ON CT.SOHD = HD.SOHD
    WHERE CT.MASP = SP.MASP AND YEAR(HD.NGHD) = 2006
);

-- III.17  In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quoc” sản xuất không bán được
--       trong năm 2006.
SELECT MASP, TENSP FROM SANPHAM WHERE NUOCSX = 'Trung Quoc'
EXCEPT
SELECT SP.MASP, SP.TENSP
FROM SANPHAM SP
JOIN CTHD   CT ON SP.MASP = CT.MASP
JOIN HOADON HD ON CT.SOHD = HD.SOHD
WHERE YEAR(HD.NGHD) = 2006;

-- III.18  Tìm số hóa đơn đã mua tất cả các sản phẩm do Singapore sản xuất.
-- Cách 1: GROUP BY + HAVING COUNT(DISTINCT)
SELECT CT.SOHD
FROM CTHD CT
JOIN SANPHAM SP ON CT.MASP = SP.MASP
WHERE SP.NUOCSX = 'Singapore'
GROUP BY CT.SOHD
HAVING COUNT(DISTINCT CT.MASP) = (SELECT COUNT(*) FROM SANPHAM WHERE NUOCSX = 'Singapore');
-- Cách 2: NOT EXISTS lồng 2 lớp
SELECT HD.SOHD
FROM HOADON HD
WHERE NOT EXISTS (
    SELECT 1 FROM SANPHAM SP
    WHERE SP.NUOCSX = 'Singapore'
      AND NOT EXISTS (
          SELECT 1 FROM CTHD CT
          WHERE CT.SOHD = HD.SOHD AND CT.MASP = SP.MASP
      )
);
-- Cách 3: NOT EXISTS + EXCEPT
SELECT HD.SOHD
FROM HOADON HD
WHERE NOT EXISTS (
    SELECT MASP FROM SANPHAM WHERE NUOCSX = 'Singapore'
    EXCEPT
    SELECT MASP FROM CTHD CT WHERE CT.SOHD = HD.SOHD
);

-- III.19  Tìm số hóa đơn trong năm 2006 đã mua ít nhất tất cả các sản phẩm do Singapore sản
--       xuất.
SELECT HD.SOHD
FROM HOADON HD
JOIN CTHD    CT ON HD.SOHD = CT.SOHD
JOIN SANPHAM SP ON CT.MASP = SP.MASP
WHERE YEAR(HD.NGHD) = 2006 AND SP.NUOCSX = 'Singapore'
GROUP BY HD.SOHD
HAVING COUNT(DISTINCT CT.MASP) = (SELECT COUNT(*) FROM SANPHAM WHERE NUOCSX = 'Singapore');

-- III.20  Có bao nhiêu hóa đơn không phải của khách hàng đăng ký thành viên mua?
SELECT COUNT(*) AS SoHD_VangLai FROM HOADON WHERE MAKH IS NULL;

-- III.21  Có bao nhiêu sản phẩm khác nhau được bán ra trong năm 2006.
SELECT COUNT(DISTINCT CT.MASP) AS SoSP
FROM CTHD CT JOIN HOADON HD ON CT.SOHD = HD.SOHD
WHERE YEAR(HD.NGHD) = 2006;

-- III.22  Cho biết trị giá hóa đơn cao nhất, thấp nhất là bao nhiêu ?
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.23  Trị giá trung bình của tất cả các hóa đơn được bán ra trong năm 2006 là bao nhiêu?
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.24  Tính doanh thu bán hàng trong năm 2006.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.25  Tìm số hóa đơn có trị giá cao nhất trong năm 2006.
SELECT SOHD FROM HOADON
WHERE YEAR(NGHD) = 2006
  AND TRIGIA = (SELECT MAX(TRIGIA) FROM HOADON WHERE YEAR(NGHD) = 2006);

-- III.26  Tìm họ tên khách hàng đã mua hóa đơn có trị giá cao nhất trong năm 2006.
SELECT KH.HOTEN
FROM HOADON HD JOIN KHACHHANG KH ON HD.MAKH = KH.MAKH
WHERE YEAR(HD.NGHD) = 2006
  AND HD.TRIGIA = (SELECT MAX(TRIGIA) FROM HOADON WHERE YEAR(NGHD) = 2006);

-- III.27  In ra danh sách 3 khách hàng đầu tiên (MAKH, HOTEN) sắp xếp theo doanh số giảm dần.
SELECT TOP 3 MAKH, HOTEN FROM KHACHHANG ORDER BY DOANHSO DESC;

-- III.28  In ra danh sách các sản phẩm (MASP, TENSP) có giá bán bằng 1 trong 3 mức giá cao
--       nhất.
SELECT MASP, TENSP, GIA
FROM SANPHAM
WHERE GIA IN (SELECT DISTINCT TOP 3 GIA FROM SANPHAM ORDER BY GIA DESC);

-- III.29  In ra danh sách các sản phẩm (MASP, TENSP) do “Thai Lan” sản xuất có giá bằng 1 trong
--       3 mức giá cao nhất (của tất cả các sản phẩm).
SELECT MASP, TENSP FROM SANPHAM
WHERE NUOCSX = 'Thai Lan'
  AND GIA IN (SELECT DISTINCT TOP 3 GIA FROM SANPHAM ORDER BY GIA DESC);

-- III.30  In ra danh sách các sản phẩm (MASP, TENSP) do “Trung Quoc” sản xuất có giá bằng 1
--       trong 3 mức giá cao nhất (của sản phẩm do “Trung Quoc” sản xuất).
SELECT MASP, TENSP FROM SANPHAM
WHERE NUOCSX = 'Trung Quoc'
  AND GIA IN (SELECT DISTINCT TOP 3 GIA FROM SANPHAM
              WHERE NUOCSX = 'Trung Quoc' ORDER BY GIA DESC);

-- III.31  * In ra danh sách khách hàng nằm trong 3 hạng cao nhất (xếp hạng theo doanh số).
SELECT MAKH, HOTEN FROM KHACHHANG
WHERE DOANHSO IN (SELECT DISTINCT TOP 3 DOANHSO FROM KHACHHANG ORDER BY DOANHSO DESC);

-- III.32  Tính tổng số sản phẩm do “Trung Quoc” sản xuất.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.33  Tính tổng số sản phẩm của từng nước sản xuất.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.34  Với từng nước sản xuất, tìm giá bán cao nhất, thấp nhất, trung bình của các sản phẩm.
SELECT NUOCSX, MAX(GIA) AS GiaCaoNhat, MIN(GIA) AS GiaThapNhat, AVG(GIA) AS GiaTB
FROM SANPHAM
GROUP BY NUOCSX;

-- III.35  Tính doanh thu bán hàng mỗi ngày.
SELECT NGHD, SUM(TRIGIA) AS DOANHTHU FROM HOADON GROUP BY NGHD;

-- III.36  Tính tổng số lượng của từng sản phẩm bán ra trong tháng 10/2006.
SELECT CT.MASP, SUM(CT.SL) AS TONGSL
FROM CTHD CT JOIN HOADON HD ON CT.SOHD = HD.SOHD
WHERE MONTH(HD.NGHD) = 10 AND YEAR(HD.NGHD) = 2006
GROUP BY CT.MASP;

-- III.37  Tính doanh thu bán hàng của từng tháng trong năm 2006.
SELECT MONTH(NGHD) AS THANG, SUM(TRIGIA) AS DOANHTHU
FROM HOADON
WHERE YEAR(NGHD) = 2006
GROUP BY MONTH(NGHD);
-- Ví dụ trong C06 có thêm: HAVING SUM(TRIGIA) > 1000000 (chỉ lấy tháng doanh thu trên 1 triệu)

-- III.38  Tìm hóa đơn có mua ít nhất 4 sản phẩm khác nhau.
SELECT SOHD FROM CTHD
GROUP BY SOHD
HAVING COUNT(DISTINCT MASP) >= 4;

-- III.39  Tìm hóa đơn có mua 3 sản phẩm do “Viet Nam” sản xuất (3 sản phẩm khác nhau).
SELECT CT.SOHD
FROM CTHD CT JOIN SANPHAM SP ON CT.MASP = SP.MASP
WHERE SP.NUOCSX = 'Viet Nam'
GROUP BY CT.SOHD
HAVING COUNT(DISTINCT CT.MASP) = 3;   -- hiểu đề là "ít nhất 3" thì dùng >= 3

-- III.40  Tìm khách hàng (MAKH, HOTEN) có số lần mua hàng nhiều nhất.
-- Cách 1: TOP 1 WITH TIES
SELECT TOP 1 WITH TIES KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
GROUP BY KH.MAKH, KH.HOTEN
ORDER BY COUNT(*) DESC;
-- Cách 2: >= ALL
SELECT KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
GROUP BY KH.MAKH, KH.HOTEN
HAVING COUNT(*) >= ALL (SELECT COUNT(*) FROM HOADON WHERE MAKH IS NOT NULL GROUP BY MAKH);
-- Cách 3: = MAX trên bảng dẫn xuất
SELECT KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
GROUP BY KH.MAKH, KH.HOTEN
HAVING COUNT(*) = (
    SELECT MAX(SL)
    FROM (SELECT COUNT(*) AS SL FROM HOADON WHERE MAKH IS NOT NULL GROUP BY MAKH) AS T
);

-- III.41  Tháng mấy trong năm 2006, doanh số bán hàng cao nhất ?
SELECT TOP 1 WITH TIES MONTH(NGHD) AS THANG
FROM HOADON
WHERE YEAR(NGHD) = 2006
GROUP BY MONTH(NGHD)
ORDER BY SUM(TRIGIA) DESC;

-- III.42  Tìm sản phẩm (MASP, TENSP) có tổng số lượng bán ra thấp nhất trong năm 2006.
-- Chỉ xét sản phẩm CÓ bán; muốn tính cả sản phẩm bán 0 cái thì dùng LEFT JOIN và ISNULL(SUM(SL), 0)
SELECT TOP 1 WITH TIES SP.MASP, SP.TENSP
FROM SANPHAM SP
JOIN CTHD   CT ON SP.MASP = CT.MASP
JOIN HOADON HD ON CT.SOHD = HD.SOHD
WHERE YEAR(HD.NGHD) = 2006
GROUP BY SP.MASP, SP.TENSP
ORDER BY SUM(CT.SL) ASC;

-- III.43  *Mỗi nước sản xuất, tìm sản phẩm (MASP,TENSP) có giá bán cao nhất.
SELECT S1.NUOCSX, S1.MASP, S1.TENSP, S1.GIA
FROM SANPHAM S1
WHERE S1.GIA = (SELECT MAX(S2.GIA) FROM SANPHAM S2 WHERE S2.NUOCSX = S1.NUOCSX);

-- III.44  Tìm nước sản xuất sản xuất ít nhất 3 sản phẩm có giá bán khác nhau.
SELECT NUOCSX FROM SANPHAM GROUP BY NUOCSX HAVING COUNT(DISTINCT GIA) >= 3;

-- III.45  *Trong 10 khách hàng có doanh số cao nhất, tìm khách hàng có số lần mua hàng nhiều
--       nhất.
SELECT TOP 1 WITH TIES KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
WHERE KH.MAKH IN (SELECT TOP 10 MAKH FROM KHACHHANG ORDER BY DOANHSO DESC)
GROUP BY KH.MAKH, KH.HOTEN
ORDER BY COUNT(*) DESC;
GO

/* ==========================================================================
   PHẦN 3 – TRUY VẤN QLGIAOVU
   ========================================================================== */
USE QLGIAOVU;
GO

-- III.1  In ra danh sách (mã học viên, họ tên, ngày sinh, mã lớp) lớp trưởng của các lớp.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.2  In ra bảng điểm khi thi (mã học viên, họ tên , lần thi, điểm số) môn CTRR của lớp
--       “K12”, sắp xếp theo tên, họ học viên.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.3  In ra danh sách những học viên (mã học viên, họ tên) và những môn học mà học viên đó
--       thi lần thứ nhất đã đạt.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.4  In ra danh sách học viên (mã học viên, họ tên) của lớp “K11” thi môn CTRR không đạt (ở
--       lần thi 1).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.5  * Danh sách học viên (mã học viên, họ tên) của lớp “K” thi môn CTRR không đạt (ở tất
--       cả các lần thi).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.6  Tìm tên những môn học mà giáo viên có tên “Tran Tam Thanh” dạy trong học kỳ 1 năm
--       2006.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.7  Tìm những môn học (mã môn học, tên môn học) mà giáo viên chủ nhiệm lớp “K11” dạy trong
--       học kỳ 1 năm 2006.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.8  Tìm họ tên lớp trưởng của các lớp mà giáo viên có tên “Nguyen To Lan” dạy môn “Co So
--       Du Lieu”.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.9  In ra danh sách những môn học (mã môn học, tên môn học) phải học liền trước môn “Co So
--       Du Lieu”.
SELECT MH_TRUOC.MAMH, MH_TRUOC.TENMH
FROM DIEUKIEN DK
JOIN MONHOC MH_SAU   ON DK.MAMH       = MH_SAU.MAMH
JOIN MONHOC MH_TRUOC ON DK.MAMH_TRUOC = MH_TRUOC.MAMH
WHERE MH_SAU.TENMH = 'Co So Du Lieu';

-- III.10  Môn “Cau Truc Roi Rac” là môn bắt buộc phải học liền trước những môn học (mã môn học,
--       tên môn học) nào.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.11  Tìm họ tên giáo viên dạy môn CTRR cho cả hai lớp “K11” và “K12” trong cùng học kỳ 1
--       năm 2006.
SELECT GV.HOTEN FROM GIAOVIEN GV JOIN GIANGDAY GD ON GV.MAGV = GD.MAGV
WHERE GD.MAMH = 'CTRR' AND GD.MALOP = 'K11' AND GD.HOCKY = 1 AND GD.NAM = 2006
INTERSECT
SELECT GV.HOTEN FROM GIAOVIEN GV JOIN GIANGDAY GD ON GV.MAGV = GD.MAGV
WHERE GD.MAMH = 'CTRR' AND GD.MALOP = 'K12' AND GD.HOCKY = 1 AND GD.NAM = 2006;

-- III.12  Tìm những học viên (mã học viên, họ tên) thi không đạt môn CSDL ở lần thi thứ 1 nhưng
--       chưa thi lại môn này.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.13  Tìm giáo viên (mã giáo viên, họ tên) không được phân công giảng dạy bất kỳ môn học
--       nào.
SELECT GV.MAGV, GV.HOTEN
FROM GIAOVIEN GV
WHERE NOT EXISTS (SELECT 1 FROM GIANGDAY GD WHERE GD.MAGV = GV.MAGV);

-- III.14  Tìm giáo viên (mã giáo viên, họ tên) không được phân công giảng dạy bất kỳ môn học
--       nào thuộc khoa giáo viên đó phụ trách.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.15  Tìm họ tên các học viên thuộc lớp “K11” thi một môn bất kỳ quá 3 lần vẫn “Khong dat”
--       hoặc thi lần thứ 2 môn CTRR được 5 điểm.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.16  Tìm họ tên giáo viên dạy môn CTRR cho ít nhất hai lớp trong cùng một học kỳ của một
--       năm học.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.17  Danh sách học viên và điểm thi môn CSDL (chỉ lấy điểm của lần thi sau cùng).
SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN, KQ.DIEM
FROM HOCVIEN HV
JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
WHERE KQ.MAMH = 'CSDL'
  AND KQ.LANTHI = (SELECT MAX(K2.LANTHI) FROM KETQUATHI K2
                   WHERE K2.MAHV = KQ.MAHV AND K2.MAMH = KQ.MAMH);

-- III.18  Danh sách học viên và điểm thi môn “Co So Du Lieu” (chỉ lấy điểm cao nhất của các lần
--       thi).
SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN, MAX(KQ.DIEM) AS DiemCaoNhat
FROM HOCVIEN HV
JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
JOIN MONHOC    MH ON KQ.MAMH = MH.MAMH
WHERE MH.TENMH = 'Co So Du Lieu'
GROUP BY HV.MAHV, HV.HO, HV.TEN;

-- III.19  Khoa nào (mã khoa, tên khoa) được thành lập sớm nhất.
SELECT TOP 1 WITH TIES MAKHOA, TENKHOA FROM KHOA ORDER BY NGTLAP ASC;

-- III.20  Có bao nhiêu giáo viên có học hàm là “GS” hoặc “PGS”.
SELECT COUNT(*) AS SOGV FROM GIAOVIEN WHERE HOCHAM IN ('GS', 'PGS');

-- III.21  Thống kê có bao nhiêu giáo viên có học vị là “CN”, “KS”, “Ths”, “TS”, “PTS” trong mỗi
--       khoa.
SELECT MAKHOA, HOCVI, COUNT(*) AS SOGV FROM GIAOVIEN GROUP BY MAKHOA, HOCVI;

-- III.22  Mỗi môn học thống kê số lượng học viên theo kết quả (đạt và không đạt).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.23  Tìm giáo viên (mã giáo viên, họ tên) là giáo viên chủ nhiệm của một lớp, đồng thời
--       dạy cho lớp đó ít nhất một môn học.
SELECT DISTINCT GV.MAGV, GV.HOTEN
FROM GIAOVIEN GV
JOIN LOP L       ON L.MAGVCN = GV.MAGV
JOIN GIANGDAY GD ON GD.MALOP = L.MALOP AND GD.MAGV = GV.MAGV;

-- III.24  Tìm họ tên lớp trưởng của lớp có sỉ số cao nhất.
SELECT HV.HO + ' ' + HV.TEN AS HOTEN
FROM LOP L JOIN HOCVIEN HV ON L.TRGLOP = HV.MAHV
WHERE L.SISO = (SELECT MAX(SISO) FROM LOP);

-- III.25  * Tìm họ tên những LOPTRG thi không đạt quá 3 môn (mỗi môn đều thi không đạt ở tất cả
--       các lần thi).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.26  Tìm học viên (mã học viên, họ tên) có số môn đạt điểm 9,10 nhiều nhất.
SELECT TOP 1 WITH TIES HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
WHERE KQ.DIEM >= 9
GROUP BY HV.MAHV, HV.HO, HV.TEN
ORDER BY COUNT(DISTINCT KQ.MAMH) DESC;

-- III.27  Trong từng lớp, tìm học viên (mã học viên, họ tên) có số môn đạt điểm 9,10 nhiều
--       nhất.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.28  Trong từng học kỳ của từng năm, mỗi giáo viên phân công dạy bao nhiêu môn học, bao
--       nhiêu lớp.
SELECT HOCKY, NAM, MAGV,
       COUNT(DISTINCT MAMH)  AS SOMON,
       COUNT(DISTINCT MALOP) AS SOLOP
FROM GIANGDAY
GROUP BY HOCKY, NAM, MAGV;

-- III.29  Trong từng học kỳ của từng năm, tìm giáo viên (mã giáo viên, họ tên) giảng dạy nhiều
--       nhất.
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.30  Tìm môn học (mã môn học, tên môn học) có nhiều học viên thi không đạt (ở lần thi thứ
--       1) nhất.
SELECT TOP 1 WITH TIES MH.MAMH, MH.TENMH
FROM MONHOC MH JOIN KETQUATHI KQ ON MH.MAMH = KQ.MAMH
WHERE KQ.LANTHI = 1 AND KQ.KQUA = 'Khong Dat'
GROUP BY MH.MAMH, MH.TENMH
ORDER BY COUNT(*) DESC;

-- III.31  Tìm học viên (mã học viên, họ tên) thi môn nào cũng đạt (chỉ xét lần thi thứ 1).
-- PHỦ ĐỊNH: trong các môn đã thi, không môn nào trượt ở lần 1
-- Cách 1: NOT EXISTS
SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
FROM HOCVIEN HV
WHERE EXISTS     (SELECT * FROM KETQUATHI WHERE MAHV = HV.MAHV AND LANTHI = 1)
  AND NOT EXISTS (SELECT * FROM KETQUATHI WHERE MAHV = HV.MAHV AND LANTHI = 1
                                            AND KQUA = 'Khong Dat');
-- Cách 2: EXCEPT
SELECT DISTINCT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
WHERE KQ.LANTHI = 1
EXCEPT
SELECT HV.MAHV, HV.HO + ' ' + HV.TEN
FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
WHERE KQ.LANTHI = 1 AND KQ.KQUA = 'Khong Dat';

-- III.32  * Tìm học viên (mã học viên, họ tên) thi môn nào cũng đạt (chỉ xét lần thi sau cùng).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.33  * Tìm học viên (mã học viên, họ tên) đã thi tất cả các môn đều đạt (chỉ xét lần thi
--       thứ 1).
-- PHÉP CHIA: số môn đạt ở lần 1 = tổng số môn trong MONHOC
SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
WHERE KQ.LANTHI = 1 AND KQ.KQUA = 'Dat'
GROUP BY HV.MAHV, HV.HO, HV.TEN
HAVING COUNT(DISTINCT KQ.MAMH) = (SELECT COUNT(*) FROM MONHOC);

-- III.34  * Tìm học viên (mã học viên, họ tên) đã thi tất cả các môn đều đạt (chỉ xét lần thi
--       sau cùng).
-- >>> Chưa có lời giải trong vault – viết bài của bạn vào đây:


-- III.35  ** Tìm học viên (mã học viên, họ tên) có điểm thi cao nhất trong từng môn (lấy điểm ở
--       lần thi sau cùng).
WITH LANCUOI AS (
    SELECT * FROM KETQUATHI K
    WHERE LANTHI = (SELECT MAX(LANTHI) FROM KETQUATHI
                    WHERE MAHV = K.MAHV AND MAMH = K.MAMH)
)
SELECT L.MAMH, HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN, L.DIEM
FROM LANCUOI L JOIN HOCVIEN HV ON L.MAHV = HV.MAHV
WHERE L.DIEM = (SELECT MAX(DIEM) FROM LANCUOI L2 WHERE L2.MAMH = L.MAMH);
GO

/* ==========================================================================
   PHẦN 4 – TRUY VẤN ĐỀ THI QLPT
   ========================================================================== */
USE QLPT;
GO
-- QLPT chưa có dữ liệu mẫu trong vault nên các câu dưới đây chạy được nhưng trả về 0 dòng.

-- Đề 201 – Câu 3.2: phòng không gác xép có hợp đồng ký năm 2024 NHƯNG chưa có phiếu nào
--                   trên 4.000.000 thanh toán bằng chuyển khoản
SELECT pt.MaPT, pt.TenPT FROM PHONGTRO pt JOIN HOPDONG hd ON pt.MaPT = hd.MaPT
WHERE pt.LoaiPT = N'Không gác xép' AND YEAR(hd.NgayKy) = 2024
EXCEPT
SELECT pt.MaPT, pt.TenPT FROM PHONGTRO pt
  JOIN HOPDONG hd ON pt.MaPT = hd.MaPT
  JOIN PHIEUTINHTIEN ptt ON hd.MaHD = ptt.MaHD
WHERE pt.LoaiPT = N'Không gác xép' AND YEAR(hd.NgayKy) = 2024
  AND ptt.TongTienTT > 4000000 AND ptt.PhuongThucTT = N'Chuyển khoản';

-- Đề 101 – Câu 3.3: phiếu tính tiền năm 2024 có TẤT CẢ dịch vụ đơn giá <= 150.000
SELECT ptt.MaPTT, ptt.MaHD
FROM PHIEUTINHTIEN ptt
JOIN CHITIETTTDV ct ON ptt.MaPTT = ct.MaPTT
JOIN DICHVU      dv ON ct.MaDV   = dv.MaDV
WHERE YEAR(ptt.NgayTinhTien) = 2024 AND dv.DonGia <= 150000
GROUP BY ptt.MaPTT, ptt.MaHD
HAVING COUNT(DISTINCT ct.MaDV) = (SELECT COUNT(*) FROM DICHVU WHERE DonGia <= 150000);

-- Đề 101 – Câu 3.4: VỚI MỖI hợp đồng, đếm số phiếu đã thanh toán bằng chuyển khoản năm 2024 (kể cả 0)
SELECT hd.MaHD, hd.MaCD, COUNT(ptt.MaPTT) AS SoLuong
FROM HOPDONG hd
LEFT JOIN PHIEUTINHTIEN ptt
       ON hd.MaHD = ptt.MaHD
      AND ptt.TinhTrangTT  = N'Đã thanh toán'
      AND ptt.PhuongThucTT = N'Chuyển khoản'
      AND YEAR(ptt.NgayTinhTien) = 2024
GROUP BY hd.MaHD, hd.MaCD;

-- C11 – Lỗi 1: với mỗi phòng, số hợp đồng ký năm 2024, kể cả phòng chưa ký hợp đồng nào
SELECT pt.MaPT, COUNT(hd.MaHD) AS SoHD
FROM PHONGTRO pt
LEFT JOIN HOPDONG hd
       ON pt.MaPT = hd.MaPT AND YEAR(hd.NgayKy) = 2024
GROUP BY pt.MaPT;
GO

/* ==========================================================================
   PHẦN 5 – VÍ DỤ THÊM TRONG BÀI GIẢNG
   ========================================================================== */
USE QLBH;
GO
-- C06 – Rẽ nhánh với CASE WHEN
SELECT MAKH, HOTEN, DOANHSO,
       CASE
           WHEN DOANHSO >= 10000000 THEN N'VIP'
           WHEN DOANHSO >= 1000000  THEN N'Thân thiết'
           ELSE N'Thường'
       END AS HangKhachHang
FROM KHACHHANG;

-- C06 §4.3 – LEFT JOIN: số hóa đơn năm 2007 của từng nhân viên, kể cả nhân viên có 0 hóa đơn
SELECT nv.MANV, COUNT(hd.SOHD) AS SoHD_2007
FROM NHANVIEN nv
LEFT JOIN HOADON hd
       ON nv.MANV = hd.MANV
      AND YEAR(hd.NGHD) = 2007
GROUP BY nv.MANV;

-- C06 §6.1 – Truy vấn con độc lập: sản phẩm có giá cao hơn giá trung bình
SELECT MASP, TENSP, GIA
FROM SANPHAM
WHERE GIA > (SELECT AVG(GIA) FROM SANPHAM);

-- C11 – Lỗi 3 (nhân dòng khi JOIN): gom CTHD theo từng hóa đơn trước rồi mới JOIN
SELECT kh.MAKH, kh.HOTEN,
       ISNULL(SUM(hd.TRIGIA), 0) AS TongTriGia,
       ISNULL(SUM(x.SL_HD), 0)   AS TongSL
FROM KHACHHANG kh
LEFT JOIN HOADON hd ON kh.MAKH = hd.MAKH
LEFT JOIN (
    SELECT SOHD, SUM(SL) AS SL_HD
    FROM CTHD
    GROUP BY SOHD
) x ON hd.SOHD = x.SOHD
GROUP BY kh.MAKH, kh.HOTEN;

/* CÁC CÂU SAI CỐ Ý trong bài giảng – giữ lại để đối chiếu, không chạy:
   - Luôn ra 0 dòng (một dòng chỉ có 1 MASP), phải dùng INTERSECT:
       SELECT SOHD FROM CTHD WHERE MASP = 'BB01' AND MASP = 'BB02';
   - Ra 0 dòng vì HOADON.MAKH có NULL, phải dùng NOT EXISTS:
       SELECT MAKH, HOTEN FROM KHACHHANG WHERE MAKH NOT IN (SELECT MAKH FROM HOADON);
   - Sai cú pháp, ADD không đi với COLUMN:
       ALTER TABLE SANPHAM ADD COLUMN GHICHU varchar(20);
*/
GO
