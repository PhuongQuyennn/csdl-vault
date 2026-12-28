---
tags: [csdl, bai-giang, chuong-4, dai-so-quan-he]
chuong: 4
trang-thai: chua-hoc
---

# Chương 4 – Đại số quan hệ

> [!abstract] Mục tiêu chương học
> - Hiểu bản chất và viết đúng 8 phép toán nền tảng: **Tập hợp ($\cup, \cap, -, \times$), Chọn ($\sigma$), Chiếu ($\pi$), Kết ($\bowtie$), Chia ($\div$), Gom nhóm ($\Im$)**.
> - Đọc và viết thành thạo cả **ký hiệu chuẩn quốc tế** lẫn **ký hiệu giáo trình UIT**.
> - Hiểu tường tận logic của **Phép chia ($\div$)** và lỗi kinh điển giữa **Giao ($\cap$)** với **`AND`**.
> - Dịch mượt từ biểu thức Đại số quan hệ sang câu lệnh SQL ([[Đại số quan hệ và SQL]]).

> [!info] Hai cách ký hiệu song song trong môn IT004
> - **Ký hiệu chuẩn quốc tế:** $\sigma_{\text{điều kiện}}(R)$ (chọn), $\pi_{A, B}(R)$ (chiếu).
> - **Ký hiệu giáo trình UIT:** `(R : điều kiện)` (chọn), `R[A, B]` (chiếu).
>
> **Cách đọc biểu thức:** Luôn đọc **từ trong ngoặc ra ngoài** (giống toán học: tính bên trong trước rồi mới áp phép toán bên ngoài).

---

## 1. Phép toán Tập hợp ($\cup, \cap, -, \times$)

Vì mỗi bảng là một **tập hợp các dòng**, ta có thể làm các phép toán tập hợp quen thuộc. Riêng **Hợp, Giao, Hiệu** đòi hỏi 2 quan hệ $R$ và $S$ phải **khả hợp** *(cùng số cột, và từng cặp cột tương ứng có cùng kiểu/miền dữ liệu)*.

| Phép toán | Ký hiệu | Lấy ra những dòng nào? | Tương ứng SQL |
| --- | :---: | --- | --- |
| **Hợp (Union)** | $R \cup S$ | Thuộc $R$ **hoặc** thuộc $S$ (tự động bỏ dòng trùng) | `{sql} UNION` |
| **Giao (Intersection)** | $R \cap S$ | Thuộc **cả** $R$ **và** $S$ | `{sql} INTERSECT` |
| **Hiệu / Trừ (Difference)** | $R - S$ | Thuộc $R$ **nhưng không** thuộc $S$ | `{sql} EXCEPT` |
| **Tích Descartes (Cartesian)** | $R \times S$ | Ghép mọi dòng của $R$ với mọi dòng của $S$ (nếu $R$ có $m$ dòng, $S$ có $n$ dòng → ra $m \times n$ dòng) | `{sql} CROSS JOIN` |

---

## 2. Phép Chọn ($\sigma$) và Phép Chiếu ($\pi$)

Hai phép toán này đi với nhau như hình với bóng trên **một bảng**:

### 2.1. Phép Chọn (Selection) – Cắt theo **chiều ngang** (lọc dòng)
- **Ký hiệu chuẩn:** $\sigma_{\text{điều kiện}}(R)$ · **UIT:** `(R : điều kiện)`
- **Tác dụng:** Giữ lại những dòng thỏa điều kiện (dùng `=, ≠, <, >, ≤, ≥` kết hợp `∧` *và*, `∨` *hoặc*, `¬` *không*). Số cột giữ nguyên, số dòng giảm đi.

### 2.2. Phép Chiếu (Projection) – Cắt theo **chiều dọc** (chọn cột)
- **Ký hiệu chuẩn:** $\pi_{A, B}(R)$ · **UIT:** `R[A, B]`
- **Tác dụng:** Chỉ giữ lại các cột liệt kê (`A, B`) và **tự động loại bỏ các dòng trùng lặp** sau khi cắt cột (trong SQL tương ứng `{sql} SELECT DISTINCT A, B`).

> [!example] Ví dụ kết hợp Chọn + Chiếu (QLBH III.1 & III.4)
> **QLBH III.1:** *In ra `MASP, TENSP` các sản phẩm do `'Trung Quoc'` sản xuất.*
> - **Bước 1 (trong ngoặc):** Lọc ra các dòng sản phẩm của Trung Quốc → $\sigma_{\text{NUOCSX} = \text{'Trung Quoc'}}(\text{SANPHAM})$.
> - **Bước 2 (ngoài ngoặc):** Chiếu lấy 2 cột `MASP, TENSP`:
>   - Chuẩn: $\pi_{\text{MASP}, \text{TENSP}}(\sigma_{\text{NUOCSX} = \text{'Trung Quoc'}}(\text{SANPHAM}))$
>   - UIT: `(SANPHAM : NUOCSX = 'Trung Quoc')[MASP, TENSP]`
>
> **QLBH III.4:** *Sản phẩm do `'Trung Quoc'` sản xuất, giá từ 30.000 đến 40.000:*
> - Chuẩn: $\pi_{\text{MASP}, \text{TENSP}}(\sigma_{\text{NUOCSX} = \text{'Trung Quoc'} \wedge \text{GIA} \ge 30000 \wedge \text{GIA} \le 40000}(\text{SANPHAM}))$

---

## 3. Phép Gán ($\leftarrow$) và Đổi tên ($\rho$)

Khi biểu thức dài nhiều bước, viết lồng 4–5 lớp ngoặc rất khó đọc và dễ sai ngoặc. Ta dùng **phép gán ($\leftarrow$)** để tách thành từng bước nhỏ (giống đặt biến trung gian trong lập trình):
```
SP_TQ ← σ_{NUOCSX = 'Trung Quoc'}(SANPHAM)
KQ    ← π_{MASP, TENSP}(SP_TQ)
```
Còn **phép đổi tên ($\rho_{S}(R)$)** dùng khi cần đặt tên bí danh cho bảng — đặc biệt bắt buộc khi **kết một bảng với chính nó** (như bảng `MONHOC` trong bài tìm môn học trước/sau ở QLGV III.9, III.10).

---

## 4. Phép Kết ($\bowtie$) – Ghép nhiều bảng lại với nhau

Bản chất của phép kết $R \bowtie_{\theta} S$ là: thực hiện **Tích Descartes** ($R \times S$) để ghép mọi cặp dòng, rồi **lọc ($\sigma_{\theta}$)** chỉ giữ lại những cặp dòng khớp điều kiện nối (thường là khóa ngoại = khóa chính).

| Loại kết | Ký hiệu | Ý nghĩa dễ hiểu |
| --- | :---: | --- |
| **Kết theta** | $R \bowtie_{\theta} S$ | Kết theo điều kiện bất kỳ $\theta$ (`=`, `<`, `>`, `≠`) |
| **Kết bằng (Equi-join)** | $R \bowtie_{R.A = S.B} S$ | Điều kiện chỉ dùng dấu `=` (cả hai cột `R.A` và `S.B` đều xuất hiện trong kết quả) |
| **Kết tự nhiên (Natural join)** | $R * S$ | Tự động kết bằng trên các cột **trùng tên** giữa hai bảng và **bỏ bớt 1 cột trùng** |
| **Kết ngoài trái (Left Outer Join)** | $R \mathbin{\text{⟕}} S$ | Giữ lại **mọi dòng** của $R$; dòng nào không khớp bên $S$ thì điền `NULL` sang phía $S$ |

> [!tip] Mẹo viết gọn & tối ưu: Lọc ($\sigma$) trước rồi mới Kết ($\bowtie$)
> **Ví dụ (QLBH III.8):** *Khách hàng (`MAKH, HOTEN`) đã mua hàng ngày `1/1/2007`.*
> Thay vì kết toàn bộ 23 hóa đơn với 10 khách hàng rồi mới lọc ngày, hãy lọc hóa đơn ngày `1/1/2007` trước (chỉ còn 2 dòng!), rồi mới kết với `KHACHHANG`:
> ```
> HD_0101 ← σ_{NGHD = '1/1/2007'}(HOADON)
> KQ      ← π_{MAKH, HOTEN}(HD_0101 ⋈_{HD_0101.MAKH = KHACHHANG.MAKH} KHACHHANG)
> ```

### Phân tích bẫy kinh điển: Khi nào dùng Giao ($\cap$), khi nào dùng Hiệu ($-$)?
1. **Dạng "cùng lúc A và B" (QLBH III.13):** *Hóa đơn mua cùng lúc `BB01` và `BB02`, mỗi SP SL từ 10 đến 20.*
   - ❌ **Không bao giờ viết:** $\sigma_{\text{MASP='BB01'} \wedge \text{MASP='BB02'}}(\text{CTHD})$ — vì một dòng trong `CTHD` không thể đồng thời có 2 mã sản phẩm!
   - ✅ **Cách đúng (dùng Giao $\cap$):**
     ```
     A  ← π_{SOHD}(σ_{MASP = 'BB01' ∧ SL ≥ 10 ∧ SL ≤ 20}(CTHD))
     B  ← π_{SOHD}(σ_{MASP = 'BB02' ∧ SL ≥ 10 ∧ SL ≤ 20}(CTHD))
     KQ ← A ∩ B
     ```
2. **Dạng phủ định "không / chưa từng" (QLBH III.15, III.16):** *Sản phẩm không bán được (trong năm 2006).*
   - Tư duy: Lấy **(Tất cả sản phẩm)** **TRỪ ĐI ($-$)** **(Các sản phẩm ĐÃ bán được trong năm 2006)**:
     ```
     TATCA   ← π_{MASP, TENSP}(SANPHAM)
     DABAN06 ← π_{MASP, TENSP}(σ_{YEAR(NGHD) = 2006}(HOADON) * CTHD * SANPHAM)
     KQ      ← TATCA − DABAN06
     ```

> [!tip] Bài tập áp dụng 4.1 – Chọn, Chiếu, Kết, Tập hợp (trích QLBH III.9, III.14 & QLGV III.13)
> Viết biểu thức Đại số quan hệ cho các câu sau:
> 1. *(QLBH III.9)* In ra `SOHD, TRIGIA` các hóa đơn do nhân viên `'Nguyen Van B'` lập trong ngày `'28/10/2006'`.
> 2. *(QLBH III.14)* In ra `MASP, TENSP` các sản phẩm do `'Trung Quoc'` sản xuất **hoặc** được bán ra trong ngày `'1/1/2007'`.
> 3. *(QLGV III.13)* Tìm `MAGV, HOTEN` các giáo viên **không** được phân công giảng dạy bất kỳ môn học nào.
>
> > [!question]- Xem đáp án & giải thích
> > 1. **QLBH III.9:**
> >    ```
> >    NV_B  ← σ_{HOTEN = 'Nguyen Van B'}(NHANVIEN)
> >    HD_28 ← σ_{NGHD = '28/10/2006'}(HOADON)
> >    KQ    ← π_{SOHD, TRIGIA}(HD_28 ⋈_{HD_28.MANV = NV_B.MANV} NV_B)
> >    ```
> > 2. **QLBH III.14 (dùng Hợp $\cup$):**
> >    ```
> >    A  ← π_{MASP, TENSP}(σ_{NUOCSX = 'Trung Quoc'}(SANPHAM))
> >    B  ← π_{MASP, TENSP}(σ_{NGHD = '1/1/2007'}(HOADON) * CTHD * SANPHAM)
> >    KQ ← A ∪ B
> >    ```
> > 3. **QLGV III.13 (dùng Hiệu $-$):**
> >    ```
> >    KQ ← π_{MAGV, HOTEN}(GIAOVIEN) − π_{MAGV, HOTEN}(GIAOVIEN ⋈_{GIAOVIEN.MAGV = GIANGDAY.MAGV} GIANGDAY)
> >    ```

> [!todo] ✍️ Học xong §1 → §4 – có thể làm (viết bằng đại số quan hệ)
> - [ ] [[Bài tập QLBH]] III.1 → III.7 – chọn $\sigma$ + chiếu $\pi$ trên 1 quan hệ
> - [ ] [[Bài tập QLBH]] III.8 → III.12 – kết $\bowtie$ rồi lọc
> - [ ] [[Bài tập QLBH]] III.13, III.14 – giao $\cap$ / hợp $\cup$
> - [ ] [[Bài tập QLBH]] III.15 → III.17 – phủ định bằng hiệu $-$
> - [ ] [[Bài tập QLGV]] III.1 → III.14 – kết, tự kết, giao, hiệu
>
> ⏭️ Câu có chữ **"tất cả"** (QLBH III.18, III.19) → học tiếp §5.

---

## 5. Phép Chia ($\div$) ⭐

Dùng khi câu hỏi xuất hiện từ khóa **"tất cả"** hoặc **"mọi"** (VD: *"Tìm hóa đơn đã mua **tất cả** sản phẩm của Singapore"*).

### Hiểu trực giác phép chia qua bảng dữ liệu nhỏ
Giả sử số chia $S$ là tập sản phẩm Singapore gồm 2 mã: **`{BC01, BC02}`**.
Số bị chia $R$ là bảng `CTHD[SOHD, MASP]` rút gọn gồm 5 dòng:

| `SOHD` ($Y$) | `MASP` ($X$) |
| :---: | :---: |
| `1001` | `BC01` |
| `1001` | `BC02` |
| `1001` | `ST01` |
| `1014` | `BC02` |
| `1015` | `BB02` |

Khi lấy $R(\text{SOHD}, \text{MASP}) \div S(\text{MASP})$:
- Xét `1001`: có cả `(1001, BC01)` và `(1001, BC02)` trong $R$ → **Chọn `1001`!** *(dư thêm `ST01` không sao)*.
- Xét `1014`: chỉ có `BC02`, thiếu `BC01` → Loại.
- Xét `1015`: thiếu cả hai → Loại.
⇒ Kết quả thương $T(\text{SOHD}) = \{\text{1001}\}$.

### Công thức viết phép chia trong bài làm (QLBH III.18)
Luôn xác định rõ **3 thành phần** trước khi viết:
1. **Số chia $S(X)$** = *"tất cả cái gì?"* → `SP_SG ← π_{MASP}(σ_{NUOCSX = 'Singapore'}(SANPHAM))`
2. **Số bị chia $R(Y, X)$** = *"ai – đã làm gì?"* (chỉ giữ đúng 2 nhóm cột: cột cần tìm $Y$ và cột chia $X$) → `R ← π_{SOHD, MASP}(CTHD)`
3. **Thương $T(Y)$** = `R ÷ SP_SG` → trả về đúng các `SOHD` thỏa mãn!

### Tại sao phép chia biểu diễn được bằng các phép toán cơ bản?
Công thức toán học sau nhìn hơi lạ nhưng hiểu bản chất lại cực kỳ dễ:
```
T1 ← π_Y(R)                 -- Mọi ứng viên SOHD (1001, 1014, 1015)
T2 ← π_Y((T1 × S) − R)      -- (T1 × S) là danh sách "đáng lẽ phải mua đủ";
                            -- trừ đi R (những món đã mua) -> còn lại những cặp CÒN THIẾU!
                            -- Chiếu lên Y -> T2 là danh sách các SOHD CÒN THIẾU ít nhất 1 món!
T  ← T1 − T2                -- Mọi ứng viên trừ đi những người còn thiếu = người mua ĐỦ TẤT CẢ!
```
*(Cách dịch phép chia sang 3 cách viết trong SQL → xem [[C06 - SQL - Truy vấn dữ liệu#7. Phép chia trong SQL]].)*

> [!tip] Bài tập áp dụng 5.1 – Phép chia (trích QLBH III.19)
> *(QLBH III.19)* Viết biểu thức Đại số quan hệ: *"Tìm số hóa đơn **trong năm 2006** đã mua ít nhất tất cả các sản phẩm do `'Singapore'` sản xuất."*
>
> > [!question]- Xem đáp án & giải thích
> > - **Số chia** (giữ nguyên): `SP_SG ← π_{MASP}(σ_{NUOCSX = 'Singapore'}(SANPHAM))`
> > - **Số bị chia** (phải lọc hóa đơn năm 2006 trước rồi mới kết với `CTHD`):
> >   `HD_CT_06 ← π_{SOHD, MASP}(σ_{YEAR(NGHD) = 2006}(HOADON) * CTHD)`
> > - **Kết quả:** `KQ ← HD_CT_06 ÷ SP_SG`

---

## 6. Hàm tính toán và Gom nhóm ($\Im$)

Trong đại số quan hệ mở rộng, ta dùng ký hiệu **$\Im$** để thực hiện `COUNT, SUM, AVG, MIN, MAX` và gom nhóm (tương ứng `GROUP BY` trong SQL):

$$_{G_1, \dots, G_n} \Im_{F_1(A_1), F_2(A_2), \dots}(R)$$

- **Bên trái $\Im$ ($G_1, \dots, G_n$):** Các cột dùng để **gom nhóm** (nếu tính trên toàn bảng không gom nhóm thì **để trống bên trái**).
- **Bên phải $\Im$ ($F_1(A_1), \dots$):** Các hàm thống kê cần tính trên từng nhóm.

> [!example] Hai ví dụ tiêu biểu (QLBH III.22 & III.33)
> - **Không gom nhóm (QLBH III.22):** *Cho biết trị giá hóa đơn cao nhất, thấp nhất:*
>   $\Im_{\text{MAX(TRIGIA), MIN(TRIGIA)}}(\text{HOADON})$
> - **Có gom nhóm (QLBH III.33):** *Tính tổng số sản phẩm của từng nước sản xuất:*
>   $_{\text{NUOCSX}}\Im_{\text{COUNT(MASP)}}(\text{SANPHAM})$

> [!todo] ✍️ Học xong §5 – §6 – có thể làm tiếp
> - [ ] [[Bài tập QLBH]] III.18, III.19 – phép chia $\div$ ("tất cả")
> - [ ] [[Bài tập QLBH]] III.20 → III.24 – hàm $\Im$ không gom nhóm (`COUNT, MAX, MIN, AVG, SUM`)
> - [ ] [[Bài tập QLBH]] III.32 → III.37 – $\Im$ có gom nhóm theo nước / ngày / tháng
> - [ ] [[Bài tập QLGV]] III.16 → III.18 – gom nhóm, lần thi sau cùng ($\Im$ `MAX`)
>
> 💡 Viết xong đại số thì dịch sang SQL bằng [[Đại số quan hệ và SQL]].

---

## 7. Tập đầy đủ các phép toán (Lý thuyết hay thi)

Chỉ cần **5 phép toán cơ bản** $\{\sigma, \pi, \cup, -, \times\}$ là đủ để biểu diễn **mọi** phép toán đại số quan hệ khác — vì vậy người ta gọi đây là **tập đầy đủ**:
- Phép giao: $R \cap S = R - (R - S)$
- Phép kết: $R \bowtie_{\theta} S = \sigma_{\theta}(R \times S)$
- Phép chia: $R(Y, X) \div S(X) = \pi_Y(R) - \pi_Y((\pi_Y(R) \times S) - R)$

---

## 8. Tự kiểm tra nhanh

> [!question]- Câu 1: Vì sao trong phép chiếu $\pi_{\text{NUOCSX}}(\text{SANPHAM})$ chỉ trả về 4 dòng, còn `SELECT NUOCSX FROM SANPHAM` trong SQL lại trả về 24 dòng?
> Vì trong đại số quan hệ, kết quả là một **tập hợp** nên phép chiếu tự động loại bỏ dòng trùng. Còn SQL mặc định giữ nguyên dòng trùng trừ khi bạn viết thêm `SELECT DISTINCT`.

> [!question]- Câu 2: Tập $\{\sigma, \pi, \cup, \cap, \times\}$ có phải là tập đầy đủ không?
> **Không.** Thiếu phép **hiệu ($-$)** nên không thể biểu diễn được các câu phủ định hay phép chia.

> [!question]- Câu 3: Viết biểu thức ĐSQH cho QLBH III.34: *"Với từng nước sản xuất, tìm giá bán cao nhất, thấp nhất, trung bình."*
> $_{\text{NUOCSX}}\Im_{\text{MAX(GIA), MIN(GIA), AVG(GIA)}}(\text{SANPHAM})$

---
⬅️ [[C03 - Mô hình dữ liệu quan hệ]] · ➡️ [[C05 - SQL - DDL và DML]] · 🏠 [[Trang chủ]]
