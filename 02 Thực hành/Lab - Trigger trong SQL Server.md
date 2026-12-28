---
tags: [csdl, thuc-hanh, trigger, rbtv]
nguon: "Lab04/23521327_de101..302.sql"
---

# Lab – Trigger trong SQL Server

> [!abstract] Trigger là gì và khi nào bắt buộc dùng?
> **Trigger** là một đoạn code SQL được gắn vào một bảng và **tự động chạy ngầm** mỗi khi có người thực hiện `INSERT`, `UPDATE`, hoặc `DELETE` trên bảng đó.
> - Nếu ràng buộc chỉ nằm trên **1 dòng của 1 bảng** → dùng `CHECK`.
> - Nếu ràng buộc phải **nhìn sang bảng khác** (VD `NGHD >= NGDK`) hoặc **nhìn nhiều dòng cùng lúc** (VD `TRIGIA = SUM(SL * GIA)`, hay tối đa 3 môn/học kỳ) → **bắt buộc dùng Trigger**.
>
> 📖 Lý thuyết bảng tầm ảnh hưởng & phân loại RBTV: [[C08 - Ràng buộc toàn vẹn]].

---

## 1. Hiểu rõ cơ chế hoạt động: Bảng ảo `inserted` và `deleted` ⭐

Đây là chỗ quan trọng nhất để hiểu Trigger thay vì chép máy móc. Mỗi khi một lệnh `INSERT`, `UPDATE`, hoặc `DELETE` chạy trên bảng `T`, SQL Server tự động tạo ra **2 bảng tạm trong bộ nhớ** có cùng danh sách cột với bảng `T`:

| Thao tác vừa chạy | Bảng ảo `inserted` chứa gì? | Bảng ảo `deleted` chứa gì? |
| --- | --- | --- |
| **`INSERT`** | Các dòng **mới vừa được thêm** vào | *(Rỗng)* |
| **`DELETE`** | *(Rỗng)* | Các dòng **vừa bị xóa** đi |
| **`UPDATE`** | Các dòng mang **giá trị MỚI** (sau khi sửa) | Các dòng mang **giá trị CŨ** (trước khi sửa) |

*(Mẹo nhớ cực dễ: SQL Server coi `UPDATE` = `DELETE` dòng cũ (bỏ vào `deleted`) + `INSERT` dòng mới (bỏ vào `inserted`)!)*

### Khung cú pháp chuẩn
```sql
GO   -- Luôn có GO ngay trước CREATE TRIGGER
CREATE TRIGGER <Tên_Trigger>
ON <Tên_Bảng>
AFTER INSERT [, UPDATE] [, DELETE]
AS
BEGIN
    IF EXISTS ( <Câu truy vấn tìm dòng VI PHẠM quy tắc> )
    BEGIN
        RAISERROR(N'<Thông báo lỗi rõ ràng>', 16, 1);
        ROLLBACK TRANSACTION;    -- Hủy toàn bộ thao tác vừa làm!
        RETURN;
    END
END;
GO
```

> [!tip] Tư duy 2 bước viết mọi Trigger "Kiểm tra & Từ chối"
> 1. Quên Trigger đi trong 1 phút, chỉ tập trung viết một câu `SELECT 1 ...` nối `inserted` (hoặc `deleted`) với các bảng liên quan để **tìm ra những dòng SAI / VI PHẠM** điều kiện đề bài.
> 2. Bọc câu `SELECT` đó vào bên trong `IF EXISTS (...)` → nếu tìm thấy dù chỉ 1 dòng sai thì `RAISERROR` + `ROLLBACK TRANSACTION`!

### Vì sao KHÔNG ĐƯỢC gán biến `SELECT @x = ... FROM inserted`?
> [!important] Luôn viết Trigger theo **TẬP HỢP** (`JOIN inserted` hoặc `IN (SELECT ... FROM inserted)`)
> Giả sử ai đó chạy một lệnh `INSERT` thêm cùng lúc **2 dòng**: dòng 1 hợp lệ, dòng 2 vi phạm. Khi đó bảng `inserted` có **2 dòng**.
> - Nếu bạn viết `SELECT @gia = GIA FROM inserted` rồi chỉ `IF (@gia < 500)`, biến `@gia` chỉ hứng được **1 giá trị duy nhất** → có thể bỏ lọt dòng vi phạm kia!
> - Khi dùng `IF EXISTS (SELECT 1 FROM inserted i ... WHERE <điều kiện sai>)`, SQL Server kiểm tra **toàn bộ mọi dòng** trong `inserted` cùng lúc — đúng cả khi tác động 1 dòng lẫn 1000 dòng!

---

## 2. Mẫu 1 – Thuộc tính tính từ bảng khác khi `INSERT`
*Đề 101 / 102 – [[QLPT - Quản lý phòng trọ]]: Khi thêm chi tiết dịch vụ (`CHITIETTTDV`), `ThanhTien` phải bằng `ChiSoDV × DonGia` (lấy `DonGia` bên bảng `DICHVU`).*

```sql
CREATE TRIGGER trg_CHITIETTTDV_ThanhTien
ON CHITIETTTDV
AFTER INSERT
AS
BEGIN
    -- Tìm trong các dòng mới thêm (inserted) xem có dòng nào tính sai thành tiền không
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN DICHVU dv ON i.MaDV = dv.MaDV
        WHERE i.ThanhTien <> i.ChiSoDV * dv.DonGia
    )
    BEGIN
        RAISERROR(N'Thành tiền phải bằng chỉ số dịch vụ nhân với đơn giá', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
```

---

## 3. Mẫu 2 – Thuộc tính tổng hợp khi `DELETE` (dùng bảng `deleted`)
*Đề 202 – [[QLPT - Quản lý phòng trọ]]: Khi **xóa** dòng trong `CHITIETTTDV`, đảm bảo `SoTienDichVu` ở `PHIEUTINHTIEN` vẫn bằng tổng `ThanhTien` các chi tiết còn lại của phiếu đó.*

*Phân tích:* Vì thao tác là **`DELETE`**, bảng `inserted` rỗng — mã các phiếu vừa bị xóa chi tiết nằm trong bảng **`deleted`**. Sau lệnh `DELETE`, bảng `CHITIETTTDV` đã mất các dòng vừa xóa, ta chỉ cần tính lại tổng trên những dòng còn lại của các `MaPTT` thuộc `deleted` rồi đem so với `ptt.SoTienDichVu`:

```sql
CREATE TRIGGER trg_CHITIETTTDV_SoTienDichVu
ON CHITIETTTDV
AFTER DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM PHIEUTINHTIEN ptt
        WHERE ptt.MaPTT IN (SELECT MaPTT FROM deleted)
          AND ptt.SoTienDichVu <> ISNULL(
              (SELECT SUM(ct.ThanhTien) FROM CHITIETTTDV ct WHERE ct.MaPTT = ptt.MaPTT),
              0
          )
    )
    BEGIN
        RAISERROR(N'Số tiền dịch vụ của phiếu phải bằng tổng thành tiền các chi tiết', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
```
> [!note] Tại sao bắt buộc bọc `ISNULL(SUM(...), 0)`?
> Nếu người dùng xóa sạch **chi tiết cuối cùng** của một phiếu, câu `SUM(ct.ThanhTien)` trả về **`NULL`** chứ không phải `0`. Nếu không có `ISNULL(..., 0)`, phép so sánh `ptt.SoTienDichVu <> NULL` sẽ trả về `UNKNOWN` và Trigger **không bắt được lỗi**!
> *(Đề 301 / 302 của [[QLKB - Quản lý khám bệnh]] có cùng dạng hệt như trên: `DONTHUOC.TriGiaDT = SUM(CHITIETDT.ThanhTien)`.)*

---

## 4. Mẫu 3 – Tự động cập nhật thay vì từ chối
*QLBH I.14 – [[QLBH - Quản lý bán hàng]]: Tự động tính lại `HOADON.TRIGIA = Σ (SL × GIA)` mỗi khi thêm, sửa hoặc xóa trên `CTHD`.*

*Phân tích:* Thay vì từ chối người dùng, Trigger tự chạy lệnh `UPDATE` cập nhật lại `HOADON`. Vì Trigger bắt cả `INSERT, UPDATE, DELETE`, những `SOHD` bị ảnh hưởng có thể nằm ở `inserted` (khi thêm/sửa) hoặc `deleted` (khi xóa/sửa đổi `SOHD`) → ta gộp cả hai bằng **`SELECT SOHD FROM inserted UNION SELECT SOHD FROM deleted`**.

```sql
CREATE TRIGGER trg_CTHD_CapNhatTriGia
ON CTHD
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE HD
    SET TRIGIA = ISNULL(
        (SELECT SUM(C.SL * S.GIA)
         FROM CTHD C JOIN SANPHAM S ON C.MASP = S.MASP
         WHERE C.SOHD = HD.SOHD),
        0
    )
    FROM HOADON HD
    WHERE HD.SOHD IN (
        SELECT SOHD FROM inserted
        UNION
        SELECT SOHD FROM deleted
    );
END;
```

---

## 5. Mẫu 4 – Liên thuộc tính, liên quan hệ
*QLBH I.12: Ngày bán hàng (`HOADON.NGHD`) phải lớn hơn hoặc bằng ngày vào làm (`NHANVIEN.NGVL`) của nhân viên lập hóa đơn.*

Theo bảng tầm ảnh hưởng (xem [[C08 - Ràng buộc toàn vẹn]]), có **2 bảng** chứa dấu `+` nên ta phải viết **2 Trigger**:
1. Trên `HOADON` (`AFTER INSERT, UPDATE`): chặn thêm/sửa hóa đơn có `NGHD < NGVL`.
2. Trên `NHANVIEN` (`AFTER UPDATE`): chặn sửa `NGVL` của nhân viên lùi về sau ngày họ đã lập hóa đơn!

```sql
CREATE TRIGGER trg_HOADON_NGHD_NGVL
ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN NHANVIEN nv ON i.MANV = nv.MANV
        WHERE i.NGHD < nv.NGVL
    )
    BEGIN
        RAISERROR(N'Ngày bán hàng phải >= ngày vào làm của nhân viên', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

CREATE TRIGGER trg_NHANVIEN_NGVL
ON NHANVIEN
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN HOADON hd ON hd.MANV = i.MANV
        WHERE hd.NGHD < i.NGVL
    )
    BEGIN
        RAISERROR(N'Nhân viên đã lập hóa đơn trước ngày vào làm mới', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
```

---

## 6. Mẫu 5 – Đếm (liên bộ)
*QLGV I.16 – [[QLGV - Quản lý giáo vụ]]: Mỗi học kỳ của một năm học, một lớp chỉ được học tối đa 3 môn.*

*Phân tích:* Chỉ cần kiểm tra lại những bộ `(MALOP, HOCKY, NAM)` vừa có mặt trong `inserted`, gom nhóm trên toàn bảng `GIANGDAY` để đếm xem tổng số môn của lớp đó trong kỳ đó có vượt quá `3` hay không:

```sql
CREATE TRIGGER trg_GIANGDAY_Max3Mon
ON GIANGDAY
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM GIANGDAY gd
        JOIN (SELECT DISTINCT MALOP, HOCKY, NAM FROM inserted) i
          ON gd.MALOP = i.MALOP AND gd.HOCKY = i.HOCKY AND gd.NAM = i.NAM
        GROUP BY gd.MALOP, gd.HOCKY, gd.NAM
        HAVING COUNT(*) > 3
    )
    BEGIN
        RAISERROR(N'Mỗi học kỳ một lớp chỉ học tối đa 3 môn', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
```

---

## 7. Bài tập áp dụng & Lệnh quản lý Trigger

> [!tip] Bài tập áp dụng 7.1 – Tự viết Trigger (trích Đề 302 Câu 2.3 & QLGV I.24)
> 1. *(Đề 302 – Câu 2.3 – QLKB)* Viết Trigger trên bảng `CHITIETDT` khi **xóa** (`AFTER DELETE`) đảm bảo `TriGiaDT` của `DONTHUOC` luôn bằng tổng `ThanhTien` của các chi tiết thuộc đơn thuốc đó.
> 2. *(QLGV I.24)* Viết Trigger trên `GIANGDAY` (`AFTER INSERT, UPDATE`) đảm bảo giáo viên chỉ được phân công dạy môn học thuộc khoa mà giáo viên đó phụ trách (`GIAOVIEN.MAKHOA = MONHOC.MAKHOA`).
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. Đề 302 - Câu 2.3 (giống hệt Mẫu 2 - nhớ dùng deleted và ISNULL!)
> > CREATE TRIGGER trg_CHITIETDT_TriGiaDT
> > ON CHITIETDT
> > AFTER DELETE
> > AS
> > BEGIN
> >     IF EXISTS (
> >         SELECT 1 FROM DONTHUOC dt
> >         WHERE dt.MaDT IN (SELECT MaDT FROM deleted)
> >           AND dt.TriGiaDT <> ISNULL(
> >               (SELECT SUM(ct.ThanhTien) FROM CHITIETDT ct WHERE ct.MaDT = dt.MaDT), 0)
> >     )
> >     BEGIN
> >         RAISERROR(N'Trị giá đơn thuốc phải bằng tổng thành tiền các chi tiết', 16, 1);
> >         ROLLBACK TRANSACTION;
> >     END
> > END;
> > GO
> >
> > -- 2. QLGV I.24: nối inserted với GIAOVIEN và MONHOC, tìm dòng có MAKHOA khác nhau
> > CREATE TRIGGER trg_GIANGDAY_Khoa
> > ON GIANGDAY
> > AFTER INSERT, UPDATE
> > AS
> > BEGIN
> >     IF EXISTS (
> >         SELECT 1
> >         FROM inserted i
> >         JOIN GIAOVIEN gv ON i.MAGV = gv.MAGV
> >         JOIN MONHOC   mh ON i.MAMH = mh.MAMH
> >         WHERE gv.MAKHOA <> mh.MAKHOA
> >     )
> >     BEGIN
> >         RAISERROR(N'Giáo viên chỉ được dạy môn thuộc khoa mình phụ trách', 16, 1);
> >         ROLLBACK TRANSACTION;
> >     END
> > END;
> > ```

### Các lệnh quản lý Trigger khi thực hành
```sql
DROP TRIGGER trg_GIANGDAY_Max3Mon;                  -- Xóa hẳn trigger để tạo lại
DISABLE TRIGGER trg_GIANGDAY_Max3Mon ON GIANGDAY;   -- Tạm tắt (rất hữu ích khi cần INSERT dữ liệu mẫu)
ENABLE  TRIGGER trg_GIANGDAY_Max3Mon ON GIANGDAY;   -- Bật lại sau khi nhập xong
```

## 8. Checklist khi viết trigger
- [ ] Đã lập **bảng tầm ảnh hưởng** và có trigger cho **mọi ô `+`** (hoặc đúng bảng/sự kiện đề yêu cầu)?
- [ ] Dùng đúng bảng ảo: thêm/sửa → `inserted`, xóa → `deleted`, cả ba → `inserted UNION deleted`?
- [ ] Xử lý theo **tập hợp** (`JOIN` / `IN`), tuyệt đối không gán biến `@x = ...`?
- [ ] Đã bọc `ISNULL(SUM(...), 0)` khi tổng có khả năng rỗng?
- [ ] Có `GO` trước mỗi `CREATE TRIGGER`?
- [ ] Đã chạy thử cả 2 test case: **1 dòng hợp lệ** (thành công) và **1 dòng vi phạm** (bị chặn)?

---
⬅️ [[Lab01 - SQL Server, DDL và DML]] · 🏠 [[Trang chủ]]
