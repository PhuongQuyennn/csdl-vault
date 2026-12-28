---
tags: [csdl, moc]
mon: IT004 - Cơ sở dữ liệu
truong: UIT - ĐHQG-HCM
---

# 🗄️ IT004 – Cơ sở dữ liệu

> [!info] Cách dùng vault
> - Học **theo thứ tự chương** ở bảng dưới; mỗi mục kiến thức đều có **giải thích trực quan**, **ví dụ minh họa trên CSDL mẫu** và **bài tập áp dụng ngay tại chỗ** (có đáp án gấp gọn để tự kiểm tra).
> - Trong C04 → C08 và C11, giữ nguyên các block **✍️ Học xong … – có thể làm** giúp bạn mở SSMS làm ngay các câu thực hành tương ứng và tick tiến độ.
> - Khi làm bài truy vấn, mở [[Nhận diện dạng câu truy vấn]] song song – đây là "bản đồ" từ từ khóa trong đề → kỹ thuật SQL.
> - Tài liệu gốc (đề bài PDF, slide Lab, file `.sql`) nằm nguyên vẹn trong `99 Tài liệu gốc/`.

## 📚 Lộ trình bài giảng

| #   | Chương                                  | Nội dung chính                                         | Liên quan Lab / Bài tập                           |
| --- | --------------------------------------- | ------------------------------------------------------ | ------------------------------------------------- |
| 1   | [[C01 - Tổng quan về CSDL]]             | CSDL, DBMS, lược đồ vs thể hiện, kiến trúc 3 mức, độc lập dữ liệu | –                                       |
| 2   | [[C02 - Mô hình thực thể kết hợp]]      | Thực thể, thuộc tính, mối kết hợp, bản số `(min, max)` | [[Lab01 - SQL Server, DDL và DML]]                |
| 3   | [[C03 - Mô hình dữ liệu quan hệ]]       | Quan hệ, bộ, 4 loại khóa, 7 quy tắc chuyển ER → quan hệ | [[QLBH - Quản lý bán hàng]]                       |
| 4   | [[C04 - Đại số quan hệ]]                | $\sigma, \pi, \bowtie, \cup, \cap, -, \div, \Im$       | [[Bài tập QLBH]] phần III                         |
| 5   | [[C05 - SQL - DDL và DML]]              | Kiểu dữ liệu, CREATE / ALTER / DROP, CHECK, INSERT / UPDATE / DELETE | [[Lab01 - SQL Server, DDL và DML]]  |
| 6   | [[C06 - SQL - Truy vấn dữ liệu]]        | Thứ tự chạy, SELECT, JOIN, GROUP BY, Subquery, Phép chia, Cực trị | [[Bài tập QLBH]], [[Bài tập QLGV]]     |
| 7   | [[C07 - Phép tính quan hệ]]             | Phép tính quan hệ trên bộ, $\exists \wedge$ vs $\forall \to$, đổi sang `NOT EXISTS` | [[C08 - Ràng buộc toàn vẹn]] |
| 8   | [[C08 - Ràng buộc toàn vẹn]]            | 3 yếu tố RBTV, tư duy lập bảng tầm ảnh hưởng, trigger  | [[Lab - Trigger trong SQL Server]]                |
| 9   | [[C09 - Phụ thuộc hàm]]                 | Armstrong, bao đóng $X^+$, tìm khóa TN/TG, phủ tối thiểu | [[Phụ thuộc hàm - Công thức và thuật toán]]     |
| 10  | [[C10 - Dạng chuẩn và chuẩn hóa]]       | 3 dị thường, 1NF → 2NF → 3NF → BCNF, phân rã           | –                                                 |
| 11  | [[C11 - Quy trình khi làm bài thi]]     | 4 lỗi kinh điển khi JOIN, quy trình 5 bước giải đề thực hành | [[Đề thực hành - Phân tích dạng câu]]       |

## 🧪 Thực hành
- [[Cài đặt SQL Server và SSMS]]
- [[Lab01 - SQL Server, DDL và DML]]
- [[Lab - Trigger trong SQL Server]]

## 🗂️ CSDL mẫu dùng trong môn
- [[QLBH - Quản lý bán hàng]] – KHACHHANG, NHANVIEN, SANPHAM, HOADON, CTHD
- [[QLGV - Quản lý giáo vụ]] – HOCVIEN, LOP, KHOA, MONHOC, DIEUKIEN, GIAOVIEN, GIANGDAY, KETQUATHI
- [[QLPT - Quản lý phòng trọ]] – đề thực hành 101 → 202
- [[QLKB - Quản lý khám bệnh]] – đề thực hành 301, 302

## ✍️ Bài tập & đề thi
- [[Bài tập QLBH]] – 15 câu DDL, 5 câu DML, 45 câu truy vấn
- [[Bài tập QLGV]] – 24 RBTV, 4 câu DML, 35 câu truy vấn
- [[Đề thực hành - Phân tích dạng câu]] – cấu trúc đề thi thực hành + lời giải mẫu

## ⚡ Cheatsheet
- [[Nhận diện dạng câu truy vấn]] ⭐
- [[SQL Cheatsheet]]
- [[Đại số quan hệ và SQL]]
- [[Phụ thuộc hàm - Công thức và thuật toán]]
