---
tags: [csdl, csdl-mau, qlkb, de-thi]
nguon: "Lab04/23521327_de301, de302"
---

# CSDL Quản lý khám bệnh (QLKB) – đề thực hành 301, 302

## Lược đồ

| Quan hệ                                                                                           |
| ------------------------------------------------------------------------------------------------- |
| **BENHNHAN**(<u>MaBN</u>, HoTenBN, NgaySinh, CCCD, SoBHYT, BHYTChiTra, DiaChi)                    |
| **BACSI**(<u>MaBS</u>, HoTenBS, NgayBDLV, ChuyenKhoa)                                              |
| **KHAMBENH**(<u>MaKB</u>, MaBN, MaBS, NgayKham, TrieuChung, KetLuan, TaiKham)                      |
| **THUOC**(<u>MaThuoc</u>, TenThuoc, LoaiThuoc, DVT, DonGia)                                        |
| **DONTHUOC**(<u>MaDT</u>, MaKB, TriGiaDT, BHYTChiTra, NgayCapThuoc, TongTienTT, TinhTrangDT)       |
| **CHITIETDT**(<u>MaDT, MaThuoc</u>, SoLuong, ThanhTien)                                            |

```mermaid
erDiagram
    BENHNHAN ||--o{ KHAMBENH  : "được khám"
    BACSI    ||--o{ KHAMBENH  : "khám"
    KHAMBENH ||--o{ DONTHUOC  : "kê"
    DONTHUOC ||--o{ CHITIETDT : "gồm"
    THUOC    ||--o{ CHITIETDT : ""
```

> [!tip] Cấu trúc giống hệt QLPT
> HOPDONG ↔ KHAMBENH, PHIEUTINHTIEN ↔ DONTHUOC, CHITIETTTDV ↔ CHITIETDT, DICHVU ↔ THUOC.
> → Học kỹ một đề là làm được đề còn lại. Xem [[QLPT - Quản lý phòng trọ]].

## Câu 2 – RBTV đã gặp (đề 301)
- 2.1 `CHECK (BHYTChiTra BETWEEN 0 AND 0.7)`
- 2.2 `CHECK (TinhTrangDT IN (N'Chưa thanh toán', N'Đã thanh toán'))`
- 2.3 Trigger: `TriGiaDT (DONTHUOC) = SUM(ThanhTien)` các chi tiết của đơn thuốc (đề 302: thao tác XÓA → `deleted`).

## Lưu ý riêng của đề 30x
- "Không có thẻ BHYT" → `SoBHYT IS NULL OR SoBHYT = ''`.
- "Số lượt khám" → `COUNT(*)` các lần khám, **không** `DISTINCT` bệnh nhân.
- Lọc ngày bằng **khoảng** (`>= '20240101' AND < '20250101'`) để không bị phần giờ của `smalldatetime` làm lệch.

Phân tích dạng câu: [[Đề thực hành - Phân tích dạng câu]] · 🏠 [[Trang chủ]]
