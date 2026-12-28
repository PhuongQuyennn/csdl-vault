---
tags: [csdl, csdl-mau, qlpt, de-thi]
nguon: "Lab04/23521327_de101, de102, de201, de202"
---

# CSDL Quản lý phòng trọ (QLPT) – đề thực hành 101 → 202

## Lược đồ

| Quan hệ                                                                                              |
| ---------------------------------------------------------------------------------------------------- |
| **PHONGTRO**(<u>MaPT</u>, TenPT, DienTich, *LoaiPT*, GiaPT, TinhTrangPT) – `LoaiPT` có ở đề 201/202  |
| **CUDAN**(<u>MaCD</u>, HoTen, CCCD, DiaChi, SoDT, NgayThue, TrangThaiCD)                              |
| **HOPDONG**(<u>MaHD</u>, MaCD, MaPT, NgayKy, NgayHetHan, TrangThaiHD)                                 |
| **DICHVU**(<u>MaDV</u>, TenDV, DonGia)                                                               |
| **PHIEUTINHTIEN**(<u>MaPTT</u>, MaHD, SoTienDichVu, SoTienThuePT, TongTienTT, NgayTinhTien, TinhTrangTT, PhuongThucTT) |
| **CHITIETTTDV**(<u>MaPTT, MaDV</u>, ChiSoDV, ThanhTien)                                               |

```mermaid
erDiagram
    CUDAN         ||--o{ HOPDONG       : "ký"
    PHONGTRO      ||--o{ HOPDONG       : "cho thuê"
    HOPDONG       ||--o{ PHIEUTINHTIEN : "tính tiền"
    PHIEUTINHTIEN ||--o{ CHITIETTTDV   : "gồm"
    DICHVU        ||--o{ CHITIETTTDV   : ""
```

## Kiểu dữ liệu dùng trong lời giải
`char(5)` cho mã; `nvarchar` cho tên/trạng thái tiếng Việt; `money` cho tiền; `float` cho diện tích, chỉ số; `smalldatetime` cho ngày.

## Câu 2 – RBTV đã gặp
| Đề  | 2.1 (CHECK)                         | 2.2 (CHECK miền giá trị)                              | 2.3 (Trigger)                                         |
| --- | ----------------------------------- | ----------------------------------------------------- | ----------------------------------------------------- |
| 101 | `{sql} DienTich BETWEEN 10 AND 50`        | `{sql} TinhTrangTT IN (N'Chưa thanh toán', N'Đã thanh toán')` | `ThanhTien = ChiSoDV * DonGia` (INSERT)              |
| 202 | `NgayKy <= NgayHetHan`              | `{sql} TinhTrangPT IN (N'Trống', N'Đã cho thuê')`            | `{sql} SoTienDichVu = SUM(ThanhTien)` (DELETE → `deleted`) |

Mẫu trigger: [[Lab - Trigger trong SQL Server]].

## Câu 3 – Truy vấn: dạng câu theo đề
Xem phân tích chi tiết: [[Đề thực hành - Phân tích dạng câu]].

🏠 [[Trang chủ]]
