---
tags: [csdl, csdl-mau, qlgv]
nguon: "[[QlyGiaovu_Cauhoi.pdf]], Lab04/qlygiaovu_buoi4.sql"
---

# CSDL Quản lý giáo vụ (QLGV)

## Lược đồ và tân từ

| Quan hệ                                                                                   | Tân từ                                                                                 |
| ----------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| **HOCVIEN**(<u>MAHV</u>, HO, TEN, NGSINH, GIOITINH, NOISINH, MALOP)                        | Học viên thuộc một lớp.                                                                |
| **LOP**(<u>MALOP</u>, TENLOP, TRGLOP, SISO, MAGVCN)                                        | Lớp trưởng (`TRGLOP` = mã học viên), sĩ số, giáo viên chủ nhiệm.                       |
| **KHOA**(<u>MAKHOA</u>, TENKHOA, NGTLAP, TRGKHOA)                                          | Trưởng khoa là một giáo viên thuộc khoa.                                               |
| **MONHOC**(<u>MAMH</u>, TENMH, TCLT, TCTH, MAKHOA)                                         | Tín chỉ lý thuyết / thực hành, khoa phụ trách.                                         |
| **DIEUKIEN**(<u>MAMH, MAMH_TRUOC</u>)                                                      | Môn học phải học trước.                                                                |
| **GIAOVIEN**(<u>MAGV</u>, HOTEN, HOCVI, HOCHAM, GIOITINH, NGSINH, NGVL, HESO, MUCLUONG, MAKHOA) | Giáo viên thuộc một khoa.                                                       |
| **GIANGDAY**(<u>MALOP, MAMH</u>, MAGV, HOCKY, NAM, TUNGAY, DENNGAY)                        | Phân công: lớp nào học môn gì do ai dạy, học kỳ nào.                                   |
| **KETQUATHI**(<u>MAHV, MAMH, LANTHI</u>, NGTHI, DIEM, KQUA)                                | Kết quả thi từng lần.                                                                  |

```mermaid
erDiagram
    KHOA     ||--o{ GIAOVIEN : "có"
    GIAOVIEN |o--o| KHOA     : "làm trưởng khoa"
    KHOA     ||--o{ MONHOC   : "phụ trách"
    LOP      ||--o{ HOCVIEN  : "gồm"
    HOCVIEN  |o--o| LOP      : "làm lớp trưởng"
    GIAOVIEN ||--o{ LOP      : "chủ nhiệm"
    MONHOC   ||--o{ DIEUKIEN : "môn sau"
    MONHOC   ||--o{ DIEUKIEN : "môn trước"
    LOP      ||--o{ GIANGDAY : ""
    MONHOC   ||--o{ GIANGDAY : ""
    GIAOVIEN ||--o{ GIANGDAY : "dạy"
    HOCVIEN  ||--o{ KETQUATHI : "thi"
    MONHOC   ||--o{ KETQUATHI : ""
```

> [!warning] Tham chiếu vòng
> `LOP.TRGLOP → HOCVIEN` và `HOCVIEN.MALOP → LOP`; `KHOA.TRGKHOA → GIAOVIEN` và `GIAOVIEN.MAKHOA → KHOA`.
> → Tạo **tất cả bảng trước (chỉ PK)**, sau đó mới `ALTER TABLE … ADD CONSTRAINT … FOREIGN KEY`. Khi nhập dữ liệu, có thể phải `NOCHECK CONSTRAINT` tạm thời hoặc nhập NULL rồi UPDATE sau.

## Script tạo bảng
```sql
CREATE DATABASE QLGIAOVU;
GO
USE QLGIAOVU;
GO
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
```

## Đặc điểm dữ liệu mẫu
- 3 lớp `K11, K12, K13`; học viên mã dạng `K1101` (3 ký tự mã lớp + 2 số thứ tự).
- 15 giáo viên `GV01–GV15`; các khoa: KHMT, HTTT, CNPM, MTT, KTMT.
- Mã môn: `THDC, CTRR, CSDL, CTDLGT, PTTKTT, DHMT, KTMT, LTHDT, PTTKHTTT, …`. Tên môn **không dấu**, VD `'Co So Du Lieu'`.
- `KQUA` có giá trị `'Dat'` / `'Khong Dat'`.
- Tiên quyết (DIEUKIEN): CSDL ← CTRR, CTDLGT; CTDLGT ← THDC; PTTKHTTT ← CSDL…

## Kỹ thuật đặc trưng của QLGV
- **Họ tên** ghép: `HO + ' ' + TEN AS HOTEN`; sắp xếp "theo tên, họ" → `ORDER BY TEN, HO`.
- **Lần thi sau cùng**: `LANTHI = (SELECT MAX(LANTHI) … tương quan)` → [[C06 - SQL - Truy vấn dữ liệu#10. Mẫu "lần thi sau cùng" (QLGV)]].
- **Tự kết** trên `DIEUKIEN` với 2 bí danh `MONHOC`.

Bài tập: [[Bài tập QLGV]] · 🏠 [[Trang chủ]]
