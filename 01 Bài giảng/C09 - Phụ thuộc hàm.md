---
tags: [csdl, bai-giang, chuong-9, phu-thuoc-ham]
chuong: 9
trang-thai: chua-hoc
---

# Chương 9 – Phụ thuộc hàm (Functional Dependency)

> [!abstract] Mục tiêu chương học
> - Hiểu bản chất thực tế của **phụ thuộc hàm ($X \to Y$)** và 6 luật suy diễn của **hệ tiên đề Armstrong**.
> - Thành thạo 3 thuật toán "xương sống" chắc chắn ra trong bài thi lý thuyết:
>   1. Tính **Bao đóng của tập thuộc tính ($X^+$)**.
>   2. **Tìm tất cả các khóa** của lược đồ quan hệ (theo bảng TN / TG).
>   3. Tìm **Phủ tối thiểu** của tập phụ thuộc hàm.
> - Kiểm tra hai tập phụ thuộc hàm tương đương ($F \equiv G$).
>
> ⚡ Tóm tắt công thức gọn: [[Phụ thuộc hàm - Công thức và thuật toán]].

---

## 1. Phụ thuộc hàm ($X \to Y$) nghĩa là gì?

Cho lược đồ quan hệ $Q(A_1, \dots, A_n)$ với hai tập thuộc tính $X, Y \subseteq Q^+$.
Ta nói **$X \to Y$** (đọc là *"$X$ xác định hàm $Y$"* hay *"$Y$ phụ thuộc hàm vào $X$"*) nếu:

> **Hễ hai dòng nào có cùng giá trị ở $X$, thì BẮT BUỘC phải có cùng giá trị ở $Y$.**
> *(Toán học: $\forall q_1, q_2 \in Q:\; q_1.X = q_2.X \implies q_1.Y = q_2.Y$)*

### Hiểu bằng ví dụ thực tế trên [[QLBH - Quản lý bán hàng]]
- **`MASP → TENSP, DVT, NUOCSX, GIA`**: Đúng! Vì biết mã sản phẩm `'BC01'` thì chỉ có **duy nhất** 1 tên `'But chi'`, 1 nước `'Singapore'`, 1 giá `3000`.
- **`TENSP → GIA`**: **Sai!** Vì `'BC01'` và `'BC02'` cùng có `TENSP = 'But chi'`, nhưng giá lại khác nhau (`3000` vs `5000`) → cùng `TENSP` nhưng không suy ra duy nhất `GIA`!
- **`SOHD, MASP → SL`**: Đúng! Phải biết **cả** số hóa đơn lẫn mã sản phẩm mới xác định duy nhất số lượng mua.

### Ba thuật ngữ phụ cần nhớ
- **PTH hiển nhiên:** $X \to Y$ với $Y \subseteq X$ (VD: `AB → A` — biết cả `A` lẫn `B` thì đương nhiên biết `A`!).
- **PTH đầy đủ:** $X \to Y$ là đầy đủ nếu **không thể bỏ bớt** bất kỳ thuộc tính nào trong $X$ mà vẫn xác định được $Y$ (VD: `SOHD, MASP → SL` là đầy đủ, vì biết riêng `SOHD` hay riêng `MASP` đều không biết được `SL`).
- **Bao đóng $F^+$:** Tập hợp **tất cả** các PTH có thể suy diễn ra được từ tập $F$ ban đầu.

---

## 2. Hệ tiên đề Armstrong

Từ tập PTH $F$ ban đầu, ta dùng 3 luật gốc và 3 hệ quả để suy ra thêm các PTH mới:

| Nhóm | Tên luật | Phát biểu | Cách hiểu nhanh |
| --- | --- | --- | --- |
| **3 Tiên đề gốc** | **Phản xạ** | Nếu $Y \subseteq X$ thì $X \to Y$ | Cái lớn luôn suy ra được phần con của nó (`AB → A`) |
| | **Tăng trưởng** | $X \to Y \implies XZ \to YZ$ | Ghép thêm cùng một thuộc tính $Z$ vào hai vế |
| | **Bắc cầu** | $X \to Y,\; Y \to Z \implies X \to Z$ | Giống bắc cầu toán học |
| **3 Hệ quả** | **Hợp** | $X \to Y,\; X \to Z \implies X \to YZ$ | Cùng vế trái thì gộp vế phải lại |
| | **Tách** | $X \to YZ \implies X \to Y$ và $X \to Z$ | Chỉ được **tách vế phải**! *(⚠️ KHÔNG được tách vế trái: `AB → C` KHÔNG suy ra `A → C`!)* |
| | **Bắc cầu giả** | $X \to Y,\; WY \to Z \implies WX \to Z$ | Thay $Y$ ở vế trái bằng $X$ (vì $X$ suy ra $Y$) |

---

## 3. Thuật toán 1: Tính Bao đóng của tập thuộc tính ($X^+$)

**$X^+$** là tập hợp **tất cả các thuộc tính** mà bắt đầu từ $X$, ta có thể lần theo các mũi tên trong $F$ để "lụm" về được.

### Cách làm (3 bước cực đơn giản)
1. Khởi tạo: $X^+ = X$ (bản thân $X$ luôn có sẵn trong tay).
2. Lặp đi lặp lại: duyệt từng PTH $(L \to R) \in F$. Nếu **toàn bộ vế trái $L$ đã nằm trong $X^+$** thì "lụm" toàn bộ vế phải $R$ bỏ thêm vào $X^+$ ($X^+ \leftarrow X^+ \cup R$).
3. Dừng lại khi đi hết một vòng mà không nhặt thêm được thuộc tính mới nào.

> [!example] Minh họa từng vòng lặp – $Q(A, B, C, D, E),\; F = \{\, A \to B,\; B \to C,\; CD \to E \,\}$
> **Yêu cầu:** Tính $\{A\}^+$ và $\{A, D\}^+$.
>
> **1. Tính $\{A\}^+$:**
> - Ban đầu: `{A}`
> - Dùng `A → B` (vì `A ⊆ {A}`): nhặt `B` → `{A, B}`
> - Dùng `B → C` (vì `B ⊆ {A, B}`): nhặt `C` → `{A, B, C}`
> - Xét `CD → E`: cần cả `C` và `D`, nhưng chưa có `D` → bỏ qua. Không nhặt thêm được gì → **Dừng!**
> - ⇒ **$\{A\}^+ = ABC$**.
>
> **2. Tính $\{A, D\}^+$:**
> - Ban đầu: `{A, D}`
> - Dùng `A → B` → `{A, B, D}`
> - Dùng `B → C` → `{A, B, C, D}`
> - Dùng `CD → E` (vì cả `C` và `D` đều đã có!) → `{A, B, C, D, E}` = $Q^+$ → **Dừng!**
> - ⇒ **$\{A, D\}^+ = ABCDE = Q^+$**.

### Hai ứng dụng cực mạnh của Bao đóng $X^+$
1. **Kiểm tra $X \to Y$ có suy ra được từ $F$ hay không ($X \to Y \in F^+$)?**
   → Chỉ cần tính $X^+$ rồi xem **$Y$ có nằm gọn trong $X^+$ không** ($Y \subseteq X^+$). Không cần mò từng bước Armstrong!
2. **Kiểm tra $X$ có phải Siêu khóa của $Q$ không?**
   → Chỉ cần xem **$X^+ = Q^+$** (từ $X$ suy ra được tất cả mọi thuộc tính của bảng) không!

---

## 4. Tìm khóa ⭐

### Trực giác trước khi nhớ thuật toán: Tại sao chia thuộc tính thành 3 tập?
Khi nhìn vào tập PTH $F$, mọi thuộc tính của $Q$ chỉ rơi vào 1 trong 3 loại:

| Tập | Định nghĩa | Vai trò trong khóa & **Lý do** |
| --- | --- | --- |
| **TN (Tập nguồn)** | Chỉ xuất hiện ở **vế trái** của $F$, hoặc **không xuất hiện** ở vế nào cả | **BẮT BUỘC nằm trong mọi khóa!** *(Vì không có mũi tên nào chỉ vào nó — nếu bạn không tự mang nó theo ngay từ đầu thì không bao giờ suy ra được nó!)* |
| **TG (Trung gian)** | Xuất hiện ở **cả vế trái lẫn vế phải** | **Có thể** nằm trong khóa, có thể không → phải thử kết hợp với TN |
| **Đích** *(loại bỏ)* | Chỉ xuất hiện ở **vế phải** | **KHÔNG BAO GIỜ** nằm trong khóa *(vì nó không kéo theo thêm được ai, mà bản thân nó đã có vế trái khác suy ra rồi)* |

### Quy trình 4 bước tìm TẤT CẢ các khóa
1. Xác định tập **TN** và **TG** (bỏ qua các thuộc tính chỉ nằm ở vế phải).
2. Tính bao đóng **$TN^+$**:
   - Nếu **$TN^+ = Q^+$** → $Q$ có **duy nhất 1 khóa là $TN$**. **Dừng ngay!** (Gặp trường hợp này làm xong trong 30 giây!).
3. Ngược lại ($TN^+ \neq Q^+$): Liệt kê từng tập con $X_i$ của **TG** (từ ít thuộc tính đến nhiều thuộc tính: cỡ 1, rồi cỡ 2…), ghép thành $K = TN \cup X_i$ và tính $K^+$:
   - Nếu $K^+ = Q^+$ → $K$ là **siêu khóa**.
4. **Lọc tối tiểu:** Bỏ những siêu khóa đã chứa một siêu khóa nhỏ hơn ở trên (VD đã có `AB` là khóa thì không cần xét `ABC`, `ABD` nữa!) → Những tập còn lại chính là **tất cả các khóa** của $Q$.

> [!example] Ví dụ 1 (1 khóa duy nhất) – $Q(A,B,C,D,E),\; F = \{\, A \to B,\; B \to C,\; CD \to E \,\}$
> - Các thuộc tính xuất hiện ở vế trái: `{A, B, C, D}` · Vế phải: `{B, C, E}`.
> - **TN** (chỉ vế trái / không xuất hiện) = `{A, D}` · **TG** (cả hai vế) = `{B, C}` · (Đích = `{E}`).
> - Tính $TN^+ = \{A, D\}^+ = ABCDE = Q^+$ → **Khóa duy nhất: `AD`**.

> [!example] Ví dụ 2 (nhiều khóa) – $Q(A,B,C,D),\; F = \{\, AB \to C,\; C \to D,\; D \to A \,\}$
> - Vế trái: `{A, B, C, D}` · Vế phải: `{A, C, D}`.
> - **TN** = `{B}` · **TG** = `{A, C, D}`.
> - Tính $TN^+ = \{B\}^+ = B \neq Q^+$ → phải thử ghép từng tập con của `TG = {A, C, D}` với `B`:
>
> | $X_i \subseteq TG$ | $K = TN \cup X_i$ | $K^+$ | Kết luận |
> | :---: | :---: | :---: | --- |
> | `{A}` | `AB` | `AB → C → D` = `ABCD` | ✅ **Khóa 1: `AB`** |
> | `{C}` | `BC` | `BC → D → A` = `ABCD` | ✅ **Khóa 2: `BC`** |
> | `{D}` | `BD` | `BD → A → C` = `ABCD` | ✅ **Khóa 3: `BD`** |
> | `{A,C}, {A,D}, {C,D}, {A,C,D}` | `ABC, ABD, BCD, ABCD` | Đều chứa `AB`, `BC` hoặc `BD` | ❌ Không tối tiểu (loại ngay không cần tính!) |
>
> ⇒ **Tất cả các khóa của $Q$: `AB`, `BC`, `BD`.**

---

## 5. Thuật toán 3: Tìm Phủ tối thiểu (Minimal Cover)

Một tập PTH $F$ thường bị viết dài dòng, dư thừa. **Phủ tối thiểu** là phiên bản "rút gọn sạch sẽ nhất" của $F$ (vẫn tương đương $F$ nhưng không thừa bất kỳ chữ hay mũi tên nào), dùng làm đầu vào cho thuật toán chuẩn hóa 3NF ở Chương 10.

### Ba bước tìm Phủ tối thiểu (làm đúng theo thứ tự 1 → 2 → 3!)
1. **Bước 1 – Tách vế phải thành 1 thuộc tính:**
   - Mọi PTH dạng $X \to AB$ tách thành $X \to A$ và $X \to B$.
2. **Bước 2 – Loại thuộc tính dư ở vế trái** *(chỉ xét các PTH có vế trái từ **2 thuộc tính trở lên**)*:
   - Xét $XY \to A$: muốn kiểm tra `Y` có dư không, ta **tạm che `Y` đi**, tính bao đóng phần còn lại $X^+$ (theo tập $F$ hiện tại).
   - Nếu **$A \in X^+$** (không cần `Y` mà `X` vẫn suy ra được `A`!) ⇒ **`Y` dư** → rút gọn thành $X \to A$.
3. **Bước 3 – Loại PTH dư:**
   - Xét từng PTH $f: (X \to A)$ trong tập hiện tại: **tạm che hẳn $f$ đi** (gọi tập còn lại là $F' = F - \{f\}$), rồi tính $X^+_{F'}$.
   - Nếu **$A \in X^+_{F'}$** (không có $f$ nhưng đi đường vòng qua các PTH khác vẫn suy ra được $A$!) ⇒ **$f$ dư** → xóa bỏ vĩnh viễn khỏi $F$ rồi mới xét PTH tiếp theo!

> [!warning] Lưu ý cực quan trọng ở Bước 3
> Khi xóa một PTH dư $f_1$, bạn phải **xóa nó luôn trước khi kiểm tra $f_2$** (vì có thể $f_1$ và $f_2$ cùng suy ra được nhau; nếu không xóa ngay mà xét song song sẽ xóa nhầm cả hai!). Ngoài ra, phủ tối thiểu có thể **không duy nhất** tùy thứ tự bạn xét ở Bước 3 — mọi kết quả đúng quy trình đều được chấm đủ điểm.

> [!example] Minh họa từng bước – $F = \{\, A \to BC,\; B \to C,\; AB \to C \,\}$
> - **Bước 1 (Tách vế phải):** `A → B`, `A → C`, `B → C`, `AB → C`.
> - **Bước 2 (Loại dư vế trái — chỉ có `AB → C` có 2 thuộc tính vế trái):**
>   - Thử bỏ `B`: tính $A^+ = \{A, B, C\}$ có chứa `C` → **`B` dư!** Thay `AB → C` bằng `A → C` (trùng với `A → C` đang có nên gộp bỏ).
>   - Tập hiện tại còn 3 PTH: `{ A → B, A → C, B → C }`.
> - **Bước 3 (Loại PTH dư):**
>   - Thử bỏ `A → B`: còn `{A → C, B → C}`. $A^+ = \{A, C\}$ không chứa `B` → **Giữ `A → B`**.
>   - Thử bỏ `A → C`: còn `{A → B, B → C}`. $A^+ = \{A, B, C\}$ **vẫn chứa `C`** (đi vòng qua `A → B → C`) → **Xóa `A → C`!**
>   - Thử bỏ `B → C`: còn `{A → B}`. $B^+ = \{B\}$ không chứa `C` → **Giữ `B → C`**.
> - ⇒ **Phủ tối thiểu:** $F_{tt} = \{\, A \to B,\; B \to C \,\}$.

---

## 6. Kiểm tra hai tập PTH tương đương ($F \equiv G$)

Hai tập $F$ và $G$ tương đương khi và chỉ khi mọi PTH trong $F$ đều suy ra được từ $G$ **và ngược lại** mọi PTH trong $G$ đều suy ra được từ $F$:
- Với mỗi $(X \to Y) \in F$: tính $X^+_G$, kiểm tra $Y \subseteq X^+_G$.
- Với mỗi $(U \to V) \in G$: tính $U^+_F$, kiểm tra $V \subseteq U^+_F$.
Nếu cả hai chiều đều đúng 100% → $F \equiv G$.

---

## 7. Bài tập luyện tập tổng hợp

> [!tip] Bài tập áp dụng 7.1 – Luyện trọn 3 thuật toán (Bao đóng, Tìm khóa, Phủ tối thiểu)
> 1. Cho $Q(A,B,C,D,E,G),\; F = \{\, AB \to C,\; C \to D,\; D \to E,\; E \to G \,\}$.
>    - a) Tìm tất cả các khóa của $Q$.
>    - b) Hỏi $AB \to G$ có thuộc $F^+$ không?
> 2. Cho $Q(A,B,C),\; F = \{\, AB \to C,\; C \to B \,\}$. Tìm tất cả các khóa của $Q$.
> 3. Cho $F = \{\, A \to B,\; B \to C,\; AC \to D,\; A \to D \,\}$. Tìm một phủ tối thiểu của $F$.
>
> > [!question]- Xem đáp án & giải thích từng bước
> > **Bài 1:**
> > - a) Vế trái: `{A,B,C,D,E}`, Vế phải: `{C,D,E,G}` → **TN = `{A, B}`**, TG = `{C, D, E}`.
> >   Tính $TN^+ = \{A, B\}^+ = ABCDEG = Q^+$ → **Khóa duy nhất: `AB`**.
> > - b) Vì $\{A, B\}^+$ chứa `G` nên **$AB \to G \in F^+$ (Có)**.
> >
> > **Bài 2:**
> > - Vế trái: `{A,B,C}`, Vế phải: `{B,C}` → **TN = `{A}`**, TG = `{B, C}`.
> > - $\{A\}^+ = A \neq Q^+$. Thử tập con của TG:
> >   - $\{A, B\}^+ = ABC = Q^+$ → **Khóa `AB`**.
> >   - $\{A, C\}^+ = ACB = Q^+$ → **Khóa `AC`**.
> >   - `{A,B,C}` chứa `AB` nên loại.
> > - ⇒ **Các khóa: `AB`, `AC`**.
> >
> > **Bài 3:**
> > - **Bước 1:** Các vế phải đều đã có 1 thuộc tính (`A → B`, `B → C`, `AC → D`, `A → D`).
> > - **Bước 2 (xét `AC → D`):** Thử bỏ `C`: tính $A^+ = \{A, B, C, D\}$ chứa `D` → **`C` dư!** Thay `AC → D` bằng `A → D` (trùng với `A → D` có sẵn nên gộp lại). Tập còn: `{ A → B, B → C, A → D }`.
> > - **Bước 3 (xét từng PTH):**
> >   - Bỏ `A → B` → $A^+ = \{A, D\}$ không có `B` (Giữ).
> >   - Bỏ `B → C` → $B^+ = \{B\}$ không có `C` (Giữ).
> >   - Bỏ `A → D` → $A^+ = \{A, B, C\}$ không có `D` (Giữ).
> > - ⇒ **Phủ tối thiểu:** $\{\, A \to B,\; B \to C,\; A \to D \,\}$.

---
⬅️ [[C08 - Ràng buộc toàn vẹn]] · ➡️ [[C10 - Dạng chuẩn và chuẩn hóa]] · 🏠 [[Trang chủ]]
