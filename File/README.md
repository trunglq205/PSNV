/* ============================================================================
   BUOC 1 — GOP HAI LUONG BACK LAM MOT
   ----------------------------------------------------------------------------
   Dung 4 bang wms.fa_back_* dung chung cho CA HAI nguon:
       source_type = 'return_instruction'  -> hang Tam nhap tai xuat (rework)
       source_type = 'stop_shipment'       -> hang Stop shipment

   Chuyen du lieu luong back cu sang, roi XOA:
       - 3 bang  wms.return_back_lines / _rounds / _deliveries
       - toan bo cot back_* tren wms.return_instructions

   ----------------------------------------------------------------------------
   AN TOAN
   - CHI CHAY TREN CSDL _DEV. Ngoai _DEV la dung han, khong chay dong nao.
   - @WhatIf = 1 (MAC DINH): chi IN RA se lam gi, KHONG ghi mot dong nao.
     Doc ky ban in roi moi dat @WhatIf = 0 de chay that.
   - @WhatIf = 0: tao bang + chuyen du lieu + xoa, trong MOT transaction.
     Hong giua chung thi rollback sach, khong de lai trang thai nua voi.
   - Chay lai duoc nhieu lan: bang da co thi bo qua, cot da xoa thi bo qua.

   ⚠ THU TU CO CHU Y: chuyen du lieu TRUOC, xoa SAU. Va xoa rang buoc
     default/check cua cot back_* TRUOC khi xoa cot — DROP COLUMN that bai neu
     cot con default constraint, va ten constraint do la ten TU SINH khac nhau
     giua cac moi truong nen phai do theo CO T chu khong doan theo ten.
   ========================================================================== */

SET NOCOUNT ON;

DECLARE @WhatIf bit = 1;        -- <<< DAT 0 DE CHAY THAT

/* ---------------------------------------------------------------------------
   0. CHOT _DEV — script nay CO GHI va CO XOA
   --------------------------------------------------------------------------- */
DECLARE @db sysname = DB_NAME();
IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'Script nay GHI va XOA du lieu, chi chay tren CSDL _DEV. CSDL hien tai: %s', 16, 1, @db);
    SET NOEXEC ON;
END

PRINT N'CSDL: ' + @db;
PRINT N'Che do: ' + CASE WHEN @WhatIf = 1 THEN N'@WhatIf = 1 (CHI IN RA, khong ghi gi)'
                         ELSE N'@WhatIf = 0 (CHAY THAT)' END;
PRINT N'';

/* ---------------------------------------------------------------------------
   1. HIEN TRANG — se chuyen bao nhieu, se xoa nhung gi
   --------------------------------------------------------------------------- */
PRINT N'=== 1. Hien trang ===';

DECLARE @hasBackCols int =
    (SELECT COUNT(*) FROM sys.columns
     WHERE object_id = OBJECT_ID('wms.return_instructions') AND name LIKE 'back[_]%');

DECLARE @nDocs  int = 0, @nRounds int = 0, @nLines int = 0, @nDeliv int = 0;

/* ⚠ BOC sp_executesql CO LY DO, khong phai cho dep: batch khong co GO bind TEN
   COT luc COMPILE. De cau nay o dang SQL tran thi lan chay THU HAI — khi cot
   back_* da bi xoa — CA SCRIPT khong compile duoc va KHONG DONG NAO chay, ke ca
   phan in thong bao. Ten BANG thi co deferred name resolution nen khong can boc,
   vi vay cac cau doc 3 bang cu ben duoi de tran duoc.                          */
IF @hasBackCols > 0
    EXEC sp_executesql
        N'SELECT @n = COUNT(*) FROM wms.return_instructions WHERE back_status IS NOT NULL;',
        N'@n int OUTPUT', @n = @nDocs OUTPUT;

IF OBJECT_ID('wms.return_back_rounds')     IS NOT NULL SELECT @nRounds = COUNT(*) FROM wms.return_back_rounds;
IF OBJECT_ID('wms.return_back_lines')      IS NOT NULL SELECT @nLines  = COUNT(*) FROM wms.return_back_lines;
IF OBJECT_ID('wms.return_back_deliveries') IS NOT NULL SELECT @nDeliv  = COUNT(*) FROM wms.return_back_deliveries;

SELECT  @hasBackCols AS [So cot back_* con tren return_instructions],
        @nDocs       AS [Phieu co luong back],
        @nRounds     AS [Dong return_back_rounds],
        @nLines      AS [Dong return_back_lines],
        @nDeliv      AS [Dong return_back_deliveries];

PRINT N'';
PRINT N'--- Cot back_* se bi xoa ---';

SELECT  c.name                                   AS [Cot],
        t.name + CASE WHEN t.name LIKE N'%char%'
                      THEN N'(' + CASE WHEN c.max_length = -1 THEN N'max'
                                       ELSE CAST(c.max_length / 2 AS nvarchar(10)) END + N')'
                      ELSE N'' END               AS [Kieu],
        CASE WHEN c.is_nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END AS [Null],
        ISNULL(d.name, N'(khong co)')            AS [Default constraint]
FROM        sys.columns c
JOIN        sys.types   t ON t.user_type_id = c.user_type_id
LEFT JOIN   sys.default_constraints d ON d.parent_object_id = c.object_id
                                     AND d.parent_column_id = c.column_id
WHERE  c.object_id = OBJECT_ID('wms.return_instructions')
  AND  c.name LIKE 'back[_]%'
ORDER BY c.column_id;

PRINT N'';

/* ---------------------------------------------------------------------------
   2. TAO 4 BANG MOI
   --------------------------------------------------------------------------- */
PRINT N'=== 2. Tao 4 bang wms.fa_back_* ===';

IF @WhatIf = 1
BEGIN
    PRINT N'   [WhatIf] Se tao (neu chua co): fa_back_docs, fa_back_rounds,';
    PRINT N'            fa_back_lines, fa_back_moves.';
END
ELSE
BEGIN
BEGIN TRY
    BEGIN TRANSACTION;

    /* --- 2.1 fa_back_docs: MOT dong cho moi phieu goc co luong back --------
       Bang nay CHI giu quan he va so lan dang mo. Moc cua tung lan nam o
       fa_back_rounds.

       ⚠ KHAC HAN thiet ke cu, va day la ly do chinh cua lan gop: ban cu giu
       moc cua lan dang mo tren 16 cot back_* CUA return_instructions, con moc
       cua cac lan DA XONG o bang rounds — hai cho giu cung mot thu, phai co
       SyncRoundAsync chep qua lai moi lan ghi. Nay rounds la NGUON SU THAT DUY
       NHAT: trang thai cua lan dang mo doc bang JOIN round = current_round.
       SyncRoundAsync vi vay BIEN MAT, khong phai chuyen di cho khac.           */
    IF OBJECT_ID('wms.fa_back_docs') IS NULL
    BEGIN
        CREATE TABLE wms.fa_back_docs
        (
            id              bigint        IDENTITY(1,1) NOT NULL,

            /* 'return_instruction' = hang Tam nhap tai xuat (chi thi tai gia cong)
               'stop_shipment'      = hang Stop shipment (phieu OQC dung xuat)  */
            source_type     nvarchar(30)  NOT NULL,
            source_id       bigint        NOT NULL,

            /* Lan dang mo. 0 = chua de nghi lan nao.                          */
            current_round   int           NOT NULL
                CONSTRAINT df_fabd_round DEFAULT ((0)),

            is_deleted      bit           NOT NULL
                CONSTRAINT df_fabd_deleted DEFAULT ((0)),
            created_at      datetime2     NOT NULL
                CONSTRAINT df_fabd_created DEFAULT (SYSDATETIME()),
            created_by      nvarchar(100) NULL,
            updated_at      datetime2     NULL,
            updated_by      nvarchar(100) NULL,

            CONSTRAINT pk_fa_back_docs PRIMARY KEY CLUSTERED (id),

            CONSTRAINT ck_fabd_source CHECK (source_type IN
                (N'return_instruction', N'stop_shipment'))
        );

        /* Mot phieu goc chi co MOT dong back doc. Loc is_deleted de xoa mem
           roi tao lai duoc.                                                   */
        CREATE UNIQUE INDEX ux_fabd_source ON wms.fa_back_docs (source_type, source_id)
            WHERE is_deleted = 0;

        PRINT N'   DA TAO wms.fa_back_docs.';
    END
    ELSE PRINT N'   wms.fa_back_docs da co san.';

    /* --- 2.2 fa_back_rounds: MOT dong moi LAN de nghi ----------------------
       Nguon su that cua trang thai. Khong co cot asked_qty: tong SL da xin
       dem tu fa_back_lines. Nguyen tac #1 cua luong back — bang de nghi cu co
       total_qty luu san va NO DA LECH THAT.                                   */
    IF OBJECT_ID('wms.fa_back_rounds') IS NULL
    BEGIN
        CREATE TABLE wms.fa_back_rounds
        (
            id                  bigint        IDENTITY(1,1) NOT NULL,
            back_doc_id         bigint        NOT NULL,
            round               int           NOT NULL,

            /*  fa_requested   FA da de nghi, cho quan ly FA duyet
                fa_approved    QL FA da duyet, cho quan ly SCS duyet
                scs_approved   QL SCS da duyet -> WH duoc dua hang ra
                delivered      lan nay da xong (FA da nhan du SL da xin)
                cancelled      lan nay bi huy khi chua giao con nao             */
            status              nvarchar(20)  NOT NULL
                CONSTRAINT df_fabr_status DEFAULT (N'fa_requested'),

            note                nvarchar(500) NULL,

            requested_at        datetime2     NULL,
            requested_by        nvarchar(100) NULL,

            fa_approved_at      datetime2     NULL,
            fa_approved_by      nvarchar(100) NULL,
            fa_comment          nvarchar(500) NULL,

            scs_approved_at     datetime2     NULL,
            scs_approved_by     nvarchar(100) NULL,
            scs_comment         nvarchar(500) NULL,

            delivered_at        datetime2     NULL,
            delivered_by        nvarchar(100) NULL,

            cancelled_at        datetime2     NULL,
            cancelled_by        nvarchar(100) NULL,
            cancel_reason       nvarchar(500) NULL,

            /* Chot lech: FA scrap mot phan thi khong bao gio tra du. Thieu
               duong nay la phieu treo vinh vien va khong ai dam dong.          */
            closed_short_at     datetime2     NULL,
            closed_short_by     nvarchar(100) NULL,
            closed_short_reason nvarchar(500) NULL,

            CONSTRAINT pk_fa_back_rounds PRIMARY KEY CLUSTERED (id),

            CONSTRAINT fk_fabr_doc FOREIGN KEY (back_doc_id)
                REFERENCES wms.fa_back_docs (id),

            CONSTRAINT ck_fabr_status CHECK (status IN
                (N'fa_requested', N'fa_approved', N'scs_approved',
                 N'delivered', N'cancelled'))
        );

        CREATE UNIQUE INDEX ux_fabr_doc_round
            ON wms.fa_back_rounds (back_doc_id, round);

        PRINT N'   DA TAO wms.fa_back_rounds.';
    END
    ELSE PRINT N'   wms.fa_back_rounds da co san.';

    /* --- 2.3 fa_back_lines: model + SL FA xin, theo tung lan ---------------
       ⚠ UNIQUE phai GOM CA round. Ban cu la ux_rbl_doc_model(doc_id, model)
       va no chep dung cau "mot phieu mot luot back" vao chi muc: ngay nghiep
       vu cho de nghi nhieu lan, header ghi xong roi moi vo o dong — nua duong,
       va thong bao loi la loi chi muc chu khong phai loi nghiep vu.           */
    IF OBJECT_ID('wms.fa_back_lines') IS NULL
    BEGIN
        CREATE TABLE wms.fa_back_lines
        (
            id          bigint        IDENTITY(1,1) NOT NULL,
            back_doc_id bigint        NOT NULL,
            round       int           NOT NULL,
            model       nvarchar(50)  NOT NULL,
            req_qty     int           NOT NULL,

            created_at  datetime2     NOT NULL
                CONSTRAINT df_fabl_created DEFAULT (SYSDATETIME()),
            created_by  nvarchar(100) NULL,

            CONSTRAINT pk_fa_back_lines PRIMARY KEY CLUSTERED (id),

            CONSTRAINT fk_fabl_doc FOREIGN KEY (back_doc_id)
                REFERENCES wms.fa_back_docs (id),

            CONSTRAINT ck_fabl_qty CHECK (req_qty > 0)
        );

        CREATE UNIQUE INDEX ux_fabl_doc_round_model
            ON wms.fa_back_lines (back_doc_id, round, model);

        PRINT N'   DA TAO wms.fa_back_lines.';
    END
    ELSE PRINT N'   wms.fa_back_lines da co san.';

    /* --- 2.4 fa_back_moves: so giao / nhan --------------------------------
       MOT DONG MOI (luot, model). Pallet nhieu model thi nhieu dong — ban cu
       chi co serial_count khong co model nen khong tinh duoc so du theo model.

         handover  SCS WH dua pallet ra mot o thuoc khu Nhan hang
         pickup    FA den lay, pallet roi vi tri
         return    FA tra hang ve SCS

       SO DU theo model = SUM(qty) cua handover|pickup  -  SUM(qty) cua return.
       KHONG luu so du thanh cot — dem tu bang nay.                            */
    IF OBJECT_ID('wms.fa_back_moves') IS NULL
    BEGIN
        CREATE TABLE wms.fa_back_moves
        (
            id           bigint        IDENTITY(1,1) NOT NULL,
            back_doc_id  bigint        NOT NULL,
            round        int           NOT NULL,

            kind         nvarchar(20)  NOT NULL,

            /* pallet_id la KHOA CHINH cua wms.pallets (bigint), lot_no la ma
               12 chu so nguoi doc. Giu ca hai: bang nay song lau hon pallet,
               nen khong dat FK — cung ly do voi return_serial_mismatches.      */
            pallet_id    bigint        NULL,
            lot_no       nvarchar(20)  NULL,
            locator_code nvarchar(50)  NULL,

            model        nvarchar(50)  NULL,
            qty          int           NOT NULL
                CONSTRAINT df_fabm_qty DEFAULT ((0)),

            moved_at     datetime2     NOT NULL
                CONSTRAINT df_fabm_at DEFAULT (SYSDATETIME()),
            moved_by     nvarchar(100) NULL,

            CONSTRAINT pk_fa_back_moves PRIMARY KEY CLUSTERED (id),

            CONSTRAINT fk_fabm_doc FOREIGN KEY (back_doc_id)
                REFERENCES wms.fa_back_docs (id),

            CONSTRAINT ck_fabm_kind CHECK (kind IN
                (N'handover', N'pickup', N'return'))
        );

        CREATE INDEX ix_fabm_doc_round ON wms.fa_back_moves (back_doc_id, round);

        /* "Dang o FA" = co dong pickup ma chua co return. Cau EXISTS nay chay
           MOI LUOT QUET PALLET tren PDA, nen phai seek duoc theo pallet_id —
           dung bai hoc ix_ris_pallet cua so serial.                           */
        CREATE INDEX ix_fabm_pallet ON wms.fa_back_moves (pallet_id)
            WHERE pallet_id IS NOT NULL;

        PRINT N'   DA TAO wms.fa_back_moves.';
    END
    ELSE PRINT N'   wms.fa_back_moves da co san.';

    PRINT N'';

    /* -----------------------------------------------------------------------
       3. CHUYEN DU LIEU LUONG BACK CU SANG
       ----------------------------------------------------------------------- */
    PRINT N'=== 3. Chuyen du lieu cu ===';

    IF @hasBackCols > 0
    BEGIN
        /* ⚠ CA KHOI 3.1 - 3.3 BOC TRONG sp_executesql vi chung doc cot back_*.
           Ly do: xem ghi chu o muc 1. De SQL tran la script khong chay lai duoc
           lan hai. Chuoi ben trong phai NHAN DOI dau nhay don.                 */
        DECLARE @mig nvarchar(max) = N'
        /* 3.1 Moi phieu co back_status -> mot dong fa_back_docs */
        INSERT INTO wms.fa_back_docs (source_type, source_id, current_round, created_by)
        SELECT N''return_instruction'', d.id, ISNULL(d.back_round, 0), d.created_by
        FROM   wms.return_instructions d
        WHERE  d.back_status IS NOT NULL
          AND  NOT EXISTS (SELECT 1 FROM wms.fa_back_docs f
                           WHERE f.source_type = N''return_instruction''
                             AND f.source_id = d.id AND f.is_deleted = 0);

        PRINT N''   fa_back_docs: +'' + CAST(@@ROWCOUNT AS nvarchar(10)) + N'' dong.'';

        /* 3.2 Moc cua TUNG lan: bang rounds cu la nguon day du nhat.
               Trang thai cua lan DANG MO lay tu back_status; lan da xong thi
               suy ra tu moc (co delivered_at -> delivered, co cancelled_at ->
               cancelled, con lai -> buoc cuoi cung da di qua).                 */
        IF OBJECT_ID(''wms.return_back_rounds'') IS NOT NULL
        BEGIN
            INSERT INTO wms.fa_back_rounds
                (back_doc_id, round, status, note,
                 requested_at, requested_by, fa_approved_at, fa_approved_by, fa_comment,
                 scs_approved_at, scs_approved_by, scs_comment,
                 delivered_at, delivered_by, cancelled_at, cancelled_by, cancel_reason)
            SELECT f.id, r.round,
                   CASE WHEN r.round = f.current_round AND d.back_status IS NOT NULL
                             THEN d.back_status
                        WHEN r.cancelled_at IS NOT NULL THEN N''cancelled''
                        WHEN r.delivered_at IS NOT NULL THEN N''delivered''
                        WHEN r.scs_approved_at IS NOT NULL THEN N''scs_approved''
                        WHEN r.fa_approved_at  IS NOT NULL THEN N''fa_approved''
                        ELSE N''fa_requested'' END,
                   r.note,
                   r.requested_at, r.requested_by,
                   r.fa_approved_at, r.fa_approved_by, r.fa_comment,
                   r.scs_approved_at, r.scs_approved_by, r.scs_comment,
                   r.delivered_at, r.delivered_by,
                   r.cancelled_at, r.cancelled_by, r.cancel_reason
            FROM        wms.return_back_rounds   r
            JOIN        wms.fa_back_docs         f ON f.source_type = N''return_instruction''
                                                 AND f.source_id = r.doc_id
            JOIN        wms.return_instructions  d ON d.id = r.doc_id
            WHERE  NOT EXISTS (SELECT 1 FROM wms.fa_back_rounds x
                               WHERE x.back_doc_id = f.id AND x.round = r.round);

            PRINT N''   fa_back_rounds: +'' + CAST(@@ROWCOUNT AS nvarchar(10)) + N'' dong.'';
        END

        /* 3.3 Phieu co back_status ma KHONG co dong rounds nao (du lieu truoc
               ban danh so lan 12/11) -> dung mot dong lan 1 tu cot back_*.
               Khong co buoc nay thi nhung phieu do mat sach moc.               */
        INSERT INTO wms.fa_back_rounds
            (back_doc_id, round, status, note,
             requested_at, requested_by, fa_approved_at, fa_approved_by, fa_comment,
             scs_approved_at, scs_approved_by, scs_comment,
             delivered_at, delivered_by, cancelled_at, cancelled_by, cancel_reason)
        SELECT f.id, CASE WHEN f.current_round = 0 THEN 1 ELSE f.current_round END,
               d.back_status, d.back_note,
               d.back_requested_at, d.back_requested_by,
               d.back_approved_at, d.back_approved_by, d.back_fa_comment,
               d.back_scs_approved_at, d.back_scs_approved_by, d.back_scs_comment,
               d.back_delivered_at, d.back_delivered_by,
               d.back_cancelled_at, d.back_cancelled_by, d.back_cancel_reason
        FROM        wms.fa_back_docs        f
        JOIN        wms.return_instructions d ON d.id = f.source_id
        WHERE  f.source_type = N''return_instruction''
          AND  d.back_status IS NOT NULL
          AND  NOT EXISTS (SELECT 1 FROM wms.fa_back_rounds x WHERE x.back_doc_id = f.id);

        PRINT N''   fa_back_rounds (phieu khong co dong rounds): +''
              + CAST(@@ROWCOUNT AS nvarchar(10)) + N'' dong.'';
        ';

        EXEC sp_executesql @mig;

        /* 3.4 Dong de nghi — KHONG doc cot back_* nen de tran duoc */
        IF OBJECT_ID('wms.return_back_lines') IS NOT NULL
        BEGIN
            INSERT INTO wms.fa_back_lines
                (back_doc_id, round, model, req_qty, created_at, created_by)
            SELECT f.id, l.round, l.model, l.req_qty, l.created_at, l.created_by
            FROM        wms.return_back_lines l
            JOIN        wms.fa_back_docs      f ON f.source_type = N'return_instruction'
                                              AND f.source_id = l.doc_id
            WHERE  NOT EXISTS (SELECT 1 FROM wms.fa_back_lines x
                               WHERE x.back_doc_id = f.id AND x.round = l.round
                                 AND x.model = l.model);

            PRINT N'   fa_back_lines: +' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong.';
        END

        /* 3.5 So giao / nhan.
               Dong cu khong co model -> de NULL. So du theo model cua nhung
               phieu cu vi vay khong day du; chap nhan, day la du lieu test.    */
        IF OBJECT_ID('wms.return_back_deliveries') IS NOT NULL
        BEGIN
            INSERT INTO wms.fa_back_moves
                (back_doc_id, round, kind, pallet_id, lot_no, locator_code,
                 model, qty, moved_at, moved_by)
            SELECT f.id, v.round, v.kind, v.pallet_id, v.lot_no, v.locator_code,
                   NULL, ISNULL(v.serial_count, 0), v.delivered_at, v.delivered_by
            FROM        wms.return_back_deliveries v
            JOIN        wms.fa_back_docs           f ON f.source_type = N'return_instruction'
                                                   AND f.source_id = v.doc_id;

            PRINT N'   fa_back_moves: +' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong.';
        END
    END
    ELSE
        PRINT N'   Khong con cot back_* -> da chuyen tu luot truoc, bo qua.';

    PRINT N'';

    /* -----------------------------------------------------------------------
       4. XOA DO CU
       ----------------------------------------------------------------------- */
    PRINT N'=== 4. Xoa do cu ===';

    /* 4.1 Ba bang cu */
    IF OBJECT_ID('wms.return_back_deliveries') IS NOT NULL
    BEGIN DROP TABLE wms.return_back_deliveries; PRINT N'   DA XOA wms.return_back_deliveries.'; END

    IF OBJECT_ID('wms.return_back_lines') IS NOT NULL
    BEGIN DROP TABLE wms.return_back_lines; PRINT N'   DA XOA wms.return_back_lines.'; END

    IF OBJECT_ID('wms.return_back_rounds') IS NOT NULL
    BEGIN DROP TABLE wms.return_back_rounds; PRINT N'   DA XOA wms.return_back_rounds.'; END

    /* 4.2 Rang buoc tren cot back_* — PHAI xoa truoc cot.
           Do theo COT qua sys.default_constraints / sys.check_constraints,
           KHONG doan theo ten: ten tu sinh khac nhau giua cac moi truong.      */
    DECLARE @sql nvarchar(max) = N'';

    /* 4.2a INDEX co chua cot back_* — PHAI xoa truoc cot, neu khong DROP COLUMN
            that bai voi loi "is used in index". Luong back co index loc theo
            back_status / back_round cho man danh sach. Do theo COT qua
            sys.index_columns, khong doan theo ten.                             */
    SELECT @sql = @sql + N'DROP INDEX [' + i.name + N'] ON wms.return_instructions;'
                       + CHAR(13) + CHAR(10)
    FROM   sys.indexes i
    WHERE  i.object_id = OBJECT_ID('wms.return_instructions')
      AND  i.is_primary_key = 0
      AND  i.name IS NOT NULL
      AND  EXISTS (SELECT 1
                   FROM   sys.index_columns ic
                   JOIN   sys.columns c ON c.object_id = ic.object_id
                                       AND c.column_id = ic.column_id
                   WHERE  ic.object_id = i.object_id
                     AND  ic.index_id  = i.index_id
                     AND  c.name LIKE 'back[_]%');

    SELECT @sql = @sql + N'ALTER TABLE wms.return_instructions DROP CONSTRAINT ['
                       + d.name + N'];' + CHAR(13) + CHAR(10)
    FROM        sys.default_constraints d
    JOIN        sys.columns c ON c.object_id = d.parent_object_id
                            AND c.column_id = d.parent_column_id
    WHERE  d.parent_object_id = OBJECT_ID('wms.return_instructions')
      AND  c.name LIKE 'back[_]%';

    SELECT @sql = @sql + N'ALTER TABLE wms.return_instructions DROP CONSTRAINT ['
                       + k.name + N'];' + CHAR(13) + CHAR(10)
    FROM   sys.check_constraints k
    WHERE  k.parent_object_id = OBJECT_ID('wms.return_instructions')
      AND  k.definition LIKE N'%back[_]%';

    /* 4.3 Chinh cac cot */
    SELECT @sql = @sql + N'ALTER TABLE wms.return_instructions DROP COLUMN ['
                       + c.name + N'];' + CHAR(13) + CHAR(10)
    FROM   sys.columns c
    WHERE  c.object_id = OBJECT_ID('wms.return_instructions')
      AND  c.name LIKE 'back[_]%';

    IF LEN(@sql) > 0
    BEGIN
        PRINT N'   Chay:';
        PRINT @sql;
        EXEC sp_executesql @sql;
        PRINT N'   DA XOA rang buoc + cot back_*.';
    END
    ELSE PRINT N'   Khong con cot back_* nao de xoa.';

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

/* ---------------------------------------------------------------------------
   5. DOI CHIEU SAU KHI CHAY
   --------------------------------------------------------------------------- */
PRINT N'=== 5. Doi chieu ===';

IF @WhatIf = 1
    PRINT N'   [WhatIf] Chua chay nen chua co gi de doi chieu.';
ELSE
BEGIN
    SELECT  (SELECT COUNT(*) FROM wms.fa_back_docs   WHERE is_deleted = 0) AS [fa_back_docs],
            (SELECT COUNT(*) FROM wms.fa_back_rounds)                      AS [fa_back_rounds],
            (SELECT COUNT(*) FROM wms.fa_back_lines)                       AS [fa_back_lines],
            (SELECT COUNT(*) FROM wms.fa_back_moves)                       AS [fa_back_moves],
            (SELECT COUNT(*) FROM sys.columns
             WHERE object_id = OBJECT_ID('wms.return_instructions')
               AND name LIKE 'back[_]%')                                   AS [Cot back_* con lai],
            CASE WHEN OBJECT_ID('wms.return_back_lines')      IS NULL
                  AND OBJECT_ID('wms.return_back_rounds')     IS NULL
                  AND OBJECT_ID('wms.return_back_deliveries') IS NULL
                 THEN N'da xoa het' ELSE N'VAN CON' END                    AS [3 bang cu];

    /* Lan dang mo cua moi phieu PHAI co mot dong round tuong ung. Thieu la
       man hinh doc trang thai ra NULL va tien trinh khong ve duoc.             */
    PRINT N'';
    PRINT N'--- Phieu co current_round ma THIEU dong round (phai rong) ---';

    SELECT  f.id AS [back_doc_id], f.source_type, f.source_id, f.current_round
    FROM    wms.fa_back_docs f
    WHERE   f.is_deleted = 0
      AND   f.current_round > 0
      AND   NOT EXISTS (SELECT 1 FROM wms.fa_back_rounds r
                        WHERE r.back_doc_id = f.id AND r.round = f.current_round);
END

PRINT N'';
PRINT N'=== Het ===';

SET NOEXEC OFF;
