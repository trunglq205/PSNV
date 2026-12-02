/* ============================================================================
   KIỂM KÊ SHIPMENT — khảo sát trước khi sửa code
   ----------------------------------------------------------------------------
   CHỈ ĐỌC. Không INSERT, không UPDATE, không ALTER, không DROP.

   Mục đích: trả lời 4 câu mà nhìn source không biết được, vì chúng nằm trong DB
   chứ không nằm trong code:

     1. CHECK constraint của wms.inventory_counts.count_type có cho 'shipment'
        không. Nếu không thì mở khoá trong C# xong INSERT vẫn nổ.
     2. Đã có phiếu count_type = 'shipment' nào chưa (dữ liệu thử nghiệm cũ).
     3. Có bao nhiêu SI đã hoàn thành 100% mà chưa có phiếu kiểm kê — tức là
        khối lượng việc thật của màn hình này.
     4. Các cột NOT NULL của inventory_count_lines, để biết nhánh sinh dòng
        cho shipment bắt buộc phải điền những gì.

   Chạy trên DEV. Có chặn: sai DB thì script tự dừng.
   ========================================================================== */

SET NOCOUNT ON;

/* --- Chặn chạy nhầm database -------------------------------------------- */
IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay chi chay tren database _DEV. Dang o [%s].',
              16, 1, DB_NAME());
    SET NOEXEC ON;
END
GO

PRINT N'=== Database: ' + DB_NAME() + N' ===';
PRINT N'';

/* ========================================================================
   1. CHECK constraint tren count_type
   ======================================================================== */
PRINT N'--- 1. CHECK constraint cua count_type ---';

SELECT  cc.name                       AS [TenConstraint],
        cc.is_disabled                AS [DangTat],
        cc.is_not_trusted             AS [KhongTinCay],
        cc.definition                 AS [DinhNghia]
FROM    sys.check_constraints cc
JOIN    sys.objects  o ON o.object_id = cc.parent_object_id
JOIN    sys.schemas  s ON s.schema_id = o.schema_id
WHERE   s.name = N'wms'
  AND   o.name = N'inventory_counts'
  AND  (cc.definition LIKE N'%count_type%' OR cc.parent_column_id =
            (SELECT column_id FROM sys.columns
             WHERE object_id = o.object_id AND name = N'count_type'));

PRINT N'';
PRINT N'   -> Neu dinh nghia CHI liet ke morning/monthly thi PHAI sua constraint';
PRINT N'      truoc khi mo khoa trong C#. Neu khong co dong nao: khong co CHECK,';
PRINT N'      INSERT gia tri nao cung duoc.';
PRINT N'';

/* ========================================================================
   2. Da co phieu shipment nao chua
   ======================================================================== */
PRINT N'--- 2. Phieu theo tung count_type ---';

SELECT  c.count_type      AS [LoaiPhieu],
        COUNT(*)          AS [SoPhieu],
        MIN(c.count_date) AS [SomNhat],
        MAX(c.count_date) AS [MuonNhat],
        SUM(CASE WHEN c.source_ref IS NOT NULL THEN 1 ELSE 0 END) AS [CoSourceRef]
FROM    wms.inventory_counts c
WHERE   c.is_deleted = 0
GROUP   BY c.count_type
ORDER   BY [SoPhieu] DESC;

PRINT N'';

/* ========================================================================
   3. SI da hoan thanh 100% ma chua co phieu kiem ke
   --------------------------------------------------------------------------
   "100%" o day dinh nghia CHAT: doc_status = completed VA khong con gi cho
   quet VA khong thieu. Chi dua vao doc_status la khong du — ham doi trang
   thai sang completed khong kiem tra hang da lay hay chua (chu thich cua
   chinh IShipmentInstructionRepository ghi vay), nen co the co phieu
   completed ma chua lay mot thung nao.
   ======================================================================== */
PRINT N'--- 3. SI hoan thanh 100%, chua co phieu kiem ke ---';

WITH task AS (
    SELECT  sp.si_line_id,
            SUM(CASE WHEN sp.pick_mode =  N'pallet' AND sp.shipment_status = N'picked'
                          THEN sp.qty_planned
                     WHEN sp.pick_mode <> N'pallet' AND sp.shipment_status IN (N'pending', N'picked')
                          THEN ISNULL(sc.qty, 0)
                END) AS qty_picked,
            SUM(CASE WHEN sp.shipment_status = N'pending'
                          THEN CASE WHEN sp.qty_planned - ISNULL(sc.qty, 0) > 0
                                    THEN sp.qty_planned - ISNULL(sc.qty, 0) ELSE 0 END
                END) AS qty_pending
    FROM        wms.shipment_instruction_pallets sp
    OUTER APPLY (SELECT SUM(b.qty) AS qty
                 FROM   wms.shipment_instruction_boxes b
                 WHERE  b.si_pallet_id = sp.id AND b.is_deleted = 0) sc
    WHERE   sp.is_deleted = 0
    GROUP   BY sp.si_line_id
),
agg AS (
    SELECT  l.si_id,
            SUM(l.qty_required)              AS qty_required,
            SUM(ISNULL(t.qty_picked, 0))     AS qty_picked,
            SUM(ISNULL(t.qty_pending, 0))    AS qty_pending
    FROM        wms.shipment_instruction_lines l
    LEFT JOIN   task t ON t.si_line_id = l.id
    WHERE   l.is_deleted = 0
    GROUP   BY l.si_id
)
SELECT  s.si_no                       AS [SoSI],
        s.doc_status                  AS [TrangThai],
        s.etd_date                    AS [NgayETD],
        a.qty_required                AS [SLYeuCau],
        a.qty_picked                  AS [SLDaLay],
        a.qty_pending                 AS [SLChoQuet],
        CASE WHEN EXISTS (SELECT 1 FROM wms.inventory_counts c
                          WHERE c.source_ref = s.si_no
                            AND c.count_type = N'shipment'
                            AND c.is_deleted = 0)
             THEN N'da co' ELSE N'chua co' END AS [PhieuKiemKe]
FROM        wms.shipment_instructions s
JOIN        agg a ON a.si_id = s.id
WHERE   s.is_deleted = 0
  AND   s.doc_status = N'completed'
  AND   a.qty_pending = 0
  AND   a.qty_picked >= a.qty_required
ORDER   BY s.etd_date DESC;

PRINT N'';
PRINT N'   -> Day la danh sach se hien khi bam "Tao phieu" o man kiem ke shipment.';
PRINT N'      Rong = chua co SI nao du dieu kien, hoac dinh nghia 100% can noi long.';
PRINT N'';

/* So sanh: neu chi dua vao doc_status thi duoc bao nhieu phieu */
PRINT N'--- 3b. So sanh dinh nghia "hoan thanh" ---';

SELECT  N'Chi doc_status = completed'          AS [DinhNghia],
        COUNT(*)                               AS [SoSI]
FROM    wms.shipment_instructions s
WHERE   s.is_deleted = 0 AND s.doc_status = N'completed'
UNION ALL
SELECT  N'completed + da lay du + khong cho quet',
        COUNT(*)
FROM    wms.shipment_instructions s
JOIN   (SELECT  l.si_id,
                SUM(l.qty_required) AS qty_required,
                SUM(ISNULL(x.qty_picked, 0))  AS qty_picked,
                SUM(ISNULL(x.qty_pending, 0)) AS qty_pending
        FROM        wms.shipment_instruction_lines l
        LEFT JOIN  (SELECT  sp.si_line_id,
                            SUM(CASE WHEN sp.pick_mode =  N'pallet' AND sp.shipment_status = N'picked'
                                          THEN sp.qty_planned
                                     WHEN sp.pick_mode <> N'pallet' AND sp.shipment_status IN (N'pending', N'picked')
                                          THEN ISNULL(sc.qty, 0)
                                END) AS qty_picked,
                            SUM(CASE WHEN sp.shipment_status = N'pending'
                                          THEN CASE WHEN sp.qty_planned - ISNULL(sc.qty, 0) > 0
                                                    THEN sp.qty_planned - ISNULL(sc.qty, 0) ELSE 0 END
                                END) AS qty_pending
                    FROM        wms.shipment_instruction_pallets sp
                    OUTER APPLY (SELECT SUM(b.qty) AS qty
                                 FROM   wms.shipment_instruction_boxes b
                                 WHERE  b.si_pallet_id = sp.id AND b.is_deleted = 0) sc
                    WHERE   sp.is_deleted = 0
                    GROUP   BY sp.si_line_id) x ON x.si_line_id = l.id
        WHERE   l.is_deleted = 0
        GROUP   BY l.si_id) a ON a.si_id = s.id
WHERE   s.is_deleted = 0
  AND   s.doc_status = N'completed'
  AND   a.qty_pending = 0
  AND   a.qty_picked >= a.qty_required;

PRINT N'';
PRINT N'   -> Hai con so lech nhieu = co nhieu SI duoc dong "completed" bang tay';
PRINT N'      ma hang chua lay xong. Khi do phai dung dinh nghia chat.';
PRINT N'';

/* ========================================================================
   4. Cot bat buoc cua inventory_count_lines
   ======================================================================== */
PRINT N'--- 4. Cot NOT NULL cua wms.inventory_count_lines ---';

SELECT  c.name                                   AS [Cot],
        t.name                                   AS [Kieu],
        c.is_nullable                            AS [ChoNull],
        OBJECT_DEFINITION(c.default_object_id)   AS [MacDinh],
        c.is_computed                            AS [CotTinh]
FROM    sys.columns c
JOIN    sys.types   t ON t.user_type_id = c.user_type_id
WHERE   c.object_id = OBJECT_ID(N'wms.inventory_count_lines')
ORDER   BY c.column_id;

PRINT N'';
PRINT N'   -> Cot nao ChoNull = 0 va khong co MacDinh thi nhanh sinh dong cho';
PRINT N'      shipment BAT BUOC phai dien.';
PRINT N'';

GO
SET NOEXEC OFF;
PRINT N'=== Xong. Gui lai toan bo ket qua. ===';
