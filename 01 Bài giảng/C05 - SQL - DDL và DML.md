---
tags: [csdl, bai-giang, chuong-5, sql, ddl, dml]
chuong: 5
trang-thai: chua-hoc
nguon: Lab01-CSDL.pptx (IT004 - UIT)
---

# Chương 5 – SQL: Định nghĩa (DDL) và Thao tác dữ liệu (DML)

> [!abstract] Mục tiêu chương học
> - Hiểu rõ sự khác nhau giữa **DDL** (xây cấu trúc) và **DML** (xử lý dữ liệu).
> - Chọn đúng **kiểu dữ liệu** trong SQL Server, tránh lỗi dấu tiếng Việt và lỗi ngày tháng.
> - Thành thạo các lệnh `CREATE`, `ALTER`, `DROP` và khai báo **ràng buộc** (`PK`, `FK`, `CHECK`, `UNIQUE`, `DEFAULT`, `NOT NULL`).
> - Thành thạo các lệnh thêm, sửa, xóa dữ liệu (`INSERT`, `SELECT INTO`, `UPDATE`, `DELETE`) an toàn, không xóa/sửa nhầm.
>
> 🧪 Thực hành đi kèm: [[Lab01 - SQL Server, DDL và DML]] · 🗂️ CSDL mẫu: [[QLBH - Quản lý bán hàng]], [[QLGV - Quản lý giáo vụ]].

---

## 1. Bức tranh tổng quan về SQL và Kiểu dữ liệu

### 1.1. SQL gồm những nhóm lệnh nào?
**SQL (Structured Query Language)** là ngôn ngữ để bạn giao tiếp với Hệ quản trị CSDL (ở môn này là **MS SQL Server**). Hãy tưởng tượng CSDL giống như một **tủ hồ sơ**:

| Nhóm lệnh | Ý nghĩa dễ hiểu | Tác động vào đâu? | Lệnh chính |
| --- | --- | --- | --- |
| **DDL** *(Data Definition)* | Đóng tủ, chia ngăn, dán nhãn nội quy cho từng ngăn | **Cấu trúc** (CSDL, bảng, cột, ràng buộc) | `{sql} CREATE`, `{sql} ALTER`, `{sql} DROP` |
| **DML** *(Data Manipulation)* | Bỏ hồ sơ vào tủ, chỉnh sửa nội dung, hoặc xé bỏ hồ sơ | **Dữ liệu** (các dòng bên trong bảng) | `{sql} INSERT`, `{sql} UPDATE`, `{sql} DELETE` |
| **DQL** *(Data Query)* | Tìm kiếm, thống kê xem trong tủ đang có gì | Chỉ **đọc** dữ liệu, không làm thay đổi bảng | `{sql} SELECT` → [[C06 - SQL - Truy vấn dữ liệu]] |
| **DCL** *(Data Control)* | Giao chìa khóa: ai được mở ngăn nào, ai chỉ được xem | **Quyền truy cập** | `{sql} GRANT`, `{sql} REVOKE` |

> [!info] Quy tắc phân biệt nhanh DDL và DML
> - Nếu câu lệnh làm thay đổi **hình dáng bảng** (tạo bảng mới, thêm cột, đổi kiểu cột, thêm ràng buộc) → **DDL**.
> - Nếu bảng đã có sẵn và bạn chỉ **thêm/sửa/xóa các dòng dữ liệu** bên trong nó → **DML**.
>
> *(Các hàm xử lý chuỗi, ngày tháng và hàm gom nhóm `SUM/COUNT/AVG` phục vụ cho việc truy vấn sẽ được trình bày đầy đủ và đúng mạch ở [[C06 - SQL - Truy vấn dữ liệu]]).*

---

### 1.2. Kiểu dữ liệu trong SQL Server
Khi tạo bảng, mỗi cột bắt buộc phải có một **kiểu dữ liệu** để SQL Server biết nó chỉ được phép lưu loại thông tin gì (chữ, số, tiền hay ngày tháng) và cần cấp bao nhiêu bộ nhớ.

| Nhóm | Kiểu hay dùng | Phạm vi / Đặc điểm | Khi nào chọn? |
| --- | --- | --- | --- |
| **Chuỗi không dấu** | `{sql} char(n)`, `{sql} varchar(n)` | Lưu ký tự ASCII (tiếng Anh, mã, SĐT) | Mã cố định → `char(n)`; độ dài thay đổi → `varchar(n)` |
| **Chuỗi có dấu (Unicode)** | `{sql} nchar(n)`, `{sql} nvarchar(n)` | Lưu được **tiếng Việt có dấu** (tốn gấp đôi bộ nhớ) | Họ tên, địa chỉ, tên sản phẩm, trạng thái tiếng Việt |
| **Số nguyên** | `{sql} tinyint`, `{sql} smallint`, `{sql} int`, `{sql} bigint` | `tinyint`: 0–255 · `smallint`: ±32.767 · `int`: ±2,1 tỷ | Tín chỉ, học kỳ, lần thi, sĩ số → `tinyint`; số lượng, số HĐ → `int` |
| **Số thập phân chính xác** | `{sql} numeric(p, s)` / `{sql} decimal(p, s)` | Tổng `p` chữ số, trong đó `s` chữ số sau dấu phẩy | Điểm thi `numeric(4,2)` (lưu tối đa `99.99`, VD `10.00`, `6.25`), hệ số lương |
| **Tiền tệ** | `{sql} money` | Chính xác đến 4 chữ số thập phân | Giá bán, trị giá hóa đơn, doanh số, mức lương |
| **Số thực gần đúng** | `{sql} float`, `{sql} real` | Có thể có sai số làm tròn rất nhỏ | Diện tích phòng (`DienTich`), chỉ số điện nước (`ChiSoDV`) |
| **Ngày giờ** | `{sql} smalldatetime`, `{sql} datetime` | `smalldatetime`: năm 1900–2079, chính xác tới **phút** | Ngày sinh, ngày lập hóa đơn, ngày thi, ngày vào làm |

#### Ba chỗ sinh viên cực kỳ dễ nhầm về kiểu dữ liệu

1. **`char(n)` khác `varchar(n)` ở chỗ nào?**
   - `char(4)` luôn chiếm **đúng 4 ký tự** (nếu bạn lưu `'A1'`, máy sẽ tự đệm thêm 2 khoảng trắng thành `'A1  '`). Vì vậy chỉ dùng `char` cho **mã có độ dài cố định** như `MAKH char(4)` (`'KH01'`), `MALOP char(3)` (`'K11'`), `MaPT char(5)` (`'PT001'`).
   - `varchar(40)` là **độ dài thay đổi**: lưu bao nhiêu ký tự thì tốn bấy nhiêu (tối đa 40). Dùng cho tên, địa chỉ, số điện thoại (`SODT` phải lưu kiểu chuỗi `varchar`, **không** lưu `int` vì `int` sẽ làm mất số `0` ở đầu như `0908...` → `908...`).

2. **Chữ `N` trước chuỗi tiếng Việt có dấu**
   - Khi cột là `nvarchar` và bạn viết chuỗi tiếng Việt có dấu trong SQL, **luôn đặt chữ `N` ngay trước dấu nháy đơn**:
     - ✅ Đúng: `N'Đã thanh toán'`, `N'Nguyễn Văn A'`
     - ❌ Sai: `'Đã thanh toán'` → SQL Server hiểu là chuỗi không dấu và lưu thành `'Đ? thanh to?n'` hoặc không khớp khi so sánh `WHERE`!

3. **Bẫy định dạng ngày tháng (`dd/mm/yyyy` vs `mm/dd/yyyy`)**
   - Mặc định SQL Server đọc ngày theo kiểu Mỹ là **tháng/ngày/năm** (`mdy`). Nếu bạn gõ `'23/07/2006'`, máy sẽ tưởng là *tháng 23* và báo lỗi ngay!
   - Có **2 cách xử lý an toàn**:
     - **Cách 1 (khuyên dùng khi viết `WHERE` hoặc `CHECK`):** Dùng định dạng chuẩn ISO không dấu gạch `'yyyymmdd'`, ví dụ `'20060723'`. Cách này luôn đúng trên mọi máy tính mà không phụ thuộc cài đặt.
     - **Cách 2 (khi nhập nhiều dữ liệu kiểu Việt Nam `dd/mm/yyyy`):** Chạy dòng `{sql} SET DATEFORMAT dmy;` ở đầu file trước khi `INSERT`.

> [!example] Ví dụ chọn kiểu dữ liệu trên bảng `HOCVIEN` (QLGV)
> - `MAHV` luôn có dạng `'K1101'` (đúng 5 ký tự) → **`char(5)`**
> - `HO`, `TEN`, `NOISINH` độ dài không cố định → **`varchar(40)`** (nếu có dấu tiếng Việt thì **`nvarchar(40)`**)
> - `NGSINH` lưu ngày tháng năm → **`smalldatetime`**
> - `DIEM` từ 0 đến 10, có 2 chữ số lẻ (VD `8.25`, `10.00`) → **`numeric(4, 2)`** (tổng 4 chữ số, 2 số lẻ → lưu được `10.00`).

> [!tip] Bài tập áp dụng 1.1 – Chọn kiểu dữ liệu (trích Đề 101 – QLPT)
> Cho biết nên chọn kiểu dữ liệu nào trong SQL Server cho các thuộc tính sau của hệ thống Quản lý phòng trọ (có lưu tiếng Việt có dấu):
> 1. `MaPT` (mã phòng trọ dài đúng 5 ký tự, VD `'PT001'`)
> 2. `TenPT` (tên phòng trọ, tối đa 50 ký tự, có dấu)
> 3. `SoDT` (số điện thoại, tối đa 15 chữ số)
> 4. `GiaPT` (giá thuê phòng)
> 5. `NgayKy` (ngày ký hợp đồng)
>
> > [!question]- Xem đáp án & giải thích
> > 1. `MaPT char(5)` — mã có độ dài cố định 5 ký tự, không dấu.
> > 2. `TenPT nvarchar(50)` — chuỗi có độ dài thay đổi và có dấu tiếng Việt.
> > 3. `SoDT varchar(15)` — **không** dùng `int` để tránh mất số `0` đầu tiên.
> > 4. `GiaPT money` — dữ liệu tiền tệ, tránh sai số của `float`.
> > 5. `NgayKy smalldatetime` — lưu ngày ký hợp đồng.

---

## 2. DDL – Tạo, sửa, xóa Database và Table

### 2.1. Tạo, chọn và xóa Database
Trước khi tạo bất kỳ bảng nào, bạn phải tạo một **CSDL (Database)** và chuyển con trỏ làm việc vào đúng CSDL đó.

```sql
CREATE DATABASE QLBH;   -- Bước 1: Tạo CSDL mới tên QLBH
GO                      -- Báo SQL Server chạy xong lệnh trên rồi mới chạy lệnh dưới
USE QLBH;               -- Bước 2: Chuyển sang làm việc bên trong QLBH
GO
```

Khi cần xóa hẳn một CSDL (ví dụ muốn làm lại từ đầu):
```sql
USE master;             -- Phải thoát khỏi QLBH sang master trước!
GO
DROP DATABASE QLBH;     -- Sau đó mới xóa được QLBH
```

> [!warning] Hai lỗi người mới hay gặp nhất
> 1. **Quên chạy `USE QLBH;`**: Bảng của bạn sẽ bị tạo nhầm vào CSDL hệ thống `master`.
> 2. **Thiếu `GO` giữa `CREATE DATABASE` và `USE`**: SQL Server kiểm tra cả khối lệnh trước khi chạy; nếu không có `GO`, nó chưa kịp tạo `QLBH` nên báo lỗi *"Database 'QLBH' does not exist"*.

---

### 2.2. Tạo bảng (`CREATE TABLE`)

#### Cú pháp cơ bản
```sql
CREATE TABLE <TênBảng>
(
    <TênCột1> <KiểuDữLiệu> [RàngBuộcCột],
    <TênCột2> <KiểuDữLiệu> [RàngBuộcCột],
    ...
    CONSTRAINT <TênKhóaChính> PRIMARY KEY (<CộtKhóa1> [, <CộtKhóa2>])
);
```

> [!tip] Mẹo đọc & viết cú pháp không bị lỗi dấu phẩy
> - Giữa các cột và dòng `CONSTRAINT` cách nhau bằng **dấu phẩy (`,`)**.
> - Dòng cuối cùng trước dấu `)` **không có dấu phẩy**.
> - Nếu khóa chính chỉ gồm **1 cột**, bạn có thể viết `PRIMARY KEY` ngay sau kiểu dữ liệu hoặc viết riêng bằng `CONSTRAINT PK_... PRIMARY KEY (...)` ở cuối (nên viết riêng để có tên rõ ràng).
> - Nếu khóa chính gồm **2 cột trở lên** (khóa chính ghép, như `(SOHD, MASP)` của `CTHD`), **bắt buộc** phải viết ở dòng riêng cuối bảng.

#### Ví dụ minh họa (QLBH)
```sql
-- Bảng cha: KHACHHANG (khóa chính 1 cột: MAKH)
CREATE TABLE KHACHHANG
(
    MAKH    char(4),
    HOTEN   varchar(40) NOT NULL,   -- Không cho phép để trống họ tên
    DCHI    varchar(50),
    SODT    varchar(20),
    NGSINH  smalldatetime,
    DOANHSO money,
    NGDK    smalldatetime,
    CONSTRAINT PK_KHACHHANG PRIMARY KEY (MAKH)
);
GO

-- Bảng con: CTHD (khóa chính ghép 2 cột: SOHD và MASP)
CREATE TABLE CTHD
(
    SOHD int,
    MASP char(4),
    SL   int,
    CONSTRAINT PK_CTHD PRIMARY KEY (SOHD, MASP)
);
GO
```

#### Chiến thuật vàng khi tạo nhiều bảng (tránh lỗi thứ tự & tham chiếu vòng)
Nếu bạn khai báo `FOREIGN KEY` ngay bên trong lệnh `CREATE TABLE`, bạn **bắt buộc** phải tạo bảng cha trước, bảng con sau (ví dụ tạo `KHACHHANG`, `NHANVIEN` trước rồi mới được tạo `HOADON`). Nhưng trong CSDL phức tạp như [[QLGV - Quản lý giáo vụ]], `LOP` trỏ sang `HOCVIEN` (`TRGLOP`) mà `HOCVIEN` lại trỏ ngược về `LOP` (`MALOP`) — gọi là **tham chiếu vòng** → không thể tạo bảng nào trước nếu nhét FK vào trong `CREATE TABLE`!

> [!important] Chiến thuật làm Câu 1 đề thi thực hành trong 10 phút
> 1. **Bước 1:** Tạo **tất cả các bảng** trước, bên trong `CREATE TABLE` **chỉ khai báo `PRIMARY KEY`** (chưa khai báo `FOREIGN KEY`). Nhờ đó bạn tạo bảng theo thứ tự nào cũng không bao giờ bị lỗi!
> 2. **Bước 2:** Sau khi tất cả bảng đã tồn tại, dùng `ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY` để nối toàn bộ khóa ngoại một lượt ở bên dưới.

> [!tip] Bài tập áp dụng 2.1 – Tạo bảng với `CREATE TABLE` (trích Lab01 & Đề 101)
> **Bài 1 (Lab01 – Yêu cầu 1):** Hãy viết lệnh tạo CSDL `QLYKHACHHANG` và 2 bảng sau (chỉ cần khai báo khóa chính trong `CREATE TABLE`, khóa ngoại thêm bằng `ALTER TABLE`):
> - `SACH`(**MaSach** `char(5)`, `TenSach` `nvarchar(20)`, `TheLoai` `nvarchar(50)`, `NXB` `nvarchar(20)`)
> - `PHIEUMUA`(**MaPM** `char(5)`, `MaKH` `char(5)`, `NgayMua` `smalldatetime`, `SoSachMua` `int`)
> - `CHITIET_PHIEUMUA`(**MaSach** `char(5)`, **MaPM** `char(5)`) — có khóa ngoại trỏ về `SACH` và `PHIEUMUA`.
>
> **Bài 2 (Đề 101 – Câu 1):** Viết lệnh tạo bảng `CHITIETTTDV` gồm: `MaPTT char(5)`, `MaDV char(5)`, `ChiSoDV float`, `ThanhTien money`, với khóa chính là `(MaPTT, MaDV)`.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- Bài 1 (Lab01 - Yêu cầu 1)
> > CREATE DATABASE QLYKHACHHANG;
> > GO
> > USE QLYKHACHHANG;
> > GO
> >
> > CREATE TABLE SACH
> > (
> >     MaSach  char(5),
> >     TenSach nvarchar(20),
> >     TheLoai nvarchar(50),
> >     NXB     nvarchar(20),
> >     CONSTRAINT PK_SACH PRIMARY KEY (MaSach)
> > );
> >
> > CREATE TABLE PHIEUMUA
> > (
> >     MaPM      char(5),
> >     MaKH      char(5),
> >     NgayMua   smalldatetime,
> >     SoSachMua int,
> >     CONSTRAINT PK_PHIEUMUA PRIMARY KEY (MaPM)
> > );
> >
> > CREATE TABLE CHITIET_PHIEUMUA
> > (
> >     MaSach char(5),
> >     MaPM   char(5),
> >     CONSTRAINT PK_CTPM PRIMARY KEY (MaSach, MaPM)
> > );
> > GO
> >
> > -- Thêm khóa ngoại sau khi các bảng đã tồn tại
> > ALTER TABLE CHITIET_PHIEUMUA
> >     ADD CONSTRAINT FK_CTPM_SACH FOREIGN KEY (MaSach) REFERENCES SACH(MaSach);
> > ALTER TABLE CHITIET_PHIEUMUA
> >     ADD CONSTRAINT FK_CTPM_PM FOREIGN KEY (MaPM) REFERENCES PHIEUMUA(MaPM);
> >
> > -- Bài 2 (Đề 101 - Câu 1)
> > CREATE TABLE CHITIETTTDV
> > (
> >     MaPTT     char(5),
> >     MaDV      char(5),
> >     ChiSoDV   float,
> >     ThanhTien money,
> >     CONSTRAINT PK_CHITIETTTDV PRIMARY KEY (MaPTT, MaDV)
> > );
> > ```
> > *Lưu ý:* `CHITIET_PHIEUMUA` và `CHITIETTTDV` đều có **khóa chính ghép 2 cột**, nên bắt buộc khai báo `PRIMARY KEY (cột1, cột2)` ở cuối bảng, không thể viết `PRIMARY KEY` riêng lẻ ở từng cột.

---

### 2.3. Sửa cấu trúc bảng (`ALTER TABLE`) và Đổi tên
Sau khi bảng đã được tạo, nghiệp vụ có thể thay đổi (cần thêm cột mới, nới rộng độ dài cột, hoặc bỏ cột thừa). Lúc này ta dùng `ALTER TABLE` chứ **không** xóa bảng tạo lại (vì xóa bảng sẽ mất sạch dữ liệu đang có).

| Thao tác | Cú pháp SQL Server | Ghi nhớ dễ sai |
| --- | --- | --- |
| **Thêm cột mới** | `{sql} ALTER TABLE <Bảng> ADD <TênCột> <Kiểu>;` | ❌ **KHÔNG** có chữ `COLUMN` |
| **Đổi kiểu / độ dài cột** | `{sql} ALTER TABLE <Bảng> ALTER COLUMN <TênCột> <KiểuMới>;` | ✅ **BẮT BUỘC** có chữ `COLUMN` |
| **Xóa cột** | `{sql} ALTER TABLE <Bảng> DROP COLUMN <TênCột>;` | ✅ **BẮT BUỘC** có chữ `COLUMN` |
| **Đổi tên bảng** | `{sql} EXEC sp_rename '<TênCũ>', '<TênMới>';` | Dùng stored procedure `sp_rename` |
| **Đổi tên cột** | `{sql} EXEC sp_rename '<Bảng>.<CộtCũ>', '<CộtMới>', 'COLUMN';` | Nhớ tham số thứ 3 là `'COLUMN'` |
| **Xem cấu trúc & ràng buộc** | `{sql} EXEC sp_help '<Bảng>';` · `{sql} EXEC sp_helpconstraint '<Bảng>';` | Rất hữu ích để kiểm tra kết quả |

> [!example] Ví dụ minh họa `ALTER TABLE`
> ```sql
> -- Thêm cột mới có giá trị mặc định
> ALTER TABLE KHACHHANG ADD DIEMTICHLUY int NOT NULL DEFAULT 0;
>
> -- Nới rộng cột địa chỉ từ varchar(50) lên nvarchar(100)
> ALTER TABLE KHACHHANG ALTER COLUMN DCHI nvarchar(100);
>
> -- Xóa cột vừa thêm
> ALTER TABLE KHACHHANG DROP COLUMN DIEMTICHLUY;
> ```
> *Giải thích logic:* Nếu bảng đã có sẵn dữ liệu mà bạn muốn thêm cột `NOT NULL`, bạn **phải kèm `DEFAULT`** (như `DEFAULT 0`) để SQL Server biết điền giá trị gì cho các dòng cũ đang có trong bảng. Còn nếu muốn xóa cột đang dính ràng buộc (`DEFAULT`, `CHECK`, `FK`), bạn phải `DROP CONSTRAINT` đó trước rồi mới `DROP COLUMN` được.

> [!tip] Bài tập áp dụng 2.2 – Sửa cấu trúc bảng với `ALTER TABLE` (trích QLBH Phần I câu 2–6 & QLGV I.1)
> 1. *(QLBH I.2)* Thêm thuộc tính `GHICHU` có kiểu `varchar(20)` cho bảng `SANPHAM`.
> 2. *(QLBH I.3)* Thêm thuộc tính `LOAIKH` có kiểu `tinyint` cho bảng `KHACHHANG`.
> 3. *(QLBH I.4)* Sửa kiểu dữ liệu của `GHICHU` trong `SANPHAM` thành `varchar(100)`.
> 4. *(QLBH I.5)* Xóa thuộc tính `GHICHU` trong bảng `SANPHAM`.
> 5. *(QLBH I.6)* Làm thế nào để thuộc tính `LOAIKH` trong `KHACHHANG` có thể lưu các chuỗi như `'Vang lai'`, `'Thuong xuyen'`, `'Vip'`?
> 6. *(QLGV I.1)* Thêm cùng lúc 3 thuộc tính `GHICHU varchar(50)`, `DIEMTB numeric(4,2)`, `XEPLOAI varchar(10)` vào bảng `HOCVIEN`.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH I.2 (Lưu ý: ADD không có chữ COLUMN)
> > ALTER TABLE SANPHAM ADD GHICHU varchar(20);
> >
> > -- 2. QLBH I.3
> > ALTER TABLE KHACHHANG ADD LOAIKH tinyint;
> >
> > -- 3. QLBH I.4 (ALTER COLUMN bắt buộc có chữ COLUMN)
> > ALTER TABLE SANPHAM ALTER COLUMN GHICHU varchar(100);
> >
> > -- 4. QLBH I.5 (DROP COLUMN bắt buộc có chữ COLUMN)
> > ALTER TABLE SANPHAM DROP COLUMN GHICHU;
> >
> > -- 5. QLBH I.6: hiện LOAIKH đang là tinyint (chỉ lưu số 0..255), cần đổi sang varchar
> > ALTER TABLE KHACHHANG ALTER COLUMN LOAIKH varchar(20);
> >
> > -- 6. QLGV I.1: có thể thêm nhiều cột trong 1 lệnh ADD, cách nhau bởi dấu phẩy
> > ALTER TABLE HOCVIEN ADD
> >     GHICHU  varchar(50),
> >     DIEMTB  numeric(4, 2),
> >     XEPLOAI varchar(10);
> > ```

---

### 2.4. Xóa bảng (`DROP TABLE`)
```sql
DROP TABLE KHACHHANG;   -- Xóa hoàn toàn cả cấu trúc bảng lẫn toàn bộ dữ liệu bên trong
```

> [!warning] Tại sao đôi khi chạy `DROP TABLE` bị báo lỗi?
> Nếu bảng `HOADON` đang có khóa ngoại trỏ về `KHACHHANG`, SQL Server sẽ **không cho phép** bạn xóa `KHACHHANG` (vì nếu xóa đi thì các hóa đơn cũ sẽ bị "mồ côi", trỏ vào mã khách hàng không còn tồn tại).
> → **Cách xử lý:** Xóa **bảng con trước, bảng cha sau** (VD: `CTHD` → `HOADON` → `KHACHHANG`), hoặc xóa khóa ngoại trước (`ALTER TABLE HOADON DROP CONSTRAINT FK_HD_KH;`).

---

## 3. Ràng buộc toàn vẹn bằng DDL (`CONSTRAINT`)

**Ràng buộc (Constraint)** là những "nội quy" bạn đặt ra cho bảng để SQL Server tự động **chặn đứng dữ liệu sai** ngay khi có người nhập hoặc sửa (ví dụ: không cho giá sản phẩm âm, không cho ngày đăng ký nhỏ hơn ngày sinh).

### 3.1. Sáu loại ràng buộc cơ bản

| Ràng buộc | Tác dụng | Ví dụ dễ hiểu |
| --- | --- | --- |
| `{sql} PRIMARY KEY` | Khóa chính: **duy nhất** (không trùng) và **không được `NULL`**. Mỗi bảng chỉ có **1** khóa chính | `CONSTRAINT PK_CTHD PRIMARY KEY (SOHD, MASP)` |
| `{sql} FOREIGN KEY` | Khóa ngoại: giá trị nhập vào **phải tồn tại** bên khóa chính của bảng cha (hoặc `NULL`) | `FOREIGN KEY (MAKH) REFERENCES KHACHHANG(MAKH)` |
| `{sql} NOT NULL` | Bắt buộc phải nhập, không được để trống | `HOTEN varchar(40) NOT NULL` |
| `{sql} UNIQUE` | Không được trùng lặp giữa các dòng (nhưng khác PK: cho phép có nhiều cột `UNIQUE` trên 1 bảng) | `CCCD varchar(12) UNIQUE` |
| `{sql} CHECK` | Giá trị phải thỏa một biểu thức điều kiện đúng/sai | `CHECK (GIA >= 500)` |
| `{sql} DEFAULT` | Tự điền giá trị mặc định nếu người dùng bỏ trống khi `INSERT` | `NGDK smalldatetime DEFAULT GETDATE()` |

### 3.2. Quy ước đặt tên và 3 vị trí khai báo
Luôn đặt tên rõ ràng cho ràng buộc theo chuẩn:
- Khóa chính: `PK_<TênBảng>` (VD: `PK_HOADON`)
- Khóa ngoại: `FK_<BảngCon>_<BảngCha>` (VD: `FK_HOADON_KHACHHANG`)
- Kiểm tra điều kiện: `CK_<TênBảng>_<TênCột>` (VD: `CK_SANPHAM_GIA`)
- Duy nhất / Mặc định: `UQ_<Bảng>_<Cột>`, `DF_<Bảng>_<Cột>`

*Lý do:* Nếu bạn không đặt tên, SQL Server sẽ sinh ra cái tên ngẫu nhiên kiểu `CK__SANPHAM__GIA__3A81B327` — lúc cần xóa hoặc sửa ràng buộc đó bạn sẽ không biết tên gì để gọi `DROP CONSTRAINT`.

**3 cách khai báo ràng buộc:**
1. **Ngay tại cột trong `CREATE TABLE`**: gọn khi ràng buộc chỉ dính 1 cột (`NOT NULL`, `DEFAULT`, `UNIQUE`).
2. **Cuối lệnh `CREATE TABLE`**: bắt buộc khi `PRIMARY KEY` / `UNIQUE` gồm nhiều cột.
3. **Bằng `ALTER TABLE` sau khi đã tạo bảng**: **khuyên dùng nhất** cho `FOREIGN KEY` và `CHECK` (đúng với cấu trúc câu 1 & câu 2 trong đề thi UIT).

```sql
-- Thêm khóa ngoại
ALTER TABLE HOADON
    ADD CONSTRAINT FK_HD_KH FOREIGN KEY (MAKH) REFERENCES KHACHHANG(MAKH);

-- Thêm CHECK kiểm tra miền giá trị
ALTER TABLE SANPHAM
    ADD CONSTRAINT CK_SP_DVT CHECK (DVT IN ('cay', 'hop', 'cai', 'quyen', 'chuc'));

-- Thêm CHECK liên thuộc tính (so sánh 2 cột trên CÙNG một dòng)
ALTER TABLE KHACHHANG
    ADD CONSTRAINT CK_KH_NGDK CHECK (NGDK > NGSINH);

-- Thêm DEFAULT bằng ALTER TABLE (lưu ý có thêm chữ FOR <TênCột>)
ALTER TABLE KHACHHANG
    ADD CONSTRAINT DF_KH_DOANHSO DEFAULT 0 FOR DOANHSO;

-- Xóa ràng buộc khi cần sửa lại
ALTER TABLE SANPHAM DROP CONSTRAINT CK_SP_DVT;
```

### 3.3. Phân tích sâu: `CHECK` làm được gì và KHÔNG làm được gì?

#### 1. `CHECK` kết hợp mẫu chuỗi `LIKE`
Đôi khi đề bài yêu cầu kiểm tra **định dạng mã** (VD: mã học viên dài 5 ký tự, 3 ký tự đầu là mã lớp, 2 ký tự cuối là số). Khi đó ta dùng `LIKE` với các ký tự đại diện:

| Ký tự mẫu | Ý nghĩa | Ví dụ khớp |
| --- | --- | --- |
| `_` (gạch dưới) | Đúng **1 ký tự** bất kỳ | `'A_'` khớp `'A1'`, `'AB'`, không khớp `'A12'` |
| `%` (phần trăm) | **0, 1 hoặc nhiều** ký tự bất kỳ | `'B%01'` khớp `'B01'`, `'BB01'`, `'B12301'` |
| `[0-9]` | Đúng **1 chữ số** từ 0 đến 9 | `'___[0-9][0-9]'` khớp `'K1101'`, không khớp `'K11AB'` |

```sql
-- Ví dụ QLGV I.2: MAHV gồm 5 ký tự, 3 ký tự đầu trùng MALOP, 2 ký tự cuối là số
ALTER TABLE HOCVIEN ADD CONSTRAINT CK_HV_MAHV
    CHECK (MAHV LIKE '___[0-9][0-9]' AND LEFT(MAHV, 3) = MALOP);
```
*Phân tích từng vế:*
- `MAHV LIKE '___[0-9][0-9]'`: 3 dấu gạch dưới `___` ép đúng 3 ký tự bất kỳ ở đầu, theo sau là đúng 2 chữ số `[0-9][0-9]` → vừa đảm bảo đủ 5 ký tự, vừa đảm bảo 2 ký tự cuối là số.
- `LEFT(MAHV, 3) = MALOP`: cắt 3 ký tự đầu của `MAHV` đem so với cột `MALOP` trên **cùng dòng học viên đó**.

#### 2. Ranh giới giữa `CHECK` và `TRIGGER` (cực kỳ quan trọng!)
> [!caution] Nguyên tắc sống còn của `CHECK`
> `CHECK` **chỉ nhìn thấy dữ liệu trên CÙNG MỘT DÒNG của CÙNG MỘT BẢNG**.
> - ✅ `NGDK > NGSINH` (cả hai đều nằm trên 1 dòng của bảng `KHACHHANG`) → **Dùng `CHECK`**.
> - ✅ `(DIEM >= 5 AND KQUA = 'Dat') OR (DIEM < 5 AND KQUA = 'Khong dat')` (cùng 1 dòng của `KETQUATHI`) → **Dùng `CHECK`**.
> - ❌ `NGHD >= NGDK` (`NGHD` ở bảng `HOADON`, còn `NGDK` ở bảng `KHACHHANG` — khác bảng!) → **`CHECK` không làm được**, bắt buộc dùng **TRIGGER** (xem [[C08 - Ràng buộc toàn vẹn]]).
> - ❌ *"Mỗi học kỳ một lớp học tối đa 3 môn"* (phải đếm trên **nhiều dòng** cùng lúc) → **`CHECK` không làm được**, phải dùng **TRIGGER**.

> [!tip] Bài tập áp dụng 3.1 – Viết ràng buộc `CHECK` (trích QLBH, QLGV & Đề 101)
> Viết các lệnh `ALTER TABLE ... ADD CONSTRAINT` cho các yêu cầu sau:
> 1. *(QLBH I.8)* Giá bán của sản phẩm từ 500 đồng trở lên.
> 2. *(QLBH I.9)* Mỗi lần mua hàng, khách hàng phải mua ít nhất 1 sản phẩm (`CTHD.SL`).
> 3. *(QLGV I.5)* Kết quả thi (`KQUA`) là `'Dat'` nếu điểm từ 5 đến 10 và `'Khong dat'` nếu điểm nhỏ hơn 5.
> 4. *(QLGV I.14)* Tất cả các môn học đều có số tín chỉ lý thuyết (`TCLT`) và thực hành (`TCTH`) chênh lệch nhau không quá 3.
> 5. *(Đề 101 – Câu 2.1 & 2.2)* Diện tích phòng trọ (`PHONGTRO.DienTich`) từ 10 đến 50; Tình trạng thanh toán (`PHIEUTINHTIEN.TinhTrangTT`) chỉ nhận `'Chưa thanh toán'` hoặc `'Đã thanh toán'` (có dấu tiếng Việt).
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH I.8
> > ALTER TABLE SANPHAM ADD CONSTRAINT CK_SP_GIA CHECK (GIA >= 500);
> >
> > -- 2. QLBH I.9
> > ALTER TABLE CTHD ADD CONSTRAINT CK_CTHD_SL CHECK (SL >= 1);
> >
> > -- 3. QLGV I.5: dùng tổ hợp AND / OR để kiểm tra đúng cả 2 trường hợp
> > ALTER TABLE KETQUATHI ADD CONSTRAINT CK_KQ_KQUA
> >     CHECK ((DIEM >= 5 AND DIEM <= 10 AND KQUA = 'Dat')
> >         OR (DIEM < 5 AND KQUA = 'Khong dat'));
> >
> > -- 4. QLGV I.14: "chênh lệch không quá 3" phải dùng trị tuyệt đối ABS()
> > -- vì TCLT có thể lớn hơn hoặc nhỏ hơn TCTH
> > ALTER TABLE MONHOC ADD CONSTRAINT CK_MH_TC CHECK (ABS(TCLT - TCTH) <= 3);
> >
> > -- 5. Đề 101 - Câu 2.1 & 2.2 (chú ý tiền tố N'...' cho tiếng Việt có dấu!)
> > ALTER TABLE PHONGTRO ADD CONSTRAINT CK_PT_DT
> >     CHECK (DienTich BETWEEN 10 AND 50);
> >
> > ALTER TABLE PHIEUTINHTIEN ADD CONSTRAINT CK_PTT_TTTT
> >     CHECK (TinhTrangTT IN (N'Chưa thanh toán', N'Đã thanh toán'));
> > ```

> [!todo] ✍️ Học xong §1 – §3 (DDL + ràng buộc) – có thể làm
> - [ ] [[Lab01 - SQL Server, DDL và DML#Yêu cầu 1 – CSDL Quản lý khách hàng (mua sách)|Lab01 – Yêu cầu 1]] – tạo CSDL mua sách
> - [ ] [[Bài tập QLBH]] Phần I câu 1 → 10 – CREATE TABLE, ALTER, CHECK
> - [ ] [[Bài tập QLGV]] Phần I câu 1 → 8, 11 → 14 – PK/FK và các RBTV cài bằng CHECK
> - [ ] [[Đề thực hành - Phân tích dạng câu]] câu 1, 2.1, 2.2 – tạo bảng + CHECK
>
> ⏳ QLBH I.11 → I.15 và QLGV I.9, I.10, I.15 → I.24 cần **trigger** → để sau [[C08 - Ràng buộc toàn vẹn]] + [[Lab - Trigger trong SQL Server]].

---

## 4. DML – Thao tác dữ liệu (`INSERT`, `UPDATE`, `DELETE`)

Sau khi đã xây xong các bảng bằng DDL, ta dùng DML để đưa dữ liệu vào, chỉnh sửa khi có thay đổi, hoặc xóa bớt dữ liệu không còn cần thiết.

### 4.1. Thêm dữ liệu (`INSERT INTO` và `SELECT INTO`)

#### Cách 1: Thêm trực tiếp một hoặc nhiều dòng
```sql
SET DATEFORMAT dmy;  -- Báo SQL Server hiểu ngày theo kiểu ngày/tháng/năm

-- Thêm 1 dòng (nên liệt kê rõ danh sách cột để không bị lệch thứ tự)
INSERT INTO NHANVIEN (MANV, HOTEN, SODT, NGVL)
VALUES ('NV01', 'Nguyen Nhu Nhut', '0927345678', '13/04/2006');

-- Thêm nhiều dòng cùng lúc (mỗi dòng là 1 cặp ngoặc, cách nhau bằng dấu phẩy)
INSERT INTO NHANVIEN (MANV, HOTEN, SODT, NGVL)
VALUES
    ('NV02', 'Le Thi Phi Yen', '0987567390', '21/04/2006'),
    ('NV03', 'Nguyen Van B',   '0997047382', '27/04/2006');

-- Chỉ nhập một vài cột (các cột bỏ qua sẽ nhận giá trị DEFAULT hoặc NULL)
INSERT INTO NHANVIEN (MANV, HOTEN)
VALUES ('NV06', N'Lê Thị An');
```

> [!important] Quy tắc thứ tự khi nhập dữ liệu
> - **Luôn nhập bảng cha trước, bảng con sau.** Ví dụ trong QLBH: phải nhập `KHACHHANG`, `NHANVIEN`, `SANPHAM` xong rồi mới nhập `HOADON`, cuối cùng mới nhập `CTHD`. Nếu nhập `HOADON` với `MAKH = 'KH01'` khi `KHACHHANG` chưa có `'KH01'`, khóa ngoại sẽ báo lỗi ngay!
> - **Với tham chiếu vòng (như `LOP ↔ HOCVIEN` trong QLGV):** Nhập `LOP` trước với `TRGLOP = NULL` → nhập `HOCVIEN` → sau đó dùng `UPDATE LOP SET TRGLOP = ...` để cập nhật lại lớp trưởng.

#### Cách 2: Sao chép dữ liệu từ bảng khác (`INSERT ... SELECT` vs `SELECT ... INTO`)
Hai lệnh này rất dễ bị nhầm cú pháp — hãy phân biệt rõ bảng đích **đã tồn tại chưa**:

```sql
-- Trường hợp A: Bảng SANPHAM_SING ĐÃ TẠO SẴN bằng CREATE TABLE
-- -> Dùng INSERT INTO ... SELECT ...
INSERT INTO SANPHAM_SING (MASP, TENSP, DVT, NUOCSX, GIA)
SELECT MASP, TENSP, DVT, NUOCSX, GIA
FROM SANPHAM
WHERE NUOCSX = 'Singapore';

-- Trường hợp B: Bảng SANPHAM1 CHƯA TỒN TẠI, muốn tự tạo mới và chép dữ liệu sang luôn
-- -> Dùng SELECT * INTO <BảngMới> FROM <BảngCũ>
SELECT * INTO SANPHAM1 FROM SANPHAM;
```

> [!warning] Điểm cần nhớ về `SELECT * INTO`
> `SELECT * INTO SANPHAM1 FROM SANPHAM` chỉ sao chép **tên cột, kiểu dữ liệu và các dòng dữ liệu** — nó **KHÔNG** sao chép khóa chính (`PK`), khóa ngoại (`FK`) hay ràng buộc (`CHECK`). Đây là lý do trong Lab01 thầy cô hay yêu cầu tạo bảng phụ `SANPHAM1`, `KHACHHANG1` để bạn tập `UPDATE` thoải mái mà không làm hỏng dữ liệu gốc ở `SANPHAM`, `KHACHHANG`.

> [!tip] Bài tập áp dụng 4.1 – Thêm & sao chép dữ liệu (trích QLBH Phần II câu 1–2)
> 1. *(QLBH II.1)* Viết lệnh thêm 2 dòng sản phẩm sau vào bảng `SANPHAM`:
>    - `('BC01', 'But chi', 'cay', 'Singapore', 3000)`
>    - `('BB01', 'But bi', 'cay', 'Viet Nam', 5000)`
>    Và thêm 1 hóa đơn khách vãng lai (`MAKH` để trống): `(1022, '16/01/2007', NULL, 'NV03', 7000)`.
> 2. *(QLBH II.2)* Tạo bảng `SANPHAM1` chứa toàn bộ dữ liệu của `SANPHAM`, và `KHACHHANG1` chứa toàn bộ dữ liệu của `KHACHHANG`.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH II.1
> > SET DATEFORMAT dmy;
> >
> > INSERT INTO SANPHAM (MASP, TENSP, DVT, NUOCSX, GIA)
> > VALUES
> >     ('BC01', 'But chi', 'cay', 'Singapore', 3000),
> >     ('BB01', 'But bi',  'cay', 'Viet Nam',  5000);
> >
> > INSERT INTO HOADON (SOHD, NGHD, MAKH, MANV, TRIGIA)
> > VALUES (1022, '16/01/2007', NULL, 'NV03', 7000);
> >
> > -- 2. QLBH II.2
> > SELECT * INTO SANPHAM1   FROM SANPHAM;
> > SELECT * INTO KHACHHANG1 FROM KHACHHANG;
> > ```
> > *Lưu ý:* Giá trị `NULL` viết trực tiếp không có dấu nháy đơn (`NULL`, **không** viết `'NULL'` vì `'NULL'` là chuỗi 4 ký tự).

---

### 4.2. Cập nhật dữ liệu (`UPDATE`)

#### Cú pháp
```sql
UPDATE <TênBảng>
SET    <Cột1> = <GiáTrịMới1>,
       <Cột2> = <GiáTrịMới2>
WHERE  <ĐiềuKiệnLọcCácDòngCầnSửa>;
```

#### Cơ chế hoạt động và 2 bẫy cần tránh
1. **Bẫy quên `WHERE` (nguy hiểm nhất):**
   SQL Server sẽ duyệt từng dòng trong bảng; dòng nào thỏa `WHERE` mới bị sửa. Nếu bạn **bỏ quên mệnh đề `WHERE`**, câu lệnh vẫn chạy thành công và sửa **toàn bộ mọi dòng trong bảng**!
   > [!danger] Thói quen an toàn trước khi chạy `UPDATE` (và `DELETE`)
   > Luôn chạy thử `SELECT * FROM <Bảng> WHERE <ĐiềuKiện>;` trước để nhìn tận mắt xem đúng những dòng mình muốn sửa chưa. Kiểm tra xong xuôi rồi mới thay dòng đầu thành `UPDATE ... SET ...`.

2. **Bẫy thứ tự ưu tiên `AND` mạnh hơn `OR`:**
   Giả sử đề yêu cầu sửa các dòng thỏa: *(Điều kiện A VÀ B) HOẶC (Điều kiện C VÀ D)*. Dù `AND` có độ ưu tiên cao hơn `OR`, bạn **luôn nên đóng ngoặc tròn** `(...) OR (...)` để tránh sai logic và dễ đọc lại khi kiểm tra bài.

> [!example] Ví dụ phân tích – QLBH II.3 & II.5
> ```sql
> -- Ví dụ 1 (QLBH II.3): Tăng giá 5% cho sản phẩm của Thái Lan trên bảng SANPHAM1
> -- Tăng 5% nghĩa là Giá mới = Giá cũ + 5% * Giá cũ = Giá cũ * 1.05
> UPDATE SANPHAM1
> SET GIA = GIA * 1.05
> WHERE NUOCSX = 'Thai Lan';
>
> -- Ví dụ 2 (QLBH II.5): Cập nhật LOAIKH = 'Vip' nếu:
> --   (đăng ký trước 1/1/2007 VÀ doanh số >= 10 triệu)
> --   HOẶC (đăng ký từ 1/1/2007 trở về sau VÀ doanh số >= 2 triệu)
> UPDATE KHACHHANG1
> SET LOAIKH = 'Vip'
> WHERE (NGDK <  '20070101' AND DOANHSO >= 10000000)
>    OR (NGDK >= '20070101' AND DOANHSO >= 2000000);
> ```
> *Giải thích thêm:* Khi viết `'20070101'` (định dạng `yyyymmdd`), bạn không cần lo máy đang bật `dmy` hay `mdy`. Ngoài ra, lưu ý bảng `KHACHHANG1` phải có cột `LOAIKH` đã đổi sang `varchar` từ Câu I.6 trước khi `SELECT INTO` thì mới lưu được chữ `'Vip'`.

> [!tip] Bài tập áp dụng 4.2 – Cập nhật dữ liệu với `UPDATE` (trích QLBH II.4 & QLGV II.1, II.3)
> 1. *(QLBH II.4)* Trên bảng `SANPHAM1`, cập nhật **giảm giá 5%** đối với những sản phẩm do `'Trung Quoc'` sản xuất có giá từ `10.000` trở xuống.
> 2. *(QLGV II.1 – nâng cao dùng truy vấn con)* Tăng hệ số lương (`HESO`) thêm `0.2` cho những giáo viên là trưởng khoa (mã giáo viên nằm trong cột `TRGKHOA` của bảng `KHOA`).
> 3. *(QLGV II.3)* Cập nhật cột `GHICHU` của bảng `HOCVIEN` thành `'Cam thi'` đối với những học viên có một môn bất kỳ thi lần thứ 3 mà điểm dưới 5.
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. QLBH II.4: giảm 5% nghĩa là còn 95% (GIA * 0.95)
> > UPDATE SANPHAM1
> > SET GIA = GIA * 0.95
> > WHERE NUOCSX = 'Trung Quoc' AND GIA <= 10000;
> >
> > -- 2. QLGV II.1: dùng IN (...) để lấy danh sách mã trưởng khoa
> > UPDATE GIAOVIEN
> > SET HESO = HESO + 0.2
> > WHERE MAGV IN (SELECT TRGKHOA FROM KHOA);
> >
> > -- 3. QLGV II.3
> > UPDATE HOCVIEN
> > SET GHICHU = 'Cam thi'
> > WHERE MAHV IN (
> >     SELECT MAHV FROM KETQUATHI
> >     WHERE LANTHI = 3 AND DIEM < 5
> > );
> > ```
> > *(Ghi chú: Câu 2 và Câu 3 có kết hợp truy vấn con `IN (SELECT ...)` — bạn sẽ học kỹ hơn về truy vấn con ở [[C06 - SQL - Truy vấn dữ liệu]].)*

---

### 4.3. Xóa dữ liệu (`DELETE`)

#### Cú pháp
```sql
DELETE FROM <TênBảng>
WHERE <ĐiềuKiện>;
```

#### Phân biệt `DELETE`, `TRUNCATE` và `DROP` (cực hay bị hỏi lý thuyết)

| Lệnh | Xóa gì? | Có dùng `WHERE` không? | Bảng còn tồn tại không? |
| --- | --- | --- | --- |
| `{sql} DELETE FROM T WHERE ...` | Xóa **các dòng** thỏa điều kiện | ✅ Có (thiếu `WHERE` sẽ xóa hết dòng) | ✅ Còn bảng |
| `{sql} TRUNCATE TABLE T` | Xóa **sạch mọi dòng** rất nhanh | ❌ Không | ✅ Còn bảng (trống rỗng) |
| `{sql} DROP TABLE T` | Xóa **cả bảng lẫn dữ liệu** | ❌ Không | ❌ Mất luôn bảng |

> [!warning] Lỗi khóa ngoại khi chạy `DELETE`
> Giống như `DROP TABLE`, nếu bạn chạy `DELETE FROM SANPHAM WHERE MASP = 'BC01'` mà sản phẩm `'BC01'` đã từng xuất hiện trong bảng `CTHD`, SQL Server sẽ **chặn không cho xóa** để bảo vệ toàn vẹn tham chiếu.
> → Muốn xóa dữ liệu bảng cha đang được tham chiếu, phải xóa các dòng liên quan ở **bảng con (`CTHD`) trước**, rồi mới xóa ở bảng cha (`SANPHAM`).

> [!tip] Bài tập áp dụng 4.3 – Xóa dữ liệu với `DELETE`
> Thực hiện trên bảng bản sao `SANPHAM1` và `KHACHHANG1` (không ảnh hưởng dữ liệu gốc):
> 1. Xóa khỏi `SANPHAM1` tất cả các sản phẩm của `'Trung Quoc'` có giá dưới `5.000`.
> 2. Xóa khỏi `KHACHHANG1` những khách hàng chưa có doanh số (`DOANHSO = 0` hoặc `DOANHSO IS NULL`).
>
> > [!question]- Xem đáp án & giải thích
> > ```sql
> > -- 1. Kiểm tra trước bằng SELECT * FROM SANPHAM1 WHERE NUOCSX = 'Trung Quoc' AND GIA < 5000;
> > DELETE FROM SANPHAM1
> > WHERE NUOCSX = 'Trung Quoc' AND GIA < 5000;
> >
> > -- 2. Lưu ý kiểm tra NULL phải dùng IS NULL, KHÔNG dùng = NULL
> > DELETE FROM KHACHHANG1
> > WHERE DOANHSO = 0 OR DOANHSO IS NULL;
> > ```

> [!todo] ✍️ Học xong §4 (DML) – có thể làm
> - [ ] [[Bài tập QLBH]] Phần II câu 1 → 5 – nhập liệu, `SELECT INTO`, `UPDATE` · lời giải: [[Lab01 - SQL Server, DDL và DML#Lời giải Phần II (câu 2 → 5)|Lab01 Phần II]]
> - [ ] Nhập đủ dữ liệu mẫu [[QLBH - Quản lý bán hàng]] (`99 Tài liệu gốc/Du lieuQLBH.xlsx`) để chạy truy vấn ở C06
>
> ⏳ [[Bài tập QLGV#Phần II – DML|QLGV Phần II]] dùng truy vấn con và `CASE` → làm sau [[C06 - SQL - Truy vấn dữ liệu]].

---

## 5. Tổng hợp lỗi hay gặp & Tự kiểm tra

> [!question]- Câu 1: Hai lệnh sau lệnh nào sai cú pháp, vì sao?
> ```sql
> ALTER TABLE SANPHAM ADD COLUMN GHICHU varchar(20);
> ALTER TABLE SANPHAM DROP COLUMN GHICHU;
> ```
> Lệnh 1 **sai** — trong SQL Server, thêm cột chỉ viết `ADD GHICHU varchar(20)` (không có chữ `COLUMN`). Lệnh 2 **đúng** — xóa cột và sửa cột bắt buộc có chữ `COLUMN`.

> [!question]- Câu 2: Tại sao câu lệnh sau khi chạy ở SQL Server không thêm được tiếng Việt đúng dấu?
> `INSERT INTO PHONGTRO(MaPT, TenPT) VALUES ('PT001', 'Phòng số 1');`
> Thiếu tiền tố **`N`** trước chuỗi Unicode → phải sửa thành `N'Phòng số 1'` (và cột `TenPT` phải có kiểu `nvarchar`).

> [!question]- Câu 3: Có nên dùng `CHECK` để cài ràng buộc *"Ngày lập hóa đơn (NGHD) phải lớn hơn hoặc bằng ngày vào làm (NGVL) của nhân viên lập hóa đơn"* không?
> **Không.** `NGHD` nằm ở bảng `HOADON`, còn `NGVL` nằm ở bảng `NHANVIEN`. `CHECK` chỉ kiểm tra được các cột nằm trên cùng 1 dòng của cùng 1 bảng → ràng buộc này phải cài bằng **TRIGGER** ([[C08 - Ràng buộc toàn vẹn]]).

> [!question]- Câu 4: Sau khi chạy `SELECT * INTO SANPHAM1 FROM SANPHAM`, bảng `SANPHAM1` có giữ nguyên khóa chính `MASP` không?
> **Không.** `SELECT * INTO` chỉ chép cấu trúc cột và dữ liệu, không chép `PRIMARY KEY`, `FOREIGN KEY`, `CHECK` hay `DEFAULT`.

---
⬅️ [[C04 - Đại số quan hệ]] · ➡️ [[C06 - SQL - Truy vấn dữ liệu]] · 🏠 [[Trang chủ]]
