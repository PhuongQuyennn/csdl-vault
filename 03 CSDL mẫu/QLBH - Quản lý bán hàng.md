---
tags: [csdl, csdl-mau, qlbh]
nguon: "[[QlyBanHang_Cauhoi.pdf]], [[Du lieuQLBH.xlsx]], qlybh_DDL01.sql"
---

# CSDL Quản lý bán hàng (QLBH)

## Lược đồ và tân từ

| Quan hệ                                                         | Tân từ                                                                                                    |
| --------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| **KHACHHANG**(<u>MAKH</u>, HOTEN, DCHI, SODT, NGSINH, DOANHSO, NGDK) | Khách hàng thành viên; `DOANHSO` = tổng trị giá các hóa đơn của khách hàng đó.                         |
| **NHANVIEN**(<u>MANV</u>, HOTEN, NGVL, SODT)                     | Nhân viên bán hàng, ngày vào làm.                                                                         |
| **SANPHAM**(<u>MASP</u>, TENSP, DVT, NUOCSX, GIA)                | Sản phẩm, đơn vị tính, nước sản xuất, giá bán.                                                            |
| **HOADON**(<u>SOHD</u>, NGHD, MAKH, MANV, TRIGIA)                | Hóa đơn; `MAKH` chỉ có **nếu là khách hàng thành viên** (khách vãng lai → NULL).                           |
| **CTHD**(<u>SOHD, MASP</u>, SL)                                  | Chi tiết: hóa đơn gồm sản phẩm gì, số lượng bao nhiêu.                                                     |

```mermaid
erDiagram
    KHACHHANG ||--o{ HOADON : "mua"
    NHANVIEN  ||--o{ HOADON : "lập"
    HOADON    ||--|{ CTHD : "gồm"
    SANPHAM   ||--o{ CTHD : "có trong"
    KHACHHANG {
        char4 MAKH PK
        varchar40 HOTEN
        varchar50 DCHI
        varchar20 SODT
        smalldatetime NGSINH
        money DOANHSO
        smalldatetime NGDK
    }
    NHANVIEN {
        char4 MANV PK
        varchar40 HOTEN
        varchar20 SODT
        smalldatetime NGVL
    }
    SANPHAM {
        char4 MASP PK
        varchar40 TENSP
        varchar20 DVT
        varchar40 NUOCSX
        money GIA
    }
    HOADON {
        int SOHD PK
        smalldatetime NGHD
        char4 MAKH FK
        char4 MANV FK
        money TRIGIA
    }
    CTHD {
        int SOHD PK,FK
        char4 MASP PK,FK
        int SL
    }
```

## Script tạo bảng
```sql
CREATE DATABASE QLBH;
GO
USE QLBH;
GO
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
```
Thứ tự nhập dữ liệu: **KHACHHANG, NHANVIEN, SANPHAM → HOADON → CTHD**. Dữ liệu mẫu đầy đủ: `99 Tài liệu gốc/Du lieuQLBH.xlsx` và đề PDF.

## Đặc điểm dữ liệu mẫu (cần nhớ khi kiểm tra kết quả)
- 5 nhân viên `NV01–NV05`; 10 khách hàng `KH01–KH10`; 24 sản phẩm (`BC`, `BB`, `TV`, `ST`); 23 hóa đơn `1001–1023`.
- Nước sản xuất: *Singapore, Viet Nam, Trung Quoc, Thai Lan* (viết **không dấu**).
- Hóa đơn **1022** (16/01/2007) và **1023** (17/01/2007) có `MAKH = NULL` → khách vãng lai (câu III.20 → kết quả **2**).
- Hóa đơn từ 23/07/2006 đến 17/01/2007 → nhiều câu hỏi "năm 2006", "tháng 1/2007"; ngày 01/01/2007 có 2 hóa đơn (1015, 1016).
- Sản phẩm Singapore chỉ có **BC01, BC02** → câu III.18 (phép chia) dễ tự kiểm tra bằng tay.

## Thuộc tính suy diễn & RBTV quan trọng
| RBTV                                  | Loại                           | Ghi chú                              |
| ------------------------------------- | ------------------------------ | ------------------------------------ |
| `TRIGIA = Σ SL × GIA`                 | Thuộc tính tổng hợp            | Trigger – [[Lab - Trigger trong SQL Server#4. Mẫu 3 – Tự động cập nhật thay vì từ chối]] |
| `DOANHSO = Σ TRIGIA` của khách hàng    | Thuộc tính tổng hợp            | Trigger                              |
| `NGHD ≥ NGDK`                          | Liên thuộc tính, liên quan hệ  | [[C08 - Ràng buộc toàn vẹn#3. Ví dụ đầy đủ – QLBH I.11]] |
| `NGHD ≥ NGVL`                          | Liên thuộc tính, liên quan hệ  | [[Lab - Trigger trong SQL Server#5. Mẫu 4 – Liên thuộc tính, liên quan hệ]] |

Bài tập: [[Bài tập QLBH]] · 🏠 [[Trang chủ]]
