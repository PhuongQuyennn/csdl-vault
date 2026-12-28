---
tags: [csdl, bai-tap, qlgv]
nguon: "[[QlyGiaovu_Cauhoi.pdf]], Lab04/qlygiaovu_buoi4.sql"
---

# Bài tập – Quản lý giáo vụ

Lược đồ: [[QLGV - Quản lý giáo vụ]] · Dạng câu: [[Nhận diện dạng câu truy vấn]]

> [!info] Tiến độ
> - [ ] Phần I – 24 RBTV
> - [ ] Phần II – DML (4 câu)
> - [x] Phần III câu 1 → 18 – đã làm ở buổi 4 (`99 Tài liệu gốc/Lab04/qlygiaovu_buoi4.sql`)
> - [ ] Phần III câu 19 → 35

## Phần I – Ràng buộc toàn vẹn: phân loại và cách cài

| Câu   | Nội dung                                                         | Loại RBTV                         | Cài đặt   |
| ----- | ---------------------------------------------------------------- | --------------------------------- | --------- |
| 1     | PK, FK; thêm GHICHU, DIEMTB, XEPLOAI vào HOCVIEN                  | Khóa, tham chiếu                  | DDL       |
| 2     | MAHV = mã lớp (3 ký tự) + 2 số thứ tự                              | Liên thuộc tính                   | CHECK     |
| 3     | GIOITINH ∈ {Nam, Nu}                                              | Miền giá trị                      | CHECK     |
| 4     | DIEM 0–10, 2 số lẻ                                                | Miền giá trị                      | CHECK + `{sql} numeric(4,2)` |
| 5     | KQUA = 'Dat' nếu DIEM ≥ 5, ngược lại 'Khong dat'                  | Liên thuộc tính                   | CHECK     |
| 6     | Thi một môn tối đa 3 lần                                          | Miền giá trị (LANTHI ≤ 3)         | CHECK     |
| 7     | HOCKY 1–3                                                         | Miền giá trị                      | CHECK     |
| 8     | HOCVI ∈ {CN, KS, Ths, TS, PTS}                                    | Miền giá trị                      | CHECK     |
| 9     | Lớp trưởng phải là học viên của lớp đó                            | Liên thuộc tính, liên quan hệ     | Trigger   |
| 10    | Trưởng khoa thuộc khoa và có học vị TS/PTS                        | Liên thuộc tính, liên quan hệ     | Trigger   |
| 11    | Học viên ≥ 18 tuổi                                                | Miền giá trị                      | CHECK (`{sql} YEAR(GETDATE()) - YEAR(NGSINH) >= 18`) |
| 12    | TUNGAY < DENNGAY                                                  | Liên thuộc tính                   | CHECK     |
| 13    | Giáo viên vào làm ≥ 22 tuổi                                        | Liên thuộc tính                   | CHECK (`{sql} YEAR(NGVL) - YEAR(NGSINH) >= 22`) |
| 14    | \|TCLT − TCTH\| ≤ 3                                               | Liên thuộc tính                   | CHECK (`{sql} ABS(TCLT - TCTH) <= 3`) |
| 15, 22| Chỉ thi môn mà lớp đã học xong                                    | **Chu trình**                     | Trigger   |
| 16    | Mỗi HK một lớp ≤ 3 môn                                            | Liên bộ                           | Trigger – [[Lab - Trigger trong SQL Server#6. Mẫu 5 – Đếm (liên bộ)]] |
| 17    | SISO = số học viên của lớp                                        | Thuộc tính tổng hợp               | Trigger   |
| 18    | DIEUKIEN không có (A,A) và không có cả (A,B), (B,A)               | Liên thuộc tính + liên bộ         | CHECK + Trigger |
| 19    | Cùng học vị, học hàm, hệ số → mức lương bằng nhau                 | Liên bộ                           | Trigger   |
| 20    | Thi lại chỉ khi lần trước < 5                                     | Liên bộ                           | Trigger   |
| 21    | Ngày thi lần sau > lần trước                                       | Liên bộ                           | Trigger   |
| 23    | Phân công môn sau khi đã học xong môn trước                       | Liên bộ, liên quan hệ             | Trigger   |
| 24    | GV chỉ dạy môn thuộc khoa mình                                    | Liên thuộc tính, liên quan hệ     | Trigger   |

> [!question]- Câu I.9 – Lớp trưởng phải là học viên của lớp
> ```sql
> CREATE TRIGGER trg_LOP_TRGLOP ON LOP AFTER INSERT, UPDATE AS
> BEGIN
>     IF EXISTS (SELECT 1 FROM inserted i
>                JOIN HOCVIEN hv ON i.TRGLOP = hv.MAHV
>                WHERE hv.MALOP <> i.MALOP)
>     BEGIN
>         RAISERROR(N'Lớp trưởng phải là học viên của lớp', 16, 1);
>         ROLLBACK TRANSACTION;
>     END
> END;
> -- + trigger trên HOCVIEN (sửa MALOP của học viên đang là lớp trưởng)
> ```

## Phần II – DML

> [!question]- Lời giải II.1 → II.4
> ```sql
> -- II.1 Tăng hệ số 0.2 cho trưởng khoa
> UPDATE GIAOVIEN SET HESO = HESO + 0.2
> WHERE MAGV IN (SELECT TRGKHOA FROM KHOA);
>
> -- II.2 DIEMTB = trung bình điểm lần thi sau cùng của mỗi môn
> UPDATE HOCVIEN
> SET DIEMTB = (SELECT AVG(KQ.DIEM) FROM KETQUATHI KQ
>               WHERE KQ.MAHV = HOCVIEN.MAHV
>                 AND KQ.LANTHI = (SELECT MAX(K2.LANTHI) FROM KETQUATHI K2
>                                  WHERE K2.MAHV = KQ.MAHV AND K2.MAMH = KQ.MAMH));
>
> -- II.3 "Cam thi": có môn thi lần 3 dưới 5 điểm
> UPDATE HOCVIEN SET GHICHU = 'Cam thi'
> WHERE MAHV IN (SELECT MAHV FROM KETQUATHI WHERE LANTHI = 3 AND DIEM < 5);
>
> -- II.4 Xếp loại
> UPDATE HOCVIEN
> SET XEPLOAI = CASE
>     WHEN DIEMTB >= 9   THEN 'XS'
>     WHEN DIEMTB >= 8   THEN 'G'
>     WHEN DIEMTB >= 6.5 THEN 'K'
>     WHEN DIEMTB >= 5   THEN 'TB'
>     ELSE 'Y' END;
> ```

## Phần III – Truy vấn

| Câu     | Dạng                                                         |
| ------- | ------------------------------------------------------------ |
| 1–4, 6–8| Kết và lọc                                                    |
| 5*, 12, 13, 14 | **Phủ định** (EXCEPT / NOT EXISTS)                     |
| 9, 10   | **Tự kết** trên DIEUKIEN                                      |
| 11      | **Giao** (dạy cả K11 và K12)                                  |
| 16      | GROUP BY + HAVING COUNT ≥ 2                                   |
| 17, 18  | Lần thi sau cùng (MAX LANTHI) / điểm cao nhất (MAX DIEM)       |
| 19–22   | Cực trị đơn giản, đếm, thống kê                               |
| 23, 24  | Kết nhiều điều kiện, cực trị                                  |
| 25*–27  | Cực trị theo nhóm / trong từng nhóm                            |
| 28, 29  | Thống kê theo học kỳ – năm, cực trị trong từng nhóm            |
| 30      | Cực trị theo nhóm                                             |
| 31–34*  | **"Môn nào cũng đạt" (phủ định)** vs **"tất cả các môn" (phép chia)** |
| 35**    | Cực trị trong từng nhóm + lần thi sau cùng                    |

Lời giải câu 1–18: file buổi 4, các mẫu tiêu biểu đã có trong [[C06 - SQL - Truy vấn dữ liệu]].

> [!question]- III.19, 20, 21
> ```sql
> -- 19 Khoa thành lập sớm nhất
> SELECT TOP 1 WITH TIES MAKHOA, TENKHOA FROM KHOA ORDER BY NGTLAP ASC;
> -- 20 Số GV có học hàm GS hoặc PGS
> SELECT COUNT(*) FROM GIAOVIEN WHERE HOCHAM IN ('GS', 'PGS');
> -- 21 Số GV theo học vị trong mỗi khoa
> SELECT MAKHOA, HOCVI, COUNT(*) AS SOGV FROM GIAOVIEN GROUP BY MAKHOA, HOCVI;
> ```

> [!question]- III.23, 24
> ```sql
> -- 23 GVCN của lớp và dạy lớp đó ít nhất 1 môn
> SELECT DISTINCT GV.MAGV, GV.HOTEN
> FROM GIAOVIEN GV
> JOIN LOP L       ON L.MAGVCN = GV.MAGV
> JOIN GIANGDAY GD ON GD.MALOP = L.MALOP AND GD.MAGV = GV.MAGV;
> -- 24 Lớp trưởng của lớp sĩ số cao nhất
> SELECT HV.HO + ' ' + HV.TEN AS HOTEN
> FROM LOP L JOIN HOCVIEN HV ON L.TRGLOP = HV.MAHV
> WHERE L.SISO = (SELECT MAX(SISO) FROM LOP);
> ```

> [!question]- III.26 – HV có số môn đạt điểm 9, 10 nhiều nhất
> ```sql
> SELECT TOP 1 WITH TIES HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
> FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
> WHERE KQ.DIEM >= 9
> GROUP BY HV.MAHV, HV.HO, HV.TEN
> ORDER BY COUNT(DISTINCT KQ.MAMH) DESC;
> ```

> [!question]- III.28 – Mỗi HK mỗi năm, mỗi GV dạy bao nhiêu môn, bao nhiêu lớp
> ```sql
> SELECT HOCKY, NAM, MAGV,
>        COUNT(DISTINCT MAMH)  AS SOMON,
>        COUNT(DISTINCT MALOP) AS SOLOP
> FROM GIANGDAY
> GROUP BY HOCKY, NAM, MAGV;
> ```

> [!question]- III.30 – Môn có nhiều HV thi không đạt lần 1 nhất
> ```sql
> SELECT TOP 1 WITH TIES MH.MAMH, MH.TENMH
> FROM MONHOC MH JOIN KETQUATHI KQ ON MH.MAMH = KQ.MAMH
> WHERE KQ.LANTHI = 1 AND KQ.KQUA = 'Khong Dat'
> GROUP BY MH.MAMH, MH.TENMH
> ORDER BY COUNT(*) DESC;
> ```

> [!question]- III.31 vs III.33 – "môn nào cũng đạt" khác "tất cả các môn đều đạt"
> ```sql
> -- 31: trong các môn ĐÃ THI, không môn nào trượt lần 1  → PHỦ ĐỊNH
> SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
> FROM HOCVIEN HV
> WHERE EXISTS     (SELECT * FROM KETQUATHI WHERE MAHV = HV.MAHV AND LANTHI = 1)
>   AND NOT EXISTS (SELECT * FROM KETQUATHI WHERE MAHV = HV.MAHV AND LANTHI = 1
>                                             AND KQUA = 'Khong Dat');
>
> -- 33: đã thi TẤT CẢ các môn (trong MONHOC) và đều đạt lần 1 → PHÉP CHIA
> SELECT HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN
> FROM HOCVIEN HV JOIN KETQUATHI KQ ON HV.MAHV = KQ.MAHV
> WHERE KQ.LANTHI = 1 AND KQ.KQUA = 'Dat'
> GROUP BY HV.MAHV, HV.HO, HV.TEN
> HAVING COUNT(DISTINCT KQ.MAMH) = (SELECT COUNT(*) FROM MONHOC);
> ```

> [!question]- III.35** – HV có điểm cao nhất từng môn (lần thi sau cùng)
> ```sql
> WITH LANCUOI AS (
>     SELECT * FROM KETQUATHI K
>     WHERE LANTHI = (SELECT MAX(LANTHI) FROM KETQUATHI
>                     WHERE MAHV = K.MAHV AND MAMH = K.MAMH)
> )
> SELECT L.MAMH, HV.MAHV, HV.HO + ' ' + HV.TEN AS HOTEN, L.DIEM
> FROM LANCUOI L JOIN HOCVIEN HV ON L.MAHV = HV.MAHV
> WHERE L.DIEM = (SELECT MAX(DIEM) FROM LANCUOI L2 WHERE L2.MAMH = L.MAMH);
> ```

> [!note] So sánh chuỗi
> Collation mặc định của SQL Server **không phân biệt hoa thường** → `'Khong Dat'` = `'khong dat'`. Vẫn nên viết đúng như dữ liệu.

> [!warning] Các lời giải câu 19 → 35 chưa được chạy thử trên SQL Server – hãy chạy với dữ liệu mẫu để kiểm tra.

🏠 [[Trang chủ]]
