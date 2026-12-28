---
tags: [csdl, bai-giang, chuong-1]
chuong: 1
trang-thai: chua-hoc
---

# Chương 1 – Tổng quan về Cơ sở dữ liệu

> [!abstract] Mục tiêu chương học
> - Phân biệt rõ ràng 6 khái niệm nền tảng: **Dữ liệu, CSDL, DBMS, Hệ CSDL, Lược đồ, Thể hiện**.
> - Hiểu vì sao phải dùng CSDL thay vì lưu rời rạc bằng các file Excel/Text (hệ thống tập tin).
> - Hiểu chắc **kiến trúc 3 mức ANSI/SPARC** và phân biệt không bị nhầm giữa **độc lập logic** với **độc lập vật lý**.

---

## 1. Các khái niệm cơ bản

Để dễ nhớ, hãy liên hệ ngay với phần mềm quản lý đào tạo của trường đại học:

| Khái niệm | Cách hiểu đơn giản | Ví dụ thực tế |
| --- | --- | --- |
| **Dữ liệu (Data)** | Các sự kiện, con số, chữ viết ghi nhận được và có ý nghĩa | `'KH01'`, `'Nguyen Van A'`, `3000`, `'23/07/2006'` |
| **Cơ sở dữ liệu (Database – CSDL)** | Tập hợp dữ liệu **có cấu trúc, liên kết chặt chẽ với nhau**, phản ánh một lĩnh vực thực tế và cho phép nhiều người dùng chung | Toàn bộ dữ liệu khách hàng, sản phẩm, hóa đơn của [[QLBH - Quản lý bán hàng]] |
| **Hệ quản trị CSDL (DBMS)** | **Phần mềm** đứng ra giúp ta tạo bảng, nhập/sửa/xóa, tìm kiếm và bảo vệ CSDL | **MS SQL Server** (môn này dùng), MySQL, PostgreSQL, Oracle |
| **Hệ CSDL (Database System)** | Bức tranh trọn gói: `CSDL + DBMS + Ứng dụng + Người dùng` | Hệ thống đăng ký học phần UIT (gồm DB + DBMS + Web ĐKHP + sinh viên/giảng viên) |

### Phân biệt **Lược đồ (Schema)** và **Thể hiện (Instance)**
Đây là cặp khái niệm rất hay gặp trong câu hỏi lý thuyết:
- **Lược đồ (Schema):** Là **bộ khung / cấu trúc** của CSDL (tên bảng, tên các cột, kiểu dữ liệu, ràng buộc). Bộ khung này được thiết kế từ đầu và **rất ít thay đổi**.
- **Thể hiện (Instance):** Là **toàn bộ dữ liệu thực tế** đang nằm trong các bảng tại một thời điểm cụ thể. Dữ liệu này **thay đổi liên tục** mỗi khi có người mua hàng, thêm sinh viên hay cập nhật điểm.

> [!example] Ví dụ trên [[QLBH - Quản lý bán hàng]]
> - **Lược đồ:** `SANPHAM(MASP, TENSP, DVT, NUOCSX, GIA)` — giống như một bảng Excel trống mới có dòng tiêu đề cột.
> - **Thể hiện lúc 8h sáng:** có 24 dòng sản phẩm (`BC01`, `BC02`, ...). Đến 9h sáng cửa hàng nhập thêm sản phẩm `BC05` → **thể hiện đã thay đổi**, nhưng **lược đồ vẫn y nguyên**.

> [!tip] Bài tập áp dụng 1.1
> Xác định từng tình huống sau thuộc về **Lược đồ (Schema)** hay **Thể hiện (Instance)**:
> 1. Bảng `HOCVIEN` gồm 7 cột: `MAHV, HO, TEN, NGSINH, GIOITINH, NOISINH, MALOP`.
> 2. Phòng đào tạo cập nhật điểm thi môn CSDL của học viên `K1101` thành `10.00`.
> 3. Quản trị viên dùng lệnh `ALTER TABLE SANPHAM ADD GHICHU varchar(20);` (QLBH I.2).
>
> > [!question]- Xem đáp án & giải thích
> > 1. **Lược đồ** — mô tả cấu trúc của bảng.
> > 2. **Thể hiện** — chỉ thay đổi giá trị dữ liệu bên trong bảng (cấu trúc cột không đổi).
> > 3. Thay đổi **Lược đồ** — vì lệnh DDL `ALTER TABLE` làm thay đổi cấu trúc cột của bảng.

---

## 2. Tại sao cần CSDL thay cho Hệ thống tập tin?

Trước khi có DBMS, mỗi phòng ban tự lưu dữ liệu vào file riêng (VD: phòng Đào tạo có 1 file danh sách sinh viên, phòng Công tác SV có 1 file khác, phòng Kế toán lại có 1 file nữa). Cách làm này kéo theo **5 nhược điểm lớn**:

| Vấn đề của hệ thống tập tin | Ví dụ dễ hiểu | Hệ CSDL giải quyết bằng cách nào? |
| --- | --- | --- |
| **1. Dư thừa dữ liệu** | Thông tin 1 sinh viên bị chép lặp ở 3 file của 3 phòng khác nhau → tốn dung lượng | Lưu tập trung tại một chỗ, các phòng ban dùng chung |
| **2. Không nhất quán** | Sinh viên đổi SĐT ở phòng Đào tạo, nhưng phòng Kế toán chưa sửa → 1 người có 2 SĐT khác nhau | Ràng buộc toàn vẹn + lưu 1 nguồn duy nhất ([[C08 - Ràng buộc toàn vẹn]]) |
| **3. Khó truy xuất dữ liệu mới** | Sếp hỏi đột xuất *"Tháng nào doanh thu cao nhất?"* → lập trình viên phải viết lại code đọc file từ đầu | Dùng ngôn ngữ truy vấn khai báo **SQL** (`SELECT`) chỉ vài dòng |
| **4. Khó chia sẻ đồng thời** | 2 nhân viên cùng bán 1 món hàng cuối cùng trong kho cùng lúc → dễ ghi đè sai số lượng | Cơ chế **giao tác (Transaction)** kiểm soát truy xuất đồng thời |
| **5. Kém bảo mật & khó phục hồi** | Mất điện giữa chừng khi đang ghi file dễ hỏng dữ liệu; khó chỉ cho xem 1 vài cột | Phân quyền (`GRANT/REVOKE`), cơ chế sao lưu & phục hồi (Backup/Recovery) |

---

## 3. Đặc điểm nổi bật của phương pháp CSDL
1. **Tính tự mô tả:** DBMS không chỉ lưu dữ liệu mà còn lưu cả **siêu dữ liệu (Metadata / Từ điển dữ liệu)** mô tả cấu trúc các bảng, kiểu dữ liệu, ràng buộc (nhờ đó ta chạy được `EXEC sp_help 'SANPHAM'`).
2. **Độc lập chương trình – dữ liệu:** Cấu trúc lưu trữ nằm trong DBMS chứ không "cứng" trong code ứng dụng → đổi cách lưu dưới đĩa không cần sửa lại code ứng dụng.
3. **Trừu tượng hóa dữ liệu:** Ẩn đi các chi tiết lưu trữ phức tạp trên ổ cứng, chỉ cho người dùng thấy các bảng logic gọn gàng.
4. **Hỗ trợ nhiều khung nhìn (View):** Cùng một CSDL nhưng kế toán chỉ nhìn thấy bảng lương/hóa đơn, còn giảng viên chỉ thấy bảng điểm lớp mình dạy.
5. **Chia sẻ dữ liệu & xử lý giao tác đa người dùng:** Nhiều người truy cập cùng lúc mà dữ liệu vẫn toàn vẹn.

---

## 4. Kiến trúc 3 mức (ANSI/SPARC) và Độc lập dữ liệu ⭐

Để tách biệt hoàn toàn giữa *cách người dùng nhìn thấy dữ liệu* và *cách máy tính lưu dữ liệu trên ổ cứng*, CSDL được chia thành **3 tầng (mức)**:

```mermaid
flowchart TB
    U1[Kế toán] --> V1[Mức ngoài / View 1<br/>Chỉ thấy Hóa đơn & Doanh thu]
    U2[Nhân viên kho] --> V2[Mức ngoài / View 2<br/>Chỉ thấy Sản phẩm & Số lượng]
    V1 --> C[Mức quan niệm / Conceptual Schema<br/>Toàn bộ bảng, cột, mối quan hệ, ràng buộc]
    V2 --> C
    C --> I[Mức trong / Internal Schema<br/>Cách lưu file vật lý, Index, nén dữ liệu trên đĩa]
```

| Mức | Nằm ở đâu & Mô tả cái gì? | Ai làm việc chính ở mức này? |
| --- | --- | --- |
| **Mức ngoài (External / View)** | Phần dữ liệu được cắt lọc riêng cho từng nhóm người dùng; che giấu những gì họ không được phép thấy | Người dùng cuối, lập trình viên ứng dụng |
| **Mức quan niệm (Conceptual)** | Toàn bộ bức tranh logic của CSDL: có bao nhiêu bảng, mỗi bảng có cột nào, khóa gì, ràng buộc gì | Người thiết kế CSDL, quản trị CSDL (DBA) |
| **Mức trong (Internal)** | Chi tiết lưu trữ vật lý trên đĩa cứng: tổ chức tệp tin, chỉ mục (Index), băm (Hashing), mã hóa/nén | Hệ quản trị CSDL (DBMS), DBA tối ưu hiệu năng |

### Phân tích sâu: Độc lập Logic vs. Độc lập Vật lý (cực hay hỏi thi!)
Hãy nhớ quy tắc **"Sửa tầng dưới → Không làm hỏng tầng ngay trên nó"**:

- **Độc lập vật lý (giữa Mức trong và Mức quan niệm):**
  - *Định nghĩa:* Khi ta thay đổi cách lưu trữ vật lý ở **mức trong** (ví dụ: tạo thêm chỉ mục Index để tìm nhanh hơn, chuyển file dữ liệu sang ổ SSD khác, đổi cách nén dữ liệu) thì **mức quan niệm** (tên bảng, tên cột, câu SQL của bạn) **KHÔNG hề phải sửa**.
  - *Mức độ:* Dễ đạt được và hầu hết DBMS hiện đại hỗ trợ rất tốt.
- **Độc lập logic (giữa Mức quan niệm và Mức ngoài):**
  - *Định nghĩa:* Khi ta thay đổi cấu trúc logic ở **mức quan niệm** (ví dụ: thêm một bảng mới, thêm một cột `GHICHU` vào bảng `SANPHAM`, tách bảng) thì các **mức ngoài (View)** và ứng dụng cũ không dùng tới phần mới đó **KHÔNG bị ảnh hưởng**.
  - *Mức độ:* Khó đạt được hơn độc lập vật lý (vì nếu xóa cột mà ứng dụng cũ đang gọi thì chắc chắn lỗi).

> [!tip] Bài tập áp dụng 4.1 – Nhận diện Mức kiến trúc & Độc lập dữ liệu
> Xác định mỗi tình huống sau liên quan tới **Độc lập vật lý** hay **Độc lập logic**:
> 1. DBA tạo thêm một chỉ mục (Index) trên cột `NGHD` của bảng `HOADON` để truy vấn theo ngày chạy nhanh gấp 10 lần; các câu lệnh SQL trong phần mềm bán hàng vẫn chạy bình thường.
> 2. Bộ phận phát triển thêm cột `EMAIL` vào bảng `KHACHHANG`, nhưng màn hình in hóa đơn cũ (chỉ đọc `MAKH, HOTEN, SODT`) không cần viết lại code.
> 3. Quản trị viên phân vùng lại file lưu trữ `.mdf` của SQL Server sang ổ đĩa D.
>
> > [!question]- Xem đáp án & giải thích
> > 1. **Độc lập vật lý** — Index là thay đổi cách tổ chức lưu trữ ở *mức trong*, không ảnh hưởng đến *mức quan niệm*.
> > 2. **Độc lập logic** — Thêm cột là thay đổi cấu trúc ở *mức quan niệm*, không ảnh hưởng đến *mức ngoài (ứng dụng cũ)*.
> > 3. **Độc lập vật lý** — Chuyển vị trí file vật lý trên ổ cứng thuộc *mức trong*.

---

## 5. Mô hình dữ liệu, Ngôn ngữ CSDL và Người dùng

### 5.1. Ba nhóm mô hình dữ liệu
- **Mức quan niệm (mức cao):** Gần với cách con người tư duy, dùng hình vẽ để trao đổi với khách hàng → **Mô hình Thực thể – Kết hợp (ER)** ([[C02 - Mô hình thực thể kết hợp]]).
- **Mức cài đặt (logic):** DBMS hiểu và cài đặt được → phổ biến nhất là **Mô hình Quan hệ** (dạng bảng) ([[C03 - Mô hình dữ liệu quan hệ]]).
- **Mức vật lý:** Mô tả chi tiết cách lưu bản ghi, con trỏ, chỉ mục trên bộ nhớ ngoài.

### 5.2. Các nhóm ngôn ngữ CSDL và Vai trò người dùng
- **Ngôn ngữ CSDL:** Gồm **DDL** (`CREATE/ALTER/DROP`), **DML** (`INSERT/UPDATE/DELETE`), **DQL** (`SELECT`), **DCL** (`GRANT/REVOKE`) → học chi tiết ở [[C05 - SQL - DDL và DML]] và [[C06 - SQL - Truy vấn dữ liệu]].
- **Các nhóm người dùng:**
  - **Quản trị CSDL (DBA):** Cài đặt DBMS, phân quyền bảo mật, sao lưu phục hồi, tối ưu tốc độ.
  - **Người thiết kế CSDL:** Phân tích nghiệp vụ, thiết kế sơ đồ ER, chuẩn hóa bảng và đặt ràng buộc.
  - **Lập trình viên ứng dụng:** Viết phần mềm (web/app) gửi câu lệnh SQL tới CSDL.
  - **Người dùng cuối:** Thu ngân, sinh viên, bác sĩ… thao tác trực tiếp qua giao diện phần mềm.

---

## 6. Tự kiểm tra nhanh

> [!question]- Câu 1: Vì sao nói hệ thống tập tin dễ dẫn tới "dữ liệu không nhất quán"?
> Vì dữ liệu bị lưu trùng lặp ở nhiều file khác nhau; khi cập nhật ở một file mà quên cập nhật ở các file còn lại thì cùng một đối tượng sẽ có hai thông tin mâu thuẫn nhau.

> [!question]- Câu 2: Trong hệ CSDL, `SQL Server` là CSDL hay DBMS?
> `SQL Server` là **DBMS** (phần mềm quản trị CSDL). Còn `QLBH` hay `QLGIAOVU` mà bạn tạo ra bên trong nó mới là **CSDL (Database)**.

> [!question]- Câu 3: Tạo một `VIEW` chỉ hiển thị `MAHV, HO, TEN, MALOP` cho giáo vụ (ẩn thông tin nhạy cảm) là hoạt động ở mức nào của kiến trúc 3 mức?
> **Mức ngoài (External level)**.

---
⬅️ [[Trang chủ]] · ➡️ [[C02 - Mô hình thực thể kết hợp]]
