---
tags: [csdl, bai-giang, chuong-8, rbtv, trigger]
chuong: 8
trang-thai: chua-hoc
---

# Chương 8 – Ràng buộc toàn vẹn (RBTV)

> [!abstract] Mục tiêu chương học
> - Biết cách phát biểu chuẩn một RBTV đủ **3 yếu tố**: **Bối cảnh**, **Nội dung**, và **Bảng tầm ảnh hưởng**.
> - Hiểu bản chất để **tự suy luận đúng từng dấu `+` / `-`** trong bảng tầm ảnh hưởng mà không cần học thuộc lòng.
> - Phân loại chính xác các nhóm RBTV (1 quan hệ vs. nhiều quan hệ).
> - Biết khi nào cài bằng **`CHECK` / `PK` / `FK`** và khi nào bắt buộc viết **`TRIGGER`** → thực hành ở [[Lab - Trigger trong SQL Server]].

---

## 1. Ràng buộc toàn vẹn (RBTV) là gì?

**Ràng buộc toàn vẹn** là các quy tắc bắt buộc mà dữ liệu trong CSDL phải thỏa mãn **ở mọi thời điểm**, nhằm đảm bảo dữ liệu luôn đúng với logic thực tế.
- *Ví dụ:* Giá bán không thể âm (`GIA >= 500`), ngày mua hàng của khách thành viên không thể diễn ra *trước* ngày họ đăng ký thẻ (`NGHD >= NGDK`), tổng trị giá hóa đơn phải khớp với tổng tiền các món hàng trong chi tiết (`TRIGIA = Σ SL × GIA`).

---

## 2. Ba yếu tố bắt buộc khi phát biểu một RBTV

Khi làm bài thi lý thuyết hoặc thiết kế Trigger, mỗi RBTV phải được mô tả đầy đủ 3 phần:

### (1) Bối cảnh
Liệt kê **các quan hệ (bảng)** có liên quan trực tiếp đến điều kiện của RBTV — tức là thao tác trên các bảng này có khả năng làm RBTV bị vi phạm.

### (2) Nội dung
Phát biểu quy tắc bằng **lời văn tự nhiên** kết hợp **biểu thức Phép tính quan hệ** (đã học ở [[C07 - Phép tính quan hệ]]) hoặc Đại số quan hệ.

### (3) Bảng tầm ảnh hưởng ⭐
Là bảng cho biết: với từng quan hệ trong bối cảnh, trong 3 thao tác **Thêm (`INSERT`)**, **Xóa (`DELETE`)**, **Sửa (`UPDATE`)**, thao tác nào **có nguy cơ phá vỡ RBTV**?

| Ký hiệu | Ý nghĩa | Ý nghĩa khi viết SQL Trigger |
| :---: | --- | --- |
| **`+`** | **Có thể** làm vi phạm RBTV → **phải kiểm tra** | Phải có Trigger (hoặc CHECK) chặn sự kiện này! |
| **`−`** | **Không bao giờ** làm vi phạm RBTV | Không cần kiểm tra |
| **`+(A, B)`** | Chỉ có thể vi phạm khi **sửa đúng các cột `A` hoặc `B`** | Trigger `AFTER UPDATE` kiểm tra thay đổi trên `A, B` |
| **`−(*)`** | Không xét vì cột đó là **khóa chính** (quy ước không được sửa) | – |

### Mẹo tư duy điền bảng tầm ảnh hưởng không bao giờ nhầm
Với **mỗi bảng** trong bối cảnh, hãy lần lượt tưởng tượng CSDL hiện tại đang đúng 100%, rồi tự hỏi **3 câu**:
1. **Thêm 1 dòng mới vào bảng này:** Dòng mới thêm có thể mang giá trị sai làm vỡ quy tắc không? Nếu có → **`+`**.
2. **Xóa 1 dòng khỏi bảng này:** Mất đi 1 dòng thì các dòng còn lại (hoặc tổng/số lượng ở bảng khác) có bị sai lệch không? Nếu có → **`+`**.
3. **Sửa giá trị trên bảng này:** Nhìn lên công thức Nội dung xem bảng này có **những cột nào xuất hiện trong công thức** (kể cả cột khóa ngoại dùng để nối!). Sửa các cột đó có thể làm điều kiện từ Đúng thành Sai không? Nếu có → **`+(tên các cột đó)`**.

---

## 3. Ví dụ đầy đủ – QLBH I.11

> **Đề bài:** *"Ngày mua hàng (`NGHD`) của một khách hàng thành viên phải lớn hơn hoặc bằng ngày khách hàng đó đăng ký thành viên (`NGDK`)."*

1. **Bối cảnh:** `KHACHHANG`, `HOADON`
2. **Nội dung:**
   $$\forall hd \in \text{HOADON},\; \forall kh \in \text{KHACHHANG}\;\big(hd.\text{MAKH} = kh.\text{MAKH} \to hd.\text{NGHD} \ge kh.\text{NGDK}\big)$$
3. **Bảng tầm ảnh hưởng** *(suy luận từng ô)*:

| Quan hệ | Thêm | Xóa | Sửa | Lý giải chi tiết từng ô |
| --- | :---: | :---: | :---: | --- |
| `KHACHHANG` | `−` | `−` | **`+(NGDK)`** | • **Thêm KH mới:** KH mới chưa có hóa đơn nào → không thể vi phạm.<br>• **Xóa KH:** Không sinh ra cặp `(KH, HD)` sai nào (khóa ngoại đã chặn nếu còn HĐ).<br>• **Sửa `NGDK`:** Nếu sửa `NGDK` trễ hơn (VD lùi sang năm sau), các hóa đơn cũ đã mua sẽ thành `NGHD < NGDK` → **Vi phạm (`+`)!** *(Sửa `HOTEN`, `DCHI` thì không ảnh hưởng).* |
| `HOADON` | **`+`** | `−` | **`+(NGHD, MAKH)`** | • **Thêm HĐ mới:** Lỡ nhập `NGHD` nhỏ hơn `NGDK` của khách → **Vi phạm (`+`)!**<br>• **Xóa HĐ:** Xóa bớt hóa đơn không bao giờ làm sai các hóa đơn còn lại.<br>• **Sửa `NGHD` hoặc `MAKH`:** Đổi `NGHD` lùi về quá khứ, hoặc đổi `MAKH` sang một khách hàng khác mới đăng ký sau ngày mua đó → **Vi phạm (`+`)!** |

4. **Cài đặt Trigger trong SQL Server** *(ứng với 2 bảng có ô `+`)*:
```sql
-- Trigger 1: Chặn ô Thêm (+) và Sửa (NGHD, MAKH) trên bảng HOADON
CREATE TRIGGER trg_HOADON_NGHD ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN KHACHHANG kh ON i.MAKH = kh.MAKH
        WHERE i.NGHD < kh.NGDK
    )
    BEGIN
        RAISERROR(N'Ngày mua hàng phải >= ngày đăng ký thành viên', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Trigger 2: Chặn ô Sửa (NGDK) trên bảng KHACHHANG
CREATE TRIGGER trg_KHACHHANG_NGDK ON KHACHHANG
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN HOADON hd ON hd.MAKH = i.MAKH
        WHERE hd.NGHD < i.NGDK
    )
    BEGIN
        RAISERROR(N'Khách hàng đã có hóa đơn mua trước ngày đăng ký mới', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
```

---

## 4. Phân loại RBTV (1 quan hệ vs. Nhiều quan hệ)

```mermaid
mindmap
  root((RBTV))
    Một quan hệ
      Miền giá trị
      Liên thuộc tính
      Liên bộ
    Nhiều quan hệ
      Tham chiếu - Khóa ngoại
      Liên thuộc tính - liên quan hệ
      Liên bộ - liên quan hệ
      Thuộc tính tổng hợp
      Chu trình
```

| Nhóm | Loại RBTV | Bản chất dễ hiểu | Ví dụ từ QLBH & QLGV | Cách cài đặt |
| --- | --- | --- | --- | --- |
| **1 bảng** | **Miền giá trị** | Giới hạn tập giá trị của **1 cột** | QLBH I.7 `DVT IN (...)`; QLGV I.7 `HOCKY BETWEEN 1 AND 3` | `{sql} CHECK` |
| | **Liên thuộc tính** | So sánh **nhiều cột trên cùng 1 dòng** | QLBH I.10 `NGDK > NGSINH`; QLGV I.12 `TUNGAY < DENNGAY` | `{sql} CHECK` |
| | **Liên bộ** | So sánh **nhiều dòng trong cùng 1 bảng** | Khóa chính; QLGV I.19 cùng học vị/học hàm/hệ số → cùng lương; QLGV I.21 ngày thi lần sau > lần trước | `PK / UNIQUE` hoặc **`TRIGGER`** |
| **Nhiều bảng** | **Tham chiếu** | Khóa ngoại tồn tại ở bảng cha | `HOADON.MAKH → KHACHHANG.MAKH` | `{sql} FOREIGN KEY` |
| | **Liên thuộc tính, liên quan hệ** | So sánh cột của bảng này với cột của bảng kia | QLBH I.11 (`NGHD ≥ NGDK`), I.12 (`NGHD ≥ NGVL`); QLGV I.9 lớp trưởng thuộc lớp | **`TRIGGER`** |
| | **Liên bộ, liên quan hệ** | Đếm / kiểm tra sự tồn tại giữa nhiều dòng của nhiều bảng | QLBH I.13 mỗi HĐ có $\ge 1$ `CTHD`; QLGV I.16 mỗi HK 1 lớp học $\le 3$ môn | **`TRIGGER`** |
| | **Thuộc tính tổng hợp** | Cột ở bảng cha = `SUM / COUNT` các dòng ở bảng con | QLBH I.14 `TRIGIA = Σ SL×GIA`; I.15 `DOANHSO = Σ TRIGIA`; QLGV I.17 `SISO` | **`TRIGGER`** |
| | **Chu trình** | Liên quan một vòng khép kín 3–4 bảng nối nhau | QLGV I.15: HV chỉ thi môn mà **lớp của HV** đã học xong (`HOCVIEN → LOP → GIANGDAY → MONHOC ← KETQUATHI`) | **`TRIGGER`** |

> [!todo] ✍️ Học xong §1 → §4 – có thể làm (trên giấy, chưa cần code)
> - [ ] [[Bài tập QLGV]] Phần I câu 1 → 24 – xác định bối cảnh, nội dung, **loại RBTV** (che cột "Loại RBTV" rồi tự điền)
> - [ ] [[Bài tập QLBH]] Phần I câu 11 → 15 – lập **bảng tầm ảnh hưởng** cho từng câu

---

## 5. Phân tích RBTV Thuộc tính tổng hợp – QLBH I.14

> **Đề bài:** *"Trị giá của một hóa đơn (`HOADON.TRIGIA`) là tổng thành tiền (`SL × GIA`) của các chi tiết thuộc hóa đơn đó."*

- **Bối cảnh:** `HOADON`, `CTHD`, `SANPHAM` *(đủ 3 bảng vì cần `TRIGIA`, `SL`, và `GIA`!)*
- **Nội dung:**
  $$\forall hd \in \text{HOADON}\;\left( hd.\text{TRIGIA} = \sum_{\substack{c \in \text{CTHD},\; s \in \text{SANPHAM} \\ c.\text{SOHD} = hd.\text{SOHD} \,\wedge\, c.\text{MASP} = s.\text{MASP}}} c.\text{SL} \times s.\text{GIA} \right)$$
- **Bảng tầm ảnh hưởng:**

| Quan hệ | Thêm | Xóa | Sửa | Giải thích nhanh |
| --- | :---: | :---: | :---: | --- |
| `HOADON` | **`+`** | `−` | **`+(TRIGIA)`** | Thêm HĐ mới với `TRIGIA` khác 0 (chưa có CTHD) hoặc sửa tay `TRIGIA` → sai tổng |
| `CTHD` | **`+`** | **`+`** | **`+(SL, MASP, SOHD)`** | Thêm, xóa, hoặc đổi số lượng/sản phẩm/số hóa đơn của chi tiết đều làm tổng tiền thay đổi! |
| `SANPHAM` | `−` | `−` | **`+(GIA)`** | Đổi đơn giá sản phẩm sẽ làm thay đổi thành tiền các CTHD liên quan |

> [!tip] Hai cách cài đặt Trigger cho thuộc tính tổng hợp
> 1. **Kiểm tra & từ chối (`ROLLBACK`):** Nếu người dùng nhập/xóa làm `TRIGIA` lệch khỏi tổng → báo lỗi và hủy (cách này thường dùng ở Câu 2.3 đề thi thực hành 101–302).
> 2. **Tự động cập nhật (`UPDATE`):** Mỗi khi `CTHD` thay đổi, Trigger tự tính lại và cập nhật luôn `HOADON.TRIGIA` cho khớp! Xem code mẫu đầy đủ tại [[Lab - Trigger trong SQL Server]].

---

## 6. Sơ đồ quyết định chọn cách cài đặt trong SQL Server

```mermaid
flowchart TD
    A[Đọc đề RBTV] --> B{Chỉ kiểm tra các cột trên<br/>CÙNG 1 DÒNG của 1 BẢNG?}
    B -- Có --> C[Dùng CHECK / NOT NULL / DEFAULT]
    B -- Không --> D{Là ràng buộc khóa duy nhất<br/>hoặc khóa ngoại tham chiếu?}
    D -- Có --> E[Dùng PRIMARY KEY / UNIQUE / FOREIGN KEY]
    D -- Không --> F[Lập Bảng tầm ảnh hưởng<br/>Viết TRIGGER cho các ô dấu '+']
```

---

## 7. Bài tập áp dụng (từ QLBH & QLGV)

> [!tip] Bài tập áp dụng 7.1 – Lập Bảng tầm ảnh hưởng & Chọn cách cài đặt
> 1. *(QLBH I.12)* Lập bối cảnh và bảng tầm ảnh hưởng cho RBTV: *"Ngày bán hàng (`NGHD`) của một nhân viên phải lớn hơn hoặc bằng ngày nhân viên đó vào làm (`NGVL`)."*
> 2. *(QLGV I.9)* Lập bối cảnh và bảng tầm ảnh hưởng cho RBTV: *"Lớp trưởng của một lớp (`LOP.TRGLOP`) phải là học viên thuộc lớp đó (`HOCVIEN.MALOP`)."*
> 3. *(QLBH I.13)* Với RBTV *"Mỗi hóa đơn phải có ít nhất một chi tiết hóa đơn"*, hãy chỉ ra 3 thao tác có dấu `+` trên `HOADON` và `CTHD`.
>
> > [!question]- Xem đáp án & giải thích
> > 1. **QLBH I.12** — Bối cảnh: `NHANVIEN`, `HOADON`.
> >    | Quan hệ | Thêm | Xóa | Sửa |
> >    | --- | :---: | :---: | :---: |
> >    | `NHANVIEN` | `−` | `−` | `+(NGVL)` |
> >    | `HOADON` | `+` | `−` | `+(NGHD, MANV)` |
> > 2. **QLGV I.9** — Bối cảnh: `LOP`, `HOCVIEN`.
> >    | Quan hệ | Thêm | Xóa | Sửa |
> >    | --- | :---: | :---: | :---: |
> >    | `LOP` | `+` | `−` | `+(TRGLOP)` |
> >    | `HOCVIEN` | `−` | `−` | `+(MALOP)` |
> >    *(Giải thích: Thêm lớp mà gán nhầm lớp trưởng ở lớp khác → `+`; Sửa `TRGLOP` → `+`; Chuyển lớp `MALOP` của học viên đang làm lớp trưởng sang lớp khác → `+`!)*
> > 3. **QLBH I.13** — 3 thao tác có thể vi phạm:
> >    - **Thêm `HOADON`** (mới tạo hóa đơn chưa kịp có chi tiết nào → trong thực tế phải chèn `HOADON` và `CTHD` trong cùng một giao tác).
> >    - **Xóa `CTHD`** (lỡ xóa mất chi tiết cuối cùng của hóa đơn).
> >    - **Sửa `CTHD.SOHD`** (chuyển chi tiết cuối cùng của HĐ A sang HĐ B, làm HĐ A trở nên trống rỗng).

> [!todo] ✍️ Học xong §5 – §6 + [[Lab - Trigger trong SQL Server]] – có thể cài đặt
> - [ ] [[Bài tập QLBH]] Phần I câu 11 → 15 – trigger (I.11 có lời giải ở §3, I.15 ở file bài tập)
> - [ ] [[Bài tập QLGV]] Phần I các câu cài bằng trigger: 9, 10, 15 → 24
> - [ ] [[Đề thực hành - Phân tích dạng câu]] câu 2.3 – RBTV trigger
>
> 💡 Mỗi ô `+` trong bảng tầm ảnh hưởng là một trường hợp trigger phải xử lý; đối chiếu [[Lab - Trigger trong SQL Server#8. Checklist khi viết trigger|checklist]].

---
⬅️ [[C07 - Phép tính quan hệ]] · ➡️ [[C09 - Phụ thuộc hàm]] · 🏠 [[Trang chủ]]
