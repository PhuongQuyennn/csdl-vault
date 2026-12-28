---
tags: [csdl, bai-giang, chuong-3, mo-hinh-quan-he]
chuong: 3
trang-thai: chua-hoc
---

# Chương 3 – Mô hình Dữ liệu Quan hệ

> [!abstract] Mục tiêu chương học
> - Ánh xạ trôi chảy giữa **thuật ngữ toán học của mô hình quan hệ** và **bảng SQL thực tế**.
> - Phân biệt rạch ròi 4 loại khóa: **Siêu khóa, Khóa, Khóa chính, Khóa ngoại** (nền tảng để học [[C09 - Phụ thuộc hàm]] và [[C10 - Dạng chuẩn và chuẩn hóa]]).
> - Thuộc lòng **7 quy tắc chuyển từ sơ đồ ER → Lược đồ quan hệ** (kể cả cách xử lý tham chiếu vòng).
> - Nắm 4 ràng buộc toàn vẹn mặc định của mô hình quan hệ.

---

## 1. Từ bảng dữ liệu thực tế đến thuật ngữ Mô hình quan hệ

Trong mô hình quan hệ (do E.F. Codd đề xuất), mọi dữ liệu đều được tổ chức dưới dạng **bảng 2 chiều** gọi là **quan hệ (relation)**. Điểm hay gây bối rối cho người mới là giáo trình lý thuyết và SQL gọi cùng một thứ bằng hai cái tên khác nhau:

| Thuật ngữ Lý thuyết | Tên gọi trong SQL / Thực tế | Ví dụ trên bảng `SANPHAM` ([[QLBH - Quản lý bán hàng]]) |
| --- | --- | --- |
| **Quan hệ (Relation)** | Bảng (`Table`) | Bảng `SANPHAM` |
| **Thuộc tính (Attribute)** | Cột (`Column`) | `MASP`, `TENSP`, `DVT`, `NUOCSX`, `GIA` |
| **Bộ (Tuple)** | Dòng / Bản ghi (`Row`) | `('BC01', 'But chi', 'cay', 'Singapore', 3000)` |
| **Miền giá trị (Domain)** | Kiểu dữ liệu + Tập giá trị hợp lệ | `GIA` là kiểu `{sql} money` ($\ge 500$) |
| **Bậc (Degree)** | Số cột của bảng | `SANPHAM` có bậc **5** |
| **Lực lượng (Cardinality)** | Số dòng hiện có trong bảng | `SANPHAM` trong dữ liệu mẫu có lực lượng **24** |

### Bốn tính chất cốt lõi của một Quan hệ
1. **Không có 2 bộ trùng nhau hoàn toàn:** Vì quan hệ là một *tập hợp* các bộ.
2. **Thứ tự dòng và thứ tự cột không quan trọng** về mặt lý thuyết (trừ khi bạn dùng `ORDER BY` trong SQL).
3. **Mỗi ô chỉ chứa 1 giá trị nguyên tố (Atomic):** Không được nhét 2 số điện thoại vào cùng 1 ô (như `'0901..., 0902...'`) — đây chính là yêu cầu của [[C10 - Dạng chuẩn và chuẩn hóa|Dạng chuẩn 1 (1NF)]].
4. **Giá trị `NULL`:** Biểu thị *"chưa biết"* hoặc *"không áp dụng"*. Ví dụ trong `HOADON`, hóa đơn `1022` có `MAKH = NULL` nghĩa là khách vãng lai, không có mã thành viên. *(Ký hiệu: `Q(A1, A2, ..., An)` là lược đồ quan hệ; `Q⁺` là tập các thuộc tính của Q).*

---

## 2. Phân biệt 4 loại Khóa (cực kỳ quan trọng!) ⭐

Nhiều bạn hay gộp chung "siêu khóa", "khóa", "khóa chính" thành một. Hãy phân biệt thật kỹ bằng ví dụ bảng `KHACHHANG(MAKH, CCCD, HOTEN, SODT)`:

| Loại khóa | Định nghĩa dễ hiểu | Ví dụ trên `KHACHHANG` |
| --- | --- | --- |
| **1. Siêu khóa (Superkey)** | Bất kỳ tập thuộc tính nào giúp **xác định duy nhất 1 dòng** (không có 2 dòng nào trùng giá trị trên tập đó) — *được phép dư thuộc tính* | `{MAKH}`, `{CCCD}`, `{MAKH, HOTEN}`, `{MAKH, CCCD, SODT}`… |
| **2. Khóa (Key / Khóa ứng viên)** | Là siêu khóa **tối tiểu** (gọn nhất có thể): hễ bỏ bớt **bất kỳ 1 thuộc tính nào** thì nó không còn phân biệt duy nhất được nữa | `{MAKH}`, `{CCCD}` *(còn `{MAKH, HOTEN}` không phải khóa vì bỏ `HOTEN` đi thì `{MAKH}` vẫn đủ phân biệt!)* |
| **3. Khóa chính (Primary Key – PK)** | Trong các khóa ứng viên, ta **chọn ra đúng 1 khóa** làm đại diện chính thức. Luôn **duy nhất** và **KHÔNG ĐƯỢC `NULL`** | Chọn `MAKH` làm khóa chính (gạch dưới: <u>`MAKH`</u>) |
| **4. Khóa ngoại (Foreign Key – FK)** | Cột (hoặc nhóm cột) ở bảng con `R` trỏ tới khóa chính của bảng cha `S`. Giá trị của nó phải **tồn tại trong `S`** hoặc bằng **`NULL`** | `HOADON.MAKH` → tham chiếu `KHACHHANG.MAKH` |

> [!important] Hai khái niệm phụ sẽ dùng suốt ở Chương 10 (Chuẩn hóa)
> - **Thuộc tính khóa (Prime attribute):** Thuộc tính có mặt trong **ít nhất một khóa ứng viên** (VD ở trên: cả `MAKH` lẫn `CCCD` đều là thuộc tính khóa).
> - **Thuộc tính không khóa (Non-prime attribute):** Không nằm trong bất kỳ khóa nào (`HOTEN`, `SODT`).

> [!example] Ví dụ giải thích: Vì sao khóa chính của `KETQUATHI` phải gồm 3 cột `(MAHV, MAMH, LANTHI)`?
> - Nếu chỉ chọn `(MAHV, MAMH)`: Học viên `K1102` thi môn `CSDL` tới 3 lần → xuất hiện 3 dòng cùng là `('K1102', 'CSDL')` → **trùng nhau**, không phân biệt được!
> - Khi thêm `LANTHI` thành `(MAHV, MAMH, LANTHI)`: 3 dòng đó trở thành `('K1102','CSDL',1)`, `('K1102','CSDL',2)`, `('K1102','CSDL',3)` → **duy nhất** và không bỏ bớt được cột nào → là khóa chính chuẩn!

---

## 3. Bảy quy tắc chuyển Sơ đồ ER → Lược đồ Quan hệ ⭐

Đây là cầu nối trực tiếp từ Chương 2 sang việc viết `CREATE TABLE` ở Chương 5:

| # | Thành phần trên sơ đồ ER | Quy tắc chuyển sang Lược đồ quan hệ | Lý do & Ví dụ thực tế |
| :-: | --- | --- | --- |
| 1 | **Thực thể mạnh** | Tạo 1 bảng riêng, khóa chính giữ nguyên | `SANPHAM(`<u>`MASP`</u>`, TENSP, DVT, NUOCSX, GIA)` |
| 2 | **Thực thể yếu** | Tạo 1 bảng riêng, **khóa chính = khóa thực thể chủ + khóa riêng phần** | `KETQUATHI(`<u>`MAHV, MAMH, LANTHI`</u>`, NGTHI, DIEM, KQUA)` |
| 3 | **Mối kết hợp `1 – n`** | **Không tạo bảng mới.** Đưa khóa chính của bên **"1"** sang làm **khóa ngoại ở bên "n"** (kèm thuộc tính của mối kết hợp nếu có) | 1 `KHACHHANG` mua `n` `HOADON` → đưa `MAKH` sang đặt ở bảng `HOADON` *(nếu đặt ngược lại ở `KHACHHANG` thì 1 khách phải nhét nhiều `SOHD` vào 1 ô → vi phạm nguyên tố!)* |
| 4 | **Mối kết hợp `1 – 1`** | Đưa khóa chính của 1 bên sang làm khóa ngoại ở bên kia (ưu tiên đặt ở bên **tham gia toàn phần** để tránh `NULL`) | 1 `LOP` có đúng 1 lớp trưởng → đặt `TRGLOP → HOCVIEN(MAHV)` ở bảng `LOP` |
| 5 | **Mối kết hợp `n – n`** | **Bắt buộc tạo 1 bảng trung gian mới.** Khóa chính = hợp khóa 2 bên (đồng thời là 2 FK), kèm thuộc tính của mối kết hợp | `HOADON` – `n:n` – `SANPHAM` → tạo `CTHD(`<u>`SOHD, MASP`</u>`, SL)` |
| 6 | **Thuộc tính đa trị** | Tách thành **1 bảng mới** gồm *(Khóa thực thể + Thuộc tính đa trị)*, cả 2 cột cùng làm khóa chính | Nếu 1 khách hàng có nhiều SĐT → tách `DIENTHOAI_KH(`<u>`MAKH, SODT`</u>`)` |
| 7 | **Thuộc tính phức hợp** | Chỉ giữ lại các **thuộc tính con (đơn)**, bỏ thuộc tính cha | `HOTEN` tách thành `HO`, `TEN` trong bảng `HOCVIEN` |

### Lưu ý đặc biệt: Đọc "Tân từ" và Tham chiếu vòng
- **Tân từ** là đoạn văn mô tả ngữ nghĩa của từng bảng trong đề. Đọc kỹ tân từ giúp bạn biết cột nào được `NULL` và ràng buộc gì. VD tân từ `HOADON`: *"...mã số của khách hàng **nếu là** khách hàng thành viên"* → `MAKH` cho phép `NULL`.
- **Tham chiếu vòng (Circular Reference):** Trong [[QLGV - Quản lý giáo vụ]], `LOP.TRGLOP` trỏ tới `HOCVIEN`, còn `HOCVIEN.MALOP` lại trỏ ngược về `LOP`. Khi chuyển sang SQL, ta luôn **tạo hết bảng (chỉ PK) trước**, sau đó mới `ALTER TABLE` thêm toàn bộ FK!

---

## 4. Bốn ràng buộc toàn vẹn cơ bản của mô hình quan hệ

Mọi CSDL quan hệ đúng chuẩn đều phải thỏa sẵn 4 loại ràng buộc cơ bản sau (đều cài được ngay bằng DDL ở [[C05 - SQL - DDL và DML]]):
1. **Toàn vẹn miền giá trị (Domain):** Giá trị nhập vào phải đúng kiểu và miền cho phép (VD `GIA >= 500`).
2. **Toàn vẹn khóa (Key):** Không có 2 dòng nào trùng giá trị khóa chính (`PRIMARY KEY`) hoặc cột `UNIQUE`.
3. **Toàn vẹn thực thể (Entity Integrity):** Mọi thuộc tính thuộc **khóa chính** tuyệt đối **không được `NULL`** (vì nếu `NULL` thì không nhận diện được dòng đó là ai).
4. **Toàn vẹn tham chiếu (Referential Integrity):** Giá trị khóa ngoại ở bảng con hoặc phải **khớp với 1 khóa chính đang tồn tại** ở bảng cha, hoặc bằng `NULL` (nếu nghiệp vụ cho phép).

*(Các ràng buộc nghiệp vụ phức tạp hơn liên quan nhiều bảng/nhiều dòng → học ở [[C08 - Ràng buộc toàn vẹn]].)*

---

## 5. Bài tập áp dụng (từ Lab01 & CSDL mẫu)

> [!tip] Bài tập áp dụng 5.1 – Phân biệt Siêu khóa & Khóa
> Xét bảng `SANPHAM(MASP, TENSP, DVT, NUOCSX, GIA)` biết chỉ có `MASP` là duy nhất (hai sản phẩm khác nhau vẫn có thể trùng tên, VD `BC01` và `BC02` cùng tên `'But chi'`).
> Trong các tập sau, tập nào là **Siêu khóa**, tập nào là **Khóa**?
> 1. `{TENSP}` · 2. `{MASP}` · 3. `{MASP, TENSP}` · 4. `{MASP, NUOCSX, GIA}`
>
> > [!question]- Xem đáp án & giải thích
> > - `{TENSP}`: **Không phải siêu khóa** (vì `BC01` và `BC02` trùng tên `'But chi'`).
> > - `{MASP}`: Vừa là **Siêu khóa**, vừa là **Khóa** (tối tiểu, không bỏ bớt được).
> > - `{MASP, TENSP}` và `{MASP, NUOCSX, GIA}`: Là **Siêu khóa**, nhưng **không phải Khóa** vì có thể bỏ `TENSP` (hoặc `NUOCSX, GIA`) đi mà `{MASP}` vẫn đủ xác định duy nhất.

> [!tip] Bài tập áp dụng 5.2 – Chuyển ER sang Lược đồ quan hệ (trích Lab01 – CSDL Mua sách & QLPT)
> 1. *(Lab01 – Yêu cầu 1)* Từ sơ đồ ER đã phân tích ở Chương 2 gồm `KHACHHANG(MaKH, HoTen, ...)`, `PHIEUMUA(MaPM, NgayMua, SoSachMua)` (`1-n` với `KHACHHANG`), và `SACH(MaSach, TenSach, ...)` (`n-n` với `PHIEUMUA`), hãy viết đầy đủ lược đồ quan hệ (gạch dưới khóa chính, chỉ rõ các khóa ngoại).
> 2. *(QLPT – Đề 101)* Một cư dân (`CUDAN`) có thể ký nhiều hợp đồng (`HOPDONG`), mỗi hợp đồng cho thuê đúng 1 phòng trọ (`PHONGTRO`), một phòng trọ qua thời gian có thể được ký nhiều hợp đồng. Hỏi bảng `HOPDONG` cần chứa những khóa ngoại nào?
>
> > [!question]- Xem đáp án & giải thích
> > 1. **CSDL Mua sách:**
> >    - `KHACHHANG(`<u>`MaKH`</u>`, HoTen, NgaySinh, DiaChi, SoDT, NgDK)`
> >    - `SACH(`<u>`MaSach`</u>`, TenSach, TheLoai, NXB)`
> >    - `PHIEUMUA(`<u>`MaPM`</u>`, MaKH, NgayMua, SoSachMua)` — với `MaKH` là **FK** trỏ về `KHACHHANG(MaKH)` *(quy tắc 1–n: đặt FK bên "n")*.
> >    - `CHITIET_PHIEUMUA(`<u>`MaSach, MaPM`</u>`)` — bảng trung gian cho quan hệ `n–n`, gồm 2 **FK** trỏ về `SACH` và `PHIEUMUA`.
> > 2. **QLPT:** `HOPDONG` nằm ở phía **"n"** của cả `CUDAN (1–n)` lẫn `PHONGTRO (1–n)` ⇒ bảng `HOPDONG` chứa 2 khóa ngoại: **`MaCD → CUDAN(MaCD)`** và **`MaPT → PHONGTRO(MaPT)`**.

---
⬅️ [[C02 - Mô hình thực thể kết hợp]] · ➡️ [[C04 - Đại số quan hệ]] · 🏠 [[Trang chủ]]
