---
tags: [csdl, cheatsheet, sql]
---

# SQL Cheatsheet (SQL Server / T-SQL)

## DDL
```sql
CREATE DATABASE QLBH;  USE QLBH;  DROP DATABASE QLBH;

CREATE TABLE T (
    A char(4) NOT NULL,
    B nvarchar(40),
    C money DEFAULT 0,
    CONSTRAINT PK_T PRIMARY KEY (A)
);
ALTER TABLE T ADD D int;
ALTER TABLE T ALTER COLUMN D bigint;
ALTER TABLE T DROP COLUMN D;
ALTER TABLE T ADD CONSTRAINT FK_T_S FOREIGN KEY (X) REFERENCES S(X);
ALTER TABLE T ADD CONSTRAINT CK_T_C CHECK (C >= 0);
ALTER TABLE T ADD CONSTRAINT UQ_T_B UNIQUE (B);
ALTER TABLE T ADD CONSTRAINT DF_T_C DEFAULT 0 FOR C;
ALTER TABLE T DROP CONSTRAINT CK_T_C;
DROP TABLE T;
EXEC sp_help 'T';  EXEC sp_helpconstraint 'T';
```

## DML
```sql
SET DATEFORMAT dmy;
INSERT INTO T (A, B) VALUES ('X001', N'Tiếng Việt');
UPDATE T SET C = C * 1.05 WHERE …;
DELETE FROM T WHERE …;
SELECT * INTO T_COPY FROM T;            -- không chép ràng buộc
```

## SELECT
```sql
SELECT [DISTINCT] [TOP n [WITH TIES]] cột, hàm(cột) AS bidanh
FROM A JOIN B ON A.k = B.k
       LEFT JOIN C ON B.k = C.k AND <điều kiện trên C>
WHERE  <điều kiện dòng>
GROUP BY cột
HAVING <điều kiện nhóm>
ORDER BY cột [ASC|DESC];
```

## Toán tử & hàm thường dùng
| Nhóm        | Cú pháp                                                                  |
| ----------- | ------------------------------------------------------------------------ |
| So sánh     | `=  <>  <  >  <=  >=`, `{sql} BETWEEN a AND b`, `{sql} IN (…)`, `{sql} LIKE 'B%01'`, `{sql} IS NULL` |
| Logic       | `{sql} AND  OR  NOT` (nhớ ngoặc khi trộn AND/OR)                                |
| Gộp         | `{sql} COUNT(*)`, `{sql} COUNT(DISTINCT x)`, `{sql} SUM`, `{sql} AVG`, `{sql} MIN`, `{sql} MAX`               |
| Ngày        | `{sql} YEAR(d)`, `{sql} MONTH(d)`, `{sql} DAY(d)`, `{sql} GETDATE()`, `{sql} DATEDIFF(day, d1, d2)`, `{sql} DATEADD(month, 1, d)` |
| Chuỗi       | `+` (nối), `{sql} LEFT(s,n)`, `{sql} RIGHT(s,n)`, `{sql} SUBSTRING(s,i,n)`, `{sql} LEN(s)`, `{sql} UPPER`, `{sql} LTRIM/RTRIM` |
| NULL        | `{sql} ISNULL(x, 0)`, `{sql} COALESCE(x, y, 0)`                                       |
| Điều kiện   | `{sql} CASE WHEN … THEN … ELSE … END`                                           |
| Tập hợp     | `{sql} UNION [ALL]`, `{sql} INTERSECT`, `{sql} EXCEPT`                                      |
| Truy vấn con| `{sql} IN`, `{sql} NOT IN`, `{sql} EXISTS`, `{sql} NOT EXISTS`, `{sql} >= ALL`, `{sql} > ANY`                  |

## Mẫu nhanh
```sql
-- Phép chia
… GROUP BY x HAVING COUNT(DISTINCT y) = (SELECT COUNT(*) FROM <số chia>)
-- Cực trị có đồng hạng
SELECT TOP 1 WITH TIES … GROUP BY … ORDER BY COUNT(*) DESC
-- Cực trị trong từng nhóm
WHERE t.v = (SELECT MAX(v) FROM T t2 WHERE t2.nhom = t.nhom)
-- Top n mức giá trị
WHERE v IN (SELECT DISTINCT TOP n v FROM T ORDER BY v DESC)
```

## Trigger
```sql
GO
CREATE TRIGGER trg_X ON T AFTER INSERT, UPDATE[, DELETE] AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i JOIN … WHERE <vi phạm>)
    BEGIN
        RAISERROR(N'…', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
```
Chi tiết: [[Lab - Trigger trong SQL Server]] · 🏠 [[Trang chủ]]
