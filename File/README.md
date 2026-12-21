/* ============================================================================
   LUỒNG FA — SCHEMA CHO BƯỚC 2…6            (đợt 1 / 6)
   ----------------------------------------------------------------------------
   THUẦN THÊM. Script này KHÔNG xoá bảng, KHÔNG xoá cột, KHÔNG ALTER CHECK nào.
   Chạy xong mà chưa bung code thì mọi thứ đang chạy vẫn chạy y như cũ — bốn
   bảng dưới đây chỉ nằm đó chờ.

   Cố ý KHÔNG có trong script này, để DB không đi trước code (đúng cái đã trả
   giá sáng 21/12 khi fa_back_merge_schema.sql chạy xong thì luồng TNTX chết):

     · KHÔNG xoá wms.return_serial_mismatches — còn 3 chỗ SQL + 1 entity đang
       dùng. Bảng mới fa_serial_mismatches được tạo và CHÉP dữ liệu sang, nhưng
       bảng cũ ở lại. Xoá nó đi kèm code đợt 4.
     · KHÔNG ALTER ck_return_instructions_goods_type để bỏ N'refurbish', và
       KHÔNG xoá dữ liệu RB. Web vẫn còn mục chọn Refurbish; siết CHECK trước
       là người dùng lập phiếu RB sẽ ăn lỗi DB thay vì lập được. Đi kèm code
       đợt 6.

   Bốn bảng:
     1. wms.fa_pallet_origin          — pallet FA tạo thuộc phiếu back nào (bước 3)
     2. wms.fa_serial_conversions     — serial cũ -> serial mới (bước 4)
     3. wms.fa_serial_mismatches      — sổ lệch DÙNG CHUNG (bước 4, 5)
     4. wms.stop_shipment_pallet_releases — gỡ stop theo từng pallet (bước 6)

   An toàn:
     · Chốt _DEV CỨNG. Lý do: 10/12 một lệnh RESTORE … WITH REPLACE đã xoá sạch
       DB DEV. Script này ghi, nên không có @AllowNonDev.
     · @WhatIf = 1 mặc định — chạy lần đầu chỉ IN RA sẽ làm gì.
     · Một transaction, TRY/CATCH, ROLLBACK + THROW.
     · Chạy lại được: mọi CREATE đều bọc IF NOT EXISTS, phần chép dữ liệu có
       NOT EXISTS nên không nhân đôi.
   ========================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

/* ---- Chốt môi trường ---------------------------------------------------- */
DECLARE @db sysname = DB_NAME();
IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG LAI: dang o [%s]. Script nay CHI chay tren DB co duoi _DEV.',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

DECLARE @WhatIf bit = 1;      /* <<< ĐẶT 0 ĐỂ GHI THẬT */

PRINT N'=== DB: ' + DB_NAME() + N' | WhatIf = ' + CAST(@WhatIf AS nvarchar(1)) + N' ===';
PRINT N'';

BEGIN TRY
BEGIN TRANSACTION;

/* ========================================================================== */
/* 1. wms.fa_pallet_origin — pallet FA tạo thuộc phiếu back nào               */
/* ========================================================================== */
/* VÌ SAO CẦN MỘT BẢNG, không suy từ fa_back_moves:
   fa_back_moves ghi lúc hàng ĐÃ đi (handover / pickup / return). Còn ở màn
   "Tạo pallet ID", FA chọn phiếu stop NGAY LÚC TẠO — trước khi giao lại SCS,
   có khi trước cả ngày. Giữa hai mốc đó phải có chỗ nhớ pallet này thuộc phiếu
   nào, nếu không thì lúc SCS nhận lại chẳng biết trừ vào số dư của phiếu nào.

   VÌ SAO KHÔNG THÊM CỘT VÀO wms.pallets: nguyên tắc #5 của luồng back. Thêm
   cột là phải nhớ dọn ở mọi đường tách / gộp / xoá pallet, và quên một đường
   là số dư sai vĩnh viễn. Một bảng nối thì pallet bị xoá mềm vẫn còn dòng, và
   câu đếm tự lọc theo is_deleted của pallet.

   KHÔNG có FK sang wms.pallets: pallet có thể bị xoá mềm rồi khôi phục, và
   lịch sử "pallet này từng khai thuộc phiếu X" phải ở lại kể cả thế.          */

IF NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
               WHERE s.name = N'wms' AND t.name = N'fa_pallet_origin')
BEGIN
    PRINT N'1. TAO wms.fa_pallet_origin';
    IF @WhatIf = 0
    BEGIN
        CREATE TABLE wms.fa_pallet_origin (
            id            bigint         IDENTITY(1,1) NOT NULL,
            pallet_id     bigint         NOT NULL,
            back_doc_id   bigint         NOT NULL,
            /* Lượt đề nghị mà pallet này sinh ra để trả. NULL = FA khai trước
               khi có lượt nào đang mở (hiếm, nhưng không chặn). */
            round         int            NULL,
            /* Loại FA chọn trên màn: stop | rework. Lưu lại chứ không suy từ
               fa_back_docs.source_type, vì đây là thứ NGƯỜI khai — lệch nhau là
               manh mối, không phải lỗi dữ liệu cần tự sửa. */
            kind          nvarchar(20)   NOT NULL,
            note          nvarchar(500)  NULL,
            is_deleted    bit            NOT NULL CONSTRAINT df_fapo_del DEFAULT (0),
            created_at    datetime2      NOT NULL CONSTRAINT df_fapo_at  DEFAULT (SYSDATETIME()),
            created_by    nvarchar(100)  NULL,
            CONSTRAINT pk_fa_pallet_origin PRIMARY KEY CLUSTERED (id),
            CONSTRAINT fk_fapo_doc FOREIGN KEY (back_doc_id)
                REFERENCES wms.fa_back_docs (id),
            CONSTRAINT ck_fapo_kind CHECK (kind IN (N'stop', N'rework'))
        );

        /* Một pallet chỉ thuộc MỘT phiếu back. Lọc is_deleted để khai sai còn
           xoá mềm rồi khai lại được. */
        CREATE UNIQUE INDEX ux_fapo_pallet ON wms.fa_pallet_origin (pallet_id)
            WHERE is_deleted = 0;

        /* Đếm "phiếu này đã nhận lại bao nhiêu pallet". */
        CREATE INDEX ix_fapo_doc_round ON wms.fa_pallet_origin (back_doc_id, round)
            WHERE is_deleted = 0;
    END
END
ELSE PRINT N'1. wms.fa_pallet_origin DA CO — bo qua';

/* ========================================================================== */
/* 2. wms.fa_serial_conversions — serial cũ -> serial mới                     */
/* ========================================================================== */
/* FA rework xong thì serial ĐỔI (thay bo, thay máy). Bảng này giữ lịch sử đổi;
   serial đang dán trên hàng thì cập nhật TẠI CHỖ vào
   return_instruction_serials.serial_no, vì mục 9 ("so serial trước khi xuất")
   phải so với serial thật trên thùng.

   batch_no: FA upload NHIỀU LƯỢT cho một phiếu (giao lại một phần). Mỗi lượt
   một số, để tra được "serial này đổi ở lượt nào, ngày nào" — không có nó thì
   lỗi "serial cũ đã chuyển đổi ở lượt trước" không chỉ ra được lượt nào.      */

IF NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
               WHERE s.name = N'wms' AND t.name = N'fa_serial_conversions')
BEGIN
    PRINT N'2. TAO wms.fa_serial_conversions';
    IF @WhatIf = 0
    BEGIN
        CREATE TABLE wms.fa_serial_conversions (
            id            bigint         IDENTITY(1,1) NOT NULL,
            back_doc_id   bigint         NOT NULL,
            round         int            NULL,
            batch_no      int            NOT NULL,
            serial_old    nvarchar(100)  NOT NULL,
            serial_new    nvarchar(100)  NOT NULL,
            model         nvarchar(100)  NULL,
            /* Pallet mới mang serial mới. NULL lúc upload, điền khi SCS nhận
               hàng và quét pallet. */
            pallet_id     bigint         NULL,
            is_deleted    bit            NOT NULL CONSTRAINT df_fasc_del DEFAULT (0),
            created_at    datetime2      NOT NULL CONSTRAINT df_fasc_at  DEFAULT (SYSDATETIME()),
            created_by    nvarchar(100)  NULL,
            CONSTRAINT pk_fa_serial_conversions PRIMARY KEY CLUSTERED (id),
            CONSTRAINT fk_fasc_doc FOREIGN KEY (back_doc_id)
                REFERENCES wms.fa_back_docs (id),
            /* Serial cũ và mới không được rỗng — ô trống trong file Excel là
               một trong ba loại lệch CHẶN, bắt ở tầng nghiệp vụ, nhưng chặn
               thêm ở DB để không có đường nào lọt. */
            CONSTRAINT ck_fasc_old CHECK (LEN(LTRIM(RTRIM(serial_old))) > 0),
            CONSTRAINT ck_fasc_new CHECK (LEN(LTRIM(RTRIM(serial_new))) > 0),
            /* Đổi thành chính nó là người khai nhầm cột. */
            CONSTRAINT ck_fasc_diff CHECK (LTRIM(RTRIM(serial_old)) <> LTRIM(RTRIM(serial_new)))
        );

        /* Một serial cũ chỉ được đổi MỘT LẦN trong một phiếu. Đây là cái bắt
           loại lệch thứ tư ("serial cũ đã chuyển đổi ở lượt upload trước") —
           không có chỉ mục này thì nó rơi vào loại "không có trong list gốc"
           và người đọc đi tìm nhầm hướng. */
        CREATE UNIQUE INDEX ux_fasc_old ON wms.fa_serial_conversions (back_doc_id, serial_old)
            WHERE is_deleted = 0;

        /* Serial mới không được trùng nhau trong cùng phiếu. */
        CREATE UNIQUE INDEX ux_fasc_new ON wms.fa_serial_conversions (back_doc_id, serial_new)
            WHERE is_deleted = 0;

        /* Tra ngược từ serial mới về serial gốc — dùng ở mục 9. */
        CREATE INDEX ix_fasc_new ON wms.fa_serial_conversions (serial_new)
            WHERE is_deleted = 0;

        CREATE INDEX ix_fasc_pallet ON wms.fa_serial_conversions (pallet_id)
            WHERE pallet_id IS NOT NULL AND is_deleted = 0;
    END
END
ELSE PRINT N'2. wms.fa_serial_conversions DA CO — bo qua';

/* ========================================================================== */
/* 3. wms.fa_serial_mismatches — sổ lệch DÙNG CHUNG                          */
/* ========================================================================== */
/* Gộp sổ lệch của mục 2d (SCS quét serial lúc nhận hàng từ khách) với sổ lệch
   của file chuyển đổi. Hai nguồn, cùng một câu hỏi của người dùng: "con nào
   không khớp và vì sao".

   source_type + source_id thay cho doc_id: lệch của mục 2d thuộc PHIẾU CHỈ THỊ
   (chưa có luồng back nào), còn lệch của file chuyển đổi thuộc PHIẾU BACK. Khoá
   theo back_doc_id không thôi là không ghi nổi loại thứ nhất.

   kind: 'scan' (quét lúc nhận) | 'conversion' (đối chiếu file chuyển đổi).
   BẮT BUỘC in cột này ra màn hình. Bài học 2b: tách một bước làm hai mà hai
   bước ghi chung một bảng thì bảng phải có cột phân loại VÀ màn phải hiện nó,
   không thì người đọc kết luận là ghi trùng.

   ⚠ Bảng cũ wms.return_serial_mismatches KHÔNG bị xoá ở đợt này — xem đầu file. */

IF NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
               WHERE s.name = N'wms' AND t.name = N'fa_serial_mismatches')
BEGIN
    PRINT N'3. TAO wms.fa_serial_mismatches';
    IF @WhatIf = 0
    BEGIN
        CREATE TABLE wms.fa_serial_mismatches (
            id            bigint         IDENTITY(1,1) NOT NULL,
            source_type   nvarchar(30)   NOT NULL,
            source_id     bigint         NOT NULL,
            kind          nvarchar(20)   NOT NULL,
            batch_no      int            NULL,
            pallet_id     bigint         NULL,
            serial_no     nvarchar(100)  NOT NULL,
            serial_new    nvarchar(100)  NULL,
            model         nvarchar(100)  NULL,
            reason        nvarchar(30)   NOT NULL,
            found_status  nvarchar(20)   NULL,
            other_doc_no  nvarchar(50)   NULL,
            scanned_at    datetime2      NOT NULL CONSTRAINT df_fasm_at DEFAULT (SYSDATETIME()),
            scanned_by    nvarchar(100)  NULL,
            resolved_at   datetime2      NULL,
            resolved_by   nvarchar(100)  NULL,
            resolve_note  nvarchar(500)  NULL,
            is_deleted    bit            NOT NULL CONSTRAINT df_fasm_del DEFAULT (0),
            created_at    datetime2      NOT NULL CONSTRAINT df_fasm_cat DEFAULT (SYSDATETIME()),
            created_by    nvarchar(100)  NULL,
            updated_at    datetime2      NULL,
            updated_by    nvarchar(100)  NULL,
            CONSTRAINT pk_fa_serial_mismatches PRIMARY KEY CLUSTERED (id),
            CONSTRAINT ck_fasm_source CHECK (source_type IN (N'return_instruction', N'stop_shipment')),
            CONSTRAINT ck_fasm_kind   CHECK (kind IN (N'scan', N'conversion')),
            /* Năm loại lệch của tài liệu. 'not_in_doc' / 'wrong_status' /
               'other_doc' là của mục 2d (ghi sổ, không chặn); 'new_exists' /
               'already_converted' / 'file_bad' là của file chuyển đổi (CHẶN,
               nhưng vẫn ghi sổ để FA biết sửa gì). */
            CONSTRAINT ck_fasm_reason CHECK (reason IN (
                N'not_in_doc', N'wrong_status', N'other_doc',
                N'new_exists', N'already_converted', N'file_bad')),
            /* serial_new chỉ có nghĩa với lệch của file chuyển đổi. */
            CONSTRAINT ck_fasm_new CHECK (kind = N'conversion' OR serial_new IS NULL)
        );

        CREATE INDEX ix_fasm_source ON wms.fa_serial_mismatches (source_type, source_id, kind)
            WHERE is_deleted = 0;

        /* Màn hình mặc định lọc "chưa xử lý". */
        CREATE INDEX ix_fasm_open ON wms.fa_serial_mismatches (source_type, source_id)
            INCLUDE (serial_no, reason)
            WHERE is_deleted = 0 AND resolved_at IS NULL;

        CREATE INDEX ix_fasm_serial ON wms.fa_serial_mismatches (serial_no)
            WHERE is_deleted = 0;
    END
END
ELSE PRINT N'3. wms.fa_serial_mismatches DA CO — bo qua';

/* ---- 3b. Chép dữ liệu sổ lệch cũ sang --------------------------------- */
/* Bảng cũ vẫn ở lại và code vẫn ghi vào nó cho tới đợt 4. Chép ở đây để bảng
   mới không rỗng khi màn mới lên, và có NOT EXISTS nên chạy lại không nhân đôi.
   Bọc sp_executesql vì nếu đợt 4 đã xoá bảng cũ thì câu này không được làm
   chết cả script lúc biên dịch.                                              */
IF EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
           WHERE s.name = N'wms' AND t.name = N'return_serial_mismatches')
   AND EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
               WHERE s.name = N'wms' AND t.name = N'fa_serial_mismatches')
BEGIN
    DECLARE @cnt int, @sqlCount nvarchar(max) = N'
        SELECT @n = COUNT(*)
        FROM   wms.return_serial_mismatches o
        WHERE  NOT EXISTS (
                   SELECT 1 FROM wms.fa_serial_mismatches n
                   WHERE  n.source_type = N''return_instruction''
                     AND  n.source_id   = o.doc_id
                     AND  n.kind        = N''scan''
                     AND  n.serial_no   = o.serial_no
                     AND  n.reason      = o.reason);';
    EXEC sp_executesql @sqlCount, N'@n int OUTPUT', @n = @cnt OUTPUT;

    PRINT N'3b. Chep ' + CAST(@cnt AS nvarchar(10)) + N' dong so lech cu sang bang moi';

    IF @WhatIf = 0 AND @cnt > 0
    BEGIN
        DECLARE @sqlCopy nvarchar(max) = N'
            INSERT INTO wms.fa_serial_mismatches
                (source_type, source_id, kind, pallet_id, serial_no, model,
                 reason, found_status, other_doc_no, scanned_at, scanned_by,
                 resolved_at, resolved_by, resolve_note, is_deleted,
                 created_at, created_by, updated_at, updated_by)
            SELECT N''return_instruction'', o.doc_id, N''scan'', o.pallet_id,
                   o.serial_no, o.model, o.reason, o.found_status, o.other_doc_no,
                   o.scanned_at, o.scanned_by, o.resolved_at, o.resolved_by,
                   o.resolve_note, o.is_deleted, o.created_at, o.created_by,
                   o.updated_at, o.updated_by
            FROM   wms.return_serial_mismatches o
            WHERE  NOT EXISTS (
                       SELECT 1 FROM wms.fa_serial_mismatches n
                       WHERE  n.source_type = N''return_instruction''
                         AND  n.source_id   = o.doc_id
                         AND  n.kind        = N''scan''
                         AND  n.serial_no   = o.serial_no
                         AND  n.reason      = o.reason);';
        EXEC sp_executesql @sqlCopy;
        PRINT N'    -> da chep ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong';
    END
END

/* ========================================================================== */
/* 4. wms.stop_shipment_pallet_releases — gỡ stop theo từng pallet           */
/* ========================================================================== */
/* Ngoại lệ gắn theo TỪNG CẶP phiếu–pallet, không phải theo pallet: pallet bị
   hai phiếu phủ thì gỡ một phiếu vẫn còn khoá của phiếu kia — tự đúng, không
   cần câu điều kiện nào thêm.

   VẪN HAI BƯỚC (OQC xin gỡ -> SCS duyệt): gỡ từng pallet mà chỉ cần OQC thì ai
   cũng gỡ được cả phiếu bằng cách tick lần lượt — đường vòng qua bước duyệt của
   SCS. Hai cặp mốc requested_* / released_* là để ép đúng hai bước đó.

   cancelled_*: ngoại lệ bị HUỶ khi nội dung pallet đổi (thêm thùng, tách) —
   lúc đó trong pallet có cả hàng đã nghiệm thu lẫn chưa.                      */

IF NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
               WHERE s.name = N'wms' AND t.name = N'stop_shipment_pallet_releases')
BEGIN
    PRINT N'4. TAO wms.stop_shipment_pallet_releases';
    IF @WhatIf = 0
    BEGIN
        CREATE TABLE wms.stop_shipment_pallet_releases (
            id               bigint         IDENTITY(1,1) NOT NULL,
            stop_doc_id      bigint         NOT NULL,
            pallet_id        bigint         NOT NULL,
            status           nvarchar(20)   NOT NULL
                             CONSTRAINT df_sspr_status DEFAULT (N'pending'),
            requested_at     datetime2      NULL,
            requested_by     nvarchar(100)  NULL,
            request_reason   nvarchar(500)  NULL,
            released_at      datetime2      NULL,
            released_by      nvarchar(100)  NULL,
            release_comment  nvarchar(500)  NULL,
            cancelled_at     datetime2      NULL,
            cancelled_by     nvarchar(100)  NULL,
            cancel_reason    nvarchar(500)  NULL,
            is_deleted       bit            NOT NULL CONSTRAINT df_sspr_del DEFAULT (0),
            created_at       datetime2      NOT NULL CONSTRAINT df_sspr_at DEFAULT (SYSDATETIME()),
            created_by       nvarchar(100)  NULL,
            CONSTRAINT pk_stop_shipment_pallet_releases PRIMARY KEY CLUSTERED (id),
            CONSTRAINT fk_sspr_doc FOREIGN KEY (stop_doc_id)
                REFERENCES wms.stop_shipments (id),
            CONSTRAINT ck_sspr_status CHECK (status IN (N'pending', N'released', N'cancelled')),
            /* Đã gỡ thì phải có mốc gỡ. Cùng khuôn với CK_pallet_lists_done. */
            CONSTRAINT ck_sspr_released CHECK (status <> N'released' OR released_at IS NOT NULL),
            CONSTRAINT ck_sspr_cancelled CHECK (status <> N'cancelled' OR cancelled_at IS NOT NULL)
        );

        /* Một cặp phiếu–pallet chỉ có MỘT ngoại lệ đang sống. */
        CREATE UNIQUE INDEX ux_sspr_doc_pallet
            ON wms.stop_shipment_pallet_releases (stop_doc_id, pallet_id)
            WHERE is_deleted = 0;

        /* Câu khớp luật thêm NOT EXISTS vào đây, nên nó chạy trên MỌI lượt tính
           cờ — phải có chỉ mục theo pallet, không phải theo phiếu. */
        CREATE INDEX ix_sspr_pallet
            ON wms.stop_shipment_pallet_releases (pallet_id, stop_doc_id)
            WHERE is_deleted = 0 AND status = N'released';
    END
END
ELSE PRINT N'4. wms.stop_shipment_pallet_releases DA CO — bo qua';

/* ========================================================================== */
/* KIỂM LẠI                                                                   */
/* ========================================================================== */
PRINT N'';
PRINT N'--- Bang sau khi chay ---';
SELECT  s.name + N'.' + t.name COLLATE DATABASE_DEFAULT AS [bang],
        (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS [so_cot],
        (SELECT COUNT(*) FROM sys.indexes i WHERE i.object_id = t.object_id AND i.type > 0) AS [so_index],
        (SELECT COUNT(*) FROM sys.foreign_keys f WHERE f.parent_object_id = t.object_id) AS [so_fk],
        (SELECT COUNT(*) FROM sys.check_constraints k WHERE k.parent_object_id = t.object_id) AS [so_check]
FROM    sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE   s.name = N'wms'
  AND   t.name IN (N'fa_pallet_origin', N'fa_serial_conversions',
                   N'fa_serial_mismatches', N'stop_shipment_pallet_releases')
ORDER BY t.name;

PRINT N'';
PRINT N'--- So dong ---';
IF EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON s.schema_id = t.schema_id
           WHERE s.name = N'wms' AND t.name = N'fa_serial_mismatches')
BEGIN
    DECLARE @sqlRows nvarchar(max) = N'
        SELECT (SELECT COUNT(*) FROM wms.fa_serial_mismatches)          AS [fa_serial_mismatches],
               (SELECT COUNT(*) FROM wms.return_serial_mismatches)      AS [return_serial_mismatches_CU],
               (SELECT COUNT(*) FROM wms.fa_pallet_origin)              AS [fa_pallet_origin],
               (SELECT COUNT(*) FROM wms.fa_serial_conversions)         AS [fa_serial_conversions],
               (SELECT COUNT(*) FROM wms.stop_shipment_pallet_releases) AS [stop_pallet_releases];';
    IF @WhatIf = 0 EXEC sp_executesql @sqlRows;
    ELSE PRINT N'    (WhatIf = 1 — bang chua tao nen khong dem duoc)';
END

IF @WhatIf = 0
BEGIN
    COMMIT TRANSACTION;
    PRINT N'';
    PRINT N'=== DA GHI THAT (COMMIT) ===';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    PRINT N'';
    PRINT N'=== WhatIf = 1: DA ROLLBACK, khong ghi gi. Dat @WhatIf = 0 de ghi that. ===';
END

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'';
    PRINT N'!!! LOI — da ROLLBACK, DB khong doi gi !!!';
    THROW;
END CATCH
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== HET ===';
GO
