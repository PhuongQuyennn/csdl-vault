---
tags: [csdl, bai-tap, qlbh]
nguon: "[[QlyBanHang_Cauhoi.pdf]]"
---

# Bài tập – Quản lý bán hàng

Lược đồ: [[QLBH - Quản lý bán hàng]] · Dạng câu: [[Nhận diện dạng câu truy vấn]]

> [!info] Tiến độ
> - [ ] Phần I – DDL (15 câu) · Lời giải câu 2–10: [[Lab01 - SQL Server, DDL và DML#Lời giải Phần I (câu 2 → 10)]]
> - [ ] Phần II – DML (5 câu) · Lời giải: [[Lab01 - SQL Server, DDL và DML#Lời giải Phần II (câu 2 → 5)]]
> - [ ] Phần III – Truy vấn (45 câu)

## Phần I – Ngôn ngữ định nghĩa dữ liệu

| Câu | Yêu cầu                                                         | Cài đặt                     |
| --- | --------------------------------------------------------------- | --------------------------- |
| 1   | Tạo quan hệ, khóa chính, khóa ngoại                             | CREATE TABLE                |
| 2–5 | Thêm / sửa kiểu / xóa cột GHICHU, thêm LOAIKH                    | ALTER TABLE                 |
| 6   | LOAIKH lưu "Vang lai", "Thuong xuyen", "Vip"                     | ALTER COLUMN varchar        |
| 7   | DVT ∈ {cay, hop, cai, quyen, chuc}                               | CHECK miền giá trị          |
| 8   | GIA ≥ 500                                                        | CHECK miền giá trị          |
| 9   | Mua ít nhất 1 sản phẩm (SL ≥ 1)                                  | CHECK                       |
| 10  | NGDK > NGSINH                                                    | CHECK liên thuộc tính       |
| 11  | NGHD ≥ NGDK của khách hàng                                       | **Trigger** – [[C08 - Ràng buộc toàn vẹn#3. Ví dụ đầy đủ – QLBH I.11]] |
| 12  | NGHD ≥ NGVL của nhân viên                                        | **Trigger** – [[Lab - Trigger trong SQL Server#5. Mẫu 4 – Liên thuộc tính, liên quan hệ]] |
| 13  | Mỗi hóa đơn có ≥ 1 chi tiết                                      | **Trigger** (liên bộ, liên quan hệ) |
| 14  | TRIGIA = Σ SL × GIA                                              | **Trigger** – [[Lab - Trigger trong SQL Server#4. Mẫu 3 – Tự động cập nhật thay vì từ chối]] |
| 15  | DOANHSO = Σ TRIGIA                                               | **Trigger** (thuộc tính tổng hợp) |

> [!question]- Câu I.15 – Trigger cập nhật DOANHSO
> ```sql
> CREATE TRIGGER trg_HOADON_DoanhSo ON HOADON
> AFTER INSERT, UPDATE, DELETE
> AS
> BEGIN
>     UPDATE KH
>     SET DOANHSO = ISNULL((SELECT SUM(TRIGIA) FROM HOADON H WHERE H.MAKH = KH.MAKH), 0)
>     FROM KHACHHANG KH
>     WHERE KH.MAKH IN (SELECT MAKH FROM inserted UNION SELECT MAKH FROM deleted);
> END;
> ```

## Phần III – Truy vấn dữ liệu

### Bảng phân dạng 45 câu

| Câu        | Nội dung ngắn                                         | Dạng                          |
| ---------- | ----------------------------------------------------- | ----------------------------- |
| 1–5        | Lọc sản phẩm theo nước, DVT, LIKE, BETWEEN            | Chọn + chiếu                  |
| 6–7        | Hóa đơn theo ngày / tháng, ORDER BY                   | Chọn + sắp xếp                |
| 8–10       | Khách hàng / sản phẩm theo ngày, tên NV, tên KH       | **Kết và lọc**                |
| 11–12      | HĐ mua BB01 **hoặc** BB02                             | IN / OR                       |
| 13         | HĐ mua **cùng lúc** BB01 **và** BB02                  | **Giao** (INTERSECT)          |
| 14         | SP Trung Quốc **hoặc** bán ngày 1/1/2007              | **Hợp** (UNION)               |
| 15–17      | SP **không** bán được                                 | **Phủ định** (EXCEPT / NOT EXISTS) |
| 18–19      | HĐ mua **tất cả** SP Singapore                        | **Phép chia**                 |
| 20–24      | Đếm, MAX, MIN, AVG, SUM                               | Hàm gộp                       |
| 25–26      | HĐ trị giá cao nhất 2006                              | **Cực trị**                   |
| 27–31      | Top 3 khách hàng, 3 mức giá cao nhất                  | TOP / TOP WITH TIES / DISTINCT TOP |
| 32–37      | Thống kê theo nước, ngày, tháng                       | **GROUP BY**                  |
| 38–39      | HĐ mua ≥ 4 SP khác nhau, 3 SP Việt Nam                | GROUP BY + HAVING             |
| 40–42      | KH mua nhiều nhất, tháng doanh số cao nhất, SP bán ít nhất | **Cực trị theo nhóm**     |
| 43         | Mỗi nước, SP giá cao nhất                             | Cực trị **trong từng nhóm**   |
| 44         | Nước có ≥ 3 SP giá khác nhau                          | HAVING COUNT(DISTINCT)        |
| 45         | Trong top 10 doanh số, KH mua nhiều lần nhất           | Truy vấn con + cực trị        |

### Lời giải tham khảo
Các câu 5, 7, 9, 13, 15, 18, 19, 20, 27, 28, 34, 37, 38, 40, 43 có lời giải trong [[C06 - SQL - Truy vấn dữ liệu]]; câu 1, 8, 13, 15, 16 có dạng đại số quan hệ trong [[C04 - Đại số quan hệ]].

> [!question]- III.3 – MASP bắt đầu "B", kết thúc "01"
> ```sql
> SELECT MASP, TENSP FROM SANPHAM WHERE MASP LIKE 'B%01';
> ```

> [!question]- III.6 – Hóa đơn ngày 1/1/2007 và 2/1/2007
> ```sql
> SELECT SOHD, TRIGIA FROM HOADON WHERE NGHD IN ('20070101', '20070102');
> ```

> [!question]- III.10 – SP "Nguyen Van A" mua trong tháng 10/2006
> ```sql
> SELECT DISTINCT SP.MASP, SP.TENSP
> FROM KHACHHANG KH
> JOIN HOADON HD  ON KH.MAKH = HD.MAKH
> JOIN CTHD CT    ON HD.SOHD = CT.SOHD
> JOIN SANPHAM SP ON CT.MASP = SP.MASP
> WHERE KH.HOTEN = 'Nguyen Van A' AND MONTH(HD.NGHD) = 10 AND YEAR(HD.NGHD) = 2006;
> ```

> [!question]- III.14 – SP Trung Quốc hoặc bán ngày 1/1/2007
> ```sql
> SELECT MASP, TENSP FROM SANPHAM WHERE NUOCSX = 'Trung Quoc'
> UNION
> SELECT SP.MASP, SP.TENSP
> FROM SANPHAM SP JOIN CTHD CT ON SP.MASP = CT.MASP
>                 JOIN HOADON HD ON CT.SOHD = HD.SOHD
> WHERE HD.NGHD = '20070101';
> ```

> [!question]- III.17 – SP Trung Quốc không bán được trong năm 2006
> ```sql
> SELECT MASP, TENSP FROM SANPHAM WHERE NUOCSX = 'Trung Quoc'
> EXCEPT
> SELECT SP.MASP, SP.TENSP
> FROM SANPHAM SP JOIN CTHD CT ON SP.MASP = CT.MASP
>                 JOIN HOADON HD ON CT.SOHD = HD.SOHD
> WHERE YEAR(HD.NGHD) = 2006;
> ```

> [!question]- III.21 – Số SP khác nhau bán ra trong năm 2006
> ```sql
> SELECT COUNT(DISTINCT CT.MASP)
> FROM CTHD CT JOIN HOADON HD ON CT.SOHD = HD.SOHD
> WHERE YEAR(HD.NGHD) = 2006;
> ```

> [!question]- III.25, 26 – HĐ trị giá cao nhất 2006 và khách hàng mua HĐ đó
> ```sql
> SELECT SOHD FROM HOADON
> WHERE YEAR(NGHD) = 2006
>   AND TRIGIA = (SELECT MAX(TRIGIA) FROM HOADON WHERE YEAR(NGHD) = 2006);
>
> SELECT KH.HOTEN
> FROM HOADON HD JOIN KHACHHANG KH ON HD.MAKH = KH.MAKH
> WHERE YEAR(HD.NGHD) = 2006
>   AND HD.TRIGIA = (SELECT MAX(TRIGIA) FROM HOADON WHERE YEAR(NGHD) = 2006);
> ```
> ⚠️ Điều kiện `YEAR = 2006` phải có ở **cả** truy vấn ngoài lẫn truy vấn con.

> [!question]- III.29, 30 – Phân biệt "3 mức giá cao nhất **của tất cả**" vs "**của sp Trung Quốc**"
> ```sql
> -- III.29: Thái Lan, giá thuộc top 3 mức giá của TẤT CẢ sản phẩm
> SELECT MASP, TENSP FROM SANPHAM
> WHERE NUOCSX = 'Thai Lan'
>   AND GIA IN (SELECT DISTINCT TOP 3 GIA FROM SANPHAM ORDER BY GIA DESC);
> -- III.30: Trung Quốc, top 3 mức giá TRONG các sp Trung Quốc
> SELECT MASP, TENSP FROM SANPHAM
> WHERE NUOCSX = 'Trung Quoc'
>   AND GIA IN (SELECT DISTINCT TOP 3 GIA FROM SANPHAM
>               WHERE NUOCSX = 'Trung Quoc' ORDER BY GIA DESC);
> ```

> [!question]- III.31* – Khách hàng nằm trong 3 hạng cao nhất (theo doanh số)
> Hiểu "hạng" là **mức doanh số** (đồng doanh số = cùng hạng):
> ```sql
> SELECT MAKH, HOTEN FROM KHACHHANG
> WHERE DOANHSO IN (SELECT DISTINCT TOP 3 DOANHSO FROM KHACHHANG ORDER BY DOANHSO DESC);
> ```

> [!question]- III.35, 36 – Doanh thu mỗi ngày; tổng SL từng SP tháng 10/2006
> ```sql
> SELECT NGHD, SUM(TRIGIA) AS DOANHTHU FROM HOADON GROUP BY NGHD;
>
> SELECT CT.MASP, SUM(CT.SL) AS TONGSL
> FROM CTHD CT JOIN HOADON HD ON CT.SOHD = HD.SOHD
> WHERE MONTH(HD.NGHD) = 10 AND YEAR(HD.NGHD) = 2006
> GROUP BY CT.MASP;
> ```

> [!question]- III.39 – HĐ mua 3 sản phẩm khác nhau do Việt Nam sản xuất
> ```sql
> SELECT CT.SOHD
> FROM CTHD CT JOIN SANPHAM SP ON CT.MASP = SP.MASP
> WHERE SP.NUOCSX = 'Viet Nam'
> GROUP BY CT.SOHD
> HAVING COUNT(DISTINCT CT.MASP) = 3;   -- đề hiểu "ít nhất 3" thì dùng >= 3
> ```

> [!question]- III.41 – Tháng nào năm 2006 doanh số cao nhất
> ```sql
> SELECT TOP 1 WITH TIES MONTH(NGHD) AS THANG
> FROM HOADON WHERE YEAR(NGHD) = 2006
> GROUP BY MONTH(NGHD)
> ORDER BY SUM(TRIGIA) DESC;
> ```

> [!question]- III.42 – SP có tổng SL bán ra thấp nhất năm 2006
> ```sql
> SELECT TOP 1 WITH TIES SP.MASP, SP.TENSP
> FROM SANPHAM SP JOIN CTHD CT ON SP.MASP = CT.MASP
>                 JOIN HOADON HD ON CT.SOHD = HD.SOHD
> WHERE YEAR(HD.NGHD) = 2006
> GROUP BY SP.MASP, SP.TENSP
> ORDER BY SUM(CT.SL) ASC;
> ```
> Chỉ xét SP **có bán**. Nếu muốn tính cả SP bán 0 cái → LEFT JOIN và `ISNULL(SUM(SL), 0)`.

> [!question]- III.44 – Nước sản xuất ≥ 3 SP có giá khác nhau
> ```sql
> SELECT NUOCSX FROM SANPHAM GROUP BY NUOCSX HAVING COUNT(DISTINCT GIA) >= 3;
> ```

> [!question]- III.45* – Trong 10 KH doanh số cao nhất, KH mua nhiều lần nhất
> ```sql
> SELECT TOP 1 WITH TIES KH.MAKH, KH.HOTEN
> FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
> WHERE KH.MAKH IN (SELECT TOP 10 MAKH FROM KHACHHANG ORDER BY DOANHSO DESC)
> GROUP BY KH.MAKH, KH.HOTEN
> ORDER BY COUNT(*) DESC;
> ```

> [!warning] Các lời giải chưa được chạy thử trên SQL Server
> Hãy chạy với dữ liệu mẫu để kiểm tra; ghi lại kết quả đúng ngay dưới mỗi câu.

🏠 [[Trang chủ]]
