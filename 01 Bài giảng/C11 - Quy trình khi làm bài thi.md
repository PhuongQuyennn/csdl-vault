---
tags: [csdl, bai-giang, chuong-11, de-thi, meo-lam-bai]
chuong: 11
trang-thai: chua-hoc
---

# Chương 11 – Quy trình làm bài thi và Các bẫy kinh điển

> [!abstract] Mục tiêu chương học
> - Tránh triệt để **4 lỗi kinh điển khi dùng `JOIN`** khiến truy vấn chạy không báo lỗi nhưng **ra sai kết quả**.
> - Nắm **quy trình 5 bước làm bài thi thực hành IT004** (phân bổ thời gian, thứ tự làm câu nào trước để ăn trọn điểm).
> - Biết cách đọc đề và gỡ rối nhanh khi câu truy vấn không ra kết quả như mong đợi.
>
> 🔗 Xem kết hợp với: [[Đề thực hành - Phân tích dạng câu]] và [[Nhận diện dạng câu truy vấn]].

---

## 1. Bốn lỗi kinh điển khi dùng phép kết

Trong SQL, lỗi đáng sợ nhất **không phải lỗi đỏ cú pháp** (vì máy báo cho bạn biết ngay), mà là **lỗi logic**: câu lệnh chạy xanh mượt nhưng kết quả bị thiếu dòng hoặc bị nhân đôi số liệu. Dưới đây là 4 cái bẫy phổ biến nhất trong phòng thi.

### Lỗi 1: Đặt điều kiện bảng phụ ở `WHERE` làm "chết" `LEFT JOIN`
- **Tình huống hay gặp:** Đề có từ khóa *"Với mỗi …"*, *"kể cả những … chưa có …"* (điển hình là **Câu 3.4** đề thực hành).
- **Vì sao bị sai?** `LEFT JOIN` cứu các dòng không khớp ở bảng trái bằng cách điền `NULL` sang toàn bộ cột của bảng phải. Sau đó `WHERE` mới chạy: mọi phép so sánh với `NULL` (như `YEAR(NULL) = 2024`) đều trả về `UNKNOWN` và bị `WHERE` loại bỏ sạch. Kết quả là `LEFT JOIN` âm thầm biến thành `INNER JOIN`!
- **Cách sửa:** Mọi điều kiện lọc trên **bảng bên phải (bảng phụ)** phải đưa lên mệnh đề **`ON`**.

```sql
-- Đề: "Với mỗi phòng trọ, cho biết số hợp đồng ký trong năm 2024, kể cả phòng chưa ký hợp đồng nào."

-- ❌ SAI: phòng chưa ký HĐ bị WHERE YEAR(NULL) = 2024 giết sạch
SELECT pt.MaPT, COUNT(hd.MaHD) AS SoHD
FROM PHONGTRO pt
LEFT JOIN HOPDONG hd ON pt.MaPT = hd.MaPT
WHERE YEAR(hd.NgayKy) = 2024
GROUP BY pt.MaPT;

-- ✅ ĐÚNG: đưa điều kiện bảng phải lên ON
SELECT pt.MaPT, COUNT(hd.MaHD) AS SoHD
FROM PHONGTRO pt
LEFT JOIN HOPDONG hd
       ON pt.MaPT = hd.MaPT AND YEAR(hd.NgayKy) = 2024
GROUP BY pt.MaPT;
```

---

### Lỗi 2: Dùng `COUNT(*)` sau `LEFT JOIN` (ra `1` thay vì `0`)
- **Tình huống hay gặp:** Bạn đã sửa Lỗi 1 đúng rồi, nhưng khi đếm lại viết `COUNT(*)`.
- **Vì sao bị sai?** Hãy nhìn bảng trung gian sau `LEFT JOIN` với phòng `PT02` chưa từng có hợp đồng nào:

| `pt.MaPT` | `hd.MaHD` |
| --- | --- |
| `PT01` | `HD01` |
| `PT01` | `HD02` |
| `PT02` | **`NULL`** |

  Dù `PT02` không có hợp đồng nào, nó vẫn chiếm **1 dòng** trong bảng trên!
  - `COUNT(*)` đếm số dòng vật lý → nhóm `PT02` có 1 dòng → trả về **`1`** (sai!).
  - `COUNT(hd.MaHD)` bỏ qua giá trị `NULL` → nhóm `PT02` có 0 giá trị khác `NULL` → trả về đúng **`0`**!
- **Cách sửa:** Sau `LEFT JOIN`, **luôn `COUNT(khóa_chính_bảng_phải)`**, tuyệt đối không dùng `COUNT(*)`.

---

### Lỗi 3: Lỗi nhân dòng (Fan-out) khi `JOIN` bảng "1 – Nhiều" rồi `SUM`
- **Tình huống hay gặp:** Nối bảng cha (`HOADON` – mức 1 hóa đơn) với bảng con (`CTHD` – mức 1 món hàng trong hóa đơn), rồi tính `SUM` trên cột của **bảng cha** (`HOADON.TRIGIA`).
- **Minh họa trực quan lý do sai:** Giả sử khách `KH01` chỉ có **1 hóa đơn `1001`** trị giá **`500.000đ`**, trong đó mua **3 món hàng** (`BC01`, `BC02`, `ST01`). Khi bạn `JOIN HOADON` với `CTHD`, bảng kết quả bị nhân thành **3 dòng**:

| `MAKH` | `SOHD` | `TRIGIA` *(bị lặp 3 lần!)* | `MASP` | `SL` |
| --- | --- | :---: | --- | :---: |
| `KH01` | `1001` | **500.000** | `BC01` | 5 |
| `KH01` | `1001` | **500.000** | `BC02` | 10 |
| `KH01` | `1001` | **500.000** | `ST01` | 2 |

  Lúc này nếu bạn tính `SUM(hd.TRIGIA)`, SQL cộng cả 3 dòng lại ra **`1.500.000đ`** — gấp 3 lần thực tế!
- **Cách sửa:**
  1. Nếu không cần cột của bảng con → **đừng `JOIN` bảng con vào**.
  2. Nếu bắt buộc lấy số liệu ở cả bảng cha lẫn bảng con → **gom nhóm (`GROUP BY`) bảng con trước** trong một truy vấn con về cùng cấp độ (độ hạt) với bảng cha, rồi mới `JOIN`!

```sql
-- Đề: Với mỗi khách hàng, tính tổng trị giá các hóa đơn VÀ tổng số lượng sản phẩm đã mua.

-- ❌ SAI: nối thẳng KHACHHANG -> HOADON -> CTHD khiến TRIGIA bị nhân theo số dòng CTHD
SELECT kh.MAKH, kh.HOTEN, SUM(hd.TRIGIA) AS TongTriGia, SUM(ct.SL) AS TongSL
FROM KHACHHANG kh
JOIN HOADON hd ON kh.MAKH = hd.MAKH
JOIN CTHD   ct ON hd.SOHD = ct.SOHD
GROUP BY kh.MAKH, kh.HOTEN;

-- ✅ ĐÚNG: gom CTHD lên mức từng hóa đơn (1 SOHD = 1 dòng) trước rồi mới JOIN
SELECT kh.MAKH, kh.HOTEN,
       ISNULL(SUM(hd.TRIGIA), 0) AS TongTriGia,
       ISNULL(SUM(x.SL_HD), 0)   AS TongSL
FROM KHACHHANG kh
LEFT JOIN HOADON hd ON kh.MAKH = hd.MAKH
LEFT JOIN (
    SELECT SOHD, SUM(SL) AS SL_HD
    FROM CTHD
    GROUP BY SOHD
) x ON hd.SOHD = x.SOHD
GROUP BY kh.MAKH, kh.HOTEN;
```

---

### Lỗi 4: Dùng `INNER JOIN` kèm dấu khác (`<>`) cho câu *"Chưa từng …"*
- **Tình huống hay gặp:** Đề hỏi *"Tìm sản phẩm chưa từng được bán trong năm 2006"*.
- **Vì sao `JOIN` + `WHERE YEAR(NGHD) <> 2006` sai kép?**
  1. Những sản phẩm **chưa từng bán bao giờ** (không xuất hiện trong `CTHD`) bị `INNER JOIN` loại ngay từ đầu!
  2. Sản phẩm `BC01` bán cả năm 2006 lẫn năm 2007: dòng năm 2007 thỏa `YEAR <> 2006`, nên máy vẫn giữ `BC01` lại và báo nhầm là *"chưa bán năm 2006"*!
  → Lý do gốc: `WHERE` chỉ nhìn từng dòng đơn lẻ, không biết các dòng khác của cùng sản phẩm đó có bán trong 2006 hay không.
- **Cách sửa:** Mọi câu *"không / chưa từng"* luôn dùng tư duy **tập hợp**: **`NOT EXISTS`** (an toàn nhất), **`EXCEPT`**, hoặc **`LEFT JOIN ... WHERE bảng_phải.Key IS NULL`**.

---

## 2. Quy trình 5 bước giải trọn một đề thi thực hành UIT

Một đề thi thực hành IT004 chuẩn (như các đề 101 → 302 trong [[Đề thực hành - Phân tích dạng câu]]) luôn xoay quanh **3 phần lớn**. Làm theo đúng trình tự dưới đây giúp bạn không bị rối và lấy chắc điểm tối đa:

```mermaid
flowchart LR
    B1[Bước 1<br/>Tạo DB + Bảng + PK + FK<br/>10 phút] --> B2[Bước 2<br/>Câu 2.1 & 2.2: CHECK<br/>5 phút]
    B2 --> B3[Bước 3<br/>Câu 2.3: TRIGGER<br/>15 phút]
    B3 --> B4[Bước 4<br/>Câu 3.1 → 3.5: SELECT<br/>35 phút]
    B4 --> B5[Bước 5<br/>Chạy lại toàn file & Check<br/>10 phút]
```

### Bước 1 – Tạo CSDL, Bảng và Khóa (Câu 1 – 10 phút)
1. Viết `CREATE DATABASE TenDB; GO USE TenDB; GO`.
2. Tạo **tất cả các bảng** trước, trong `CREATE TABLE` **chỉ khai báo `PRIMARY KEY`** (chọn đúng `char` cho mã, `nvarchar` cho tiếng Việt có dấu, `money` cho tiền, `smalldatetime` cho ngày).
3. Chạy `ALTER TABLE ... ADD CONSTRAINT FK_... FOREIGN KEY ...` cho tất cả khóa ngoại ở cuối Câu 1.
4. Bôi đen chạy thử ngay Câu 1 xem xanh 100% chưa.

### Bước 2 – Ràng buộc `CHECK` (Câu 2.1 & 2.2 – 5 phút)
- Đọc đề xem ràng buộc chỉ nằm trên **1 dòng của 1 bảng** không → dùng `ALTER TABLE ... ADD CONSTRAINT CK_... CHECK (...)`.
- Kiểm tra kỹ chuỗi tiếng Việt có tiền tố **`N'...'`** chưa (VD `N'Đã thanh toán'`).

### Bước 3 – Ràng buộc `TRIGGER` (Câu 2.3 – 15 phút)
1. Đọc kỹ đề hỏi trên **bảng nào** và **thao tác nào** (`INSERT`, `UPDATE`, hay `DELETE` — đề thi thực hành thường chỉ rõ một thao tác cụ thể!).
2. Xác định dùng bảng ảo **`inserted`** (nếu `INSERT/UPDATE`) hay **`deleted`** (nếu `DELETE`).
3. Viết trước câu `SELECT 1 ...` tìm **dòng vi phạm**, rồi mới bọc vào khung `IF EXISTS (...) BEGIN RAISERROR(...); ROLLBACK TRANSACTION; END`.
4. Đặt `GO` ngay trước `CREATE TRIGGER`. *(Chi tiết các mẫu xem [[Lab - Trigger trong SQL Server]].)*

### Bước 4 – Năm câu truy vấn `SELECT` (Câu 3.1 → 3.5 – 35 phút)
Đọc từng câu theo quy trình **4 câu hỏi tự vấn**:
1. **Đề bảo in ra cột nào?** → viết khung `SELECT ...` trước.
2. **Các cột đó nằm ở những bảng nào?** → nhìn sơ đồ khóa ngoại để vẽ đường `JOIN` ngắn nhất.
3. **Gạch chân từ khóa đặc biệt** để nhận diện dạng bài (tra [[Nhận diện dạng câu truy vấn]]):
   - *"cả … và …"* → `INTERSECT` (hoặc `GROUP BY ... HAVING COUNT(DISTINCT ...) = 2`).
   - *"nhưng chưa có … nào"* → `EXCEPT` / `NOT EXISTS`.
   - *"tất cả"* → Phép chia (`GROUP BY ... HAVING COUNT(DISTINCT ...) = (SELECT COUNT(*) ...)`).
   - *"với mỗi …"* → `LEFT JOIN` (điều kiện bảng phải đặt ở `ON` + `COUNT(khóa_bảng_phải)`).
   - *"nhiều nhất / ít nhất"* → `TOP 1 WITH TIES` (hoặc `HAVING ... = (SELECT MAX/MIN ...)`).
4. **Viết từ trong ra ngoài:** Với câu có truy vấn con, viết câu con trước rồi mới lồng vào câu ngoài.

### Bước 5 – Rà soát 10 phút cuối (tránh mất điểm oan)
- Đánh số comment rõ `-- Câu 1`, `-- Câu 2.1`, `-- Câu 3.1`...
- Nhớ kiểm tra:
  - Đã có `N'...'` trước mọi chữ tiếng Việt có dấu chưa?
  - Có `TOP 1` nào quên `WITH TIES` không?
  - Có `LEFT JOIN` nào để nhầm điều kiện bảng phải ở `WHERE` hoặc dùng `COUNT(*)` không?
  - Có câu `SELECT` nào cần `DISTINCT` do `JOIN` nhiều bảng sinh dòng trùng không?
- **Quan trọng nhất:** Xóa CSDL tạo lại (hoặc chạy toàn bộ file từ dòng đầu đến dòng cuối một lượt) để đảm bảo file `.sql` nộp lên **không văng bất kỳ lỗi cú pháp nào**.

---

## 3. Bài tập luyện sửa lỗi (Debug tình huống thi thật)

> [!tip] Bài tập áp dụng 3.1 – Tìm và sửa lỗi sai trong 3 câu SQL sau
> **Câu A (Đề 101 – Câu 3.4):** *"Với mỗi hợp đồng (`MaHD, MaCD`), đếm số phiếu tính tiền đã thanh toán năm 2024."*
> ```sql
> SELECT hd.MaHD, hd.MaCD, COUNT(*) AS SoPhieu
> FROM HOPDONG hd LEFT JOIN PHIEUTINHTIEN ptt ON hd.MaHD = ptt.MaHD
> WHERE ptt.TinhTrangTT = N'Đã thanh toán' AND YEAR(ptt.NgayTinhTien) = 2024
> GROUP BY hd.MaHD, hd.MaCD;
> ```
>
> **Câu B (QLBH III.13):** *"Tìm số hóa đơn mua cùng lúc BB01 và BB02."*
> ```sql
> SELECT SOHD FROM CTHD WHERE MASP = 'BB01' AND MASP = 'BB02';
> ```
>
> **Câu C (QLBH III.40):** *"Tìm khách hàng có số lần mua nhiều nhất."*
> ```sql
> SELECT TOP 1 KH.MAKH, KH.HOTEN
> FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
> GROUP BY KH.MAKH, KH.HOTEN
> ORDER BY COUNT(*) DESC;
> ```
>
> > [!question]- Xem đáp án sửa lỗi
> > - **Câu A dính 2 lỗi (Lỗi 1 + Lỗi 2):**
> >   1. Để điều kiện bảng phải (`ptt.TinhTrangTT`, `YEAR(ptt.NgayTinhTien)`) ở `WHERE` làm mất các hợp đồng có 0 phiếu → chuyển lên **`ON`**.
> >   2. Dùng `COUNT(*)` sẽ đếm hợp đồng không có phiếu thành `1` → đổi thành **`COUNT(ptt.MaPTT)`**.
> > - **Câu B sai logic `WHERE`:** Một dòng `CTHD` không thể đồng thời có `MASP = 'BB01'` và `'BB02'` → sửa bằng **`INTERSECT`** giữa 2 câu `SELECT SOHD` (hoặc `WHERE MASP IN ('BB01', 'BB02') GROUP BY SOHD HAVING COUNT(DISTINCT MASP) = 2`).
> > - **Câu C thiếu `WITH TIES`:** Nếu có nhiều khách hàng đồng số lần mua cao nhất, `TOP 1` sẽ bỏ sót → sửa thành **`SELECT TOP 1 WITH TIES`**.

> [!todo] ✍️ Luyện tập tổng hợp trước kỳ thi
> - [ ] Tự làm lại trọn vẹn 1 đề QLPT (`101` hoặc `201`) trong 75 phút không xem đáp án → đối chiếu [[Đề thực hành - Phân tích dạng câu]]
> - [ ] Tự làm lại trọn vẹn 1 đề QLKB (`301` hoặc `302`) trong 75 phút → kiểm tra checklist Bước 5
> - [ ] Ôn nhanh bảng từ khóa [[Nhận diện dạng câu truy vấn]] và [[SQL Cheatsheet]] trước khi vào phòng thi

---
⬅️ [[C10 - Dạng chuẩn và chuẩn hóa]] · 🏠 [[Trang chủ]]
