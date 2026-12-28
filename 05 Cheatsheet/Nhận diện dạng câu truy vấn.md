---
tags: [csdl, cheatsheet, sql]
---

# ⭐ Nhận diện dạng câu truy vấn

> Đọc đề → tìm **từ khóa** → chọn **kỹ thuật**. Chi tiết từng kỹ thuật: [[C06 - SQL - Truy vấn dữ liệu]].

| Từ khóa trong đề                                    | Dạng                    | Kỹ thuật SQL                                                     | Ví dụ                      |
| --------------------------------------------------- | ----------------------- | ---------------------------------------------------------------- | -------------------------- |
| "in ra danh sách … có/do …"                         | Chọn + chiếu            | `{sql} SELECT … WHERE`                                                 | QLBH III.1–5               |
| thông tin nằm ở **nhiều bảng**                      | Kết và lọc              | `{sql} JOIN … ON … WHERE`                                              | QLBH III.8–10, đề 3.1      |
| "… **hoặc** …" (2 nhóm khác nhau)                   | Hợp                     | `{sql} UNION`                                                          | QLBH III.14                |
| "**cả** … **và** …", "**cùng lúc**", "cả hai"        | Giao                    | `{sql} INTERSECT` / `{sql} HAVING COUNT(DISTINCT …) = 2`                     | QLBH III.13, đề 3.2        |
| "**không**", "**chưa**", "nhưng không có … nào"      | Phủ định                | `{sql} EXCEPT` / `{sql} NOT EXISTS` / `{sql} NOT IN`                               | QLBH III.15–17, đề 3.2     |
| "**tất cả**", "**mọi**", "ít nhất tất cả"            | Phép chia               | `{sql} GROUP BY … HAVING COUNT(DISTINCT x) = (SELECT COUNT(*) …)` / `{sql} NOT EXISTS` lồng | QLBH III.18–19, đề 3.3 |
| "có bao nhiêu", "tổng", "trung bình"                | Hàm gộp                 | `{sql} COUNT / SUM / AVG / MAX / MIN`                                  | QLBH III.20–24             |
| "**mỗi**, **từng**", "thống kê theo"                | Gom nhóm                | `{sql} GROUP BY`                                                       | QLBH III.33–37             |
| "**với mỗi** X, cho biết số …" (kể cả bằng 0)        | Gom nhóm giữ 0          | `{sql} LEFT JOIN` + điều kiện ở `{sql} ON` + `{sql} COUNT(cột bảng phải)`           | đề 3.4                     |
| "ít nhất n", "từ n trở lên" (đếm)                   | Lọc nhóm                | `{sql} HAVING COUNT(…) >= n`                                           | QLBH III.38, 44            |
| "**cao nhất / thấp nhất / nhiều nhất / ít nhất**"    | Cực trị                 | `{sql} TOP 1 WITH TIES … ORDER BY` / `{sql} = (SELECT MAX…)` / `{sql} >= ALL`      | QLBH III.25, 40–42, đề 3.5 |
| "**mỗi** … tìm … cao nhất"                          | Cực trị trong từng nhóm | Truy vấn con **tương quan** `{sql} = (SELECT MAX … WHERE nhóm = ngoài.nhóm)` | QLBH III.43, QLGV III.27 |
| "n mức … cao nhất"                                  | Top theo mức            | `{sql} IN (SELECT DISTINCT TOP n … ORDER BY … DESC)`                   | QLBH III.28–30             |
| "n … đầu tiên"                                      | Top theo dòng           | `{sql} TOP n … ORDER BY`                                               | QLBH III.27                |
| "lần thi **sau cùng**"                              | Lần cuối                | `{sql} LANTHI = (SELECT MAX(LANTHI) … tương quan)`                     | QLGV III.17, 32, 34        |
| "môn học **trước** / **liền trước**"                | Tự kết                  | 2 bí danh của cùng một bảng                                      | QLGV III.9, 10             |

## Phân biệt các cặp dễ nhầm

> [!warning] "BB01 **hoặc** BB02" vs "**cùng lúc** BB01 **và** BB02"
> - Hoặc: `WHERE MASP IN ('BB01','BB02')`
> - Cùng lúc: **INTERSECT** – không thể viết `MASP = 'BB01' AND MASP = 'BB02'` (một dòng chỉ có 1 mã).

> [!warning] "môn nào cũng đạt" vs "đạt **tất cả** các môn"
> - Môn nào (đã thi) cũng đạt → **phủ định**: không tồn tại môn trượt.
> - Tất cả các môn → **phép chia**: số môn đạt = tổng số môn trong MONHOC.

> [!warning] "3 khách hàng đầu tiên" vs "3 **hạng** / **mức** cao nhất"
> - `TOP 3` lấy đúng 3 dòng.
> - `DISTINCT TOP 3` giá trị rồi `IN (…)` → có thể ra > 3 dòng nếu đồng hạng.

> [!warning] Cực trị: luôn nghĩ tới **đồng hạng**
> `TOP 1` thiếu `WITH TIES` → mất kết quả đồng hạng.

## Quy trình 4 bước khi gặp câu khó
1. **Xác định đầu ra**: cột nào? (MAKH, HOTEN…)
2. **Xác định bảng**: cần những bảng nào, đường nối khóa ngoại ra sao?
3. **Gạch chân từ khóa** → tra bảng trên để chọn dạng.
4. **Viết từ trong ra ngoài**: viết truy vấn con trước, chạy thử, rồi bọc bên ngoài.

🏠 [[Trang chủ]]
