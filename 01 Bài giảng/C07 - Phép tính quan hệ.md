---
tags: [csdl, bai-giang, chuong-7, phep-tinh-quan-he]
chuong: 7
trang-thai: chua-hoc
---

# Chương 7 – Phép tính quan hệ

> [!abstract] Mục tiêu chương học
> - Hiểu sự khác biệt giữa truy vấn **khai báo** (Phép tính quan hệ) và truy vấn **thủ tục** (Đại số quan hệ).
> - Viết thành thạo biểu thức **phép tính quan hệ trên bộ** với 2 lượng từ **$\exists$ (tồn tại)** và **$\forall$ (với mọi)**.
> - Nắm chắc quy tắc vàng: **$\exists$ đi với $\wedge$**, còn **$\forall$ đi với $\to$**, và biết đổi $\forall \to \neg\exists\neg$ để dịch thẳng sang `NOT EXISTS` trong SQL.
> - Chuẩn bị ngôn ngữ toán học để **phát biểu nội dung RBTV** ở [[C08 - Ràng buộc toàn vẹn]].

---

## 1. Phép tính quan hệ khác gì với Đại số quan hệ?

| Tiêu chí | Đại số quan hệ ([[C04 - Đại số quan hệ]]) | Phép tính quan hệ |
| --- | --- | --- |
| **Bản chất** | **Thủ tục (How):** Chỉ rõ từng bước lấy bảng nào kết với bảng nào, lọc thế nào | **Khai báo (What):** Chỉ mô tả **tính chất của kết quả cần lấy**, không cần chỉ cách làm |
| **Ký hiệu** | $\sigma, \pi, \bowtie, \cup, -, \div$ | Biến bộ, phép logic ($\wedge, \vee, \neg, \to$), lượng từ ($\exists, \forall$) |
| **Liên hệ thực tế** | Gần với cách DBMS tối ưu và chạy truy vấn bên dưới | Gần với cách viết `EXISTS / NOT EXISTS` trong SQL và phát biểu RBTV |

---

## 2. Phép tính quan hệ trên bộ (Tuple Relational Calculus)

### 2.1. Cấu trúc tổng quát
$$\{\, t.A_1, t.A_2, \dots \mid P(t) \,\}$$

Hãy đọc ký hiệu trên bằng tiếng Việt tự nhiên:
- Phần **trước dấu gạch đứng `|`**: *Những cột nào ta muốn lấy ra?* (VD: `s.MASP, s.TENSP`).
- Phần **sau dấu gạch đứng `|`**: *Điều kiện $P(t)$ mà dòng $t$ phải thỏa mãn là gì?*
- **`t ∈ R`**: nghĩa là biến bộ `t` đại diện cho một dòng (bộ) nằm trong bảng `R`.

### 2.2. Bốn mức độ ví dụ (từ dễ đến khó)

> [!example] Mức 1 – Lọc 1 bảng (QLBH III.1: Sản phẩm do Trung Quốc sản xuất)
> $$\{\, s.\text{MASP}, s.\text{TENSP} \mid s \in \text{SANPHAM} \wedge s.\text{NUOCSX} = \text{'Trung Quoc'} \,\}$$
> *Đọc:* Lấy mã và tên của dòng `s` thuộc bảng `SANPHAM` **sao cho** nước sản xuất của `s` là Trung Quốc.

> [!example] Mức 2 – Kết bảng bằng lượng từ Tồn tại $\exists$ (QLBH III.8: Khách hàng mua hàng ngày 1/1/2007)
> $$\{\, k.\text{MAKH}, k.\text{HOTEN} \mid k \in \text{KHACHHANG} \wedge \exists h \in \text{HOADON}\,(h.\text{MAKH} = k.\text{MAKH} \wedge h.\text{NGHD} = \text{'1/1/2007'}) \,\}$$
> *Đọc:* Lấy khách hàng `k` sao cho **tồn tại ít nhất một hóa đơn `h`** mà mã khách của `h` khớp với `k` **và** ngày hóa đơn là 1/1/2007.

> [!example] Mức 3 – Phủ định bằng $\neg\exists$ (QLBH III.15: Sản phẩm không bán được)
> $$\{\, s.\text{MASP}, s.\text{TENSP} \mid s \in \text{SANPHAM} \wedge \neg\exists c \in \text{CTHD}\,(c.\text{MASP} = s.\text{MASP}) \,\}$$
> *Đọc:* Lấy sản phẩm `s` sao cho **không tồn tại** dòng chi tiết hóa đơn `c` nào có chứa mã của `s`. (Đây chính là câu `NOT EXISTS` trong SQL!).

> [!example] Mức 4 – Phép chia bằng lượng từ Với mọi $\forall$ (QLBH III.18: Hóa đơn mua TẤT CẢ sản phẩm Singapore)
> $$\{\, h.\text{SOHD} \mid h \in \text{HOADON} \wedge \forall s \in \text{SANPHAM}\,(s.\text{NUOCSX} = \text{'Singapore'} \to \exists c \in \text{CTHD}\,(c.\text{SOHD} = h.\text{SOHD} \wedge c.\text{MASP} = s.\text{MASP})) \,\}$$
> *Đọc:* Lấy hóa đơn `h` sao cho **với mọi** sản phẩm `s` trong bảng `SANPHAM`, **nếu** `s` là sản phẩm của Singapore **thì** phải tồn tại dòng `c` trong `CTHD` chứng tỏ `h` đã mua `s`.

---

## 3. Phân tích sâu: Chỗ 90% sinh viên viết sai khi dùng $\exists$ và $\forall$ ⭐

### 3.1. Tại sao $\forall$ đi với dấu kéo theo ($\to$), còn $\exists$ đi với dấu VÀ ($\wedge$)?
Hãy thử thay dấu $\to$ ở Mức 4 thành dấu $\wedge$ để xem điều gì xảy ra:
- ❌ **Sai:** $\forall s \in \text{SANPHAM}\,(s.\text{NUOCSX} = \text{'Singapore'} \;\mathbf{\wedge}\; \exists c \in \text{CTHD}(\dots))$
  - Câu này mang nghĩa: *"Với mọi sản phẩm `s` trong bảng `SANPHAM`, `s` phải là hàng Singapore VÀ hóa đơn `h` có mua `s`"* → chỉ cần trong bảng `SANPHAM` có 1 sản phẩm của Việt Nam là vế đầu sai ngay, làm **cả biểu thức sai với mọi hóa đơn**!
- ✅ **Đúng:** $\forall s \in \text{SANPHAM}\,(s.\text{NUOCSX} = \text{'Singapore'} \;\mathbf{\to}\; \exists c \in \text{CTHD}(\dots))$
  - Nhớ bảng chân trị của phép kéo theo $P \to Q$: khi $P$ **sai** (tức `s` là sản phẩm Việt Nam, không phải Singapore), $P \to Q$ tự động **ĐÚNG** (bỏ qua không xét); chỉ khi $P$ **đúng** (`s` đúng là hàng Singapore) thì máy mới bắt buộc $Q$ phải đúng (hóa đơn `h` phải mua `s`)!

Ngược lại, với $\exists$, ta muốn tìm **ít nhất một** dòng thỏa cả điều kiện chọn lẫn điều kiện nối → **luôn dùng $\wedge$** (nếu dùng $\to$ với $\exists$ thì bất kỳ dòng không liên quan nào làm $P$ sai cũng khiến $P \to Q$ đúng → sai bét!).

> [!important] Quy tắc vàng ghi nhớ nhanh
> - Thấy **$\forall x \in R$** (có điều kiện lọc $P(x)$) → viết **$\forall x \in R\,(P(x) \to Q(x))$**.
> - Thấy **$\exists x \in R$** (có điều kiện lọc $P(x)$) → viết **$\exists x \in R\,(P(x) \wedge Q(x))$**.

### 3.2. Biến đổi logic để dịch $\forall$ sang SQL (`NOT EXISTS` lồng nhau)
SQL **không có từ khóa `FOR ALL` ($\forall$)**, nên ta dùng 4 hằng đẳng thức logic sau để khử $\forall$:

| Công thức gốc | Tương đương | Ý nghĩa |
| --- | --- | --- |
| $P \to Q$ | $\neg P \vee Q$ | Khử dấu kéo theo |
| $\forall x\,(F(x))$ | $\neg \exists x\,(\neg F(x))$ | Đổi "với mọi" thành "không tồn tại cái ngược lại" |
| $\neg (P \wedge Q)$ | $\neg P \vee \neg Q$ | Luật De Morgan 1 |
| $\neg (P \vee Q)$ | $\neg P \wedge \neg Q$ | Luật De Morgan 2 |

**Áp dụng từng bước cho mẫu phép chia $\forall x\,(P(x) \to Q(x))$:**
1. Đổi $P \to Q$: $\forall x\,(\neg P(x) \vee Q(x))$
2. Đổi $\forall$ thành $\neg\exists\neg$: $\neg\exists x\,(\neg(\neg P(x) \vee Q(x)))$
3. Áp dụng De Morgan: **$\neg\exists x\,(P(x) \wedge \neg Q(x))$**

Áp công thức này vào ví dụ Mức 4 (QLBH III.18):
$$\neg\exists s \in \text{SANPHAM}\,\big(s.\text{NUOCSX} = \text{'Singapore'} \;\wedge\; \neg\exists c \in \text{CTHD}\,(c.\text{SOHD} = h.\text{SOHD} \wedge c.\text{MASP} = s.\text{MASP})\big)$$
Nhìn vào công thức cuối cùng này: nó dịch **từng chữ một** sang Cách 2 **`NOT EXISTS` lồng 2 lớp** ở [[C06 - SQL - Truy vấn dữ liệu#7. Phép chia trong SQL]]!

---

## 4. Phép tính quan hệ trên miền (Giới thiệu nhanh)
Khác với phép tính trên bộ (biến đại diện cho **cả một dòng** `s`), phép tính trên miền dùng biến đại diện cho **từng giá trị cột riêng lẻ**:
$$\{\, \langle ma, ten \rangle \mid \exists dvt, nuoc, gia\,(\langle ma, ten, dvt, nuoc, gia \rangle \in \text{SANPHAM} \wedge nuoc = \text{'Trung Quoc'}) \,\}$$
Đây là cơ sở lý thuyết của ngôn ngữ truy vấn trực quan **QBE (Query By Example)**. Trong bài thi UIT, bạn chủ yếu làm việc với **Phép tính quan hệ trên bộ**.

---

## 5. Bài tập áp dụng (trích QLBH & QLGV)

> [!tip] Bài tập áp dụng 5.1 – Viết biểu thức Phép tính quan hệ trên bộ
> 1. *(QLGV III.13)* Tìm `MAGV, HOTEN` các giáo viên không được phân công giảng dạy bất kỳ môn học nào.
> 2. *(QLBH III.13)* Tìm `SOHD` các hóa đơn mua cùng lúc 2 sản phẩm `'BB01'` và `'BB02'`, mỗi sản phẩm có số lượng từ 10 đến 20.
> 3. *(QLBH III.16)* Tìm `MASP, TENSP` các sản phẩm **không** bán được trong năm `2006`.
>
> > [!question]- Xem đáp án & giải thích
> > 1. **QLGV III.13:**
> >    $\{\, g.\text{MAGV}, g.\text{HOTEN} \mid g \in \text{GIAOVIEN} \wedge \neg\exists d \in \text{GIANGDAY}\,(d.\text{MAGV} = g.\text{MAGV}) \,\}$
> > 2. **QLBH III.13** *(cần 2 biến `c1, c2` khác nhau cùng thuộc `CTHD` có chung `SOHD`)*:
> >    $\{\, h.\text{SOHD} \mid h \in \text{HOADON} \wedge \exists c_1 \in \text{CTHD}\,(c_1.\text{SOHD} = h.\text{SOHD} \wedge c_1.\text{MASP} = \text{'BB01'} \wedge 10 \le c_1.\text{SL} \le 20) \wedge \exists c_2 \in \text{CTHD}\,(c_2.\text{SOHD} = h.\text{SOHD} \wedge c_2.\text{MASP} = \text{'BB02'} \wedge 10 \le c_2.\text{SL} \le 20) \,\}$
> > 3. **QLBH III.16:**
> >    $\{\, s.\text{MASP}, s.\text{TENSP} \mid s \in \text{SANPHAM} \wedge \neg\exists c \in \text{CTHD}\,\exists h \in \text{HOADON}\,(c.\text{MASP} = s.\text{MASP} \wedge c.\text{SOHD} = h.\text{SOHD} \wedge \text{YEAR}(h.\text{NGHD}) = 2006) \,\}$

> [!todo] ✍️ Học xong §1 – §3 – có thể luyện
> - [ ] Viết bằng phép tính quan hệ trên bộ: [[Bài tập QLBH]] III.13, III.16, III.19 (dựa theo 4 ví dụ ở §2)
> - [ ] [[Bài tập QLGV]] III.12 → III.14 (phủ định, dùng $\neg\exists$) và III.33 (phép chia, dùng $\forall \to \neg\exists\neg$)
>
> 💡 Bước cuối: dịch công thức $\neg\exists$ sang `NOT EXISTS` rồi đối chiếu với lời giải SQL ở [[C06 - SQL - Truy vấn dữ liệu]].

---
⬅️ [[C06 - SQL - Truy vấn dữ liệu]] · ➡️ [[C08 - Ràng buộc toàn vẹn]] · 🏠 [[Trang chủ]]
