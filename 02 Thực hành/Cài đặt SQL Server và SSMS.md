---
tags: [csdl, thuc-hanh, cai-dat]
nguon: Lab01-CSDL.pptx, slide 3–11
---

# Cài đặt MS SQL Server và SSMS

## Các bước
1. **Tải Microsoft SQL Server** (bản *Developer* hoặc *Express* – miễn phí) từ trang Microsoft, chọn cài đặt *Basic*.
2. **Tải SQL Server Management Studio (SSMS)** – công cụ giao diện để viết và chạy lệnh SQL.
3. Mở SSMS → **Connect to Server**:
   - Server type: *Database Engine*
   - Server name: tên máy (hoặc `localhost`, `.\SQLEXPRESS` nếu cài Express)
   - Authentication: *Windows Authentication*
4. ⚠️ Tick **Trust Server Certificate** rồi mới bấm **Connect**.

## Thao tác cơ bản trong SSMS
| Việc                       | Cách làm                                                    |
| -------------------------- | ----------------------------------------------------------- |
| Mở cửa sổ viết lệnh         | **New Query** (Ctrl + N)                                    |
| Chạy lệnh                  | **Execute** (F5) – bôi đen để chỉ chạy phần được chọn        |
| Chọn CSDL đang dùng         | Ô *Available Databases* trên thanh công cụ, hoặc `{sql} USE <tên>` |
| Xem bảng, ràng buộc         | Object Explorer → Databases → <CSDL> → Tables → Keys / Constraints |
| Làm mới Object Explorer     | Chuột phải → **Refresh** (F5)                               |
| Xuất script CSDL            | Chuột phải CSDL → Tasks → **Generate Scripts…**             |

> [!tip] `GO` là dấu phân lô (batch separator) của SSMS, không phải lệnh SQL. Lệnh `CREATE TRIGGER`, `CREATE VIEW`… phải là lệnh **đầu tiên** của một lô → đặt `GO` trước chúng.

> [!tip] Nhập ngày dạng `dd/mm/yyyy` như trong đề → chạy `SET DATEFORMAT dmy;` trước các lệnh INSERT.

---
➡️ [[Lab01 - SQL Server, DDL và DML]] · 🏠 [[Trang chủ]]
