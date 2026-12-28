---
tags: [csdl, bai-giang, chuong-2, er]
chuong: 2
trang-thai: chua-hoc
---

# Chương 2 – Mô hình Thực thể – Kết hợp (ER)

> [!abstract] Mục tiêu chương học
> - Hiểu vị trí của mô hình ER trong quy trình thiết kế CSDL.
> - Phân biệt chính xác **thực thể, thuộc tính (đơn/phức hợp/đa trị/suy diễn), khóa, thực thể yếu, mối kết hợp đệ quy**.
> - Nắm chắc phương pháp xác định **bản số `(min, max)`** và phân biệt `1-1`, `1-n`, `n-n` mà không bị lộn chiều.
> - Đọc và vẽ được sơ đồ ER từ mô tả bài toán để bước sang [[C03 - Mô hình dữ liệu quan hệ]].

---

## 1. Mô hình ER nằm ở đâu trong quy trình thiết kế CSDL?

Khi khách hàng đưa cho bạn một bài toán bằng lời văn (VD: *"Hãy xây dựng hệ thống quản lý bán hàng"*), bạn **không nên** nhảy thẳng vào SQL gõ `CREATE TABLE` ngay, vì rất dễ thiết kế thiếu bảng hoặc sai quan hệ. Quy trình chuẩn gồm 4 bước:

```mermaid
flowchart LR
    A[1. Phân tích yêu cầu<br/>Mô tả nghiệp vụ] --> B[2. Thiết kế quan niệm<br/>Vẽ sơ đồ ER]
    B --> C[3. Thiết kế logic<br/>Chuyển sang Bảng quan hệ]
    C --> D[4. Thiết kế vật lý<br/>Cài SQL, Index, lưu trữ]
```

**Mô hình ER (Entity – Relationship)** chính là bản vẽ thiết kế ở Bước 2: trực quan, không phụ thuộc vào phần mềm SQL Server hay MySQL, giúp người thiết kế và khách hàng thống nhất nghiệp vụ trước khi lập trình.

---

## 2. Các thành phần cơ bản của sơ đồ ER

| Thành phần | Hiểu đơn giản là gì? | Ký hiệu chuẩn Chen | Ví dụ trong [[QLBH - Quản lý bán hàng]] |
| --- | --- | --- | --- |
| **Loại thực thể (Entity Type)** | Những "đối tượng chính" cần quản lý (thường là **danh từ**) | Hình chữ nhật | `KHACHHANG`, `NHANVIEN`, `SANPHAM`, `HOADON` |
| **Thuộc tính (Attribute)** | Các thông tin chi tiết mô tả đặc điểm của thực thể | Hình elip | `HOTEN`, `GIA`, `NGSINH`, `DCHI` |
| **Thuộc tính khóa (Key)** | Thuộc tính dùng để **phân biệt duy nhất** từng đối tượng | Hình elip, **gạch dưới tên** | <u>`MAKH`</u>, <u>`MASP`</u>, <u>`SOHD`</u> |
| **Mối kết hợp (Relationship)** | Sự liên kết / hành động giữa các thực thể (thường là **động từ**) | Hình thoi | Khách hàng *"mua"* Hóa đơn; Nhân viên *"lập"* Hóa đơn |
| **Thực thể yếu (Weak Entity)** | Đối tượng không tự tồn tại độc lập, không có khóa riêng đầy đủ | Chữ nhật **viền đôi** | Chi tiết phụ thuộc vào thực thể chủ (xem §4) |

### Phân loại các kiểu thuộc tính (rất quan trọng khi chuyển sang bảng ở C03)
1. **Đơn vs. Phức hợp:**
   - *Đơn:* Không tách nhỏ nữa (`GIA`, `GIOITINH`).
   - *Phức hợp:* Có thể tách thành nhiều phần con. VD: `HOTEN` tách thành `HO` và `TEN` (như trong [[QLGV - Quản lý giáo vụ]]), hay `DIACHI` tách thành *Số nhà, Đường, Quận, Thành phố*.
2. **Đơn trị vs. Đa trị:**
   - *Đơn trị:* Mỗi đối tượng chỉ có **1** giá trị tại một thời điểm (VD: mỗi học viên có 1 `NGSINH`).
   - *Đa trị (elip viền đôi):* Một đối tượng có thể có **nhiều** giá trị cùng lúc (VD: một khách hàng có thể có 2–3 `SODT` khác nhau).
3. **Lưu trữ vs. Suy diễn (elip nét đứt):**
   - *Suy diễn:* Giá trị có thể tính toán được từ các dữ liệu khác. VD: `TUOI` suy ra từ `NGSINH`; `DOANHSO` = tổng `TRIGIA` các hóa đơn; `TRIGIA` = tổng `SL × GIA`; `SISO` = đếm số học viên của lớp.

> [!warning] Lưu ý thực tế về thuộc tính suy diễn
> Nếu ta vẫn cố tình lưu thuộc tính suy diễn xuống bảng để truy vấn nhanh hơn (như `DOANHSO`, `TRIGIA` trong QLBH hay `SISO` trong QLGV), thì bắt buộc phải viết **Ràng buộc toàn vẹn bằng Trigger** để mỗi khi hóa đơn thay đổi, dữ liệu suy diễn không bị sai lệch → học ở [[C08 - Ràng buộc toàn vẹn]].

---

## 3. Bản số (Cardinality) của mối kết hợp ⭐

Đây là phần sinh viên hay xác định sai nhất. **Bản số** cho biết: *một cá thể bên này được phép tham gia liên kết với **ít nhất bao nhiêu (`min`)** và **nhiều nhất bao nhiêu (`max`)** cá thể bên kia?*

### Cách hỏi 2 chiều để xác định bản số không bao giờ nhầm
Giả sử xét mối kết hợp **mua** giữa `KHACHHANG` và `HOADON` trong QLBH. Hãy tự đặt **đúng 2 câu hỏi**:

- **Chiều 1 (đứng từ 1 `KHACHHANG` nhìn sang `HOADON`):**
  *"Một khách hàng thành viên có thể mua tối thiểu bao nhiêu hóa đơn, tối đa bao nhiêu hóa đơn?"*
  → Tối thiểu **0** (mới đăng ký thẻ, chưa mua), tối đa **n** (mua nhiều lần) ⇒ Cặp `(0, n)` đặt phía nhánh `KHACHHANG`.
- **Chiều 2 (đứng từ 1 `HOADON` nhìn sang `KHACHHANG`):**
  *"Một hóa đơn thuộc về tối thiểu bao nhiêu khách hàng thành viên, tối đa bao nhiêu?"*
  → Đọc tân từ QLBH: khách vãng lai thì `MAKH` để trống (`NULL`) nên tối thiểu **0**; nếu có thì 1 hóa đơn chỉ thuộc tối đa **1** khách hàng ⇒ Cặp `(0, 1)` đặt phía nhánh `HOADON`.

> [!important] Cách đọc loại mối kết hợp (`1-1`, `1-n`, `n-n`) từ hai giá trị `max`
> Chỉ cần lấy **2 con số `max`** ở hai đầu ghép lại:
> - `max = 1` và `max = 1` → **Mối kết hợp `1 – 1`** (VD: 1 Lớp có 1 Lớp trưởng; 1 Học viên làm lớp trưởng tối đa 1 Lớp).
> - `max = 1` và `max = n` → **Mối kết hợp `1 – n`** (VD: 1 Khách hàng có nhiều Hóa đơn; 1 Hóa đơn của tối đa 1 Khách hàng).
> - `max = n` và `max = n` → **Mối kết hợp `n – n`** (VD: 1 Hóa đơn mua nhiều Sản phẩm; 1 Sản phẩm nằm trong nhiều Hóa đơn).

### Thuộc tính trên mối kết hợp `n – n`
Xét số lượng mua **`SL`** giữa `HOADON` và `SANPHAM`:
- Đặt `SL` ở bảng `HOADON` được không? ❌ Không, vì 1 hóa đơn mua 5 món khác nhau, mỗi món một số lượng.
- Đặt `SL` ở bảng `SANPHAM` được không? ❌ Không, vì cùng 1 cây bút chì `BC01` nhưng hóa đơn 1001 mua 5 cây, hóa đơn 1014 mua 80 cây.
→ **`SL` phụ thuộc vào CẢ cặp `(Hóa đơn, Sản phẩm)`**, nên nó là **thuộc tính của mối kết hợp `n – n`** (sang C03 sẽ trở thành bảng `CTHD(SOHD, MASP, SL)`).

### Ví dụ hoàn chỉnh: Sơ đồ ER của QLBH

```mermaid
erDiagram
    KHACHHANG |o--o{ HOADON : "mua (0..1 - 0..n)"
    NHANVIEN  ||--o{ HOADON : "lập (1..1 - 0..n)"
    HOADON    ||--|{ CTHD   : "gồm (ít nhất 1 SP)"
    SANPHAM   ||--o{ CTHD   : "có trong (0..n)"
```

*Đọc sơ đồ trên theo đúng tân từ QLBH:*
- `KHACHHANG |o--o{ HOADON`: Một hóa đơn có thể không có khách thành viên (`0..1` → `MAKH` được `NULL`), một khách mua `0..n` hóa đơn.
- `HOADON ||--|{ CTHD`: Một hóa đơn phải có **ít nhất 1** chi tiết hóa đơn (`min = 1`). Lưu ý: ràng buộc `min = 1` này **không** cài được bằng `FOREIGN KEY` thông thường mà phải dùng **Trigger** (QLBH I.13).

---

## 4. Thực thể yếu và Mối kết hợp đệ quy

### 4.1. Thực thể yếu (Weak Entity)
Là thực thể **không có khóa chính đủ mạnh để tự đứng một mình**, mà phải "mượn" khóa của thực thể chủ (thực thể mạnh) để phân biệt các dòng.
- **Ví dụ trong [[QLGV - Quản lý giáo vụ]]:** `KETQUATHI` lưu `LANTHI` (`1, 2, 3`), `NGTHI`, `DIEM`, `KQUA`. Nếu chỉ nói *"Lần thi số 1"*, ta hoàn toàn không biết là của học viên nào, môn nào! Vì vậy `KETQUATHI` phải ghép khóa của `HOCVIEN` (`MAHV`) và `MONHOC` (`MAMH`) cùng với khóa riêng phần `LANTHI` để tạo thành khóa chính đầy đủ `(MAHV, MAMH, LANTHI)`.

### 4.2. Mối kết hợp đệ quy (Tự kết hợp – Recursive Relationship)
Là mối kết hợp giữa một loại thực thể với **chính nó** (với hai vai trò khác nhau).
- **Ví dụ trong QLGV:** Một `MONHOC` có thể là môn **học trước** (tiên quyết) của nhiều `MONHOC` khác, và một `MONHOC` cũng có thể yêu cầu nhiều môn học trước (VD: muốn học `CSDL` phải học trước `CTRR` và `CTDLGT`). Đây là mối kết hợp đệ quy **`n – n`** trên `MONHOC`, chuyển sang bảng thành `DIEUKIEN(MAMH, MAMH_TRUOC)`.

---

## 5. Bài tập áp dụng (từ Lab01 & CSDL mẫu UIT)

> [!tip] Bài tập áp dụng 5.1 – Phân tích thực thể & bản số (trích Lab01 – CSDL Mua sách)
> Cho mô tả nghiệp vụ CSDL Quản lý mua sách ([[Lab01 - SQL Server, DDL và DML]]):
> - Mỗi khách hàng (`KHACHHANG`) có thể lập nhiều phiếu mua (`PHIEUMUA`), có thể chưa lập phiếu nào; mỗi phiếu mua chỉ do đúng 1 khách hàng lập.
> - Mỗi phiếu mua gồm ít nhất 1 cuốn sách (`SACH`); một cuốn sách có thể nằm trong 0 hoặc nhiều phiếu mua.
>
> **Yêu cầu:**
> 1. Xác định các loại thực thể và mối kết hợp.
> 2. Xác định bản số `(min, max)` và loại mối kết hợp (`1-1`, `1-n`, `n-n`) cho từng cặp.
>
> > [!question]- Xem đáp án & giải thích
> > 1. **Thực thể:** `KHACHHANG`, `PHIEUMUA`, `SACH`.
> > 2. **Bản số & Loại mối kết hợp:**
> >    - `KHACHHANG` – *"lập"* – `PHIEUMUA`:
> >      - 1 Khách hàng lập `(0, n)` Phiếu mua.
> >      - 1 Phiếu mua thuộc đúng `(1, 1)` Khách hàng.
> >      - ⇒ Loại **`1 – n`**.
> >    - `PHIEUMUA` – *"gồm"* – `SACH`:
> >      - 1 Phiếu mua gồm `(1, n)` Sách (ít nhất 1).
> >      - 1 Sách có trong `(0, n)` Phiếu mua.
> >      - ⇒ Loại **`n – n`** (khi chuyển sang quan hệ trở thành bảng `CHITIET_PHIEUMUA(MaSach, MaPM)`).

> [!tip] Bài tập áp dụng 5.2 – Nhận diện bản số trong [[QLGV - Quản lý giáo vụ]] & [[QLPT - Quản lý phòng trọ]]
> 1. Trong QLGV, mối kết hợp **"chủ nhiệm"** giữa `GIAOVIEN` và `LOP` (mỗi lớp có đúng 1 GVCN; 1 giáo viên có thể không chủ nhiệm hoặc chủ nhiệm nhiều lớp) có bản số loại gì?
> 2. Trong QLPT (Đề 101), mỗi `PHIEUTINHTIEN` sử dụng nhiều `DICHVU` (điện, nước, wifi…), mỗi dịch vụ được dùng ở nhiều phiếu, và mỗi lần dùng có ghi nhận `ChiSoDV` và `ThanhTien`. Hai thuộc tính `ChiSoDV`, `ThanhTien` nên gắn vào thực thể nào hay vào đâu?
>
> > [!question]- Xem đáp án & giải thích
> > 1. `GIAOVIEN (0, n)` — `LOP (1, 1)` ⇒ Mối kết hợp **`1 – n`** (vì vậy khi chuyển sang bảng, `MAGVCN` được đặt làm khóa ngoại bên bảng `LOP`).
> > 2. Đây là mối kết hợp **`n – n`** giữa `PHIEUTINHTIEN` và `DICHVU`. `ChiSoDV` và `ThanhTien` phụ thuộc vào **cả phiếu lẫn dịch vụ**, nên là **thuộc tính của mối kết hợp** (chuyển thành bảng `CHITIETTTDV(MaPTT, MaDV, ChiSoDV, ThanhTien)`).

---
⬅️ [[C01 - Tổng quan về CSDL]] · ➡️ [[C03 - Mô hình dữ liệu quan hệ]] · 🏠 [[Trang chủ]]
