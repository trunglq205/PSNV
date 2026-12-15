/* ============================================================================
   XOA REFURBISH: con gi dang dung gia tri do?
   ----------------------------------------------------------------------------
   CHI DOC. Khong INSERT / UPDATE / DELETE / ALTER mot dong nao.
   Chay truoc khi xoa, tren DUNG CSDL that (PROD doc duoc vi script chi doc).

   Vi sao phai chay truoc: bo N'refurbish' khoi rang buoc CHECK ma trong bang
   con dong mang gia tri do thi lenh ALTER THAT BAI; bo khoi ham DocPrefix /
   GoodsTypeLabel thi phieu cu MO RA LA NEM LOI. Script nay dem truoc, de quyet
   dinh xoa han hay chi bo khoi cho CHON.
   ========================================================================== */

SET NOCOUNT ON;

DECLARE @AllowNonDev bit = 1;   -- 1 = cho chay moi CSDL (vi script chi doc)

DECLARE @db sysname = DB_NAME();
IF @AllowNonDev = 0 AND RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'Script nay chi chay tren CSDL _DEV. CSDL hien tai: %s', 16, 1, @db);
    SET NOEXEC ON;
END

PRINT N'CSDL: ' + @db;
PRINT N'';

/* ---------------------------------------------------------------------------
   1. PHIEU chi thi mang goods_type = refurbish
   --------------------------------------------------------------------------- */
PRINT N'=== 1. wms.return_instructions.goods_type = refurbish ===';

SELECT  d.doc_status                AS [Trang thai phieu],
        COUNT(*)                    AS [So phieu],
        MIN(d.created_at)           AS [Cu nhat],
        MAX(d.created_at)           AS [Moi nhat]
FROM   wms.return_instructions d
WHERE  d.goods_type = N'refurbish'
GROUP BY d.doc_status;

PRINT N'';
PRINT N'=== 1b. 20 phieu dau (de con biet ma doi chieu) ===';

SELECT TOP 20
       d.doc_no        AS [So phieu],
       d.doc_status    AS [Trang thai],
       d.is_deleted    AS [Da xoa mem],
       d.created_at    AS [Tao luc]
FROM   wms.return_instructions d
WHERE  d.goods_type = N'refurbish'
ORDER BY d.created_at DESC;

PRINT N'';

/* ---------------------------------------------------------------------------
   2. PALLET mang disposition = refurbish
   --------------------------------------------------------------------------- */
PRINT N'=== 2. wms.pallets.disposition = refurbish ===';

SELECT  CASE WHEN p.is_deleted = 1 THEN N'da xoa mem' ELSE N'dang song' END AS [Tinh trang],
        CASE WHEN p.locator_id IS NULL THEN N'khong o vi tri nao'
             ELSE N'dang o mot o trong kho' END                            AS [Vi tri],
        COUNT(*)                                                           AS [So pallet]
FROM   wms.pallets p
WHERE  p.disposition = N'refurbish'
GROUP BY p.is_deleted, CASE WHEN p.locator_id IS NULL THEN 1 ELSE 0 END,
         CASE WHEN p.locator_id IS NULL THEN N'khong o vi tri nao'
              ELSE N'dang o mot o trong kho' END;

PRINT N'';
PRINT N'=== 2b. 20 pallet dau ===';

SELECT TOP 20
       RTRIM(p.pallet_id)      AS [Pallet ID],
       p.inspection_status     AS [Trang thai kiem],
       ISNULL(RTRIM(l.locator_code), N'(khong o vi tri nao)') AS [Vi tri],
       p.is_deleted            AS [Da xoa mem],
       p.created_at            AS [Tao luc]
FROM        wms.pallets p
LEFT JOIN   master.locators l ON l.id = p.locator_id
WHERE  p.disposition = N'refurbish'
ORDER BY p.created_at DESC;

PRINT N'';

/* ---------------------------------------------------------------------------
   3. SO SERIAL cua cac phieu refurbish — day la cho bi khoa, khong xoa duoc
      bang cach sua code
   --------------------------------------------------------------------------- */
PRINT N'=== 3. So serial thuoc phieu refurbish ===';

IF OBJECT_ID('wms.return_instruction_serials') IS NOT NULL
    SELECT  s.status                AS [Trang thai serial],
            COUNT(*)                AS [So con]
    FROM        wms.return_instruction_serials s
    JOIN        wms.return_instructions d ON d.id = s.doc_id
    WHERE  d.goods_type = N'refurbish'
      AND  s.is_deleted = 0
    GROUP BY s.status;

PRINT N'';

/* ---------------------------------------------------------------------------
   4. RANG BUOC CHECK nao dang nhac toi refurbish
      -> day la danh sach ALTER phai lam neu muon xoa han
   --------------------------------------------------------------------------- */
PRINT N'=== 4. Rang buoc CHECK co chua refurbish ===';

SELECT  SCHEMA_NAME(t.schema_id) + N'.' + t.name AS [Bang],
        c.name                                  AS [Ten rang buoc],
        c.definition                            AS [Dinh nghia]
FROM        sys.check_constraints c
JOIN        sys.tables t ON t.object_id = c.parent_object_id
WHERE  c.definition LIKE N'%refurbish%'
ORDER BY 1, 2;

PRINT N'';

/* ---------------------------------------------------------------------------
   5. GIA TRI MAC DINH / cot tinh toan co nhac toi refurbish
   --------------------------------------------------------------------------- */
PRINT N'=== 5. Default / computed column co chua refurbish ===';

SELECT  SCHEMA_NAME(t.schema_id) + N'.' + t.name AS [Bang],
        d.name                                  AS [Ten default],
        d.definition                            AS [Dinh nghia]
FROM        sys.default_constraints d
JOIN        sys.tables t ON t.object_id = d.parent_object_id
WHERE  d.definition LIKE N'%refurbish%';

SELECT  SCHEMA_NAME(t.schema_id) + N'.' + t.name AS [Bang],
        cc.name                                 AS [Cot tinh toan],
        cc.definition                           AS [Dinh nghia]
FROM        sys.computed_columns cc
JOIN        sys.tables t ON t.object_id = cc.object_id
WHERE  cc.definition LIKE N'%refurbish%';

PRINT N'';

/* ---------------------------------------------------------------------------
   6. VIEW / FUNCTION / PROCEDURE co nhac toi refurbish
   --------------------------------------------------------------------------- */
PRINT N'=== 6. View / function / procedure co chua refurbish ===';

SELECT  SCHEMA_NAME(o.schema_id) + N'.' + o.name AS [Doi tuong],
        o.type_desc                             AS [Loai]
FROM        sys.sql_modules m
JOIN        sys.objects o ON o.object_id = m.object_id
WHERE  m.definition LIKE N'%refurbish%'
ORDER BY 2, 1;

PRINT N'';

/* ---------------------------------------------------------------------------
   7. KET LUAN
   --------------------------------------------------------------------------- */
PRINT N'=== 7. Ket luan ===';

DECLARE @docs int = (SELECT COUNT(*) FROM wms.return_instructions WHERE goods_type = N'refurbish');
DECLARE @pals int = (SELECT COUNT(*) FROM wms.pallets WHERE disposition = N'refurbish');

SELECT  @docs AS [Phieu refurbish],
        @pals AS [Pallet refurbish],
        CASE WHEN @docs = 0 AND @pals = 0
             THEN N'KHONG CO DU LIEU NAO -> xoa han duoc, ke ca sua rang buoc CHECK'
             ELSE N'CON DU LIEU -> xoa han la lam hong du lieu cu. Chi bo khoi cho CHON, '
                + N'giu duong DOC. Hoac chuyen du lieu cu sang rework truoc roi moi xoa.'
        END AS [Nen lam gi];

PRINT N'';
PRINT N'=== Het ===';

SET NOEXEC OFF;
