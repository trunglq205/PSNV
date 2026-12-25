/* ============================================================================
   SOI QUYỀN IN NHÃN PALLET ID — CHỈ ĐỌC, KHÔNG GHI GÌ
   ----------------------------------------------------------------------------
   Vì sao cần: 25/12 chức năng in nhãn được đưa về nguyên bản — một dialog trong
   màn Tồn kho, gác bằng quyền CŨ `inventory.print`. Từ 21/12 tới 24/12 nó là
   một trang riêng gác bằng `pallet_id_print.view`. Ai được cấp quyền 21/12 thì
   KHÔNG tự nhiên có quyền cũ, nên nút không hiện ra.

   Script này chỉ SELECT. Không có chốt chặn _DEV vì nó không ghi gì —
   chạy được trên mọi CSDL, kể cả production.
   ========================================================================== */

SET NOCOUNT ON;

/* ── 1. Hai quyền này có trong danh mục không ───────────────────────────── */
PRINT N'--- 1. Quyen trong danh muc ---';
SELECT  p.code,
        p.name,
        p.is_deleted
FROM    auth.permissions p
WHERE   p.code IN (N'inventory.print', N'pallet_id_print.view', N'pallet_id_print.issue')
ORDER BY p.code;

/* ── 2. Role nào đang có quyền nào ──────────────────────────────────────── */
PRINT N'';
PRINT N'--- 2. Role nao co quyen nao ---';
SELECT  r.name            AS [Role],
        p.code            AS [Quyen]
FROM    auth.role_permissions rp
JOIN    auth.roles       r ON r.id = rp.role_id
JOIN    auth.permissions p ON p.id = rp.permission_id
WHERE   p.code IN (N'inventory.print', N'pallet_id_print.view')
  AND   ISNULL(r.is_deleted, 0) = 0
ORDER BY p.code, r.name;

/* ── 3. ROLE NÀO CẦN CẤP THÊM ────────────────────────────────────────────
   Role đã có pallet_id_print.view (tức là người ta VẪN đang in nhãn) nhưng
   CHƯA có inventory.print — chính là những role mà nút vừa biến mất. */
PRINT N'';
PRINT N'--- 3. Role can cap them inventory.print ---';
SELECT  r.name AS [Role_can_cap_them]
FROM    auth.roles r
WHERE   ISNULL(r.is_deleted, 0) = 0
  AND   EXISTS (SELECT 1
                FROM   auth.role_permissions rp
                JOIN   auth.permissions p ON p.id = rp.permission_id
                WHERE  rp.role_id = r.id AND p.code = N'pallet_id_print.view')
  AND   NOT EXISTS (SELECT 1
                    FROM   auth.role_permissions rp
                    JOIN   auth.permissions p ON p.id = rp.permission_id
                    WHERE  rp.role_id = r.id AND p.code = N'inventory.print')
ORDER BY r.name;

PRINT N'';
PRINT N'=== Cap inventory.print cho cac role o muc 3 la nut hien lai. ===';
PRINT N'=== Cap o man Phan quyen tren web, KHONG sua bang bang tay. ===';
