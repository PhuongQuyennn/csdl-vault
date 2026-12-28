---
tags: [csdl, de-thi, thuc-hanh]
nguon: "99 Tài liệu gốc/Lab04/23521327_de101..302.sql"
---

# Đề thực hành – Cấu trúc và phân tích dạng câu

> [!info] 6 đề đã làm
> | Đề        | CSDL                          |
> | --------- | ----------------------------- |
> | 101, 102, 201, 202 | [[QLPT - Quản lý phòng trọ]] |
> | 301, 302  | [[QLKB - Quản lý khám bệnh]]  |

## Cấu trúc một đề

| Câu | Nội dung                                       | Kỹ năng                                              |
| --- | ---------------------------------------------- | ---------------------------------------------------- |
| 1   | Tạo CSDL: bảng, khóa chính, khóa ngoại          | [[C05 - SQL - DDL và DML]]                           |
| 2.1 | RBTV CHECK (miền giá trị / liên thuộc tính)     | CHECK                                                |
| 2.2 | RBTV CHECK miền giá trị chuỗi tiếng Việt        | `{sql} CHECK (cột IN (N'…', N'…'))`                        |
| 2.3 | RBTV **trigger**                                | [[Lab - Trigger trong SQL Server]]                   |
| 3.1 | Truy vấn **kết và lọc**                         | JOIN + WHERE                                         |
| 3.2 | **Giao** ("cả hai") hoặc **phủ định** ("chưa có … nào") | INTERSECT / EXCEPT / NOT EXISTS              |
| 3.3 | **Phép chia** ("tất cả")                        | GROUP BY + HAVING COUNT = (SELECT COUNT…)            |
| 3.4 | **"Với mỗi …"** – đếm kể cả 0                   | LEFT JOIN, điều kiện bảng phải đặt ở ON               |
| 3.5 | **Cực trị theo nhóm** ("nhiều nhất / ít nhất")  | TOP 1 WITH TIES hoặc HAVING = MAX/MIN                 |

## Ghi chú rút ra từ lời giải

> [!tip] 3.2 – "**cả** tháng 11 **và** tháng 12" (đề 101)
> Cách 1: `INTERSECT` hai truy vấn.
> Cách 2: gộp điều kiện `MONTH IN (11,12)` rồi `HAVING COUNT(DISTINCT MONTH(…)) = 2`.

> [!tip] 3.2 – "… **nhưng chưa có** … nào" (đề 201, 301)
> ```sql
> -- Cách 1: EXCEPT
> SELECT pt.MaPT, pt.TenPT FROM PHONGTRO pt JOIN HOPDONG hd ON pt.MaPT = hd.MaPT
> WHERE pt.LoaiPT = N'Không gác xép' AND YEAR(hd.NgayKy) = 2024
> EXCEPT
> SELECT pt.MaPT, pt.TenPT FROM PHONGTRO pt
>   JOIN HOPDONG hd ON pt.MaPT = hd.MaPT
>   JOIN PHIEUTINHTIEN ptt ON hd.MaHD = ptt.MaHD
> WHERE pt.LoaiPT = N'Không gác xép' AND YEAR(hd.NgayKy) = 2024
>   AND ptt.TongTienTT > 4000000 AND ptt.PhuongThucTT = N'Chuyển khoản';
>
> -- Cách 2: NOT EXISTS (truy vấn con tương quan theo pt.MaPT)
> ```

> [!tip] 3.3 – "**tất cả** dịch vụ có đơn giá ≤ 150.000" (đề 101)
> ```sql
> SELECT ptt.MaPTT, ptt.MaHD
> FROM PHIEUTINHTIEN ptt
>   JOIN CHITIETTTDV ct ON ptt.MaPTT = ct.MaPTT
>   JOIN DICHVU dv      ON ct.MaDV   = dv.MaDV
> WHERE YEAR(ptt.NgayTinhTien) = 2024 AND dv.DonGia <= 150000
> GROUP BY ptt.MaPTT, ptt.MaHD
> HAVING COUNT(DISTINCT ct.MaDV) = (SELECT COUNT(*) FROM DICHVU WHERE DonGia <= 150000);
> ```
> Điều kiện lọc **số chia** (`DonGia <= 150000`) phải xuất hiện ở **cả** WHERE và truy vấn con đếm.

> [!tip] 3.4 – "**Với mỗi** hợp đồng, đếm số phiếu đã thanh toán bằng chuyển khoản năm 2024"
> ```sql
> SELECT hd.MaHD, hd.MaCD, COUNT(ptt.MaPTT) AS SoLuong
> FROM HOPDONG hd
> LEFT JOIN PHIEUTINHTIEN ptt
>        ON hd.MaHD = ptt.MaHD
>       AND ptt.TinhTrangTT  = N'Đã thanh toán'
>       AND ptt.PhuongThucTT = N'Chuyển khoản'
>       AND YEAR(ptt.NgayTinhTien) = 2024
> GROUP BY hd.MaHD, hd.MaCD;
> ```
> Điều kiện trên bảng bên phải đặt ở **ON** để hợp đồng có 0 phiếu vẫn ra 0.

> [!tip] 3.5 – "**ít nhất** / **nhiều nhất**" (đề 201)
> Cách 1: `TOP 1 WITH TIES … ORDER BY SUM(…) ASC`
> Cách 2: `HAVING SUM(…) = (SELECT MIN(T) FROM (SELECT SUM(…) AS T … GROUP BY …) t)`
> Đọc kỹ đề: phạm vi so sánh là **toàn bộ** bảng hay chỉ **một năm** (đề 301/302 ghi chú: xét trên toàn bộ KHAMBENH).

## Checklist trước khi nộp
- [ ] `CREATE DATABASE` + `USE` + `GO` đầy đủ, chạy lại từ đầu không lỗi.
- [ ] Mọi ràng buộc đều **đặt tên**.
- [ ] Chuỗi tiếng Việt có tiền tố `N'…'`.
- [ ] Trigger: đúng bảng `inserted` / `deleted`, có `ROLLBACK`.
- [ ] "Tất cả" → phép chia; "chưa/không" → phủ định; "với mỗi" → LEFT JOIN; "nhiều nhất" → WITH TIES.
- [ ] Ghi `-- Câu x.y` trước mỗi lời giải.

Tra nhanh: [[Nhận diện dạng câu truy vấn]] · 🏠 [[Trang chủ]]
