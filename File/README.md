/* ============================================================================
   TAO 1 PHIEU HANG BAT THUONG O TRANG THAI NHAP
   ----------------------------------------------------------------------------
   Dung de thu luong tu dau: bam Duyet tren phieu nay -> he thong doi pallet
   sang NG va GUI MAIL cho OQC + FA. Duyet xong la phieu khong con nhap nua,
   nen chay lai script de co phieu moi.

   MOI LAN CHAY TAO THEM MOT PHIEU (so phieu tu tang), khong xoa phieu cu.
   Dau phan biet: created_by = N'dummy_ng' — dung dau voi dummy_ng_luong_moi.sql,
   nen phan don cua script do xoa duoc ca cac phieu tao o day.

   Pallet: lay PALLET THAT dang co trong kho, chua bi phieu NG nao giu. Phieu
   nhap KHONG dong dau NG len pallet (dung nhu ung dung: dau chi dong khi
   Leader duyet), nen script nay khong doi gi cua pallet.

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

DECLARE @Me nvarchar(100) = N'dummy_ng';
DECLARE @pallet bigint, @code nvarchar(50), @ty nvarchar(30), @doc nvarchar(50), @id bigint;

BEGIN TRY
    BEGIN TRAN;

    /* --- loai loi --------------------------------------------------- */
    /* Uu tien loai CAN OQC: phieu nhap sinh ra de thu luong day du
       OQC -> FA -> OQC. Loai bo OQC se bo mat hai buoc do. */
    SELECT TOP 1 @ty = code FROM master.ng_types
     WHERE is_deleted = 0 AND is_active = 1 AND requires_oqc = 1
     ORDER BY sort_order, code;

    IF @ty IS NULL
        SELECT TOP 1 @ty = code FROM master.ng_types
         WHERE is_deleted = 0 AND is_active = 1
         ORDER BY sort_order, code;

    IF @ty IS NULL
    BEGIN
        ROLLBACK;
        PRINT N'DUNG: master.ng_types khong co loai loi nao dang bat.';
        RETURN;
    END

    /* --- pallet ------------------------------------------------------ */
    SELECT TOP 1 @pallet = p.id, @code = RTRIM(p.pallet_id)
    FROM        wms.pallets p
    JOIN        master.locators loc ON loc.id = p.locator_id
    WHERE   p.is_deleted = 0
      AND   p.inspection_status <> N'ng'
      AND   NOT EXISTS (SELECT 1 FROM wms.ng_inspections n
                        WHERE n.lot_id = p.id AND n.is_deleted = 0)
    ORDER   BY p.id;

    IF @pallet IS NULL
    BEGIN
        ROLLBACK;
        PRINT N'DUNG: khong con pallet nao du dieu kien (chua xoa, CON VI TRI,';
        PRINT N'      dau khac ng, chua bi phieu NG nao giu).';
        PRINT N'      Xoa bot phieu dummy cu: chay dummy_ng_luong_moi.sql voi';
        PRINT N'      @OnlyCleanup = 1.';
        RETURN;
    END

    /* --- so phieu ----------------------------------------------------- */
    /* Dem theo tien to cua HOM NAY roi + 1. Dung MAX(doc_no) toan bang se
       dem ca phieu cua ngay khac va co the nhay so. */
    DECLARE @pre nvarchar(20) = N'NG-NHAP-' + CONVERT(nvarchar(8), GETDATE(), 112) + N'-';
    DECLARE @seq int;

    SELECT  @seq = ISNULL(MAX(TRY_CAST(RIGHT(doc_no, 3) AS int)), 0) + 1
    FROM    wms.ng_inspections
    WHERE   doc_no LIKE @pre + N'%';

    SET @doc = @pre + RIGHT(N'00' + CAST(@seq AS nvarchar(3)), 3);

    /* --- phieu -------------------------------------------------------- */
    /* Trang thai NHAP dung nghia: moi cot cua cac buoc sau deu de nguyen gia
       tri khoi tao, pallet_status_before = NULL (chua dong dau), review_round
       = 1. Dien san bat cu thu gi cua buoc sau la phieu khong con la nhap. */
    INSERT INTO wms.ng_inspections
        (doc_no, lot_id, ng_type, description, discovered_at,
         doc_status, current_step,
         leader_status, fa_status, fa_result, oqc_status, resolution,
         review_round, pallet_status_before,
         is_deleted, created_at, created_by, updated_at, updated_by)
    VALUES
        (@doc, @pallet, @ty,
         N'[dummy_ng] Phieu nhap de thu luong — bam Duyet de he thong doi pallet sang NG va gui mail cho OQC va FA.',
         DATEADD(HOUR, -2, SYSDATETIME()),
         N'draft', N'created',
         N'pending', N'pending', NULL, N'pending', N'pending',
         1, NULL,
         0, SYSDATETIME(), @Me, SYSDATETIME(), @Me);

    SET @id = CAST(SCOPE_IDENTITY() AS bigint);

    /* --- mot muc pham vi --------------------------------------------- */
    INSERT INTO wms.ng_inspection_items
        (ng_id, scope, pallet_id, box_id, box_line_id, code, qty_affected, note,
         is_deleted, created_at, created_by)
    VALUES
        (@id, N'pallet', @pallet, NULL, NULL, @code, 1,
         N'[dummy_ng] muc pham vi', 0, SYSDATETIME(), @Me);

    COMMIT;

    PRINT N'';
    PRINT N'=== Da tao phieu nhap ===';
    PRINT N'   So phieu : ' + @doc;
    PRINT N'   Pallet   : ' + @code;
    PRINT N'   Loai loi : ' + @ty;
    PRINT N'';
    PRINT N'-> Vao man Hang bat thuong, mo phieu nay va bam Duyet.';
    PRINT N'   Luc do pallet moi chuyen sang NG va mail moi duoc gui.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT N'';
    PRINT N'LOI - da rollback, khong ghi gi:';
    PRINT N'  ' + ERROR_MESSAGE();
    PRINT N'  (dong ' + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
END CATCH
GO

/* --- xac nhan ---------------------------------------------------------- */
SELECT  n.doc_no            AS [SoPhieu],
        n.doc_status        AS [TrangThai],
        n.current_step      AS [Buoc],
        RTRIM(p.pallet_id)  AS [PalletID],
        p.inspection_status AS [DauPallet],
        n.ng_type           AS [LoaiLoi],
        n.created_at        AS [TaoLuc]
FROM        wms.ng_inspections n
LEFT JOIN   wms.pallets p ON p.id = n.lot_id
WHERE   n.created_by = N'dummy_ng'
  AND   n.doc_status = N'draft'
  AND   n.is_deleted = 0
ORDER   BY n.id DESC;
GO

PRINT N'';
PRINT N'-> DauPallet phai KHAC ng: phieu nhap chua dong dau len pallet.';
GO

SET NOEXEC OFF;
PRINT N'=== Xong ===';
GO
