/* ============================================================================
   CHUP SERIAL TAI THOI DIEM GIAO HANG CHO FA
   ----------------------------------------------------------------------------
   Tao bang  wms.fa_back_move_serials.

   VI SAO CAN BANG NAY
   -------------------
   Chot 23/12: "sau khi FA giao lai cho SCS thi can verify serial, bat buoc phai
   khop voi serial ban dau, khong co truong hop chuyen doi".

   Luong TNTX co so serial (wms.return_instruction_serials) nen doi chieu duoc.
   Luong DUNG XUAT khong co so nao: wms.fa_back_moves chi ghi model + qty.
   Khong co ban chup thi phep so phai lay tam noi dung cac pallet DA GIAO lam
   "ban goc", va cach do co hai lo:

     a. FA tra tren CHINH ma pallet da muon -> tap goc chua chinh no -> moi
        serial deu "hop le". Trao mot serial trong cung mot ma pallet KHONG bi
        bat. Day la truong hop PHO BIEN NHAT.
     b. Phep so dua vao viec pallet da giao CON GIU box_lines cua no — mot gia
        dinh, khong co gi bao ve.

   Bang nay dong ca hai lo: no ghi lai DUNG nhung serial da di sang FA, tai
   dung thoi diem di, va khong doi ve sau.

   ----------------------------------------------------------------------------
   AN TOAN
   - CHI CHAY TREN CSDL _DEV. Ngoai _DEV la dung han, khong chay dong nao.
   - @WhatIf = 1 (MAC DINH): chi IN RA se lam gi, KHONG ghi mot dong nao.
   - Chay lai duoc nhieu lan: bang da co thi bo qua.
   - KHONG dung toi bang nao san co. Chi THEM mot bang moi.

   ⚠ DU LIEU CU: cac phieu da giao hang cho FA TRUOC khi chay script nay se
     KHONG co ban chup. Tang nghiep vu (FaReturnGate) xu ly viec do bang cach
     QUAY VE cach so cu khi phieu khong co dong chup nao — de khong chan oan
     hang dang o FA. Nghia la cac phieu cu van con hai lo (a) va (b) o tren.
     Muon het han thi phai thu hoi het hang dang o FA roi giao lai.
   ========================================================================== */

SET NOCOUNT ON;

/* --- Guard _DEV ------------------------------------------------------------
   RAISERROR KHONG nhan loi goi ham lam tham so thay the (Msg 102), nen phai
   gan DB_NAME() vao bien truoc.                                              */
DECLARE @db sysname = DB_NAME();

IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay chi duoc chay tren CSDL _DEV. Dang o [%s].',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

/* Bien khong song qua GO -> cau hinh di qua bang tam.

   ⚠ TEN RIENG cho script nay, KHONG dung #cfg.
   Ba script khac cung dung #cfg voi CAC COT KHAC NHAU:
       muon_pallet_dev_de_test.sql       #cfg (Buoc, DocNo, ...)
       test_verify_serial_fa_tra_ve.sql  #cfg (WhatIf, Don, Tag)
   Bang tam song het PHIEN lam viec, nen chay script nay sau mot trong hai
   script do la dung "Invalid column name" — DUNG LOI DA XAY RA 23/12.

   ⚠ Va DROP phai o BATCH RIENG. SQL Server BIEN DICH CA BATCH TRUOC KHI CHAY:
   neu bang tam dang ton tai voi cot khac thi cau INSERT bi doi chieu voi bang
   CU ngay luc bien dich -> ca batch hong -> cau DROP KHONG BAO GIO CHAY, va
   batch sau cung hong theo. Dat DROP cung batch voi CREATE la vo dung.        */
IF OBJECT_ID('tempdb..#cfg_fabms') IS NOT NULL DROP TABLE #cfg_fabms;
GO

CREATE TABLE #cfg_fabms (WhatIf bit NOT NULL);
INSERT INTO #cfg_fabms (WhatIf) VALUES (1);     -- <<< DAT 0 DE CHAY THAT
GO

DECLARE @WhatIf bit = (SELECT TOP 1 WhatIf FROM #cfg_fabms);

PRINT N'=== CHUP SERIAL LUC GIAO CHO FA ===';
PRINT N'CSDL: ' + DB_NAME();
PRINT N'Che do: ' + CASE WHEN @WhatIf = 1
                         THEN N'@WhatIf = 1 — CHI IN, KHONG GHI'
                         ELSE N'@WhatIf = 0 — GHI THAT' END;
PRINT N'';

IF OBJECT_ID('wms.fa_back_move_serials') IS NOT NULL
BEGIN
    PRINT N'   wms.fa_back_move_serials DA CO SAN -> bo qua.';
    PRINT N'';
    PRINT N'--- So dong dang co ---';
    SELECT COUNT(*)                        AS [Tong dong],
           COUNT(DISTINCT back_doc_id)     AS [So phieu co ban chup]
    FROM   wms.fa_back_move_serials;
END
ELSE IF @WhatIf = 1
BEGIN
    PRINT N'   [WhatIf] SE TAO wms.fa_back_move_serials:';
    PRINT N'            id, back_doc_id, round, pallet_id, lot_no,';
    PRINT N'            serial_no, model, created_at, created_by';
    PRINT N'            + pk, fk ve wms.fa_back_docs, ck serial khong rong';
    PRINT N'            + UNIQUE (back_doc_id, serial_no)';
    PRINT N'';
    PRINT N'   Dat @WhatIf = 0 (dong INSERT INTO #cfg o tren) de chay that.';
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        CREATE TABLE wms.fa_back_move_serials
        (
            id           bigint        IDENTITY(1,1) NOT NULL,

            back_doc_id  bigint        NOT NULL,

            /* Lan de nghi ma serial nay DI SANG FA LAN DAU. Chi de truy vet:
               phep verify chi can "co trong tap cua phieu hay khong", khong
               quan tam lan nao. Xem ghi chu o UNIQUE index ben duoi.           */
            round        int           NOT NULL,

            /* Pallet da mang serial nay sang FA. KHONG dat FK: bang nay song
               lau hon pallet (pallet co the bi tach / gop sau do) — cung ly do
               voi wms.fa_back_moves.                                           */
            pallet_id    bigint        NULL,
            lot_no       nvarchar(20)  NULL,

            serial_no    nvarchar(100) NOT NULL,
            model        nvarchar(50)  NULL,

            created_at   datetime2     NOT NULL
                CONSTRAINT df_fabms_at DEFAULT (SYSDATETIME()),
            created_by   nvarchar(100) NULL,

            CONSTRAINT pk_fa_back_move_serials PRIMARY KEY CLUSTERED (id),

            CONSTRAINT fk_fabms_doc FOREIGN KEY (back_doc_id)
                REFERENCES wms.fa_back_docs (id),

            CONSTRAINT ck_fabms_serial CHECK (LEN(LTRIM(RTRIM(serial_no))) > 0)
        );

        /* MOT serial chi ghi MOT LAN cho moi phieu.
           Vi sao khong (back_doc_id, round, serial_no): FA co the muon lai dung
           pallet do o lan sau; khi do dong chup thu hai khong them thong tin gi
           cho phep verify (van la "serial nay thuoc phieu nay") ma chi lam bang
           phinh ra. Doi lai, cot `round` giu lan DAU TIEN.
           Chi muc nay cung la chot cuoi: tang nghiep vu da loc NOT EXISTS roi,
           nhung neu co duong nao khac ghi vao thi day chan.                    */
        CREATE UNIQUE INDEX ux_fabms_doc_serial
            ON wms.fa_back_move_serials (back_doc_id, serial_no);

        PRINT N'   DA TAO wms.fa_back_move_serials.';

        COMMIT TRANSACTION;
        PRINT N'';
        PRINT N'=== DA COMMIT ===';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        PRINT N'';
        PRINT N'!!! LOI — DA ROLLBACK, CSDL giu nguyen nhu truoc khi chay !!!';
        PRINT N'    ' + ERROR_MESSAGE();
        PRINT N'    (dong ' + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
        THROW;
    END CATCH
END

PRINT N'';
PRINT N'--- Phieu dung xuat DA giao hang cho FA ma CHUA co ban chup ---';
PRINT N'   (nhung phieu nay van dung cach so cu -> con hai lo o dau script)';

IF OBJECT_ID('wms.fa_back_move_serials') IS NULL
    PRINT N'   [WhatIf] Chua tao bang nen chua doi chieu duoc.';
ELSE
    SELECT  f.id              AS [back_doc_id],
            d.doc_no          AS [So phieu],
            d.doc_status      AS [Trang thai],
            COUNT(m.id)       AS [So dong giao/lay],
            SUM(m.qty)        AS [Tong SL]
    FROM    wms.fa_back_docs    f
    JOIN    wms.stop_shipments  d ON d.id = f.source_id AND d.is_deleted = 0
    JOIN    wms.fa_back_moves   m ON m.back_doc_id = f.id
                                AND m.kind IN (N'handover', N'pickup')
    WHERE   f.source_type = N'stop_shipment'
      AND   f.is_deleted  = 0
      AND   NOT EXISTS (SELECT 1 FROM wms.fa_back_move_serials s
                        WHERE s.back_doc_id = f.id)
    GROUP BY f.id, d.doc_no, d.doc_status
    ORDER BY f.id;

PRINT N'';
PRINT N'=== Het ===';
GO

SET NOEXEC OFF;
