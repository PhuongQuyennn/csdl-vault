---
tags: [csdl, thuc-hanh, lab01, ddl, dml]
nguon: "[[Lab01-CSDL.pptx]] – Trương Minh Châu, IT004 UIT"
---

# Lab01 – MS SQL Server, DDL và DML

> [!info] Nội dung buổi thực hành
> 1. Cài đặt SQL Server & SSMS → [[Cài đặt SQL Server và SSMS]]
> 2. Chọn kiểu dữ liệu và tạo cấu trúc CSDL (DDL)
> 3. Tạo ràng buộc toàn vẹn (`PK`, `FK`, `CHECK`)
> 4. Nhập liệu, sao chép và cập nhật dữ liệu (DML)
>
> 📖 Lý thuyết đầy đủ & giải thích chi tiết từng lệnh: [[C05 - SQL - DDL và DML]] · Slide gốc: `99 Tài liệu gốc/Lab01-CSDL.pptx`.

---

## Yêu cầu 1 – CSDL Quản lý khách hàng (mua sách)

### Đề bài & Lược đồ
Tạo CSDL `QLYKHACHHANG` gồm 4 bảng sau (khóa chính **in đậm**):

| Quan hệ | Thuộc tính & Kiểu dữ liệu |
| --- | --- |
| `KHACHHANG` | **MaKH** `char(5)`, `HoTen` `nvarchar(25)`, `NgaySinh` `smalldatetime`, `DiaChi` `nvarchar(50)`, `SoDT` `varchar(15)`, `NgDK` `smalldatetime` |
| `SACH` | **MaSach** `char(5)`, `TenSach` `nvarchar(20)`, `TheLoai` `nvarchar(50)`, `NXB` `nvarchar(20)` |
| `PHIEUMUA` | **MaPM** `char(5)`, `MaKH` `char(5)`, `NgayMua` `smalldatetime`, `SoSachMua` `int` |
| `CHITIET_PHIEUMUA` | **MaSach** `char(5)`, **MaPM** `char(5)` |

```mermaid
erDiagram
    KHACHHANG ||--o{ PHIEUMUA : "lập (1-n)"
    PHIEUMUA  ||--|{ CHITIET_PHIEUMUA : "gồm"
    SACH      ||--o{ CHITIET_PHIEUMUA : "có trong"
```

### Phân tích thứ tự tạo bảng trước khi code
- **Các khóa ngoại:**
  - `PHIEUMUA.MaKH` → `KHACHHANG(MaKH)`
  - `CHITIET_PHIEUMUA.MaSach` → `SACH(MaSach)`
  - `CHITIET_PHIEUMUA.MaPM` → `PHIEUMUA(MaPM)`
- **Thứ tự tạo bảng (nếu khai báo FK ngay trong `CREATE TABLE`):** Tạo 2 bảng cha độc lập `KHACHHANG`, `SACH` trước → tạo `PHIEUMUA` → cuối cùng mới tạo `CHITIET_PHIEUMUA`. *(Hoặc tạo hết 4 bảng chỉ có PK trước rồi `ALTER TABLE` thêm FK sau — xem chiến thuật ở [[C05 - SQL - DDL và DML]].)*

### Lời giải (file `yeucau1.sql`)
```sql
CREATE DATABASE QLYKHACHHANG;
GO
USE QLYKHACHHANG;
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
```

---

## Yêu cầu 2 – Quản lý bán hàng (QLBH)

- **Phần I:** Câu 1 → Câu 10 (Tạo bảng, `ALTER TABLE`, ràng buộc `CHECK`)
- **Phần II:** Câu 1 → Câu 5 (Nhập dữ liệu, `SELECT INTO`, `UPDATE`)
- Đề đầy đủ: [[Bài tập QLBH]] · Lược đồ & script tạo bảng Câu I.1: [[QLBH - Quản lý bán hàng]].

> [!tip] Trình tự chạy trên SSMS để không bao giờ bị lỗi
> 1. `CREATE DATABASE QLBH; GO USE QLBH; GO`
> 2. Chạy Câu I.1 tạo 5 bảng (`KHACHHANG, NHANVIEN, SANPHAM, HOADON, CTHD`) và nối khóa ngoại.
> 3. Chạy Câu I.2 → I.10 (`ALTER TABLE` và `CHECK`).
> 4. Chạy `SET DATEFORMAT dmy;` rồi `INSERT` dữ liệu mẫu (Phần II.1) theo đúng thứ tự: **bảng cha trước (`KHACHHANG, NHANVIEN, SANPHAM`) → `HOADON` → `CTHD`**.
> 5. Chạy Phần II.2 → II.5 trên hai bảng bản sao `SANPHAM1`, `KHACHHANG1`.

### Lời giải Phần I (câu 2 → 10)
```sql
-- I.2  Thêm cột GHICHU cho SANPHAM (lưu ý: ADD KHÔNG có chữ COLUMN)
ALTER TABLE SANPHAM ADD GHICHU varchar(20);

-- I.3  Thêm cột LOAIKH kiểu tinyint cho KHACHHANG
ALTER TABLE KHACHHANG ADD LOAIKH tinyint;

-- I.4  Đổi kiểu dữ liệu GHICHU thành varchar(100) (ALTER COLUMN bắt buộc có COLUMN)
ALTER TABLE SANPHAM ALTER COLUMN GHICHU varchar(100);

-- I.5  Xóa cột GHICHU khỏi SANPHAM (DROP COLUMN bắt buộc có COLUMN)
ALTER TABLE SANPHAM DROP COLUMN GHICHU;

-- I.6  Để LOAIKH lưu được chữ ('Vang lai', 'Thuong xuyen', 'Vip') -> đổi từ tinyint sang varchar
ALTER TABLE KHACHHANG ALTER COLUMN LOAIKH varchar(20);

-- I.7  Đơn vị tính chỉ thuộc 5 giá trị cho phép
ALTER TABLE SANPHAM ADD CONSTRAINT CK_SP_DVT
    CHECK (DVT IN ('cay', 'hop', 'cai', 'quyen', 'chuc'));

-- I.8  Giá bán từ 500 đồng trở lên
ALTER TABLE SANPHAM ADD CONSTRAINT CK_SP_GIA
    CHECK (GIA >= 500);

-- I.9  Mỗi lần mua ít nhất 1 sản phẩm
ALTER TABLE CTHD ADD CONSTRAINT CK_CTHD_SL
    CHECK (SL >= 1);

-- I.10 Ngày đăng ký thành viên phải lớn hơn ngày sinh (CHECK liên thuộc tính trên 1 dòng)
ALTER TABLE KHACHHANG ADD CONSTRAINT CK_KH_NGDK
    CHECK (NGDK > NGSINH);
```

### Lời giải Phần II (câu 2 → 5)
```sql
-- II.2 Sao chép toàn bộ cấu trúc cột và dữ liệu sang bảng mới để thực hành UPDATE an toàn
--      (Lưu ý: SELECT INTO không chép PK, FK hay CHECK)
SELECT * INTO SANPHAM1   FROM SANPHAM;
SELECT * INTO KHACHHANG1 FROM KHACHHANG;

-- II.3 Tăng 5% giá cho sản phẩm Thái Lan (tăng 5% -> nhân 1.05)
UPDATE SANPHAM1
SET GIA = GIA * 1.05
WHERE NUOCSX = 'Thai Lan';

-- II.4 Giảm 5% giá cho sản phẩm Trung Quốc có giá <= 10.000 (giảm 5% -> nhân 0.95)
UPDATE SANPHAM1
SET GIA = GIA * 0.95
WHERE NUOCSX = 'Trung Quoc' AND GIA <= 10000;

-- II.5 Xếp loại 'Vip' cho 2 nhóm khách hàng (luôn đóng ngoặc khi kết hợp AND với OR)
UPDATE KHACHHANG1
SET LOAIKH = 'Vip'
WHERE (NGDK <  '20070101' AND DOANHSO >= 10000000)
   OR (NGDK >= '20070101' AND DOANHSO >= 2000000);
```

> [!warning] 4 lỗi hay gặp nhất khi làm Lab01 trên SSMS
> 1. **Quên `USE QLBH;`**: Bảng tạo nhầm vào CSDL `master`.
> 2. **Tạo bảng con trước bảng cha** khi đặt `FOREIGN KEY` ngay trong `CREATE TABLE`.
> 3. **Nhập ngày `dd/mm/yyyy` mà quên `SET DATEFORMAT dmy;`**: Báo lỗi *conversion of a varchar data type to a smalldatetime data type resulted in an out-of-range value*.
> 4. **Thêm `CHECK` sau khi bảng đã lỡ chứa dữ liệu vi phạm**: SQL Server sẽ từ chối thêm ràng buộc → phải sửa sạch dữ liệu sai trước.

---
⬅️ [[Cài đặt SQL Server và SSMS]] · ➡️ [[Lab - Trigger trong SQL Server]] · 🏠 [[Trang chủ]]
