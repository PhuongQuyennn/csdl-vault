---
tags: [csdl, cheatsheet, phu-thuoc-ham, dang-chuan]
---

# Phụ thuộc hàm & Dạng chuẩn – Công thức nhanh

## Armstrong
| Phản xạ | Tăng trưởng | Bắc cầu | Hợp | Tách | Bắc cầu giả |
| --- | --- | --- | --- | --- | --- |
| Y ⊆ X ⇒ X→Y | X→Y ⇒ XZ→YZ | X→Y, Y→Z ⇒ X→Z | X→Y, X→Z ⇒ X→YZ | X→YZ ⇒ X→Y | X→Y, WY→Z ⇒ WX→Z |

## Bao đóng X⁺
```
X⁺ = X; lặp: với L→R ∈ F, nếu L ⊆ X⁺ thì X⁺ ∪= R; đến khi không đổi
```
- X → Y ∈ F⁺ ⇔ Y ⊆ X⁺
- X là siêu khóa ⇔ X⁺ = Q⁺

## Tìm khóa
1. **TN** = thuộc tính không xuất hiện ở vế phải nào · **TG** = xuất hiện ở cả 2 vế.
2. TN⁺ = Q⁺ → khóa duy nhất là TN.
3. Ngược lại thử TN ∪ Xᵢ (Xᵢ ⊆ TG, từ nhỏ đến lớn) → giữ các siêu khóa **tối tiểu**.

## Phủ tối thiểu
1. Tách vế phải còn 1 thuộc tính.
2. Bỏ thuộc tính dư ở vế trái: B dư trong X→A nếu A ∈ (X−B)⁺.
3. Bỏ PTH dư: X→A dư nếu A ∈ X⁺ tính theo F − {X→A}.

## Dạng chuẩn
| Dạng | Không được có                                                 |
| ---- | ------------------------------------------------------------- |
| 1NF  | Thuộc tính đa trị / phức hợp                                  |
| 2NF  | Thuộc tính **không khóa** phụ thuộc vào **một phần** của khóa |
| 3NF  | X → A với X không siêu khóa **và** A không khóa                |
| BCNF | X → A với X không siêu khóa                                   |

Mẹo: khóa 1 thuộc tính ⇒ ≥ 2NF · mọi thuộc tính đều là thuộc tính khóa ⇒ ≥ 3NF.

## Phân rã
- **Bảo toàn thông tin** (2 phần): Q₁ ∩ Q₂ → Q₁ hoặc Q₁ ∩ Q₂ → Q₂.
- **3NF (tổng hợp)**: phủ tối thiểu → mỗi nhóm vế trái thành một lược đồ → thêm lược đồ chứa khóa nếu thiếu. Bảo toàn **cả** thông tin và PTH.
- **BCNF**: tách theo PTH vi phạm X → Y thành (XY) và (Q − Y). Bảo toàn thông tin, **có thể mất PTH**.

Bài giảng: [[C09 - Phụ thuộc hàm]] · [[C10 - Dạng chuẩn và chuẩn hóa]] · 🏠 [[Trang chủ]]
