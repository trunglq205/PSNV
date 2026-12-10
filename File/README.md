/* ============================================================================
   SOI MOT PALLET: vi sao no duoc liet ke trong phieu Stop shipment
   ma co stop_shipment van = 0
   ----------------------------------------------------------------------------
   CHI DOC. Khong INSERT / UPDATE / DELETE / ALTER mot dong nao.
   Chay tren dung CSDL ma API dang tro vao.

   DIEN MA PALLET VAO DONG @PalletCode BEN DUOI.
   ========================================================================== */

SET NOCOUNT ON;

DECLARE @PalletCode varchar(50) = '10261130120';   -- <<< SUA O DAY
DECLARE @AllowNonDev bit = 1;                      -- 1 = cho chay moi CSDL (chi doc)

DECLARE @db sysname = DB_NAME();
IF @AllowNonDev = 0 AND RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'Script nay chi chay tren CSDL _DEV. CSDL hien tai: %s', 16, 1, @db);
    SET NOEXEC ON;
END

DECLARE @PalletId bigint =
    (SELECT TOP 1 p.id FROM wms.pallets p
     WHERE RTRIM(p.pallet_id) = RTRIM(@PalletCode) AND p.is_deleted = 0
     ORDER BY p.id DESC);

IF @PalletId IS NULL
BEGIN
    PRINT N'Khong tim thay pallet (hoac da xoa mem): ' + @PalletCode;
    SET NOEXEC ON;
END

PRINT N'CSDL: ' + @db;
PRINT N'Pallet: ' + @PalletCode;
PRINT N'';

/* ---------------------------------------------------------------------------
   1. Chinh con pallet: co, thoi diem tao
   --------------------------------------------------------------------------- */
PRINT N'=== 1. Pallet ===';

SELECT  p.id                       AS [DB id],
        RTRIM(p.pallet_id)         AS [Pallet ID],
        p.stop_shipment            AS [Co stop_shipment],
        p.inspection_status        AS [Trang thai kiem],
        RTRIM(l.locator_code)      AS [Vi tri],
        a.area_code                AS [Khu],
        a.map_type                 AS [Loai ban do],
        p.created_at               AS [Tao luc],
        p.updated_at               AS [Sua lan cuoi],
        p.updated_by               AS [Nguoi sua cuoi]
FROM        wms.pallets p
LEFT JOIN   master.locators        l ON l.id = p.locator_id
LEFT JOIN   master.warehouse_areas a ON a.id = l.area_id
WHERE  p.id = @PalletId;

PRINT N'';

/* ---------------------------------------------------------------------------
   2. MODEL va LOT_NAME THAT cua pallet
      In ra do dai va ban ma hex de thay khoang trang / ky tu la neu co:
      day la cho de sai nhat khi so chuoi.
   --------------------------------------------------------------------------- */
PRINT N'=== 2. Model trong pallet (qua wms.v_box_qty - dung dinh nghia ma luat dung) ===';

SELECT  v.model                    AS [Model],
        LEN(v.model)               AS [Do dai],
        DATALENGTH(v.model)        AS [So byte],
        CONVERT(varchar(200), CONVERT(varbinary(100), v.model), 1) AS [Hex],
        COUNT(*)                   AS [So dong],
        SUM(v.qty)                 AS [Tong SL]
FROM   wms.v_box_qty v
WHERE  v.lot_id = @PalletId
GROUP BY v.model;

PRINT N'';
PRINT N'=== 2b. lot_name trong pallet (qua wms.boxes) ===';

SELECT  b.lot_name                 AS [lot_name],
        LEN(b.lot_name)            AS [Do dai],
        DATALENGTH(b.lot_name)     AS [So byte],
        CONVERT(varchar(400), CONVERT(varbinary(200), b.lot_name), 1) AS [Hex],
        COUNT(*)                   AS [So thung]
FROM   wms.boxes b
WHERE  b.lot_id = @PalletId AND b.is_deleted = 0
GROUP BY b.lot_name;

PRINT N'';

/* ---------------------------------------------------------------------------
   3. TUNG PHIEU: hai phep thu CHAY RIENG
        [Bang liet ke khop]  = dieu kien ma bang pallet trong hop chi tiet dung
        [Tinh co khop]       = dieu kien ma ham bat/tat co dung
      Hai cot nay PHAI giong nhau. Lech nhau o dong nao la tim ra loi o day.
   --------------------------------------------------------------------------- */
PRINT N'=== 3. Doi chieu tung phieu ===';

SELECT  s.doc_no        AS [So phieu],
        s.doc_status    AS [Trang thai],
        s.scope_type    AS [Loai pham vi],
        s.scope_value   AS [Gia tri phieu],
        LEN(s.scope_value)        AS [Do dai gia tri],
        s.confirmed_at  AS [Duyet luc],

        /* Dieu kien cua BANG LIET KE (MatchesOneRule): so voi tham so */
        CASE WHEN (s.scope_type = N'model'
                   AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                               WHERE v.lot_id = @PalletId AND v.model = s.scope_value))
               OR (s.scope_type = N'lot_name'
                   AND EXISTS (SELECT 1 FROM wms.boxes b
                               WHERE b.lot_id = @PalletId AND b.is_deleted = 0
                                 AND b.lot_name = s.scope_value))
             THEN N'KHOP' ELSE N'khong' END       AS [Bang liet ke khop],

        /* Dieu kien cua HAM TINH CO (MatchesActiveRule): chi tinh phieu dang
           hieu luc. Phieu da go / da huy thi o day luon 'khong' - dung. */
        CASE WHEN s.doc_status IN (N'active', N'pending_release')
                  AND ( (s.scope_type = N'model'
                         AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                                     WHERE v.lot_id = @PalletId AND v.model = s.scope_value))
                     OR (s.scope_type = N'lot_name'
                         AND EXISTS (SELECT 1 FROM wms.boxes b
                                     WHERE b.lot_id = @PalletId AND b.is_deleted = 0
                                       AND b.lot_name = s.scope_value)) )
             THEN N'KHOP' ELSE N'khong' END       AS [Tinh co khop],

        /* Pallet vao kho TRUOC hay SAU khi duyet phieu: 'SAU' nghia la no phai
           duoc cong tinh lai co bat (chay sau khi luu), khong phai luc duyet. */
        CASE WHEN s.confirmed_at IS NULL THEN N'(phieu chua duyet)'
             WHEN (SELECT p.created_at FROM wms.pallets p WHERE p.id = @PalletId) > s.confirmed_at
                  THEN N'Pallet tao SAU khi duyet'
             ELSE N'Pallet tao TRUOC khi duyet' END AS [Thu tu thoi gian]
FROM   wms.stop_shipments s
WHERE  s.is_deleted = 0
ORDER BY s.doc_no;

PRINT N'';

/* ---------------------------------------------------------------------------
   4. Phieu dang hieu luc co gia tri GAN GIONG model/lot cua pallet
      Bat truong hop go nham mot ky tu, thieu duoi (-V4), hoa thuong khac nhau.
   --------------------------------------------------------------------------- */
PRINT N'=== 4. Phieu co gia tri GAN GIONG (bat go thieu/go nham) ===';

;WITH mine AS (
    SELECT DISTINCT v.model AS val, N'model' AS kind
    FROM   wms.v_box_qty v WHERE v.lot_id = @PalletId
    UNION
    SELECT DISTINCT b.lot_name, N'lot_name'
    FROM   wms.boxes b WHERE b.lot_id = @PalletId AND b.is_deleted = 0
)
SELECT  s.doc_no      AS [So phieu],
        s.doc_status  AS [Trang thai],
        s.scope_type  AS [Loai],
        s.scope_value AS [Gia tri phieu],
        m.val         AS [Gia tri trong pallet],
        m.kind        AS [Loai gia tri],
        CASE WHEN s.scope_value = m.val          THEN N'bang nhau'
             WHEN m.val LIKE s.scope_value + '%' THEN N'pallet DAI HON (phieu thieu duoi)'
             WHEN s.scope_value LIKE m.val + '%' THEN N'phieu DAI HON (phieu them duoi)'
             ELSE N'chi giong mot phan' END      AS [Lech the nao]
FROM   wms.stop_shipments s
CROSS  JOIN mine m
WHERE  s.is_deleted = 0
  AND  s.scope_type = m.kind
  AND  (m.val LIKE s.scope_value + '%' OR s.scope_value LIKE m.val + '%')
  AND  s.scope_value <> m.val
ORDER BY s.doc_no;

PRINT N'';

/* ---------------------------------------------------------------------------
   5. Lich su khoa/mo cua chinh pallet nay
      Khong co dong nao = chuc nang chua bao gio khoa con nay.
   --------------------------------------------------------------------------- */
PRINT N'=== 5. Lich su STOP_SHIPMENT cua pallet ===';

SELECT  e.event_code   AS [Event],
        e.event_at     AS [Luc],
        e.actor        AS [Boi],
        e.ref_type     AS [Loai tham chieu],
        e.ref_no       AS [So phieu],
        e.note         AS [Ghi chu]
FROM   wms.stock_events e
WHERE  e.pallet_id = @PalletId
  AND  e.event_code IN (N'STOP_SHIPMENT_SET', N'STOP_SHIPMENT_CLEARED')
ORDER BY e.event_at;

PRINT N'';
PRINT N'=== Het ===';

SET NOEXEC OFF;

/* ============================================================================
   KIEM TRA: vi sao ban do (Web + PDA) chua hien dau khoa Stop shipment
   ----------------------------------------------------------------------------
   CHI DOC. Khong INSERT / UPDATE / DELETE / ALTER mot dong nao.
   Vi chi doc nen cho chay ca ngoai _DEV; muon chan thi dat @AllowNonDev = 0.

   Chay tren dung CSDL ma API dang tro vao (khong phai CSDL khac cung ten).
   Doc ket qua theo thu tu 1 -> 5; dung o buoc dau tien ra 0 dong.
   ========================================================================== */

SET NOCOUNT ON;

DECLARE @AllowNonDev bit = 1;   -- 1 = cho chay moi CSDL (vi script chi doc)

DECLARE @db sysname = DB_NAME();
IF @AllowNonDev = 0 AND RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'Script nay chi chay tren CSDL _DEV. CSDL hien tai: %s', 16, 1, @db);
    SET NOEXEC ON;
END

PRINT N'CSDL dang kiem tra: ' + @db;
PRINT N'';

/* ---------------------------------------------------------------------------
   0. Cot va bang can co
   --------------------------------------------------------------------------- */
PRINT N'=== 0. Nen ===';

SELECT  N'wms.pallets.stop_shipment' AS [Doi tuong],
        CASE WHEN COL_LENGTH('wms.pallets', 'stop_shipment') IS NULL
             THEN N'THIEU COT -> khong the khoa pallet'
             ELSE N'co' END                                   AS [Tinh trang]
UNION ALL
SELECT  N'wms.stop_shipments (bang phieu)',
        CASE WHEN OBJECT_ID('wms.stop_shipments') IS NULL
             THEN N'CHUA CO -> chua chay stop_shipment_schema.sql'
             ELSE N'co' END
UNION ALL
SELECT  N'wms.v_box_qty (view khop model)',
        CASE WHEN OBJECT_ID('wms.v_box_qty') IS NULL
             THEN N'CHUA CO'
             ELSE N'co' END;

PRINT N'';

/* ---------------------------------------------------------------------------
   1. CO PALLET NAO DANG MANG CO KHONG?
      Ra 0 dong = khong co gi de ve. Ban do dung hoan toan.
   --------------------------------------------------------------------------- */
PRINT N'=== 1. So pallet dang mang co stop_shipment = 1 ===';

IF COL_LENGTH('wms.pallets', 'stop_shipment') IS NOT NULL
    SELECT COUNT(*) AS [So pallet dang bi khoa]
    FROM   wms.pallets
    WHERE  stop_shipment = 1 AND is_deleted = 0;

PRINT N'';
PRINT N'=== 1b. 30 pallet dau: dang nam o dau ===';

IF COL_LENGTH('wms.pallets', 'stop_shipment') IS NOT NULL
    SELECT TOP 30
           p.pallet_id                      AS [Pallet ID],
           ISNULL(l.locator_code, N'(khong o vi tri nao)') AS [Vi tri],
           r.rack_code                      AS [Ke],
           l.rack_col                       AS [Khoang],
           l.rack_level                      AS [Tang],
           a.area_code                      AS [Khu],
           a.map_type                       AS [Loai ban do],
           CASE
             WHEN l.id IS NULL THEN N'KHONG o vi tri nao -> khong ban do nao ve duoc'
             WHEN l.is_deleted = 1 THEN N'Vi tri da xoa mem'
             WHEN l.is_active = 0 THEN N'Vi tri dang TAT -> ban do khong ve o nay'
             WHEN l.rack_id IS NOT NULL AND NOT EXISTS (
                    SELECT 1 FROM master.locator_map m
                    WHERE m.rack_id = l.rack_id AND m.target_type = N'rack'
                      AND m.parent_type = N'area' AND m.is_deleted = 0)
                  THEN N'Ke CHUA duoc dat len ban do'
             WHEN l.rack_id IS NULL AND NOT EXISTS (
                    SELECT 1 FROM master.locator_map m
                    WHERE m.locator_id = l.id AND m.target_type = N'locator'
                      AND m.parent_type = N'area' AND m.is_deleted = 0)
                  THEN N'O le CHUA duoc dat len ban do'
             ELSE N'OK - ban do PHAI ve dau khoa o day'
           END                              AS [Ban do co ve duoc khong]
    FROM        wms.pallets p
    LEFT JOIN   master.locators        l ON l.id = p.locator_id
    LEFT JOIN   master.racks           r ON r.id = l.rack_id
    LEFT JOIN   master.warehouse_areas a ON a.id = l.area_id
    WHERE  p.stop_shipment = 1 AND p.is_deleted = 0
    ORDER BY a.area_code, r.rack_code, l.rack_col, l.rack_level;

PRINT N'';

/* ---------------------------------------------------------------------------
   2. PHIEU DANG HIEU LUC
      Co phieu o trang thai pending_scs = SCS CHUA duyet -> hang CHUA khoa,
      va do la dung thiet ke, khong phai loi.
   --------------------------------------------------------------------------- */
PRINT N'=== 2. Phieu Stop shipment theo trang thai ===';

IF OBJECT_ID('wms.stop_shipments') IS NOT NULL
    SELECT s.doc_status            AS [Trang thai],
           COUNT(*)                AS [So phieu],
           CASE s.doc_status
             WHEN N'pending_scs'      THEN N'SCS chua duyet -> hang CHUA khoa (dung thiet ke)'
             WHEN N'active'           THEN N'dang khoa'
             WHEN N'pending_release'  THEN N'da xin go, SCS chua duyet -> hang VAN khoa'
             WHEN N'released'         THEN N'da go -> hang da mo'
             WHEN N'cancelled'        THEN N'da huy -> hang chua tung khoa'
             ELSE N'?' END          AS [Nghia]
    FROM   wms.stop_shipments s
    WHERE  s.is_deleted = 0
    GROUP BY s.doc_status;

PRINT N'';
PRINT N'=== 2b. Tung phieu dang hieu luc va so pallet khop luat ===';

IF OBJECT_ID('wms.stop_shipments') IS NOT NULL AND OBJECT_ID('wms.v_box_qty') IS NOT NULL
    SELECT s.doc_no        AS [So phieu],
           s.doc_status    AS [Trang thai],
           s.scope_type    AS [Pham vi],
           s.scope_value   AS [Gia tri],
           (SELECT COUNT(*) FROM wms.pallets p
            WHERE p.is_deleted = 0
              AND ( (s.scope_type = N'model'
                     AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                                 WHERE v.lot_id = p.id AND v.model = s.scope_value))
                 OR (s.scope_type = N'lot_name'
                     AND EXISTS (SELECT 1 FROM wms.boxes b
                                 WHERE b.lot_id = p.id AND b.is_deleted = 0
                                   AND b.lot_name = s.scope_value)) )
           )               AS [Pallet khop luat],
           (SELECT COUNT(*) FROM wms.pallets p
            WHERE p.is_deleted = 0 AND p.stop_shipment = 1
              AND ( (s.scope_type = N'model'
                     AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                                 WHERE v.lot_id = p.id AND v.model = s.scope_value))
                 OR (s.scope_type = N'lot_name'
                     AND EXISTS (SELECT 1 FROM wms.boxes b
                                 WHERE b.lot_id = p.id AND b.is_deleted = 0
                                   AND b.lot_name = s.scope_value)) )
           )               AS [Trong do da mang co]
    FROM   wms.stop_shipments s
    WHERE  s.is_deleted = 0
      AND  s.doc_status IN (N'active', N'pending_release')
    ORDER BY s.doc_no;

PRINT N'';

/* ---------------------------------------------------------------------------
   3. KHOP LUAT MA CHUA MANG CO
      Ra > 0 dong o day la DAU HIEU RO RANG: API dang chay ban binary CU,
      chua co phan tinh lai co (RecomputeFlagsAsync). Ban do khong co loi.
   --------------------------------------------------------------------------- */
PRINT N'=== 3. Pallet KHOP luat phieu dang hieu luc nhung co = 0 ===';
PRINT N'    (ra > 0 dong -> API chua chay ban moi, hoac phieu duyet truoc khi hang ve';
PRINT N'     ma cong IStopShipmentRuleGate chua hoat dong)';

IF OBJECT_ID('wms.stop_shipments') IS NOT NULL AND OBJECT_ID('wms.v_box_qty') IS NOT NULL
    SELECT TOP 30
           p.pallet_id   AS [Pallet ID],
           s.doc_no      AS [Khop phieu],
           s.scope_type  AS [Pham vi],
           s.scope_value AS [Gia tri],
           l.locator_code AS [Vi tri]
    FROM       wms.pallets p
    JOIN       wms.stop_shipments s
           ON  s.is_deleted = 0
          AND  s.doc_status IN (N'active', N'pending_release')
          AND  ( (s.scope_type = N'model'
                  AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                              WHERE v.lot_id = p.id AND v.model = s.scope_value))
              OR (s.scope_type = N'lot_name'
                  AND EXISTS (SELECT 1 FROM wms.boxes b
                              WHERE b.lot_id = p.id AND b.is_deleted = 0
                                AND b.lot_name = s.scope_value)) )
    LEFT JOIN  master.locators l ON l.id = p.locator_id
    WHERE  p.is_deleted = 0
      AND  p.stop_shipment = 0
    ORDER BY p.pallet_id;

PRINT N'';

/* ---------------------------------------------------------------------------
   4. API DA CHAY BAN MOI CHUA?
      Ban moi ghi event STOP_SHIPMENT_SET moi lan bat co. Khong co event nao
      ma van co pallet mang co = co do dat tay duoi CSDL tu truoc.
   --------------------------------------------------------------------------- */
PRINT N'=== 4. Dau vet API ban moi: event STOP_SHIPMENT_SET / _CLEARED ===';

SELECT e.event_code                 AS [Ma event],
       COUNT(*)                     AS [So lan],
       MAX(e.event_at)              AS [Gan nhat]
FROM   wms.stock_events e
WHERE  e.event_code IN (N'STOP_SHIPMENT_SET', N'STOP_SHIPMENT_CLEARED')
GROUP BY e.event_code;

PRINT N'';

/* ---------------------------------------------------------------------------
   5. KHU NAO CO HANG KHOA -> mo dung khu do tren ban do ma xem
   --------------------------------------------------------------------------- */
PRINT N'=== 5. Hang khoa dang nam o khu nao (mo dung khu nay tren ban do) ===';

IF COL_LENGTH('wms.pallets', 'stop_shipment') IS NOT NULL
    SELECT a.area_code   AS [Ma khu],
           a.area_name   AS [Ten khu],
           a.map_type    AS [Loai ban do],
           COUNT(*)      AS [So pallet khoa]
    FROM        wms.pallets p
    JOIN        master.locators        l ON l.id = p.locator_id AND l.is_deleted = 0
    JOIN        master.warehouse_areas a ON a.id = l.area_id AND a.is_deleted = 0
    WHERE  p.stop_shipment = 1 AND p.is_deleted = 0
    GROUP BY a.area_code, a.area_name, a.map_type
    ORDER BY COUNT(*) DESC;

PRINT N'';
PRINT N'=== Het ===';

SET NOEXEC OFF;
