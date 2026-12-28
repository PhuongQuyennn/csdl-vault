---
tags: [csdl, cheatsheet, dai-so-quan-he, sql]
---

# Đại số quan hệ ↔ SQL

| Phép toán              | Đại số (chuẩn)              | UIT                    | SQL                                                    |
| ---------------------- | --------------------------- | ---------------------- | ------------------------------------------------------ |
| Chọn                   | σ<sub>P</sub>(R)            | (R : P)                | `{sql} SELECT * FROM R WHERE P`                              |
| Chiếu                  | π<sub>A,B</sub>(R)          | R[A, B]                | `{sql} SELECT DISTINCT A, B FROM R`                          |
| Tích                   | R × S                       | R × S                  | `{sql} FROM R CROSS JOIN S`                                  |
| Kết theta              | R ⋈<sub>θ</sub> S           | R ⋈<sub>θ</sub> S      | `{sql} FROM R JOIN S ON θ`                                   |
| Kết tự nhiên           | R * S                       | R * S                  | `{sql} FROM R JOIN S ON R.k = S.k` (liệt kê cột, bỏ trùng)    |
| Kết ngoài trái         | R ⟕ S                       |                        | `{sql} FROM R LEFT JOIN S ON …`                              |
| Hợp                    | R ∪ S                       | R ∪ S                  | `{sql} … UNION …`                                            |
| Giao                   | R ∩ S                       | R ∩ S                  | `{sql} … INTERSECT …`                                        |
| Trừ                    | R − S                       | R − S                  | `{sql} … EXCEPT …` / `{sql} NOT EXISTS` / `{sql} NOT IN`                 |
| Chia                   | R ÷ S                       | R ÷ S                  | `{sql} GROUP BY … HAVING COUNT(DISTINCT) = (SELECT COUNT…)` hoặc `{sql} NOT EXISTS` lồng |
| Gom nhóm + hàm         | <sub>G</sub>ℑ<sub>F(A)</sub>(R) | <sub>G</sub>ℑ<sub>F(A)</sub>(R) | `{sql} SELECT G, F(A) FROM R GROUP BY G`             |
| Gán                    | T ← biểu thức               | T ← …                  | `{sql} WITH T AS (…)` / bảng dẫn xuất / `{sql} SELECT INTO`        |
| Đổi tên                | ρ<sub>S</sub>(R)            |                        | `{sql} FROM R AS S`                                          |

## Phép tính quan hệ ↔ SQL
| Phép tính quan hệ ([[C07 - Phép tính quan hệ]]) | SQL                          |
| ----------------------------------------------- | ---------------------------- |
| ∃t ∈ R (P)                                      | `{sql} EXISTS (SELECT * FROM R WHERE P)` |
| ¬∃t ∈ R (P)                                     | `{sql} NOT EXISTS (…)`             |
| ∀t ∈ R (P)  ≡  ¬∃t ∈ R (¬P)                     | `{sql} NOT EXISTS (… WHERE NOT P)` |

## Khác biệt cần nhớ
- Đại số quan hệ làm việc trên **tập hợp** (tự loại trùng); SQL làm việc trên **đa tập** → thêm `DISTINCT` khi cần.
- `UNION / INTERSECT / EXCEPT` của SQL **tự loại trùng**; `UNION ALL` thì không.

Lý thuyết: [[C04 - Đại số quan hệ]] · [[C06 - SQL - Truy vấn dữ liệu]] · 🏠 [[Trang chủ]]
