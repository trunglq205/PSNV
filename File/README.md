/* ============================================================================
   DU LIEU GIA cho HANG BAT THUONG — theo LUONG MOI (chot 03/12)
   ----------------------------------------------------------------------------
   Vi sao: du lieu dummy cu duoc sinh theo luong CU, mang nhung trang thai gio
   khong con ton tai:
       current_step = 'fa_confirm'   (FA tu ket luan OK/NG — bo 03/12)
       current_step = 'scs_finalize' (SCS Supervisor chot    — bo 23/11)
       fa_result    = 'ok' / 'ng'    (FA ket luan chat luong — bo 03/12)
       resolution   = replace/accept/return/scrap (4 ma cu)
   Vi vay cot FA ngoai grid dang hien OK / NG / Cho — doc theo luong moi la sai.

   Script nay XOA het dummy NG cu roi sinh lai 10 phieu phu KIN luong moi:

     1  draft      / created      SCS vua lap, con sua duoc
     2  in_review  / oqc_confirm  Leader duyet xong — cho OQC danh gia (vong 1)
     3  in_review  / fa_fix       Loai loi KHONG can OQC — FA xu ly
     4  in_review  / fa_fix       OQC danh NG — FA dang xu ly (vong 1)
     5  in_review  / oqc_confirm  FA xu ly xong — cho OQC danh gia lai (vong 2)
     6  in_review  / fa_fix       OQC danh NG lan 2 — FA xu ly lai (vong 2)
     7  finalized  / done         OQC OK NGAY LAN DAU -> dong phieu
     8  finalized  / done         Lap 1 vong roi OQC nghiem thu OK -> dong
     9  finalized  / done         Loai bo OQC: FA xac nhan xong -> dong
    10  cancelled  / created      Leader huy phieu

   Phieu 7 la duong nhanh MOI (truoc 03/12 OQC noi OK van bi day xuong bat FA
   ket luan). Phieu 5/6/8 la vong lap OQC <-> FA. Phieu 9 la nhanh bo OQC.

   DAU PHAN BIET: created_by = N'dummy_ng'.
   Script cung xoa dummy NG cu (created_by = N'dummy') — nhung CHI trong cac
   bang ng_*; khong cham vao pallet, thung hay dummy cua feature khac.

   PALLET: dung PALLET THAT dang co trong kho (chua bi phieu NG nao giu).
   Phieu dang mo se dong dau inspection_status = 'ng' len chung — dung nhu ung
   dung lam. Phan don dau script HOAN NGUYEN lai, nen chay lai / xoa han deu
   khong de pallet nao ket o 'ng'.

   XOA HAN: dat @OnlyCleanup = 1 roi chay.

   Chay tren DEV. Sai database thi script tu dung.
   ========================================================================== */

SET NOCOUNT ON;
GO

IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay GHI DU LIEU, chi chay tren _DEV. Dang o [%s].',
              16, 1, DB_NAME());
    SET NOEXEC ON;
END
GO

PRINT N'=== Database: ' + DB_NAME() + N' ===';
GO

DECLARE @Me          nvarchar(100) = N'dummy_ng';
DECLARE @OnlyCleanup bit           = 0;
DECLARE @Need        int           = 10;   -- so phieu = so pallet can

DECLARE @n int, @tyOqc nvarchar(30), @tySkip nvarchar(30);

DROP TABLE IF EXISTS #pal;
DROP TABLE IF EXISTS #spec;
DROP TABLE IF EXISTS #appr;
DROP TABLE IF EXISTS #made;

BEGIN TRY
    BEGIN TRAN;

    /* ===== 1. DON DUMMY NG CU ========================================= */
    PRINT N'';
    PRINT N'--- 1. Don dummy NG cu ---';

    /* HOAN NGUYEN dau pallet TRUOC khi xoa phieu: xoa phieu roi thi
       pallet_status_before mat theo, va pallet ket o 'ng' vinh vien — khong
       xuat duoc, ma cung khong con phieu nao giai thich vi sao. Ban don cua
       script dummy cu THIEU buoc nay.
       Chi ha dau khi pallet dang that su mang 'ng'. */
    UPDATE  p
    SET     p.inspection_status =
                CASE WHEN n.pallet_status_before IN (
                          N'pass', N'inspection_exempt', N'not_inspected',
                          N'under_inspection', N'pending_result', N'ng')
                     THEN n.pallet_status_before
                     ELSE N'pass' END,
            p.updated_at = SYSDATETIME(), p.updated_by = @Me
    FROM    wms.pallets p
    JOIN    wms.ng_inspections n ON n.lot_id = p.id
    WHERE   n.created_by IN (N'dummy', N'dummy_ng')
      AND   p.is_deleted = 0
      AND   p.inspection_status = N'ng';
    PRINT N'   hoan nguyen dau cho ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' pallet';

    DELETE a FROM wms.ng_inspection_approvals a
      JOIN wms.ng_inspections n ON n.id = a.ng_id
     WHERE n.created_by IN (N'dummy', N'dummy_ng');
    PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong nhat ky';

    DELETE f FROM wms.ng_inspection_photos f
      JOIN wms.ng_inspections n ON n.id = f.ng_id
     WHERE n.created_by IN (N'dummy', N'dummy_ng');
    PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' anh';

    DELETE t FROM wms.ng_inspection_items t
      JOIN wms.ng_inspections n ON n.id = t.ng_id
     WHERE n.created_by IN (N'dummy', N'dummy_ng');
    PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' muc pham vi';

    DELETE FROM wms.ng_inspections WHERE created_by IN (N'dummy', N'dummy_ng');
    PRINT N'   xoa ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' phieu';

    IF @OnlyCleanup = 1
    BEGIN
        COMMIT;
        PRINT N'';
        PRINT N'=== @OnlyCleanup = 1 -> da xoa xong, khong tao moi. ===';
        RETURN;
    END

    /* ===== 2. LOAI LOI ================================================ */
    PRINT N'';
    PRINT N'--- 2. Loai loi ---';

    SELECT TOP 1 @tyOqc = code FROM master.ng_types
     WHERE is_deleted = 0 AND is_active = 1 AND requires_oqc = 1
     ORDER BY sort_order, code;

    SELECT TOP 1 @tySkip = code FROM master.ng_types
     WHERE is_deleted = 0 AND is_active = 1 AND requires_oqc = 0
     ORDER BY sort_order, code;

    IF @tyOqc IS NULL
    BEGIN
        ROLLBACK;
        PRINT N'DUNG: master.ng_types khong co loai loi nao requires_oqc = 1.';
        RETURN;
    END

    /* Khong co loai nao bo OQC thi phai noi ra, chu khong am tham dung loai
       can OQC cho phieu 3 va 9 — hai phieu do sinh ra chinh de thu nhanh bo
       OQC, dung sai loai thi chung khong con thu duoc gi. */
    IF @tySkip IS NULL
        PRINT N'   CANH BAO: khong co loai loi nao requires_oqc = 0.'
            + N' Phieu 3 va 9 se dung loai can OQC -> KHONG thu duoc nhanh bo OQC.';

    SET @tySkip = ISNULL(@tySkip, @tyOqc);
    PRINT N'   can OQC = ' + @tyOqc + N' | bo OQC = ' + @tySkip;

    /* ===== 3. PALLET THAT DU DIEU KIEN ================================ */
    PRINT N'';
    PRINT N'--- 3. Chon pallet ---';

    SELECT TOP (@Need)
            p.id                                        AS pallet_db,
            RTRIM(p.pallet_id)                          AS pallet_code,
            p.inspection_status                         AS status_before,
            ROW_NUMBER() OVER (ORDER BY p.id)           AS k
    INTO    #pal
    FROM        wms.pallets p
    JOIN        master.locators loc ON loc.id = p.locator_id
    WHERE   p.is_deleted = 0
      AND   p.inspection_status <> N'ng'
      AND   NOT EXISTS (SELECT 1 FROM wms.ng_inspections n
                        WHERE n.lot_id = p.id AND n.is_deleted = 0)
    ORDER   BY p.id;

    SELECT @n = COUNT(*) FROM #pal;
    PRINT N'   tim duoc ' + CAST(@n AS nvarchar(10)) + N' / ' + CAST(@Need AS nvarchar(10)) + N' pallet';

    IF @n = 0
    BEGIN
        ROLLBACK;
        PRINT N'DUNG: khong co pallet nao du dieu kien (chua xoa, CON VI TRI,';
        PRINT N'      dau khac ng, chua bi phieu NG nao giu).';
        RETURN;
    END

    IF @n < @Need
        PRINT N'   -> chi sinh duoc ' + CAST(@n AS nvarchar(10))
            + N' phieu dau tien trong 10 tinh huong.';

    /* ===== 4. 10 TINH HUONG =========================================== */
    CREATE TABLE #spec
    (
        k            int PRIMARY KEY,
        doc_status   nvarchar(30),
        current_step nvarchar(30),
        leader       nvarchar(20),
        oqc          nvarchar(20),
        fa_status    nvarchar(20),
        has_plan     bit,          -- da co hanh dong xu ly cua FA chua
        round        int,
        stamp        bit,          -- phieu dang mo -> dong dau 'ng' len pallet
        keep_before  bit,          -- co luu pallet_status_before khong
        tinh_huong   nvarchar(140)
    );

    /* fa_result KHONG xuat hien o day: CHECK ck_ngi_fa_result chi cho
       NULL | 'ok' | 'ng', va luong moi de cot do NULL suot doi (tien do FA
       doc o fa_status). Ghi 'done' vao la vi pham CHECK.
       resolution (cot header) luon 'pending': luong moi khong con buoc nao
       ghi no, nen dummy cung khong ghi — du lieu gia phai giong dung thu ma
       ung dung sinh ra. */
    INSERT INTO #spec VALUES
    ( 1, N'draft',     N'created',     N'pending',  N'pending', N'pending', 0, 1, 0, 0,
         N'SCS vua lap, con sua duoc'),
    ( 2, N'in_review', N'oqc_confirm', N'submitted',N'pending', N'pending', 0, 1, 1, 1,
         N'Leader duyet xong — cho OQC danh gia (vong 1)'),
    ( 3, N'in_review', N'fa_fix',      N'submitted',N'skipped', N'pending', 0, 1, 1, 1,
         N'Loai loi KHONG can OQC — FA xu ly'),
    ( 4, N'in_review', N'fa_fix',      N'submitted',N'ng',      N'pending', 0, 1, 1, 1,
         N'OQC danh NG — FA dang xu ly (vong 1)'),
    ( 5, N'in_review', N'oqc_confirm', N'submitted',N'pending', N'approved',1, 2, 1, 1,
         N'FA xu ly xong — cho OQC danh gia lai (vong 2)'),
    ( 6, N'in_review', N'fa_fix',      N'submitted',N'ng',      N'pending', 1, 2, 1, 1,
         N'OQC danh NG lan 2 — FA xu ly lai (vong 2)'),
    ( 7, N'finalized', N'done',        N'submitted',N'ok',      N'pending', 0, 1, 0, 1,
         N'OQC OK NGAY LAN DAU -> dong phieu (duong nhanh moi)'),
    ( 8, N'finalized', N'done',        N'submitted',N'ok',      N'approved',1, 2, 0, 1,
         N'Lap 1 vong roi OQC nghiem thu OK -> dong phieu'),
    ( 9, N'finalized', N'done',        N'submitted',N'skipped', N'approved',1, 1, 0, 1,
         N'Loai bo OQC: FA xac nhan xong -> dong phieu'),
    (10, N'cancelled', N'created',     N'cancelled',N'pending', N'pending', 0, 1, 0, 0,
         N'Leader huy phieu');

    /* ===== 5. SINH PHIEU ============================================== */
    PRINT N'';
    PRINT N'--- 4. Sinh phieu ---';

    DECLARE @tok nvarchar(8) = RIGHT(CONVERT(nvarchar(8), GETDATE(), 112), 4)
                             + RIGHT(N'00' + CAST(DATEPART(HOUR, GETDATE()) AS nvarchar(2)), 2);

    -- k de NULL luc dau roi suy lai o duoi, nen KHONG dat PRIMARY KEY.
    CREATE TABLE #made (k int NULL, ng_id bigint, pallet_db bigint);

    INSERT INTO wms.ng_inspections
        (doc_no, lot_id, ng_type, description, discovered_at,
         doc_status, current_step,
         leader_status, leader_by, leader_by_code, leader_at, leader_comment,
         fa_status, fa_result, fa_resolution, fa_by, fa_at, fa_comment,
         oqc_status, oqc_by, oqc_at, oqc_comment,
         resolution, finalized_by, finalized_at, final_comment,
         cancelled_by, cancelled_at, cancel_reason,
         review_round, pallet_status_before,
         is_deleted, created_at, created_by, updated_at, updated_by)
    OUTPUT INSERTED.id, INSERTED.lot_id
    INTO   #made (ng_id, pallet_db)
    SELECT  N'NG-' + @tok + N'-' + RIGHT(N'0' + CAST(s.k AS nvarchar(2)), 2),
            pal.pallet_db,
            CASE WHEN s.oqc = N'skipped' THEN @tySkip ELSE @tyOqc END,
            N'[dummy_ng] ' + s.tinh_huong,
            DATEADD(HOUR, -40, SYSDATETIME()),
            s.doc_status, s.current_step,
            s.leader,
            IIF(s.leader = N'pending', NULL, N'Vu Thi F (Leader SCS)'),
            IIF(s.leader = N'pending', NULL, N'SCS001'),
            IIF(s.leader = N'pending', NULL, DATEADD(HOUR, -36, SYSDATETIME())),
            IIF(s.leader = N'pending', NULL,
                IIF(s.leader = N'cancelled', N'[dummy_ng] lap sai pallet, huy phieu',
                                             N'[dummy_ng] da xem hien truong')),
            -- FA
            s.fa_status,
            NULL,                                  -- fa_result: xem chu thich #spec
            IIF(s.has_plan = 1,
                N'[dummy_ng] Da thay toan bo thung bao bi mop va dan lai tem; '
              + N'kiem lai so luong du ' + CAST(s.k * 12 AS nvarchar(10)) + N' pcs.', NULL),
            IIF(s.fa_status = N'approved', N'Pham Van C (FA)', NULL),
            IIF(s.fa_status = N'approved', DATEADD(HOUR, -14, SYSDATETIME()), NULL),
            IIF(s.fa_status = N'approved', N'[dummy_ng] da xu ly xong, moi OQC danh gia lai', NULL),
            -- OQC
            s.oqc,
            IIF(s.oqc IN (N'ok', N'ng'), N'Dang Thi G (OQC)', NULL),
            IIF(s.oqc IN (N'ok', N'ng'), DATEADD(HOUR, -10, SYSDATETIME()), NULL),
            IIF(s.oqc IN (N'ok', N'ng'),
                IIF(s.oqc = N'ok', N'[dummy_ng] ngoai quan dat, cho xuat',
                                   N'[dummy_ng] con vet mop o canh thung, khong dat'), NULL),
            -- chot / huy
            N'pending',
            IIF(s.doc_status = N'finalized',
                IIF(s.oqc = N'ok', N'Dang Thi G (OQC)', N'Pham Van C (FA)'), NULL),
            IIF(s.doc_status = N'finalized', DATEADD(HOUR, -8, SYSDATETIME()), NULL),
            IIF(s.doc_status = N'finalized', N'[dummy_ng] phieu dong, pallet duoc hoan nguyen', NULL),
            IIF(s.doc_status = N'cancelled', N'Vu Thi F (Leader SCS)', NULL),
            IIF(s.doc_status = N'cancelled', DATEADD(HOUR, -36, SYSDATETIME()), NULL),
            IIF(s.doc_status = N'cancelled', N'[dummy_ng] lap sai pallet, huy phieu', NULL),
            s.round,
            IIF(s.keep_before = 1, pal.status_before, NULL),
            0, DATEADD(HOUR, -40, SYSDATETIME()), @Me, SYSDATETIME(), @Me
    FROM        #spec s
    JOIN        #pal  pal ON pal.k = s.k
    ORDER   BY s.k;

    /* OUTPUT chi lay duoc cot cua BANG DICH, khong lay duoc s.k. Suy k lai
       qua PALLET: moi phieu dung mot pallet rieng (#pal danh so 1-1 theo
       pallet), nen phep noi nay la 1-1.
       Cach cu — OUTPUT doc_no vao cot k roi cat 2 ky tu cuoi — sai o cho co
       ban: k la int, nhet 'NG-0303-01' vao la loi doi kieu ngay tai INSERT,
       va k con la PRIMARY KEY nen khong nhan NULL. */
    UPDATE  m SET m.k = pal.k
    FROM    #made m
    JOIN    #pal  pal ON pal.pallet_db = m.pallet_db;

    IF EXISTS (SELECT 1 FROM #made WHERE k IS NULL)
    BEGIN
        ROLLBACK;
        PRINT N'DUNG: khong suy lai duoc so tinh huong tu pallet.';
        RETURN;
    END

    SELECT @n = COUNT(*) FROM #made;
    PRINT N'   tao ' + CAST(@n AS nvarchar(10)) + N' phieu';

    /* ===== 6. MUC PHAM VI ============================================= */
    INSERT INTO wms.ng_inspection_items
        (ng_id, scope, pallet_id, box_id, box_line_id, code, qty_affected, note,
         is_deleted, created_at, created_by)
    SELECT  m.ng_id,
            CASE WHEN s.k % 3 = 0 THEN N'pallet'
                 WHEN s.k % 3 = 1 THEN N'box'
                 ELSE N'serial' END,
            m.pallet_db, NULL, NULL,
            CASE WHEN s.k % 3 = 0 THEN pal.pallet_code
                 WHEN s.k % 3 = 1 THEN N'BOX-' + CAST(s.k AS nvarchar(2)) + N'-01'
                 ELSE N'SN' + @tok + RIGHT(N'0' + CAST(s.k AS nvarchar(2)), 2) END,
            CASE WHEN s.k % 3 = 0 THEN 1 ELSE s.k * 2 END,
            N'[dummy_ng] muc pham vi',
            0, DATEADD(HOUR, -40, SYSDATETIME()), @Me
    FROM        #made m
    JOIN        #spec s   ON s.k = m.k
    JOIN        #pal  pal ON pal.k = m.k;
    PRINT N'   tao ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' muc pham vi';

    /* ===== 7. NHAT KY TUNG LUOT ======================================= */
    /* Man chi tiet (ca Web va PDA) dung bang NAY de dung so do cac vong, nen
       nhat ky phai KHOP voi trang thai o header. Thieu dong la so do hien
       thieu vong, du header noi review_round = 2. */
    CREATE TABLE #appr
    (
        k int, seq int, step nvarchar(20), action nvarchar(20),
        has_plan bit, cmt nvarchar(200), h int
    );

    INSERT INTO #appr (k, seq, step, action, has_plan, cmt, h) VALUES
    -- 2: moi duyet
    ( 2,1,N'leader',N'submit',0,N'da xem hien truong',36),
    -- 3: bo OQC -> vao thang FA
    ( 3,1,N'leader',N'submit',0,N'da xem hien truong',36),
    -- 4: OQC danh NG
    ( 4,1,N'leader',N'submit',0,N'da xem hien truong',36),
    ( 4,2,N'oqc',   N'ng',    0,N'con vet mop o canh thung, khong dat',10),
    -- 5: OQC NG -> FA xong -> cho OQC lai
    ( 5,1,N'leader',N'submit',0,N'da xem hien truong',36),
    ( 5,2,N'oqc',   N'ng',    0,N'con vet mop o canh thung, khong dat',24),
    ( 5,3,N'fa_fix',N'done',  1,N'da xu ly xong, moi OQC danh gia lai',14),
    -- 6: them mot vong NG nua
    ( 6,1,N'leader',N'submit',0,N'da xem hien truong',36),
    ( 6,2,N'oqc',   N'ng',    0,N'con vet mop o canh thung, khong dat',28),
    ( 6,3,N'fa_fix',N'done',  1,N'da xu ly xong, moi OQC danh gia lai',20),
    ( 6,4,N'oqc',   N'ng',    0,N'van con vet, chua dat',10),
    -- 7: OQC OK ngay lan dau -> dong
    ( 7,1,N'leader',N'submit',0,N'da xem hien truong',36),
    ( 7,2,N'oqc',   N'ok',    0,N'ngoai quan dat, cho xuat',10),
    -- 8: lap 1 vong roi OQC OK
    ( 8,1,N'leader',N'submit',0,N'da xem hien truong',36),
    ( 8,2,N'oqc',   N'ng',    0,N'con vet mop o canh thung, khong dat',28),
    ( 8,3,N'fa_fix',N'done',  1,N'da xu ly xong, moi OQC danh gia lai',14),
    ( 8,4,N'oqc',   N'ok',    0,N'da xu ly dat, cho xuat',10),
    -- 9: bo OQC, FA xac nhan la dong
    ( 9,1,N'leader',N'submit',0,N'da xem hien truong',36),
    ( 9,2,N'fa_fix',N'done',  1,N'da bo sung du so luong',14),
    -- 10: huy
    (10,1,N'leader',N'cancel',0,N'lap sai pallet, huy phieu',36);

    INSERT INTO wms.ng_inspection_approvals
        (ng_id, step, action, resolution, comment, acted_by, acted_at)
    SELECT  m.ng_id, a.step, a.action,
            IIF(a.has_plan = 1,
                N'[dummy_ng] Da thay toan bo thung bao bi mop va dan lai tem; '
              + N'kiem lai so luong du ' + CAST(a.k * 12 AS nvarchar(10)) + N' pcs.', NULL),
            N'[dummy_ng] ' + a.cmt,
            CASE a.step WHEN N'leader' THEN N'Vu Thi F (Leader SCS)'
                        WHEN N'oqc'    THEN N'Dang Thi G (OQC)'
                        ELSE N'Pham Van C (FA)' END,
            DATEADD(HOUR, -a.h, SYSDATETIME())
    FROM        #appr a
    JOIN        #made m ON m.k = a.k
    ORDER   BY a.k, a.seq;
    PRINT N'   tao ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong nhat ky';

    /* ===== 8. DONG DAU 'ng' LEN PALLET CUA PHIEU DANG MO ============== */
    /* Chi phieu dang mo. Phieu draft va cancelled chua bao gio qua buoc
       leader nen khong co dau; phieu finalized thi ung dung da hoan nguyen
       roi, nen de nguyen dau cu. */
    UPDATE  p
    SET     p.inspection_status = N'ng',
            p.updated_at = SYSDATETIME(), p.updated_by = @Me
    FROM        wms.pallets p
    JOIN        #made m ON m.pallet_db = p.id
    JOIN        #spec s ON s.k = m.k
    WHERE   s.stamp = 1 AND p.is_deleted = 0;
    PRINT N'   dong dau ng len ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' pallet';

    COMMIT;
    PRINT N'';
    PRINT N'=== Tao xong. ===';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT N'';
    PRINT N'LOI - da rollback, khong ghi gi:';
    PRINT N'  ' + ERROR_MESSAGE();
    PRINT N'  (dong ' + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
END CATCH
GO


/* ========================================================================
   9. KIEM CHUNG
   ======================================================================== */
PRINT N'';
PRINT N'--- 5. Kiem chung ---';
GO

SELECT  n.doc_no                AS [SoPhieu],
        n.doc_status            AS [TrangThai],
        n.current_step          AS [Buoc],
        n.oqc_status            AS [OQC],
        n.fa_status             AS [FA],
        n.fa_result             AS [FaResult],
        n.review_round          AS [Vong],
        RTRIM(p.pallet_id)      AS [PalletID],
        p.inspection_status     AS [DauPallet],
        n.pallet_status_before  AS [DauTruocNG],
        (SELECT COUNT(*) FROM wms.ng_inspection_approvals a WHERE a.ng_id = n.id) AS [SoLuot],
        n.description           AS [TinhHuong]
FROM        wms.ng_inspections n
LEFT JOIN   wms.pallets p ON p.id = n.lot_id
WHERE   n.created_by = N'dummy_ng'
ORDER   BY n.doc_no;
GO

PRINT N'';
PRINT N'-> FaResult phai NULL o MOI dong: luong moi khong ghi cot do nua';
PRINT N'   (CHECK ck_ngi_fa_result chi cho NULL/ok/ng).';
PRINT N'-> Buoc chi duoc la: created | oqc_confirm | fa_fix | done.';
PRINT N'   Con fa_confirm hay scs_finalize = dummy cu chua xoa het.';
PRINT N'-> DauPallet = ng dung o cac phieu in_review; phieu finalized/draft/';
PRINT N'   cancelled thi phai la dau binh thuong (pass / not_inspected / ...).';
PRINT N'';
PRINT N'XOA HAN: mo lai script, dat @OnlyCleanup = 1 roi chay.';
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
