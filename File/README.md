/* ============================================================================
   LUỒNG NG MỚI — chuyển phiếu đang kẹt ở bước đã bỏ
   ----------------------------------------------------------------------------
   Vì sao: từ 03/12 bước "FA kết luận OK/NG" (current_step = 'fa_confirm') bị
   bỏ, endpoint fa-confirm cũng bỏ. Phiếu nào ĐANG đứng ở bước đó sau khi deploy
   sẽ KHÔNG CÒN NÚT NÀO đẩy đi được — kẹt vĩnh viễn, và pallet của nó cũng kẹt
   ở inspection_status = 'ng' nên không xuất được.

   Script chuyển chúng sang 'fa_fix' (FA xử lý rồi xác nhận) — đúng bước mà
   luồng mới dành cho FA.

   MẶC ĐỊNH CHỈ XEM, KHÔNG GHI. Đặt @Apply = 1 mới ghi.

   Mục 3 còn liệt kê dữ liệu cũ bị ảnh hưởng bởi thay đổi thứ hai: phiếu đã
   đóng mà pallet_status_before khác 'pass'. Những pallet đó trước đây bị trả
   về 'pass' cố định; từ nay phiếu mới sẽ hoàn nguyên đúng trạng thái cũ.
   Script KHÔNG tự sửa ngược dữ liệu cũ — chỉ cho thấy phạm vi, vì không biết
   được pallet đó từ lúc ấy tới giờ đã qua những gì.

   Chạy trên DEV. Sai database thì script tự dừng.
   ========================================================================== */

SET NOCOUNT ON;
GO

IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay co the GHI DU LIEU, chi chay tren _DEV. Dang o [%s].',
              16, 1, DB_NAME());
    SET NOEXEC ON;
END
GO

PRINT N'=== Database: ' + DB_NAME() + N' ===';
GO


/* ========================================================================
   MUC 1 — Phieu dang o buoc da bo
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 1: Phieu dang current_step = fa_confirm (se bi ket)';
GO

SELECT  n.id                  AS [Id],
        n.doc_no              AS [SoPhieu],
        n.doc_status           AS [TrangThai],
        n.current_step         AS [BuocHienTai],
        n.oqc_status           AS [OQC],
        n.fa_status            AS [FA],
        n.fa_result            AS [KetLuanFA],
        n.review_round         AS [Vong],
        -- pallet_code KHONG phai cot cua ng_inspections (bang chi co 37 cot,
        -- khong co pallet_code / model / category_code) — phai lay tu
        -- wms.pallets qua lot_id.
        RTRIM(p.pallet_id)     AS [PalletID],
        p.inspection_status    AS [DauPallet],
        n.pallet_status_before AS [DauTruocKhiNG]
FROM        wms.ng_inspections n
LEFT JOIN   wms.pallets p ON p.id = n.lot_id AND p.is_deleted = 0
WHERE   n.is_deleted = 0
  AND   n.current_step = N'fa_confirm'
  AND   n.doc_status NOT IN (N'finalized', N'cancelled')
ORDER   BY n.id;
GO

PRINT N'   -> Rong = khong co phieu nao bi ket, khong phai chay muc 2.';
GO


/* ========================================================================
   MUC 2 — Chuyen sang fa_fix
   ------------------------------------------------------------------------
   Vi sao chuyen sang fa_fix chu khong phai oqc_confirm:
     • oqc_status = 'ng'      -> OQC da ket luan khong dat, FA PHAI xu ly. fa_fix.
     • oqc_status = 'ok'      -> luong CU day xuong bat FA ket luan; luong MOI
                                 thi OQC noi OK la dong phieu. Nhung script
                                 KHONG tu dong phieu ho OQC: dong phieu keo theo
                                 hoan nguyen pallet va ghi finalized_by, tuc
                                 quyet dinh nghiep vu. Day sang fa_fix de FA xac
                                 nhan roi OQC danh gia lai mot luot — cham hon
                                 mot buoc nhung khong ai bi ghi ten vao mot
                                 quyet dinh ho chua bam.
     • oqc_status = 'skipped' -> loai bo OQC, FA xu ly roi xac nhan la dong. fa_fix.
   Ca ba truong hop deu la fa_fix, nen khong can CASE.
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 2: Chuyen fa_confirm -> fa_fix';
GO

DECLARE @Apply bit = 0;        -- <<< dat 1 de GHI THAT
DECLARE @n int;

SELECT  @n = COUNT(*)
FROM    wms.ng_inspections
WHERE   is_deleted = 0
  AND   current_step = N'fa_confirm'
  AND   doc_status NOT IN (N'finalized', N'cancelled');

PRINT N'   So phieu se chuyen: ' + CAST(@n AS nvarchar(10));

IF @Apply = 0
BEGIN
    PRINT N'   @Apply = 0 -> CHI XEM, khong ghi gi.';
    PRINT N'   Dat @Apply = 1 roi chay lai de ghi.';
END
ELSE IF @n = 0
    PRINT N'   Khong co phieu nao -> khong ghi gi.';
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRAN;

        UPDATE  wms.ng_inspections
        SET     current_step = N'fa_fix',
                updated_at   = SYSDATETIME(),
                updated_by   = N'ng-flow-migrate'
        WHERE   is_deleted = 0
          AND   current_step = N'fa_confirm'
          AND   doc_status NOT IN (N'finalized', N'cancelled');

        PRINT N'   DA CHUYEN ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' phieu.';

        /* Nhat ky: de nguoi doc phieu biet vi sao buoc nhay, chu khong tuong
           ai do bam. step = 'fa_fix' / action = 'migrate' — action nay KHONG
           trung voi action nao ma giao dien sinh ra (submit/cancel/ok/ng/done),
           nen cac switch hien thi roi vao nhanh mac dinh va khong hien sai. */
        INSERT INTO wms.ng_inspection_approvals
            (ng_id, step, action, resolution, comment, acted_by, acted_at)
        SELECT  n.id, N'fa_fix', N'migrate', NULL,
                N'Buoc "FA ket luan OK/NG" da bo 03/12; phieu duoc chuyen sang buoc FA xu ly.',
                N'ng-flow-migrate', SYSDATETIME()
        FROM    wms.ng_inspections n
        WHERE   n.is_deleted = 0
          AND   n.current_step = N'fa_fix'
          AND   n.doc_status NOT IN (N'finalized', N'cancelled')
          AND   NOT EXISTS (SELECT 1 FROM wms.ng_inspection_approvals a
                            WHERE a.ng_id = n.id AND a.action = N'migrate');

        PRINT N'   Ghi ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong nhat ky.';

        COMMIT;
        PRINT N'   Xong, da commit.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        PRINT N'   LOI - da rollback, khong ghi gi:';
        PRINT N'     ' + ERROR_MESSAGE() + N' (dong '
            + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
    END CATCH
END
GO


/* ========================================================================
   MUC 3 — CHI DOC: pham vi anh huong cua viec hoan nguyen dau pallet
   ------------------------------------------------------------------------
   Tu 03/12 phieu dong se tra pallet ve DUNG pallet_status_before thay vi
   'pass' co dinh. Muc nay cho thay da co bao nhieu pallet tung bi doi nghia
   boi hanh vi cu — de biet co can ra soat tay hay khong.
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 3 (chi doc): phieu DA DONG ma dau truoc khi NG khac pass';
GO

SELECT  n.pallet_status_before AS [DauTruocKhiNG],
        COUNT(*)               AS [SoPhieu],
        MIN(n.finalized_at)    AS [SomNhat],
        MAX(n.finalized_at)    AS [MuonNhat]
FROM    wms.ng_inspections n
WHERE   n.is_deleted = 0
  AND   n.doc_status = N'finalized'
  AND   ISNULL(n.pallet_status_before, N'') NOT IN (N'', N'pass')
GROUP   BY n.pallet_status_before
ORDER   BY [SoPhieu] DESC;
GO

PRINT N'   -> Rong = hanh vi cu chua lam sai pallet nao, khong phai ra soat.';
PRINT N'   -> Co dong inspection_exempt = tung co pallet mien kiem bi doi thanh';
PRINT N'      pass. Nhung pallet do trong wms.pallets co the da doi tiep tu luc';
PRINT N'      ay, nen script KHONG tu sua nguoc.';
GO


/* ========================================================================
   MUC 4 — CHI DOC: con phieu nao o buoc la khong?
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 4 (chi doc): phan bo current_step cua phieu dang mo';
GO

SELECT  n.current_step AS [Buoc],
        n.oqc_status   AS [OQC],
        COUNT(*)       AS [SoPhieu]
FROM    wms.ng_inspections n
WHERE   n.is_deleted = 0
  AND   n.doc_status NOT IN (N'finalized', N'cancelled')
GROUP   BY n.current_step, n.oqc_status
ORDER   BY [SoPhieu] DESC;
GO

PRINT N'   -> Buoc hop le cua luong moi: created | oqc_confirm | fa_fix.';
PRINT N'      Con dong fa_confirm nao = muc 2 chua chay (hoac chay voi @Apply = 0).';
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
