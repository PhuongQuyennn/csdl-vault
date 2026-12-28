---
tags:
  - csdl
  - bai-giang
  - chuong-6
  - sql
  - select
chuong: 6
trang-thai: chua-hoc
---

# Chương 6 – SQL: Truy vấn dữ liệu (`SELECT`)

> [!abstract] Mục tiêu chương học
> - Hiểu đúng **thứ tự thực thi** bên trong SQL Server để không bao giờ dính lỗi `WHERE` / `HAVING` / `LEFT JOIN`.
> - Thành thạo lọc dữ liệu, các hàm chuỗi/ngày/gom nhóm, sắp xếp và lấy `TOP` (kể cả đồng hạng và theo "mức").
> - Kết nhiều bảng (`JOIN`), kết hợp tập hợp (`UNION`, `INTERSECT`, `EXCEPT`), viết **truy vấn con độc lập & tương quan**.
> - Làm chủ 4 dạng bài thi khó nhất: **Phủ định**, **Phép chia ("tất cả")**, **Cực trị theo nhóm / trong từng nhóm**, và **Lần thi sau cùng**.
>
> 🗂️ CSDL mẫu: [[QLBH - Quản lý bán hàng]], [[QLGV - Quản lý giáo vụ]] · ⚡ Tra nhanh theo từ khóa: [[Nhận diện dạng câu truy vấn]].

---

## 1. Cấu trúc câu `SELECT` và Thứ tự thực thi thực tế

Một câu truy vấn đầy đủ có 6 mệnh đề viết theo thứ tự cố định từ trên xuống dưới, **nhưng SQL Server KHÔNG chạy theo thứ tự bạn viết**:

```sql
SELECT   [DISTINCT] [TOP n [WITH TIES]] <cột / biểu thức / hàm>   -- Bước 5 (DISTINCT: 6, TOP: 8)
FROM     <bảng> [JOIN <bảng khác> ON <điều kiện kết>]             -- Bước 1
WHERE    <điều kiện lọc trên từng dòng>                           -- Bước 2
GROUP BY <cột gom nhóm>                                           -- Bước 3
HAVING   <điều kiện lọc trên từng nhóm>                           -- Bước 4
ORDER BY <cột sắp xếp> [ASC | DESC];                              -- Bước 7
```

*(Tương ứng đại số quan hệ: `FROM … JOIN` ≈ $\bowtie$, `WHERE` ≈ $\sigma$, `SELECT` ≈ $\pi$ → xem [[Đại số quan hệ và SQL]].)*

> [!important] Thứ tự thực thi thực tế của SQL Server
> **`FROM / JOIN`** (1) → **`WHERE`** (2) → **`GROUP BY`** (3) → **`HAVING`** (4) → **`SELECT`** (5) → **`DISTINCT`** (6) → **`ORDER BY`** (7) → **`TOP`** (8)

### Tại sao phải thuộc nằm lòng thứ tự này?
Hiểu được 8 bước trên sẽ tự động giải thích **3 quy tắc** mà sinh viên hay học vẹt rồi quên:

1. **Không được dùng hàm gom nhóm (`COUNT`, `SUM`, `MAX`...) trong `WHERE`:**
   - Vì `WHERE` (bước 2) chạy **trước** `GROUP BY` (bước 3). Lúc `WHERE` đang lọc từng dòng lẻ, máy chưa hề gom nhóm nên không thể tính tổng hay đếm theo nhóm được. Muốn lọc trên kết quả hàm gom nhóm, phải đưa xuống **`HAVING`** (bước 4).
2. **Không dùng bí danh cột (`AS ...`) trong `WHERE`, `GROUP BY`, `HAVING` — nhưng dùng được ở `ORDER BY`:**
   - Vì bí danh (ví dụ `SELECT HO + ' ' + TEN AS HOTEN`) mãi tới bước 5 (`SELECT`) mới được sinh ra. Khi `WHERE` (bước 2) chạy, cái tên `HOTEN` chưa hề tồn tại! Còn `ORDER BY` (bước 7) chạy **sau** `SELECT` nên gọi `ORDER BY HOTEN` thoải mái.
3. **`TOP n WITH TIES` bắt buộc phải đi kèm `ORDER BY`:**
   - `TOP` chạy ở bước cuối cùng (bước 8). Phải sắp xếp ở bước 7 (`ORDER BY`) xong thì máy mới biết ai đứng thứ $n$ và ai đồng hạng với người thứ $n$ để lấy thêm.

---

## 2. Lọc dòng (`WHERE`), Hàm xử lý & Sắp xếp (`ORDER BY`, `TOP`)

### 2.1. Lọc dữ liệu từng dòng với `WHERE`
`WHERE` duyệt qua từng dòng lấy ra từ `FROM`. Chỉ những dòng mà điều kiện trả về **`TRUE`** mới được giữ lại; dòng nào ra **`FALSE`** hoặc **`UNKNOWN`** (khi dính `NULL`) đều bị loại bỏ.

| Toán tử | Cách dùng & Ví dụ | Lưu ý quan trọng |
| --- | --- | --- |
| So sánh & Logic | `NUOCSX = 'Trung Quoc' AND GIA >= 30000` | Dấu khác viết là `<>` hoặc `!=` |
| `{sql} BETWEEN a AND b` | `{sql} GIA BETWEEN 30000 AND 40000` | Lấy **cả 2 đầu mút** ($\ge 30000$ và $\le 40000$) |
| `{sql} IN (…)` | `{sql} DVT IN ('cay', 'quyen')` | Gọn hơn viết nhiều `OR` nối tiếp |
| `{sql} LIKE` | `{sql} MASP LIKE 'B%01'` | `%`: nhiều ký tự · `_`: đúng 1 ký tự |
| `{sql} IS NULL / IS NOT NULL` | `{sql} MAKH IS NULL` | ❌ **Không bao giờ** viết `MAKH = NULL` |

> [!warning] Hai bẫy nhỏ nhưng rất dễ mất điểm trong `WHERE`
> 1. **Trộn `AND` với `OR` phải đóng ngoặc:** Trong SQL, `AND` mạnh hơn `OR` (giống nhân mạnh hơn cộng).
>    - ❌ Sai: `WHERE NUOCSX = 'Trung Quoc' OR NUOCSX = 'Thai Lan' AND GIA BETWEEN 30000 AND 40000` (máy hiểu là: *mọi SP Trung Quốc bất kể giá*, HOẶC *SP Thái Lan giá 30–40k*).
>    - ✅ Đúng: `WHERE (NUOCSX = 'Trung Quoc' OR NUOCSX = 'Thai Lan') AND GIA BETWEEN 30000 AND 40000` (hoặc gọn hơn: `NUOCSX IN ('Trung Quoc', 'Thai Lan')`).
> 2. **Lọc theo ngày với kiểu `smalldatetime`:**
>    - Nếu dữ liệu có lưu thêm giờ phút (VD `'2007-01-01 08:30'`), viết `NGHD = '20070101'` sẽ **không khớp** vì `'20070101'` hiểu ngầm là `00:00`.
>    - Cách lọc an toàn tuyệt đối là lọc theo **khoảng**: `NGHD >= '20070101' AND NGHD < '20070102'`, hoặc dùng `YEAR(NGHD) = 2007 AND MONTH(NGHD) = 1 AND DAY(NGHD) = 1`.

### 2.2. Các hàm xử lý Chuỗi, Ngày tháng và `CASE WHEN`

| Nhóm | Hàm hay dùng | Ý nghĩa & Ví dụ |
| --- | --- | --- |
| **Chuỗi** | `{sql} LEN(s)` | Độ dài chuỗi |
| | `{sql} LEFT(s, n)` / `{sql} RIGHT(s, n)` | Lấy `n` ký tự đầu / cuối (VD `LEFT(MAHV, 3)`) |
| | `{sql} SUBSTRING(s, i, n)` | Cắt từ vị trí `i` (đếm từ 1), lấy `n` ký tự |
| | `{sql} UPPER(s)` / `{sql} LOWER(s)` | Chuyển sang chữ hoa / chữ thường |
| | `{sql} CHARINDEX(c, s)` | Vị trí đầu tiên của `c` trong `s` (0 nếu không có) |
| | `+` hoặc `{sql} CONCAT(s1, s2, …)` | Nối chuỗi (VD `HO + ' ' + TEN AS HOTEN`) |
| **Ngày** | `{sql} YEAR(d)`, `{sql} MONTH(d)`, `{sql} DAY(d)` | Tách năm / tháng / ngày |
| | `{sql} GETDATE()` | Lấy ngày giờ hiện tại của hệ thống |
| | `{sql} DATEADD(đơn_vị, n, d)` | Cộng `n` đơn vị (`DAY`, `MONTH`, `YEAR`) vào ngày `d` → ra **ngày mới** |
| | `{sql} DATEDIFF(đơn_vị, d1, d2)` | Tính khoảng cách `d2 - d1` theo đơn vị → ra **một số nguyên** |

#### Rẽ nhánh điều kiện với `CASE WHEN`
Dùng khi muốn phân loại dữ liệu hiển thị (ví dụ phân hạng khách hàng, xếp loại học lực) hoặc đếm có điều kiện:
```sql
SELECT MAKH, HOTEN, DOANHSO,
       CASE
           WHEN DOANHSO >= 10000000 THEN N'VIP'
           WHEN DOANHSO >= 1000000  THEN N'Thân thiết'
           ELSE N'Thường'
       END AS HangKhachHang
FROM KHACHHANG;
```

### 2.3. `SELECT DISTINCT`, `ORDER BY` và Phân biệt 3 kiểu `TOP`
- **`SELECT DISTINCT`**: Loại bỏ các dòng bị trùng lặp hoàn toàn ở kết quả đầu ra.
- **`ORDER BY cột1 ASC, cột2 DESC`**: Sắp xếp tăng dần (`ASC` – mặc định) hoặc giảm dần (`DESC`). Nếu `cột1` bằng nhau, máy tự sắp tiếp theo `cột2`.

#### Phân tích sâu: `TOP n` vs `TOP n WITH TIES` vs `DISTINCT TOP n`
Đây là chỗ rất hay bị nhầm trong các bài QLBH III.27 → III.31. Giả sử 7 sinh viên có điểm lần lượt là: **`10, 9, 9, 8, 8, 7, 6`**.

| Cách viết | Dữ liệu lấy ra | Số dòng | Ý nghĩa & Tín hiệu nhận biết trong đề |
| --- | --- | :---: | --- |
| `{sql} SELECT TOP 4 ... ORDER BY DIEM DESC` | `10, 9, 9, 8` | 4 | Cắt đúng 4 dòng đầu, **bỏ rơi** bạn điểm 8 thứ hai → đề nói *"4 người đầu tiên"* |
| `{sql} SELECT TOP 4 WITH TIES ... ORDER BY DIEM DESC` | `10, 9, 9, 8, 8` | 5 | Lấy 4 dòng đầu **và vớt thêm** tất cả ai bằng điểm dòng thứ 4 → đề nói *"cao nhất / nhiều nhất"* (giữ đồng hạng) |
| `{sql} WHERE DIEM IN (SELECT DISTINCT TOP 4 DIEM ... ORDER BY DIEM DESC)` | `10, 9, 9, 8, 8, 7` | 6 | Lấy **4 mức điểm khác nhau** (`10, 9, 8, 7`), rồi lấy mọi người có điểm nằm trong 4 mức đó → đề có chữ **"mức"** hoặc **"hạng"**! |

> [!example] Ví dụ minh họa (QLBH III.7 & III.28)
> ```sql
> -- QLBH III.7: Hóa đơn tháng 1/2007, ngày tăng dần, nếu cùng ngày thì trị giá giảm dần
> SELECT SOHD, TRIGIA
> FROM HOADON
> WHERE YEAR(NGHD) = 2007 AND MONTH(NGHD) = 1
> ORDER BY NGHD ASC, TRIGIA DESC;
>
> -- QLBH III.28: Sản phẩm có giá bằng 1 trong 3 MỨC GIÁ cao nhất
> SELECT MASP, TENSP, GIA
> FROM SANPHAM
> WHERE GIA IN (SELECT DISTINCT TOP 3 GIA FROM SANPHAM ORDER BY GIA DESC);
> ```

> [!tip] Bài tập áp dụng 2.1 – Truy vấn trên 1 bảng (trích QLBH III.3, III.5, III.27, III.30)
> 1. *(QLBH III.3)* In ra `MASP, TENSP` các sản phẩm có mã bắt đầu bằng `'B'` và kết thúc bằng `'01'`.
> 2. *(QLBH III.5)* In ra `MASP, TENSP` các sản phẩm do `'Trung Quoc'` hoặc `'Thai Lan'` sản xuất có giá từ `30.000` đến `40.000`.
> 3. *(QLBH III.27)* In ra 3 khách hàng đầu tiên (`MAKH, HOTEN`) sắp xếp theo doanh số giảm dần.
> 4. *(QLBH III.30)* In ra sản phẩm (`MASP, TENSP`) do `'Trung Quoc'` sản xuất có giá bằng 1 trong 3 **mức giá** cao nhất *(chỉ tính trong các sản phẩm Trung Quốc)*.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH III.3
> > SELECT MASP, TENSP FROM SANPHAM WHERE MASP LIKE 'B%01';
> >
> > -- 2. QLBH III.5 (nhớ ngoặc hoặc dùng IN)
> > SELECT MASP, TENSP FROM SANPHAM
> > WHERE NUOCSX IN ('Trung Quoc', 'Thai Lan')
> >   AND GIA BETWEEN 30000 AND 40000;
> >
> > -- 3. QLBH III.27 ("3 khách hàng đầu tiên" -> TOP 3)
> > SELECT TOP 3 MAKH, HOTEN FROM KHACHHANG ORDER BY DOANHSO DESC;
> >
> > -- 4. QLBH III.30: chú ý điều kiện NUOCSX = 'Trung Quoc' phải có ở CẢ câu ngoài lẫn câu con!
> > SELECT MASP, TENSP FROM SANPHAM
> > WHERE NUOCSX = 'Trung Quoc'
> >   AND GIA IN (
> >       SELECT DISTINCT TOP 3 GIA
> >       FROM SANPHAM
> >       WHERE NUOCSX = 'Trung Quoc'
> >       ORDER BY GIA DESC
> >   );
> > ```

> [!todo] ✍️ Học xong §1 – §2 (truy vấn trên 1 bảng) – có thể làm
> - [ ] [[Bài tập QLBH]] III.1 → III.7 – lọc (`LIKE`, `BETWEEN`, `IN`), sắp xếp
> - [ ] [[Bài tập QLBH]] III.11, III.12 – `IN` / `OR` trên `CTHD`
> - [ ] [[Bài tập QLBH]] III.27 – `TOP` / `TOP WITH TIES`
> - [ ] [[Bài tập QLBH]] III.28 → III.31 – `IN (SELECT DISTINCT TOP 3 …)` ("3 **mức** giá", "3 **hạng**")
> - [ ] [[Bài tập QLGV]] III.19, III.20 – `TOP WITH TIES`, đếm cơ bản

---

## 3. Gom nhóm (`GROUP BY`), Lọc nhóm (`HAVING`) và Bẫy `NULL`

### 3.1. Hàm tập hợp (Aggregate Functions) và Bẫy `NULL`
Các hàm `COUNT`, `SUM`, `AVG`, `MIN`, `MAX` gom nhiều dòng lại thành **1 con số duy nhất**.

**Quy tắc vàng với `NULL`:** Mọi hàm tập hợp đều **bỏ qua `NULL`**, ngoại trừ **`COUNT(*)`** (đếm tất cả các dòng, kể cả dòng chứa `NULL`).

Hãy xem sự khác nhau trên cột `TRIGIA = (100, 200, NULL, 300)`:

| Biểu thức | Kết quả | Giải thích cơ chế |
| --- | :---: | --- |
| `{sql} COUNT(*)` | **4** | Đếm tổng số dòng (kể cả dòng `NULL`) |
| `{sql} COUNT(TRIGIA)` | **3** | Chỉ đếm các dòng có `TRIGIA` khác `NULL` |
| `{sql} SUM(TRIGIA)` | **600** | `100 + 200 + 300` (bỏ qua `NULL`) |
| `{sql} AVG(TRIGIA)` | **200** | `600 / 3` — `NULL` bị loại ở **cả tử lẫn mẫu**, KHÔNG phải `600 / 4 = 150`! |
| `SUM` / `AVG` / `MIN` / `MAX` của **tập rỗng** (0 dòng) | **`NULL`** | Không ra `0`! Cần bọc `{sql} ISNULL(SUM(x), 0)` nếu muốn hiển thị `0` |
| `COUNT(*)` của **tập rỗng** (0 dòng) | **`0`** | Không bao giờ trả về `NULL` |

> [!tip] Dùng `ISNULL(a, b)` đúng lúc
> `ISNULL(a, b)` trả về `a` nếu `a` khác `NULL`, ngược lại trả về `b`.
> - Nếu muốn tính `AVG` chia đều cho **mọi dòng** (coi `NULL` là 0): viết `{sql} AVG(ISNULL(TRIGIA, 0))` hoặc `{sql} SUM(TRIGIA) / COUNT(*)`.
> - Tránh đặt `ISNULL(cột, ...)` bên trong `WHERE` vì dễ làm SQL Server không tận dụng được chỉ mục (Index).

### 3.2. `GROUP BY` và `HAVING` hoạt động như thế nào?
Hãy hình dung `GROUP BY NUOCSX` giống như bạn đem cả bảng `SANPHAM` **chia thành từng rổ theo từng nước** (rổ Việt Nam, rổ Trung Quốc, rổ Thái Lan, rổ Singapore). Sau khi chia rổ xong:
- Mọi hàm `COUNT`, `SUM`, `MAX`, `MIN`, `AVG` sẽ tính riêng **trên từng rổ**.
- **`HAVING`** kiểm tra điều kiện trên **mỗi cái rổ** đó (VD: *chỉ giữ lại những rổ có ít nhất 3 sản phẩm giá khác nhau*).

> [!important] Quy tắc bắt buộc của `GROUP BY`
> Mọi cột xuất hiện ở mệnh đề `SELECT` mà **không nằm trong hàm gom nhóm** (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`) thì **BẮT BUỘC phải có mặt trong `GROUP BY`**.
> - ✅ Đúng: `SELECT NUOCSX, COUNT(*) FROM SANPHAM GROUP BY NUOCSX;`
> - ❌ Sai: `SELECT NUOCSX, TENSP, COUNT(*) FROM SANPHAM GROUP BY NUOCSX;` (vì mỗi nước có nhiều `TENSP`, máy không biết in tên nào đại diện cho cả nhóm!).

#### Phân biệt `WHERE` vs `HAVING` trong một câu truy vấn
```sql
-- Ví dụ (QLBH III.37): Doanh thu từng tháng trong năm 2006, chỉ lấy tháng có doanh thu > 1 triệu
SELECT MONTH(NGHD) AS THANG, SUM(TRIGIA) AS DOANHTHU
FROM HOADON
WHERE YEAR(NGHD) = 2006          -- Bước 2: Lọc TỪNG HÓA ĐƠN thuộc năm 2006 trước
GROUP BY MONTH(NGHD)             -- Bước 3: Gom các hóa đơn đó theo từng tháng (1..12)
HAVING SUM(TRIGIA) > 1000000;    -- Bước 4: Lọc CẢ NHÓM THÁNG có tổng > 1 triệu
```

> [!tip] Bài tập áp dụng 3.1 – `GROUP BY` & `HAVING` (trích QLBH III.20, III.34, III.38, III.44)
> 1. *(QLBH III.20)* Có bao nhiêu hóa đơn **không phải** của khách hàng đăng ký thành viên mua?
> 2. *(QLBH III.34)* Với từng nước sản xuất, tìm giá bán cao nhất, thấp nhất và trung bình của các sản phẩm.
> 3. *(QLBH III.38)* Tìm số hóa đơn (`SOHD`) có mua ít nhất 4 sản phẩm khác nhau.
> 4. *(QLBH III.44)* Tìm nước sản xuất (`NUOCSX`) sản xuất ít nhất 3 sản phẩm có **giá bán khác nhau**.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH III.20: khách vãng lai có MAKH IS NULL
> > SELECT COUNT(*) AS SoHD_VangLai FROM HOADON WHERE MAKH IS NULL;
> >
> > -- 2. QLBH III.34
> > SELECT NUOCSX, MAX(GIA) AS GiaCaoNhat, MIN(GIA) AS GiaThapNhat, AVG(GIA) AS GiaTB
> > FROM SANPHAM
> > GROUP BY NUOCSX;
> >
> > -- 3. QLBH III.38: đếm số mã sản phẩm khác nhau trong mỗi hóa đơn
> > SELECT SOHD FROM CTHD
> > GROUP BY SOHD
> > HAVING COUNT(DISTINCT MASP) >= 4;
> >
> > -- 4. QLBH III.44: chú ý chữ "giá bán khác nhau" -> COUNT(DISTINCT GIA)
> > SELECT NUOCSX FROM SANPHAM
> > GROUP BY NUOCSX
> > HAVING COUNT(DISTINCT GIA) >= 3;
> > ```

> [!todo] ✍️ Học xong §3 (`GROUP BY / HAVING` trên 1 bảng) – có thể làm
> - [ ] [[Bài tập QLBH]] III.20, III.22 → III.24 – hàm gộp trên 1 bảng
> - [ ] [[Bài tập QLBH]] III.32 → III.35, III.37, III.38, III.44 – `GROUP BY` / `HAVING`
> - [ ] [[Bài tập QLGV]] III.21, III.28 – thống kê theo nhóm

---

## 4. Phép kết nhiều bảng (`JOIN`)

Khi thông tin bạn cần nằm rải rác ở nhiều bảng (ví dụ tên khách hàng ở `KHACHHANG`, ngày mua ở `HOADON`, tên sản phẩm ở `SANPHAM`), bạn phải nối chúng lại bằng **`JOIN`**.

### 4.1. Bản chất 3 bước của `FROM ... JOIN`
`JOIN` không phải là một bước riêng mà chính là **Bước 1 (`FROM`)**, gồm 3 bước con chạy lần lượt:
- **1a. Tích Descartes (`CROSS JOIN`):** Ghép mọi dòng của bảng A với mọi dòng của bảng B.
- **1b. Lọc theo `ON` (`INNER JOIN`):** Chỉ giữ lại những cặp dòng khớp điều kiện sau `ON` (thường là khóa ngoại = khóa chính).
- **1c. Bù `NULL` (chỉ có ở `LEFT / RIGHT / FULL JOIN`):** Những dòng của bảng chính bị loại ở 1b được **cứu quay trở lại**, còn các cột của bảng kia điền `NULL`.

### 4.2. Sáu kiểu `JOIN` thường dùng

| Loại `JOIN` | Kết quả giữ lại | Khi nào dùng? |
| --- | --- | --- |
| `{sql} INNER JOIN` (hoặc `{sql} JOIN`) | Chỉ các cặp dòng **khớp ở cả 2 bảng** | Mặc định cho hầu hết câu nối bảng |
| `{sql} LEFT JOIN` | **Mọi dòng bảng trái** + dòng khớp bên phải (không khớp → bên phải `NULL`) | Đề có chữ **"Với mỗi …"**, cần đếm ra cả số `0` |
| `{sql} RIGHT JOIN` | Ngược lại với `LEFT JOIN` (giữ mọi dòng bảng phải) | Ít dùng hơn (thường đổi thứ tự bảng dùng `LEFT JOIN` cho dễ đọc) |
| `{sql} FULL OUTER JOIN` | Mọi dòng của cả hai bảng | Muốn thấy hết hai phía kể cả không khớp |
| **`SELF JOIN` (Tự kết)** | Kết một bảng với **chính nó** bằng 2 bí danh khác nhau | Bảng `DIEUKIEN` + 2 bản `MONHOC` (`MH_TRUOC`, `MH_SAU`) |
| **`LEFT JOIN … WHERE B.Key IS NULL`** | Chỉ lấy những dòng bên trái **không có khớp** ở bên phải | Câu phủ định *"chưa từng …"* (thay thế `NOT EXISTS`) |

### 4.3. Phân tích sâu: Bẫy `LEFT JOIN` đặt điều kiện ở `ON` vs `WHERE` ⭐
Đây là lỗi **mất điểm nhiều nhất ở Câu 3.4 đề thực hành UIT**. Hãy xem ví dụ trên 2 bảng nhỏ:

**Bảng `NHANVIEN`** có 2 người: `NV01`, `NV05`.
**Bảng `HOADON`** có 2 hóa đơn: `(1001, NV01, năm 2006)` và `(1015, NV01, năm 2007)`. (`NV05` chưa lập hóa đơn nào).

**Đề bài:** *"Với mỗi nhân viên, cho biết số hóa đơn người đó lập trong năm **2007** (kể cả nhân viên chưa lập hóa đơn nào → hiện 0)."*

- **❌ Cách viết SAI (đặt `YEAR(hd.NGHD) = 2007` ở `WHERE`):**
  1. Bước 1b (`ON nv.MANV = hd.MANV`): `NV01` khớp 2 HĐ (`1001`, `1015`); `NV05` không khớp.
  2. Bước 1c (bù `NULL` của `LEFT JOIN`): cứu `NV05` lại thành dòng `(NV05, NULL, NULL)`.
  3. Bước 2 (`WHERE YEAR(hd.NGHD) = 2007`): máy kiểm tra dòng `(NV05, NULL, NULL)` → `YEAR(NULL) = 2007` cho `UNKNOWN` → **GIẾT LUÔN `NV05`!** Kết quả chỉ còn `NV01 (1)`, mất sạch `NV05 (0)` — `LEFT JOIN` biến thành `INNER JOIN` lúc nào không hay!

- **✅ Cách viết ĐÚNG (đưa `YEAR(hd.NGHD) = 2007` lên `ON` + đếm `COUNT(hd.SOHD)`):**
  1. Bước 1b (`ON nv.MANV = hd.MANV AND YEAR(hd.NGHD) = 2007`): `NV01` chỉ khớp HĐ `1015`; `NV05` không khớp.
  2. Bước 1c (bù `NULL`): cứu `NV05` lại thành `(NV05, NULL, NULL)`. Không có `WHERE` phía sau nên `NV05` **sống sót**!
  3. Bước 3–5 (`GROUP BY nv.MANV` và `COUNT(hd.SOHD)`): `NV01` đếm được **1**, `NV05` đếm `COUNT(NULL)` ra đúng **0**! *(Lưu ý: nếu viết `COUNT(*)` thì dòng `NV05` bị đếm sai thành **1**!)*

```sql
-- ĐÚNG: điều kiện lọc bảng phụ (HOADON) đặt ở ON, và COUNT(cột bảng phụ)
SELECT nv.MANV, COUNT(hd.SOHD) AS SoHD_2007
FROM NHANVIEN nv
LEFT JOIN HOADON hd
       ON nv.MANV = hd.MANV
      AND YEAR(hd.NGHD) = 2007
GROUP BY nv.MANV;
```

*(Xem thêm 4 lỗi kinh điển khi JOIN ở [[C11 - Quy trình khi làm bài thi#1. Bốn lỗi kinh điển khi dùng phép kết]].)*

> [!tip] Bài tập áp dụng 4.1 – `JOIN`, `SELF JOIN` và `LEFT JOIN` (trích QLBH III.10, QLGV III.9, Đề 101 Câu 3.4)
> 1. *(QLBH III.10)* In ra danh sách các sản phẩm (`MASP, TENSP`) được khách hàng có tên `'Nguyen Van A'` mua trong tháng `10/2006`.
> 2. *(QLGV III.9 – Tự kết)* In ra danh sách những môn học (`MAMH, TENMH`) phải học **liền trước** môn `'Co So Du Lieu'`.
> 3. *(Đề 101 – Câu 3.4 – QLPT)* Với mỗi hợp đồng (`MaHD, MaCD`), cho biết số lượng phiếu tính tiền đã thanh toán bằng `'Chuyển khoản'` trong năm `2024` (kể cả hợp đồng có 0 phiếu).
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH III.10: nối 4 bảng KHACHHANG -> HOADON -> CTHD -> SANPHAM
> > -- Dùng DISTINCT để tránh trùng nếu KH mua cùng 1 SP ở 2 hóa đơn khác nhau trong tháng 10
> > SELECT DISTINCT SP.MASP, SP.TENSP
> > FROM KHACHHANG KH
> > JOIN HOADON  HD ON KH.MAKH = HD.MAKH
> > JOIN CTHD    CT ON HD.SOHD = CT.SOHD
> > JOIN SANPHAM SP ON CT.MASP = SP.MASP
> > WHERE KH.HOTEN = 'Nguyen Van A'
> >   AND MONTH(HD.NGHD) = 10 AND YEAR(HD.NGHD) = 2006;
> >
> > -- 2. QLGV III.9: cần lấy tên của CẢ môn sau ('Co So Du Lieu') lẫn môn trước
> > -- -> phải nối bảng MONHOC 2 lần với 2 bí danh MH_SAU và MH_TRUOC
> > SELECT MH_TRUOC.MAMH, MH_TRUOC.TENMH
> > FROM DIEUKIEN DK
> > JOIN MONHOC MH_SAU   ON DK.MAMH       = MH_SAU.MAMH
> > JOIN MONHOC MH_TRUOC ON DK.MAMH_TRUOC = MH_TRUOC.MAMH
> > WHERE MH_SAU.TENMH = 'Co So Du Lieu';
> >
> > -- 3. Đề 101 - Câu 3.4: điều kiện lọc PHIEUTINHTIEN đặt hết ở ON + đếm COUNT(ptt.MaPTT)
> > SELECT hd.MaHD, hd.MaCD, COUNT(ptt.MaPTT) AS SoLuong
> > FROM HOPDONG hd
> > LEFT JOIN PHIEUTINHTIEN ptt
> >        ON hd.MaHD = ptt.MaHD
> >       AND ptt.TinhTrangTT  = N'Đã thanh toán'
> >       AND ptt.PhuongThucTT = N'Chuyển khoản'
> >       AND YEAR(ptt.NgayTinhTien) = 2024
> > GROUP BY hd.MaHD, hd.MaCD;
> > ```

> [!todo] ✍️ Học xong §4 (`JOIN`) – có thể làm
> - [ ] [[Bài tập QLBH]] III.8 → III.10 – kết và lọc
> - [ ] [[Bài tập QLBH]] III.21, III.36, III.39 – kết rồi gom nhóm
> - [ ] [[Bài tập QLGV]] III.1 → III.4, III.6 → III.8 – kết và lọc
> - [ ] [[Bài tập QLGV]] III.9, III.10 – tự kết trên `DIEUKIEN`
> - [ ] [[Bài tập QLGV]] III.16, III.22, III.23 – kết + `GROUP BY` / `HAVING`
> - [ ] [[Đề thực hành - Phân tích dạng câu]] câu 3.1 (kết và lọc), 3.4 ("với mỗi" → `LEFT JOIN`)
>
> 📌 Trước khi làm câu 3.4, đọc [[C11 - Quy trình khi làm bài thi#1. Bốn lỗi kinh điển khi dùng phép kết|4 lỗi kinh điển khi JOIN]].

---

## 5. Phép toán tập hợp (`UNION`, `INTERSECT`, `EXCEPT`)

Khác với `JOIN` ghép hai bảng theo **chiều ngang** (tăng số cột), các phép toán tập hợp ghép kết quả của hai câu `SELECT` độc lập theo **chiều dọc** (gộp, lấy phần chung, hoặc trừ bớt dòng).

### Hai điều kiện bắt buộc
Để nối hai câu `SELECT` bằng `UNION / INTERSECT / EXCEPT`:
1. **Cùng số lượng cột** (câu trên chọn 2 cột thì câu dưới cũng phải chọn đúng 2 cột).
2. **Cùng kiểu dữ liệu tương ứng** theo từng vị trí (cột 1 cùng kiểu cột 1, cột 2 cùng kiểu cột 2).
*(Tên cột kết quả lấy theo câu `SELECT` trên; `ORDER BY` nếu có phải đặt ở cuối cùng sau câu dưới).*

| Toán tử SQL | Đại số | Ý nghĩa | Dấu hiệu nhận biết trong đề |
| --- | :---: | --- | --- |
| `{sql} UNION` | $\cup$ | Dòng thuộc tập A **hoặc** tập B (tự bỏ trùng; `UNION ALL` giữ trùng) | *"… **hoặc** …"* nối 2 nhóm điều kiện khác nhau |
| `{sql} INTERSECT` | $\cap$ | Dòng thuộc **cả hai** tập A **và** B | *"**cả** … **và** …"*, *"**cùng lúc**"* |
| `{sql} EXCEPT` | $-$ | Dòng thuộc A **nhưng không** thuộc B | *"**không**"*, *"**chưa**"*, *"nhưng không có … nào"* |

### Phân tích bẫy kinh điển: "Mua cùng lúc `BB01` và `BB02`"
Rất nhiều người mới viết:
```sql
-- ❌ SAI HOÀN TOÀN: luôn trả về 0 dòng!
SELECT SOHD FROM CTHD
WHERE MASP = 'BB01' AND MASP = 'BB02';
```
**Tại sao sai?** Vì mệnh đề `WHERE` kiểm tra **từng dòng riêng lẻ** trong `CTHD`. Một dòng trong `CTHD` chỉ có **một** giá trị `MASP` duy nhất — không thể nào vừa bằng `'BB01'` vừa bằng `'BB02'` cùng lúc!
→ **Cách đúng:** Tìm tập hóa đơn mua `'BB01'`, tìm tập hóa đơn mua `'BB02'`, rồi lấy phần giao **`INTERSECT`** (hoặc dùng `GROUP BY SOHD HAVING COUNT(DISTINCT MASP) = 2`).

> [!example] Ví dụ minh họa (QLBH III.13)
> ```sql
> -- QLBH III.13: Hóa đơn mua CÙNG LÚC BB01 và BB02, mỗi SP số lượng từ 10 đến 20
> SELECT SOHD FROM CTHD WHERE MASP = 'BB01' AND SL BETWEEN 10 AND 20
> INTERSECT
> SELECT SOHD FROM CTHD WHERE MASP = 'BB02' AND SL BETWEEN 10 AND 20;
> ```

> [!tip] Bài tập áp dụng 5.1 – Phép toán tập hợp (trích QLBH III.14, QLGV III.11, QLBH III.17)
> 1. *(QLBH III.14)* In ra `MASP, TENSP` các sản phẩm do `'Trung Quoc'` sản xuất **hoặc** được bán ra trong ngày `1/1/2007`.
> 2. *(QLGV III.11)* Tìm họ tên giáo viên dạy môn `'CTRR'` cho **cả hai** lớp `'K11'` và `'K12'` trong cùng học kỳ `1` năm `2006`.
> 3. *(QLBH III.17)* In ra `MASP, TENSP` các sản phẩm do `'Trung Quoc'` sản xuất **không** bán được trong năm `2006`.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH III.14 (Hợp: UNION)
> > SELECT MASP, TENSP FROM SANPHAM WHERE NUOCSX = 'Trung Quoc'
> > UNION
> > SELECT SP.MASP, SP.TENSP
> > FROM SANPHAM SP
> > JOIN CTHD   CT ON SP.MASP = CT.MASP
> > JOIN HOADON HD ON CT.SOHD = HD.SOHD
> > WHERE HD.NGHD = '20070101';
> >
> > -- 2. QLGV III.11 (Giao: INTERSECT)
> > SELECT GV.HOTEN FROM GIAOVIEN GV JOIN GIANGDAY GD ON GV.MAGV = GD.MAGV
> > WHERE GD.MAMH = 'CTRR' AND GD.MALOP = 'K11' AND GD.HOCKY = 1 AND GD.NAM = 2006
> > INTERSECT
> > SELECT GV.HOTEN FROM GIAOVIEN GV JOIN GIANGDAY GD ON GV.MAGV = GD.MAGV
> > WHERE GD.MAMH = 'CTRR' AND GD.MALOP = 'K12' AND GD.HOCKY = 1 AND GD.NAM = 2006;
> >
> > -- 3. QLBH III.17 (Hiệu: EXCEPT)
> > SELECT MASP, TENSP FROM SANPHAM WHERE NUOCSX = 'Trung Quoc'
> > EXCEPT
> > SELECT SP.MASP, SP.TENSP
> > FROM SANPHAM SP
> > JOIN CTHD   CT ON SP.MASP = CT.MASP
> > JOIN HOADON HD ON CT.SOHD = HD.SOHD
> > WHERE YEAR(HD.NGHD) = 2006;
> > ```

> [!todo] ✍️ Học xong §5 (phép toán tập hợp) – có thể làm
> - [ ] [[Bài tập QLBH]] III.13 – "cùng lúc BB01 **và** BB02" → `INTERSECT`
> - [ ] [[Bài tập QLBH]] III.14 – "… **hoặc** …" giữa 2 nhóm → `UNION`
> - [ ] [[Bài tập QLGV]] III.11 – dạy **cả** K11 **và** K12 → `INTERSECT`
> - [ ] [[Đề thực hành - Phân tích dạng câu]] câu 3.2 dạng "**cả** … **và** …"
>
> 💡 Câu phủ định (QLBH III.15 → III.17) đã giải được bằng `EXCEPT`, học tiếp §6 để làm thêm cách `NOT EXISTS`.

---

## 6. Truy vấn con (Subquery) và Dạng phủ định

**Truy vấn con** là một câu `SELECT` nằm lồng bên trong một câu `SELECT` (hoặc `UPDATE`/`DELETE`) khác. Nó giúp bạn giải quyết những bài toán cần **tính một kết quả trung gian trước** rồi mới đem kết quả đó đi so sánh.

### 6.1. Phân biệt Truy vấn con Độc lập vs. Tương quan ⭐

| Tiêu chí | Truy vấn con Độc lập (Non-correlated) | Truy vấn con Tương quan (Correlated) |
| --- | --- | --- |
| **Cách nhận diện** | Câu con **không mượn cột nào** từ bảng ở câu ngoài. Bôi đen chạy riêng câu con vẫn chạy bình thường. | Câu con **có tham chiếu tới cột của bảng câu ngoài** (VD `WHERE S2.NUOCSX = S1.NUOCSX`). Bôi đen chạy riêng câu con sẽ báo lỗi. |
| **Cách SQL Server chạy** | Chạy **đúng 1 lần duy nhất** trước để ra 1 con số hoặc 1 danh sách cố định, rồi đưa cho câu ngoài dùng. | Hoạt động như **vòng lặp `for`**: cứ mỗi dòng `x` ở bảng ngoài, câu con lại chạy lại 1 lần với giá trị của dòng `x` đó! |
| **Ứng dụng chính** | So sánh với `MAX / AVG` toàn bảng, lọc `IN (...)`. | Tìm cực trị **trong từng nhóm**, `EXISTS / NOT EXISTS`, phép chia, lần thi sau cùng. |

```sql
-- 1. Truy vấn con ĐỘC LẬP: sản phẩm có giá cao hơn giá trung bình toàn bảng
--    Câu con chạy 1 lần ra 1 số (VD 20.500), rồi câu ngoài lọc GIA > 20500
SELECT MASP, TENSP, GIA
FROM SANPHAM
WHERE GIA > (SELECT AVG(GIA) FROM SANPHAM);

-- 2. Truy vấn con TƯƠNG QUAN: mỗi nước sản xuất, tìm sản phẩm có giá cao nhất
--    Với mỗi dòng S1 ở ngoài (VD S1 = 'BC01', NUOCSX = 'Singapore'),
--    câu con mới tìm MAX(GIA) của riêng 'Singapore' rồi đem so với S1.GIA!
SELECT S1.MASP, S1.TENSP, S1.NUOCSX, S1.GIA
FROM SANPHAM S1
WHERE S1.GIA = (
    SELECT MAX(S2.GIA)
    FROM SANPHAM S2
    WHERE S2.NUOCSX = S1.NUOCSX     -- <-- Cầu nối tương quan với bảng ngoài S1
);
```

### 6.2. Bốn vị trí đặt truy vấn con
1. **Trong `WHERE`** *(phổ biến nhất)*: dùng với `=`, `>`, `<`, `IN`, `ANY`, `ALL`, `EXISTS`.
2. **Trong `HAVING`**: so sánh giá trị gom nhóm với một cực trị (VD `HAVING COUNT(*) = (SELECT MAX(...) ...)`).
3. **Trong `FROM` (Bảng dẫn xuất / Derived Table)**: coi kết quả câu con như một bảng tạm để truy vấn tiếp — **bắt buộc phải đặt bí danh** (`AS T`).
   ```sql
   SELECT MAX(SL) FROM (SELECT MAKH, COUNT(*) AS SL FROM HOADON GROUP BY MAKH) AS T;
   ```
4. **Trong `SELECT`**: câu con chỉ được trả về **đúng 1 dòng, 1 cột** (thường để gắn thêm một cột thống kê phụ).

### 6.3. Bốn toán tử trong truy vấn con

| Toán tử | Cơ chế dễ hiểu | Khi nào dùng? |
| --- | --- | --- |
| **`[NOT] IN`** | Kiểm tra giá trị có nằm trong danh sách 1 cột của câu con không (`= v1 OR = v2 …`) | Dò danh sách mã/giá trị. ⚠️ **Tránh `NOT IN`** nếu câu con có thể chứa `NULL`! |
| **`<phép so sánh> ANY`** | So sánh lần lượt với từng phần tử rồi nối bằng **`OR`** (chỉ cần thắng **ít nhất 1** phần tử) | VD: `GIA > ANY (...)` $\Leftrightarrow$ lớn hơn giá trị **nhỏ nhất** của tập con |
| **`<phép so sánh> ALL`** | So sánh lần lượt với từng phần tử rồi nối bằng **`AND`** (phải thắng **tất cả** phần tử) | VD: `GIA >= ALL (...)` $\Leftrightarrow$ lớn hơn hoặc bằng **tất cả** (tìm `MAX`) |
| **`[NOT] EXISTS`** | Không so sánh giá trị, chỉ kiểm tra câu con có **trả về ít nhất 1 dòng** hay **rỗng (0 dòng)** | Phủ định an toàn với `NULL`, phép chia. Luôn là truy vấn **tương quan** |

### 6.4. Phân tích sâu: Bẫy `NULL` của `NOT IN` (Logic 3 giá trị) ⭐
Giả sử bảng `HOADON` có cột `MAKH = ('KH01', 'KH02', NULL)` (khách vãng lai). Bạn muốn tìm khách hàng chưa từng mua hàng và viết:
```sql
-- ❌ NGUY HIỂM: trả về 0 DÒNG (rỗng) dù thực tế có KH09 chưa mua!
SELECT MAKH, HOTEN FROM KHACHHANG
WHERE MAKH NOT IN (SELECT MAKH FROM HOADON);
```
**Tại sao lại ra rỗng?** Hãy tách `KH09 NOT IN ('KH01', 'KH02', NULL)` ra thành phép toán thật của SQL:
`KH09 <> 'KH01'  AND  KH09 <> 'KH02'  AND  KH09 <> NULL`
$\rightarrow$ `TRUE  AND  TRUE  AND  UNKNOWN` = **`UNKNOWN`**!
Mà `WHERE` chỉ giữ dòng nào là `TRUE` → `KH09` (và mọi khách hàng khác) đều bị loại sạch!

**Cách sửa an toàn:** Luôn dùng **`NOT EXISTS`** (hoặc `EXCEPT`), hoặc lọc `WHERE MAKH IS NOT NULL` trong câu con của `NOT IN`.

### 6.5. Ba cách viết dạng Phủ định ("không", "chưa từng")
*Ví dụ QLBH III.15: In ra các sản phẩm (`MASP, TENSP`) không bán được.*
```sql
-- Cách 1: NOT EXISTS (Khuyên dùng - an toàn tuyệt đối với NULL)
SELECT SP.MASP, SP.TENSP
FROM SANPHAM SP
WHERE NOT EXISTS (
    SELECT 1 FROM CTHD CT WHERE CT.MASP = SP.MASP
);

-- Cách 2: EXCEPT (Rất gọn và trực quan)
SELECT MASP, TENSP FROM SANPHAM
EXCEPT
SELECT SP.MASP, SP.TENSP FROM SANPHAM SP JOIN CTHD CT ON SP.MASP = CT.MASP;

-- Cách 3: NOT IN (Chỉ an toàn vì CTHD.MASP là khóa chính nên không có NULL)
SELECT MASP, TENSP FROM SANPHAM
WHERE MASP NOT IN (SELECT MASP FROM CTHD);
```

### 6.6. Bốn lỗi cú pháp hay gặp với truy vấn con
1. **Dùng dấu `=` khi câu con trả về nhiều dòng:** `WHERE TRIGIA = (SELECT TRIGIA FROM HOADON WHERE MAKH = 'KH01')` → lỗi *"Subquery returned more than 1 value"*. Sửa: đổi `=` thành `IN` hoặc thêm `MAX/MIN`.
2. **Bẫy `NULL` với `NOT IN`** (đã phân tích ở §6.4).
3. **Quên bí danh cho bảng dẫn xuất trong `FROM`:** `FROM (SELECT ...)` → phải thêm `AS T`.
4. **Câu con trong `WHERE` trả về hơn 1 cột:** `WHERE MASP IN (SELECT MASP, TENSP FROM CTHD)` → chỉ được chọn **1 cột** (`SELECT MASP`).

> [!tip] Bài tập áp dụng 6.1 – Truy vấn con & Phủ định (trích QLBH III.16, III.25, QLGV III.13, III.24)
> 1. *(QLBH III.16)* In ra `MASP, TENSP` các sản phẩm **không bán được trong năm 2006** (viết bằng `NOT EXISTS`).
> 2. *(QLBH III.25)* Tìm số hóa đơn (`SOHD`) có trị giá cao nhất **trong năm 2006**.
> 3. *(QLGV III.13)* Tìm giáo viên (`MAGV, HOTEN`) **không** được phân công giảng dạy bất kỳ môn học nào.
> 4. *(QLGV III.24)* Tìm họ tên lớp trưởng của lớp có sĩ số cao nhất.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH III.16: Với mỗi sản phẩm SP, không tồn tại dòng CTHD+HOADON năm 2006 nào chứa SP đó
> > SELECT SP.MASP, SP.TENSP
> > FROM SANPHAM SP
> > WHERE NOT EXISTS (
> >     SELECT 1
> >     FROM CTHD CT JOIN HOADON HD ON CT.SOHD = HD.SOHD
> >     WHERE CT.MASP = SP.MASP AND YEAR(HD.NGHD) = 2006
> > );
> >
> > -- 2. QLBH III.25: chú ý lọc YEAR(NGHD) = 2006 ở CẢ câu ngoài lẫn câu con!
> > SELECT SOHD FROM HOADON
> > WHERE YEAR(NGHD) = 2006
> >   AND TRIGIA = (SELECT MAX(TRIGIA) FROM HOADON WHERE YEAR(NGHD) = 2006);
> >
> > -- 3. QLGV III.13
> > SELECT GV.MAGV, GV.HOTEN
> > FROM GIAOVIEN GV
> > WHERE NOT EXISTS (SELECT 1 FROM GIANGDAY GD WHERE GD.MAGV = GV.MAGV);
> >
> > -- 4. QLGV III.24
> > SELECT HV.HO + ' ' + HV.TEN AS HOTEN
> > FROM LOP L JOIN HOCVIEN HV ON L.TRGLOP = HV.MAHV
> > WHERE L.SISO = (SELECT MAX(SISO) FROM LOP);
> > ```

> [!todo] ✍️ Học xong §6 (truy vấn con) – có thể làm
> - [ ] [[Bài tập QLBH]] III.15 → III.17 – phủ định (`NOT EXISTS` / `EXCEPT` / `NOT IN`)
> - [ ] [[Bài tập QLBH]] III.25, III.26 – so sánh với `MAX` (truy vấn con độc lập)
> - [ ] [[Bài tập QLGV]] III.5, III.12 → III.14 – phủ định
> - [ ] [[Bài tập QLGV]] III.24 – truy vấn con lấy `MAX(SISO)`
> - [ ] [[Bài tập QLGV#Phần II – DML|QLGV Phần II]] câu 1 → 4 – `UPDATE` có truy vấn con, `CASE`
> - [ ] [[Đề thực hành - Phân tích dạng câu]] câu 3.2 dạng "**chưa có** … nào"

---

## 7. Phép chia trong SQL

⭐ **Dấu hiệu nhận diện:** Đề bài có các chữ **"tất cả"**, **"mọi"**, **"ít nhất tất cả"**.
*Ví dụ kinh điển (QLBH III.18): Tìm số hóa đơn đã mua **tất cả** các sản phẩm do `'Singapore'` sản xuất.*

### Hiểu bản chất phép chia trên dữ liệu thật của QLBH
Trong QLBH, sản phẩm của Singapore chỉ có **2 món**: `BC01` và `BC02` (đây là **số chia**).
Ta xét bảng `CTHD` (hóa đơn nào mua món gì — đây là **số bị chia**):
- Hóa đơn `1001` mua: `TV02, ST01, BC01, BC02, ST08` → có đủ cả `BC01` và `BC02` → ✅ **Chọn!** (mua dư thêm món khác vẫn được).
- Hóa đơn `1014` mua: `BC02, BB02, BC04, BB01` → thiếu `BC01` → ❌ Loại.

Từ trực giác đó, ta có **3 cách viết trong SQL**:

#### Cách 1 – `GROUP BY` + `HAVING COUNT(DISTINCT)` (Dễ hiểu & nhanh nhất khi đi thi!)
*Tư duy:* Lọc ra các dòng mua sản phẩm Singapore, gom theo từng hóa đơn, rồi đếm xem hóa đơn đó mua được **bao nhiêu mã SP Singapore khác nhau**. Nếu bằng đúng **tổng số SP Singapore** trong bảng `SANPHAM` thì tức là đã mua đủ tất cả!
```sql
SELECT CT.SOHD
FROM CTHD CT
JOIN SANPHAM SP ON CT.MASP = SP.MASP
WHERE SP.NUOCSX = 'Singapore'          -- Chỉ đếm các món thuộc số chia!
GROUP BY CT.SOHD
HAVING COUNT(DISTINCT CT.MASP) = (
    SELECT COUNT(*) FROM SANPHAM WHERE NUOCSX = 'Singapore'
);
```
> [!warning] Chỗ cực dễ quên ở Cách 1
> Điều kiện lọc của **số chia** (`SP.NUOCSX = 'Singapore'`) phải xuất hiện ở **CẢ hai nơi**: ở `WHERE` bên ngoài (để không đếm nhầm món Việt Nam/Trung Quốc vào!) VÀ ở câu con trong `HAVING`.

#### Cách 2 – `NOT EXISTS` lồng 2 lớp (Chuẩn lý thuyết, dịch từ phép tính quan hệ $\forall \equiv \neg\exists\neg$)
*Tư duy bằng tiếng Việt:*
*"Hóa đơn `HD` mua **tất cả** sản phẩm Singapore"*
$\Longleftrightarrow$ *"Đối với hóa đơn `HD`, **không tồn tại** (`NOT EXISTS` ngoài) bất kỳ sản phẩm Singapore `SP` nào mà hóa đơn `HD` **chưa mua** (`NOT EXISTS` trong)."*
```sql
SELECT HD.SOHD
FROM HOADON HD
WHERE NOT EXISTS (                                -- Không tồn tại sản phẩm Singapore nào...
    SELECT 1 FROM SANPHAM SP
    WHERE SP.NUOCSX = 'Singapore'
      AND NOT EXISTS (                            -- ...mà hóa đơn HD KHÔNG mua nó
          SELECT 1 FROM CTHD CT
          WHERE CT.SOHD = HD.SOHD AND CT.MASP = SP.MASP
      )
);
```

#### Cách 3 – `NOT EXISTS` + `EXCEPT` (Rất trực quan!)
*Tư duy:* Lấy *(Tập tất cả SP Singapore)* **trừ đi** *(Tập SP hóa đơn `HD` đã mua)*. Nếu tập hiệu ra **rỗng (`NOT EXISTS`)** nghĩa là không còn thiếu món nào!
```sql
SELECT HD.SOHD
FROM HOADON HD
WHERE NOT EXISTS (
    SELECT MASP FROM SANPHAM WHERE NUOCSX = 'Singapore'
    EXCEPT
    SELECT MASP FROM CTHD CT WHERE CT.SOHD = HD.SOHD
);
```

> [!note] Biến thể có thêm điều kiện cho số bị chia (QLBH III.19)
> Đề hỏi: *"Tìm số hóa đơn **trong năm 2006** đã mua ít nhất tất cả sản phẩm Singapore"*.
> → Chỉ cần thêm `YEAR(HD.NGHD) = 2006` cho **hóa đơn** (số bị chia), còn **số chia** (sản phẩm Singapore) giữ nguyên không đổi!
> *(Lưu ý lý thuyết: Nếu số chia rỗng — không có SP Singapore nào — thì Cách 2 & 3 trả về mọi hóa đơn, còn Cách 1 trả về rỗng).*

> [!tip] Bài tập áp dụng 7.1 – Phép chia (trích QLBH III.19 & Đề 101 Câu 3.3)
> 1. *(QLBH III.19)* Tìm số hóa đơn **trong năm 2006** đã mua ít nhất tất cả các sản phẩm do `'Singapore'` sản xuất (viết bằng Cách 1 `GROUP BY`).
> 2. *(Đề 101 – Câu 3.3 – QLPT)* Tìm các phiếu tính tiền (`MaPTT, MaHD`) trong năm `2024` đã sử dụng **tất cả** các dịch vụ có đơn giá `<= 150.000`.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH III.19: nối thêm HOADON để lọc năm 2006
> > SELECT HD.SOHD
> > FROM HOADON HD
> > JOIN CTHD    CT ON HD.SOHD = CT.SOHD
> > JOIN SANPHAM SP ON CT.MASP = SP.MASP
> > WHERE YEAR(HD.NGHD) = 2006 AND SP.NUOCSX = 'Singapore'
> > GROUP BY HD.SOHD
> > HAVING COUNT(DISTINCT CT.MASP) = (
> >     SELECT COUNT(*) FROM SANPHAM WHERE NUOCSX = 'Singapore'
> > );
> >
> > -- 2. Đề 101 - Câu 3.3: số bị chia = PTT năm 2024; số chia = dịch vụ có DonGia <= 150000
> > SELECT ptt.MaPTT, ptt.MaHD
> > FROM PHIEUTINHTIEN ptt
> > JOIN CHITIETTTDV ct ON ptt.MaPTT = ct.MaPTT
> > JOIN DICHVU      dv ON ct.MaDV   = dv.MaDV
> > WHERE YEAR(ptt.NgayTinhTien) = 2024 AND dv.DonGia <= 150000
> > GROUP BY ptt.MaPTT, ptt.MaHD
> > HAVING COUNT(DISTINCT ct.MaDV) = (
> >     SELECT COUNT(*) FROM DICHVU WHERE DonGia <= 150000
> > );
> > ```

> [!todo] ✍️ Học xong §7 (phép chia) – có thể làm
> - [ ] [[Bài tập QLBH]] III.18, III.19 – hóa đơn mua **tất cả** SP Singapore (III.19: chỉ năm 2006)
> - [ ] [[Bài tập QLGV]] III.31, III.33 – đọc thêm §8 ngay bên dưới trước khi làm
> - [ ] [[Đề thực hành - Phân tích dạng câu]] câu 3.3
>
> 💡 Mỗi bài thử viết đủ 3 cách (`GROUP BY + HAVING COUNT`, `NOT EXISTS` lồng, `EXCEPT`) rồi so kết quả.

---

## 8. Phân biệt "Môn nào cũng đạt" (Phủ định) vs. "Đạt tất cả các môn" (Phép chia)

Đây là cặp câu hỏi "bẫy ngôn từ" nổi tiếng nhất của [[Bài tập QLGV]] (câu III.31 → III.34). Giả sử trường có **13 môn học** trong bảng `MONHOC`, xét 3 học viên ở lần thi 1:
- **An:** Mới thi 4 môn, cả 4 môn đều `Dat`.
- **Bình:** Thi 4 môn, 3 môn `Dat`, 1 môn `Khong Dat`.
- **Chi:** Thi đủ cả 13/13 môn trong trường, tất cả đều `Dat`.

| Câu hỏi | Ai thỏa mãn? | Bản chất logic | Kỹ thuật SQL |
| --- | :---: | --- | --- |
| **QLGV III.31:** *"Thi **môn nào cũng đạt** (lần 1)"* | **An, Chi** | Trong những môn *đã thi* ở lần 1, **không có môn nào rớt** (`Khong Dat`) — không bắt buộc phải thi đủ 13 môn! | **Phủ định** (`EXCEPT` / `NOT EXISTS` môn rớt ở lần 1) |
| **QLGV III.33:** *"Đã thi **tất cả các môn** đều đạt (lần 1)"* | Chỉ **Chi** | Số môn thi đạt lần 1 phải **bằng đúng tổng số môn** có trong bảng `MONHOC` (13/13) | **Phép chia** (`GROUP BY ... HAVING COUNT = (SELECT COUNT(*) FROM MONHOC)`) |

> [!example] So sánh code QLGV III.31 và III.33
> ```sql
> -- QLGV III.31 (Phủ định): đã thi lần 1, và KHÔNG CÓ môn nào không đạt ở lần 1
> SELECT DISTINCT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
> FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
> WHERE KQ.LANTHI = 1
> EXCEPT
> SELECT HV.MAHV, HV.HO + ' ' + HV.TEN
> FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
> WHERE KQ.LANTHI = 1 AND KQ.KQUA = 'Khong Dat';
>
> -- QLGV III.33 (Phép chia): số môn thi ĐẠT ở lần 1 = tổng số môn trong bảng MONHOC
> SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
> FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
> WHERE KQ.LANTHI = 1 AND KQ.KQUA = 'Dat'
> GROUP BY HV.MAHV, HV.HO, HV.TEN
> HAVING COUNT(DISTINCT KQ.MAMH) = (SELECT COUNT(*) FROM MONHOC);
> ```

---

## 9. Cực trị ("nhiều nhất", "cao nhất", "ít nhất") ⭐

Cần phân biệt rõ **2 dạng cực trị** khác hẳn nhau về tư duy:

### 9.1. Cực trị theo nhóm trên toàn bảng (ra 1 nhóm đứng đầu, có thể đồng hạng)
*Ví dụ QLBH III.40: Tìm khách hàng (`MAKH, HOTEN`) có số lần mua hàng **nhiều nhất**.*

Bạn có **3 cách viết chuẩn** (luôn giữ được người đồng hạng):
```sql
-- Cách 1: TOP 1 WITH TIES (ngắn gọn, dễ viết nhất khi đi thi!)
SELECT TOP 1 WITH TIES KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
GROUP BY KH.MAKH, KH.HOTEN
ORDER BY COUNT(*) DESC;

-- Cách 2: HAVING COUNT(*) >= ALL (...)
SELECT KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
GROUP BY KH.MAKH, KH.HOTEN
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*) FROM HOADON WHERE MAKH IS NOT NULL GROUP BY MAKH
);

-- Cách 3: HAVING COUNT(*) = (SELECT MAX(SL) FROM (bảng dẫn xuất) T)
SELECT KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
GROUP BY KH.MAKH, KH.HOTEN
HAVING COUNT(*) = (
    SELECT MAX(SL)
    FROM (SELECT COUNT(*) AS SL FROM HOADON WHERE MAKH IS NOT NULL GROUP BY MAKH) AS T
);
```
> [!caution] Tuyệt đối không dùng `TOP 1` trơn (thiếu `WITH TIES`)!
> Nếu có 2 khách hàng cùng mua nhiều nhất là 8 lần, `TOP 1` chỉ in 1 người và làm mất người còn lại → bị trừ điểm trong bài thi.

### 9.2. Cực trị **trong từng nhóm** (mỗi nhóm lấy người/món đứng đầu của riêng nhóm đó)
*Ví dụ QLBH III.43: **Mỗi nước sản xuất**, tìm sản phẩm (`MASP, TENSP`) có giá bán **cao nhất**.*

Ở đây bạn **không thể** dùng `TOP 1 WITH TIES` (vì nó chỉ trả về sản phẩm đắt nhất của cả thế giới, chứ không phải của *từng nước*). Ta dùng **truy vấn con tương quan**:
```sql
SELECT S1.NUOCSX, S1.MASP, S1.TENSP, S1.GIA
FROM SANPHAM S1
WHERE S1.GIA = (
    SELECT MAX(S2.GIA)
    FROM SANPHAM S2
    WHERE S2.NUOCSX = S1.NUOCSX    -- Chỉ tìm giá MAX trong CÙNG nước với S1
);
```
*(Cách đọc: Giữ lại sản phẩm `S1` nếu giá của nó bằng đúng mức giá lớn nhất trong tất cả các sản phẩm có cùng `NUOCSX` với `S1`.)*

> [!tip] Bài tập áp dụng 9.1 – Cực trị (trích QLBH III.41, III.42 & QLGV III.26)
> 1. *(QLBH III.41)* Tháng mấy trong năm `2006` có doanh số bán hàng cao nhất?
> 2. *(QLBH III.42)* Tìm sản phẩm (`MASP, TENSP`) có tổng số lượng bán ra **thấp nhất** trong năm `2006`.
> 3. *(QLGV III.26)* Tìm học viên (`MAHV, HOTEN`) có số môn đạt điểm `9, 10` nhiều nhất.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH III.41
> > SELECT TOP 1 WITH TIES MONTH(NGHD) AS THANG
> > FROM HOADON
> > WHERE YEAR(NGHD) = 2006
> > GROUP BY MONTH(NGHD)
> > ORDER BY SUM(TRIGIA) DESC;
> >
> > -- 2. QLBH III.42 (thấp nhất -> ORDER BY SUM(CT.SL) ASC)
> > SELECT TOP 1 WITH TIES SP.MASP, SP.TENSP
> > FROM SANPHAM SP
> > JOIN CTHD   CT ON SP.MASP = CT.MASP
> > JOIN HOADON HD ON CT.SOHD = HD.SOHD
> > WHERE YEAR(HD.NGHD) = 2006
> > GROUP BY SP.MASP, SP.TENSP
> > ORDER BY SUM(CT.SL) ASC;
> >
> > -- 3. QLGV III.26 (nhớ COUNT(DISTINCT MAMH) vì đề hỏi "số môn")
> > SELECT TOP 1 WITH TIES HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
> > FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
> > WHERE KQ.DIEM >= 9
> > GROUP BY HV.MAHV, HV.HO, HV.TEN
> > ORDER BY COUNT(DISTINCT KQ.MAMH) DESC;
> > ```

> [!todo] ✍️ Học xong §9 (cực trị) – có thể làm
> - [ ] [[Bài tập QLBH]] III.40 → III.42 – cực trị theo nhóm (KH mua nhiều nhất, tháng doanh số cao nhất, SP bán ít nhất)
> - [ ] [[Bài tập QLBH]] III.43 – cực trị **trong từng nhóm** (mỗi nước, SP giá cao nhất)
> - [ ] [[Bài tập QLBH]] III.45 – truy vấn con + cực trị
> - [ ] [[Bài tập QLGV]] III.25 → III.30 – cực trị theo nhóm / trong từng nhóm
> - [ ] [[Đề thực hành - Phân tích dạng câu]] câu 3.5 – "nhiều nhất / ít nhất"
>
> ⚠️ Dùng `TOP 1 WITH TIES` hoặc `HAVING … = MAX(…)`, không dùng `TOP 1` trơn.

---

## 10. Mẫu "lần thi sau cùng" (QLGV)

Trong [[QLGV - Quản lý giáo vụ]], một học viên có thể thi 1 môn nhiều lần (`LANTHI = 1, 2, 3`). Ví dụ học viên `K1102` thi môn `CSDL`:
- Lần 1: `4.00` · Lần 2: `4.25` · Lần 3: `4.50` → Lần thi sau cùng là lần `3`.
- Còn `K1101` chỉ thi 1 lần: `10.00` → Lần thi sau cùng là lần `1`.

**Điểm mấu chốt:** Lần thi sau cùng **không phải lúc nào cũng là 3**, mà là `MAX(LANTHI)` **ứng riêng với từng cặp `(MAHV, MAMH)`**! Vì thế ta luôn dùng mẫu **truy vấn con tương quan**:

```sql
-- QLGV III.17: Danh sách học viên và điểm thi môn CSDL (chỉ lấy lần thi sau cùng)
SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN, KQ.DIEM
FROM HOCVIEN HV
JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
WHERE KQ.MAMH = 'CSDL'
  AND KQ.LANTHI = (
      SELECT MAX(K2.LANTHI)
      FROM KETQUATHI K2
      WHERE K2.MAHV = KQ.MAHV AND K2.MAMH = KQ.MAMH
  );
```

### Phân biệt QLGV III.17 ("lần thi sau cùng") vs QLGV III.18 ("điểm cao nhất")
- **III.17 (Lần thi sau cùng):** Có thể lần cuối điểm thấp hơn lần trước, nên phải tìm đúng dòng có `LANTHI = MAX(LANTHI)` bằng truy vấn con tương quan như trên.
- **III.18 (Điểm cao nhất các lần thi):** Không cần quan tâm lần nào, chỉ cần `GROUP BY HV.MAHV, HV.HO, HV.TEN` rồi lấy `MAX(KQ.DIEM)`!

> [!tip] Bài tập áp dụng 10.1 – Lần thi sau cùng (trích QLGV III.18 & III.35**)
> 1. *(QLGV III.18)* In ra danh sách học viên và **điểm cao nhất** trong các lần thi môn `'Co So Du Lieu'`.
> 2. *(QLGV III.35\*\* – câu khó nhất QLGV)* Tìm học viên (`MAHV, HOTEN`) có điểm thi cao nhất **trong từng môn** *(chỉ tính điểm ở lần thi sau cùng)*.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLGV III.18
> > SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN, MAX(KQ.DIEM) AS DiemCaoNhat
> > FROM HOCVIEN HV
> > JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
> > JOIN MONHOC    MH ON KQ.MAMH = MH.MAMH
> > WHERE MH.TENMH = 'Co So Du Lieu'
> > GROUP BY HV.MAHV, HV.HO, HV.TEN;
> >
> > -- 2. QLGV III.35**: Chia làm 2 bước bằng CTE (WITH) cho siêu dễ đọc!
> > -- Bước 1: Tạo bảng tạm LanCuoi chỉ giữ lại kết quả lần thi sau cùng của mỗi (MAHV, MAMH)
> > -- Bước 2: Tìm cực trị trong từng nhóm (theo MAMH) trên bảng tạm LanCuoi
> > WITH LanCuoi AS (
> >     SELECT KQ.MAHV, KQ.MAMH, KQ.DIEM
> >     FROM KETQUATHI KQ
> >     WHERE KQ.LANTHI = (
> >         SELECT MAX(K2.LANTHI) FROM KETQUATHI K2
> >         WHERE K2.MAHV = KQ.MAHV AND K2.MAMH = KQ.MAMH
> >     )
> > )
> > SELECT LC.MAMH, HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN, LC.DIEM
> > FROM LanCuoi LC
> > JOIN HOCVIEN HV ON LC.MAHV = HV.MAHV
> > WHERE LC.DIEM = (
> >     SELECT MAX(LC2.DIEM) FROM LanCuoi LC2 WHERE LC2.MAMH = LC.MAMH
> > );
> > ```

> [!todo] ✍️ Học xong §10 (lần thi sau cùng) – có thể làm
> - [ ] [[Bài tập QLGV]] III.17, III.18 – điểm lần thi sau cùng / điểm cao nhất các lần thi
> - [ ] [[Bài tập QLGV]] III.32, III.34 – như III.31, III.33 nhưng chỉ xét **lần thi sau cùng**
> - [ ] [[Bài tập QLGV]] III.35** – cực trị trong từng nhóm + lần thi sau cùng (câu khó nhất)
>
> 🏁 Xong block này là đã phủ hết Phần III của QLBH và QLGV → luyện trọn [[Đề thực hành - Phân tích dạng câu|đề thực hành]] và đọc [[C11 - Quy trình khi làm bài thi]].

---

## 11. Tự kiểm tra tổng hợp

> [!question]- Câu 1: Câu lệnh sau bị lỗi gì? Sửa lại cho đúng.
> `SELECT NUOCSX, COUNT(*) AS SoSP FROM SANPHAM WHERE COUNT(*) >= 3 GROUP BY NUOCSX;`
> Không được dùng hàm gom nhóm `COUNT(*)` trong `WHERE` (vì `WHERE` chạy trước `GROUP BY`). Phải đưa xuống `HAVING`:
> `SELECT NUOCSX, COUNT(*) AS SoSP FROM SANPHAM GROUP BY NUOCSX HAVING COUNT(*) >= 3;`

> [!question]- Câu 2: Tại sao `SELECT MASP FROM SANPHAM WHERE MASP NOT IN (SELECT MAKH FROM HOADON)` (hoặc bất kỳ cột nào chứa `NULL`) lại trả về rỗng?
> Vì khi tập con chứa `NULL`, phép so sánh `x <> NULL` trả về `UNKNOWN`, kéo cả chuỗi `AND` của `NOT IN` thành `UNKNOWN` nên `WHERE` loại hết mọi dòng. Luôn ưu tiên dùng `NOT EXISTS` hoặc lọc `IS NOT NULL` trong câu con.

> [!question]- Câu 3: Muốn đếm số phiếu tính tiền trong năm 2024 của **từng hợp đồng** (kể cả hợp đồng có 0 phiếu), cần nhớ 2 quy tắc gì?
> 1. Dùng `LEFT JOIN` và đưa điều kiện `YEAR(NgayTinhTien) = 2024` lên mệnh đề **`ON`** (không để ở `WHERE`).
> 2. Dùng **`COUNT(ptt.MaPTT)`** (cột khóa chính bảng phải), tuyệt đối không dùng `COUNT(*)` vì dòng `NULL` sẽ bị đếm sai thành `1`.

> [!question]- Câu 4: Phân biệt 2 câu: *"3 khách hàng đầu tiên doanh số cao nhất"* và *"khách hàng nằm trong 3 hạng doanh số cao nhất"*.
> - *"3 khách hàng đầu tiên"*: `SELECT TOP 3 ... ORDER BY DOANHSO DESC` (lấy tối đa 3 dòng).
> - *"3 hạng cao nhất"*: `WHERE DOANHSO IN (SELECT DISTINCT TOP 3 DOANHSO FROM KHACHHANG ORDER BY DOANHSO DESC)` (lấy 3 **mức** doanh số khác nhau, có thể ra nhiều hơn 3 khách hàng nếu đồng doanh số).

---
⬅️ [[C05 - SQL - DDL và DML]] · ➡️ [[C07 - Phép tính quan hệ]] · 🏠 [[Trang chủ]]
