---
tags: [csdl, bai-giang, chuong-10, dang-chuan, chuan-hoa]
chuong: 10
trang-thai: chua-hoc
---

# Chương 10 – Dạng chuẩn và Chuẩn hóa

> [!abstract] Mục tiêu chương học
> - Hiểu tường tận vì sao một bảng thiết kế "xấu" gây ra **dư thừa dữ liệu** và **3 dị thường cập nhật (Thêm, Sửa, Xóa)**.
> - Nắm chắc bản chất & quy trình xác định dạng chuẩn cao nhất của một lược đồ: **1NF, 2NF, 3NF, BCNF**.
> - Thành thạo **thuật toán phân rã về 3NF** (bảo toàn thông tin + bảo toàn PTH) và **phân rã về BCNF**.
>
> 🔗 Kiến thức tiên quyết: [[C09 - Phụ thuộc hàm]] (tính bao đóng $X^+$, tìm khóa, tìm phủ tối thiểu).

---

## 1. Tại sao cần chuẩn hóa? (Bản chất của 3 Dị thường)

Giả sử thay vì tách riêng `CTHD` và `SANPHAM`, ai đó gom chung vào 1 bảng `CTHD_X(SOHD, MASP, SL, TENSP, GIA)` có khóa chính là `(SOHD, MASP)`:

| `SOHD` | `MASP` | `SL` | `TENSP` | `GIA` |
| :---: | :---: | :---: | --- | :---: |
| `1001` | `BC01` | 5 | `But chi` | 3000 |
| `1002` | `BC01` | 10 | `But chi` | 3000 |
| `1014` | `BC01` | 80 | `But chi` | 3000 |

Nhìn bảng trên, ta thấy ngay **4 rắc rối lớn**:
1. **Dư thừa dữ liệu:** Cứ mỗi lần bán `'BC01'` lại phải lưu lặp lại `'But chi'` và `3000`.
2. **Dị thường SỬA (Update anomaly):** Nếu `'BC01'` tăng giá lên `3500`, bạn phải đi sửa cả nghìn dòng; lỡ sửa sót 1 dòng thì cùng 1 sản phẩm có 2 mức giá mâu thuẫn nhau!
3. **Dị thường THÊM (Insert anomaly):** Cửa hàng vừa nhập sản phẩm mới `'BC09'` về kho nhưng **chưa ai mua** → không thể thêm vào bảng được vì `SOHD` là một phần khóa chính (không được `NULL`)!
4. **Dị thường XÓA (Delete anomaly):** Nếu xóa hóa đơn duy nhất có mua `'BC01'` → **bay mất luôn** thông tin tên và giá của `'BC01'` khỏi hệ thống!

**Thủ phạm gốc rễ là gì?** Là phụ thuộc hàm **`MASP → TENSP, GIA`**: `TENSP` và `GIA` chỉ phụ thuộc vào **một phần của khóa (`MASP`)**, chứ không phụ thuộc vào toàn bộ khóa `(SOHD, MASP)`! **Chuẩn hóa** chính là quá trình phát hiện các "mối phụ thuộc xấu" như vậy và tách bảng ra cho sạch (tách thành `CTHD(SOHD, MASP, SL)` và `SANPHAM(MASP, TENSP, GIA)`).

---

## 2. Bốn dạng chuẩn: 1NF → 2NF → 3NF → BCNF ⭐

Trước khi kiểm tra dạng chuẩn, luôn nhớ 2 định nghĩa từ Chương 3:
- **Thuộc tính khóa:** Thuộc tính có mặt trong **ít nhất 1 khóa** của lược đồ.
- **Thuộc tính không khóa:** Không nằm trong bất kỳ khóa nào.

Các dạng chuẩn lồng nhau theo mức độ ngày càng chặt: **$\text{BCNF} \subset \text{3NF} \subset \text{2NF} \subset \text{1NF}$** (đạt BCNF thì tự động đạt cả 3NF, 2NF, 1NF).

| Dạng chuẩn | Điều kiện chuẩn (đã đạt dạng thấp hơn) | Hiểu nôm na để nhớ suốt đời |
| --- | --- | --- |
| **1NF** | Mọi ô đều chứa giá trị **nguyên tố** (không đa trị, không phức hợp) | *Không nhét 2–3 giá trị vào chung 1 ô* |
| **2NF** | Không có thuộc tính **không khóa** nào phụ thuộc vào **một phần** của khóa (phải phụ thuộc **đầy đủ** vào mọi khóa) | *Cấm phụ thuộc bộ phận* (VD khóa là `AB`, có `A → C` với `C` không khóa → **rớt 2NF!**) |
| **3NF** | Với mọi PTH không hiển nhiên $X \to A$: **$X$ là siêu khóa** *HOẶC* **$A$ là thuộc tính khóa** | *Cấm phụ thuộc bắc cầu* (kiểu `Khóa → B → C` với cả `B, C` đều không khóa → **rớt 3NF!**) |
| **BCNF** | Với mọi PTH không hiển nhiên $X \to A$: **$X$ BẮT BUỘC là siêu khóa** | *Không có ngoại lệ: mọi mũi tên đều phải xuất phát từ siêu khóa!* |

> [!tip] Ba "đường tắt" giúp nhận diện dạng chuẩn trong 5 giây
> 1. **Mọi khóa chỉ gồm đúng 1 thuộc tính** (không có khóa ghép) → chắc chắn không có "một phần khóa" → **tự động đạt ít nhất 2NF**!
> 2. **Tất cả các thuộc tính đều là thuộc tính khóa** (không có thuộc tính không khóa nào) → vế phải $A$ lúc nào cũng là thuộc tính khóa → **tự động đạt ít nhất 3NF**!
> 3. **Mọi vế trái của $F$ đều là siêu khóa** → **đạt BCNF ngay lập tức**!

---

## 3. Quy trình 5 bước xác định Dạng chuẩn cao nhất

Để không bao giờ kết luận sai (VD thấy đạt 2NF rồi dừng mà quên kiểm tra xem nó có đạt 3NF không), luôn kiểm tra **từ cao xuống thấp (BCNF → 3NF → 2NF → 1NF)**:

1. **Bước 1:** Tìm **tất cả các khóa** (dùng thuật toán TN/TG ở [[C09 - Phụ thuộc hàm#4. Tìm khóa ⭐]]). Liệt kê rõ tập *thuộc tính khóa* và *thuộc tính không khóa*.
2. **Bước 2 – Xét BCNF:** Tách vế phải mọi PTH không hiển nhiên thành 1 thuộc tính ($X \to A$). Kiểm tra xem **mọi vế trái $X$ có đều là siêu khóa không?**
   - Nếu tất cả đều là siêu khóa → **Kết luận: BCNF**.
3. **Bước 3 – Xét 3NF:** Với **những PTH vừa vi phạm BCNF** ($X$ không phải siêu khóa), kiểm tra xem **vế phải $A$ có phải thuộc tính khóa không?**
   - Nếu mọi PTH vi phạm BCNF đều có $A$ là thuộc tính khóa → **Kết luận: 3NF**.
4. **Bước 4 – Xét 2NF:** Kiểm tra xem có thuộc tính **không khóa** nào phụ thuộc vào **tập con thực sự** của một khóa nào đó không? *(Lưu ý: nhớ kiểm tra bằng bao đóng $Y^+$ của từng tập con thực sự $Y$ của khóa để không sót phụ thuộc bắc cầu từ một phần khóa!)*
   - Nếu **không có** phụ thuộc một phần nào → **Kết luận: 2NF**.
5. **Bước 5:** Nếu vi phạm 2NF (mà giá trị nguyên tố) → **Kết luận: 1NF**.

### Ba ví dụ mẫu kinh điển (bao quát mọi bẫy thi)

> [!example] Ví dụ 1 – Dạng 1NF: $Q(A,B,C,D,E),\; F = \{\, A \to B,\; B \to C,\; CD \to E \,\}$
> - **Bước 1:** Khóa duy nhất là **`AD`** (xem C09). Thuộc tính khóa: `{A, D}`; không khóa: `{B, C, E}`.
> - **Bước 2 (BCNF):** `A → B` có `A` không phải siêu khóa → không đạt BCNF.
> - **Bước 3 (3NF):** `A → B` có `B` không phải thuộc tính khóa → không đạt 3NF.
> - **Bước 4 (2NF):** `A` là **tập con thực sự của khóa `AD`** (`A ⊊ AD`) mà `A → B` (với `B` không khóa) → **vi phạm 2NF!**
> - ⇒ **Kết luận: 1NF.**

> [!example] Ví dụ 2 – Dạng 2NF: $Q(A,B,C),\; F = \{\, A \to B,\; B \to C \,\}$
> - **Bước 1:** Khóa duy nhất là **`A`** (chỉ có 1 thuộc tính!). Không khóa: `{B, C}`.
> - **Bước 2 & 3:** Xét `B → C`: `B` không phải siêu khóa, `C` cũng không phải thuộc tính khóa → vi phạm cả BCNF và 3NF (đây là *phụ thuộc bắc cầu* `A → B → C`).
> - **Bước 4 (2NF):** Vì khóa `A` chỉ có 1 thuộc tính nên tự động đạt 2NF!
> - ⇒ **Kết luận: 2NF.**

> [!example] Ví dụ 3 – Dạng 3NF nhưng KHÔNG đạt BCNF: $Q(A,B,C),\; F = \{\, AB \to C,\; C \to B \,\}$
> - **Bước 1:** Các khóa: **`AB`, `AC`** → Thuộc tính khóa là `{A, B, C}` (**tất cả** đều là thuộc tính khóa!).
> - **Bước 2 (BCNF):** Xét `C → B`: `C` không phải siêu khóa ($C^+ = CB \neq ABC$) → **vi phạm BCNF**.
> - **Bước 3 (3NF):** Vì `B` là **thuộc tính khóa** (nằm trong khóa `AB`) nên `C → B` vẫn thỏa điều kiện của 3NF!
> - ⇒ **Kết luận: 3NF.**

---

## 4. Phân rã lược đồ (Decomposition)

Khi một bảng chưa đạt 3NF/BCNF, ta tách $Q$ thành nhiều bảng nhỏ $Q_1, Q_2, \dots, Q_k$. Một phép phân rã **tốt** cần đạt 2 tiêu chuẩn:
1. **Bảo toàn thông tin (Lossless Join):** Khi đem kết tự nhiên các bảng con $Q_1 * Q_2 * \dots * Q_k$ lại, ta phải thu được **đúng y hệt bảng $Q$ ban đầu** (không sinh ra các dòng giả/rác!).
   - *Công thức kiểm tra nhanh khi tách thành 2 bảng $Q_1, Q_2$:* Bảo toàn thông tin $\Longleftrightarrow$ **$(Q_1 \cap Q_2) \to Q_1$ HOẶC $(Q_1 \cap Q_2) \to Q_2$** (tức cột chung giữa hai bảng phải là siêu khóa của ít nhất một trong hai bảng!).
2. **Bảo toàn phụ thuộc hàm:** Không bị đánh mất quy tắc nghiệp vụ nào sau khi tách: $(\bigcup F_i)^+ = F^+$.

### 4.1. Thuật toán phân rã về 3NF (Luôn bảo toàn CẢ thông tin LẪN phụ thuộc hàm!)
1. Tìm **phủ tối thiểu $F_{tt}$** của $F$.
2. Với mỗi PTH $X \to A$ trong $F_{tt}$ (nhớ **gộp** các PTH có cùng vế trái $X \to A, X \to B$ thành $X \to AB$), tạo một lược đồ con gồm **tất cả các thuộc tính của PTH đó**: $Q_i(XA)$.
3. Kiểm tra xem trong các lược đồ con vừa tạo, **đã có cái nào chứa ít nhất 1 khóa của $Q$ chưa?**
   - Nếu **chưa** → tạo thêm 1 lược đồ con chỉ chứa **một khóa** của $Q$ (bước này đảm bảo bảo toàn thông tin!).
4. Xóa bỏ các lược đồ con nằm gọn hoàn toàn bên trong một lược đồ con khác (nếu có).

> [!example] Minh họa phân rã về 3NF – $Q(A,B,C,D,E),\; F = \{\, A \to B,\; B \to C,\; CD \to E \,\}$, khóa `AD`
> 1. $F$ đã là phủ tối thiểu (không có vế trái nào trùng nhau).
> 2. Tạo các lược đồ con theo từng PTH: $Q_1(A, B)$, $Q_2(B, C)$, $Q_3(C, D, E)$.
> 3. Kiểm tra khóa `AD`: chưa có bảng nào chứa cả `A` lẫn `D` → **thêm $Q_4(A, D)$**.
> 4. Không bảng nào nằm gọn trong bảng khác.
> ⇒ **Kết quả phân rã 3NF:** $Q_1(A, B),\; Q_2(B, C),\; Q_3(C, D, E),\; Q_4(A, D)$.

### 4.2. Thuật toán phân rã về BCNF (Bảo toàn thông tin, nhưng CÓ THỂ MẤT PTH!)
```
Bắt đầu với tập lược đồ D = { Q }
Lặp cho đến khi mọi lược đồ trong D đều đạt BCNF:
    Nếu có lược đồ Q_i chưa đạt BCNF vì một PTH vi phạm X → Y (với X ∩ Y = ∅):
        Tách Q_i thành 2 lược đồ:  (X ∪ Y)  và  (Q_i − Y)
```

> [!example] Minh họa phân rã về BCNF – $Q(A,B,C),\; F = \{\, AB \to C,\; C \to B \,\}$
> - PTH vi phạm BCNF là **`C → B`** (vì `C` không phải siêu khóa).
> - Tách $Q(A,B,C)$ thành: $Q_1(C, B)$ và $Q_2(A, C)$.
> - Cả hai bảng mới đều đạt BCNF và bảo toàn thông tin (phần chung `C` là khóa của $Q_1$).
> - **Nhược điểm:** PTH gốc **`AB → C`** bị **mất** (vì `A` và `B` đã bị tách sang 2 bảng khác nhau, không bảng nào tự kiểm tra được `AB → C` nữa!).
> → Đây chính là lý do trong thiết kế CSDL thực tế, kỹ sư thường **dừng ở 3NF** để vừa sạch dư thừa, vừa giữ nguyên vẹn mọi ràng buộc!

---

## 5. Liên hệ với CSDL thực tế (QLBH & QLGV)
- Các lược đồ trong [[QLBH - Quản lý bán hàng]] và [[QLGV - Quản lý giáo vụ]] nhìn chung đã được chuẩn hóa đạt chuẩn tốt (tách `CTHD`, `KETQUATHI`, `GIANGDAY` ra riêng).
- Riêng các cột suy diễn như `HOADON.TRIGIA`, `KHACHHANG.DOANHSO`, `LOP.SISO` là **phi chuẩn có chủ ý (Denormalization)** để khi truy vấn không phải lúc nào cũng `JOIN` và `SUM` lại từ đầu — đổi lại ta phải trả giá bằng việc viết **Trigger** ([[C08 - Ràng buộc toàn vẹn]]) để giữ dữ liệu luôn đồng bộ.

---

## 6. Bài tập luyện tập tổng hợp

> [!tip] Bài tập áp dụng 6.1 – Xác định dạng chuẩn & Phân rã
> 1. Cho $Q(A,B,C,D),\; F = \{\, AB \to C,\; B \to D \,\}$. Xác định dạng chuẩn cao nhất của $Q$ và phân rã $Q$ về **3NF**.
> 2. Cho $Q(A,B,C,D),\; F = \{\, AB \to C,\; C \to D,\; D \to A \,\}$. Xác định dạng chuẩn cao nhất của $Q$.
> 3. Phân rã $Q(A,B,C)$ với $F = \{\, A \to B \,\}$ thành $Q_1(A, B)$ và $Q_2(B, C)$ có **bảo toàn thông tin** không? Giải thích.
>
> > [!question]- Xem đáp án & giải thích từng bước
> > **Bài 1:**
> > - **Tìm khóa:** TN = `{A, B}`, $\{A, B\}^+ = ABCD = Q^+$ → khóa duy nhất **`AB`**. Thuộc tính không khóa: `{C, D}`.
> > - **Dạng chuẩn:** Xét `B → D`: `B ⊊ AB` (một phần của khóa) mà `D` không khóa → vi phạm 2NF ⇒ **Dạng chuẩn: 1NF**.
> > - **Phân rã 3NF:** $F$ đã là phủ tối thiểu → tạo $Q_1(A, B, C)$ và $Q_2(B, D)$. Vì $Q_1$ đã chứa khóa `AB` nên không cần thêm bảng khóa ⇒ **Kết quả: $Q_1(A,B,C),\; Q_2(B,D)$**.
> >
> > **Bài 2:**
> > - **Tìm khóa (từ C09 Ví dụ 2):** Các khóa là `AB`, `BC`, `BD` → mọi thuộc tính `{A, B, C, D}` đều là **thuộc tính khóa** ⇒ tự động đạt **3NF**.
> > - Kiểm tra BCNF: `C → D` có `C` không phải siêu khóa → không đạt BCNF.
> > - ⇒ **Kết luận: 3NF.**
> >
> > **Bài 3:**
> > - Phần chung: $Q_1 \cap Q_2 = \{B\}$.
> > - Kiểm tra bao đóng $\{B\}^+_F = \{B\}$ → không chứa $Q_1(A,B)$ và cũng không chứa $Q_2(B,C)$ (tức $B \not\to AB$ và $B \not\to BC$).
> > - ⇒ **KHÔNG bảo toàn thông tin!**

---
⬅️ [[C09 - Phụ thuộc hàm]] · ➡️ [[C11 - Quy trình khi làm bài thi]] · 🏠 [[Trang chủ]]
