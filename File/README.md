/* ===========================================================================
   BƯỚC 7 — BỎ HẲN LOẠI HÀNG 'refurbish' (RB)

   Anh Gnurt chốt: "sẽ không còn hàng Refurbish (RB) nữa nên bỏ đi".

   Script làm ĐÚNG hai việc:
     1. Xoá mọi phiếu goods_type = 'refurbish' và dữ liệu đu theo nó.
     2. Siết CHECK ck_return_instructions_goods_type xuống còn mỗi 'rework'.

   ⚠ KHÔNG đụng tới quyền/menu 'rework_refurbish.*'. Tên đó chỉ CHỨA chữ
     refurbish chứ không phải loại hàng. auth.role_permissions trỏ theo
     permission_id, còn auth.permissions.code mới là chuỗi — nên đổi tên mã
     quyền mà không UPDATE cột code cùng lúc thì bộ đồng bộ danh mục sẽ chèn
     quyền MỚI, mọi vai vẫn giữ quyền CŨ, và toàn bộ phân quyền của màn Tái gia
     công mất tác dụng trong im lặng. Việc đó là một lần di trú riêng, không
     phải find/replace. Chưa ai yêu cầu nên script này không làm.

   CHẠY ĐƯỢC NHIỀU LẦN. Đặt @WhatIf = 1 để xem trước mà không đổi gì.
   =========================================================================== */

SET NOCOUNT ON;

/* --- Chốt chặn: chỉ chạy trên CSDL _DEV ---------------------------------- */
IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG LAI: script nay chi duoc chay tren CSDL _DEV. CSDL hien tai: %s',
              16, 1, DB_NAME());
    SET NOEXEC ON;
END

DECLARE @WhatIf bit = 1;   /* 1 = chi xem truoc | 0 = chay that */

PRINT N'=== DB: ' + DB_NAME() + N' | WhatIf = ' + CAST(@WhatIf AS nvarchar(1)) + N' ===';
PRINT N'';

BEGIN TRY
BEGIN TRANSACTION;

    /* ─────────────────────────────────────────────────────────────────────
       1. GOM PHIẾU REFURBISH
       ───────────────────────────────────────────────────────────────────── */
    DECLARE @doomed TABLE (doc_id bigint PRIMARY KEY, doc_no nvarchar(50));

    INSERT INTO @doomed (doc_id, doc_no)
    SELECT d.id, d.doc_no
    FROM   wms.return_instructions d
    WHERE  d.goods_type = N'refurbish';

    DECLARE @soPhieu int = (SELECT COUNT(*) FROM @doomed);
    PRINT N'1. Phieu refurbish tim thay: ' + CAST(@soPhieu AS nvarchar(10));

    IF @soPhieu > 0
        SELECT doc_no AS [Phieu se xoa] FROM @doomed ORDER BY doc_no;

    /* ─────────────────────────────────────────────────────────────────────
       2. XOÁ DỮ LIỆU ĐU THEO — THỨ TỰ TỪ LÁ VỀ GỐC

       Thứ tự bắt buộc vì khoá ngoại. Ba bảng trỏ thẳng vào
       wms.return_instructions(id): return_instruction_lines,
       return_instruction_serials, return_serial_mismatches.

       Luồng back thì đi vòng: fa_back_docs khớp theo (source_type, source_id)
       chứ KHÔNG có khoá ngoại tới return_instructions, nên phải tự gom.
       ───────────────────────────────────────────────────────────────────── */
    PRINT N'';
    PRINT N'2. Xoa du lieu du theo:';

    DECLARE @backDocs TABLE (back_doc_id bigint PRIMARY KEY);

    INSERT INTO @backDocs (back_doc_id)
    SELECT f.id
    FROM   wms.fa_back_docs f
    JOIN   @doomed x ON x.doc_id = f.source_id
    WHERE  f.source_type = N'return_instruction';

    /* PRINT chi nhan BIEU THUC VO HUONG — subquery o day la loi 1046
       "Subqueries are not allowed in this context". Gan ra bien truoc.
       (DECLARE @x = (SELECT ...) thi hop le, chi PRINT la khong.) */
    DECLARE @soBackDocs int = (SELECT COUNT(*) FROM @backDocs);
    PRINT N'   fa_back_docs lien quan: ' + CAST(@soBackDocs AS nvarchar(10));

    IF @WhatIf = 0
    BEGIN
        /* 2a. Mã Pallet ID đã cấp cho các phiếu back này.
               GỠ LIÊN KẾT chứ không xoá dòng: tem có thể đã in ra giấy và dán
               lên pallet thật, nên số đã phát KHÔNG được trả về kho số. Chuyển
               về kind = 'normal' và bỏ back_doc_id. */
        UPDATE i
        SET    i.kind        = N'normal',
               i.back_doc_id = NULL
        FROM   wms.pallet_id_issues i
        JOIN   @backDocs b ON b.back_doc_id = i.back_doc_id;
        PRINT N'   pallet_id_issues chuyen ve normal: ' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE c FROM wms.fa_serial_conversions c
        JOIN   @backDocs b ON b.back_doc_id = c.back_doc_id;
        PRINT N'   fa_serial_conversions: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE m FROM wms.fa_back_moves m
        JOIN   @backDocs b ON b.back_doc_id = m.back_doc_id;
        PRINT N'   fa_back_moves: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE l FROM wms.fa_back_lines l
        JOIN   @backDocs b ON b.back_doc_id = l.back_doc_id;
        PRINT N'   fa_back_lines: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE r FROM wms.fa_back_rounds r
        JOIN   @backDocs b ON b.back_doc_id = r.back_doc_id;
        PRINT N'   fa_back_rounds: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        /* Sổ lệch của luồng back khớp theo (source_type, source_id) giống
           fa_back_docs, nên gom từ @doomed chứ không từ @backDocs. */
        DELETE s FROM wms.fa_serial_mismatches s
        JOIN   @doomed x ON x.doc_id = s.source_id
        WHERE  s.source_type = N'return_instruction';
        PRINT N'   fa_serial_mismatches: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE f FROM wms.fa_back_docs f
        JOIN   @backDocs b ON b.back_doc_id = f.id;
        PRINT N'   fa_back_docs: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        /* 2b. Ba bảng có khoá ngoại thẳng tới phiếu.

               ⚠ return_instruction_serials PHẢI xoá TRƯỚC phiếu, nếu không
               ux_ris_serial_open (UNIQUE trên serial_no, lọc is_deleted = 0 AND
               status <> 'shipped') sẽ giữ những serial đó mãi mãi: phiếu mất mà
               dòng serial còn, và không màn nào mở ra để xoá được nữa. */
        DELETE s FROM wms.return_serial_mismatches s
        JOIN   @doomed x ON x.doc_id = s.doc_id;
        PRINT N'   return_serial_mismatches: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE s FROM wms.return_instruction_serials s
        JOIN   @doomed x ON x.doc_id = s.doc_id;
        PRINT N'   return_instruction_serials: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE l FROM wms.return_instruction_lines l
        JOIN   @doomed x ON x.doc_id = l.doc_id;
        PRINT N'   return_instruction_lines: -' + CAST(@@ROWCOUNT AS nvarchar(10));

        /* 2c. Pallet từng mang dấu refurbish -> về hàng thường.
               XOÁ DẤU chứ không xoá pallet: hàng vật lý vẫn nằm trong kho. */
        UPDATE wms.pallets
        SET    disposition = NULL
        WHERE  disposition = N'refurbish';
        PRINT N'   pallets go dau refurbish: ' + CAST(@@ROWCOUNT AS nvarchar(10));

        DELETE d FROM wms.return_instructions d
        JOIN   @doomed x ON x.doc_id = d.id;
        PRINT N'   return_instructions: -' + CAST(@@ROWCOUNT AS nvarchar(10));
    END
    ELSE PRINT N'   [WhatIf] bo qua phan xoa.';

    /* ─────────────────────────────────────────────────────────────────────
       3. SIẾT CHECK XUỐNG CÒN MỖI 'rework'
       ───────────────────────────────────────────────────────────────────── */
    PRINT N'';
    PRINT N'3. Siet ck_return_instructions_goods_type:';

    IF @WhatIf = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM sys.check_constraints
                   WHERE parent_object_id = OBJECT_ID(N'wms.return_instructions')
                     AND name = N'ck_return_instructions_goods_type')
        BEGIN
            ALTER TABLE wms.return_instructions
                DROP CONSTRAINT ck_return_instructions_goods_type;
            PRINT N'   da bo rang buoc cu';
        END

        /* WITH CHECK: nếu còn sót dòng refurbish nào thì câu này PHẢI vỡ, để cả
           lượt rollback — thà hỏng ở đây còn hơn siết xong mà dữ liệu vẫn lệch
           với ràng buộc. */
        ALTER TABLE wms.return_instructions WITH CHECK
            ADD CONSTRAINT ck_return_instructions_goods_type
                CHECK (goods_type = N'rework');
        PRINT N'   da them rang buoc moi: goods_type = N''rework''';
    END
    ELSE PRINT N'   [WhatIf] bo qua.';

    IF @WhatIf = 1
    BEGIN
        PRINT N'';
        PRINT N'=== [WhatIf] ROLLBACK — CSDL khong doi gi ===';
        ROLLBACK TRANSACTION;
    END
    ELSE
    BEGIN
        COMMIT TRANSACTION;
        PRINT N'';
        PRINT N'=== DA COMMIT ===';
    END
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT N'';
    PRINT N'!!! LOI — DA ROLLBACK, CSDL giu nguyen !!!';
    PRINT N'    ' + ERROR_MESSAGE();
    PRINT N'    (dong ' + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
    THROW;
END CATCH

/* ---------------------------------------------------------------------------
   4. ĐỐI CHIẾU
   --------------------------------------------------------------------------- */
PRINT N'';
PRINT N'=== 4. Doi chieu ===';

SELECT  (SELECT COUNT(*) FROM wms.return_instructions
         WHERE goods_type = N'refurbish')              AS [Phieu refurbish con lai],
        (SELECT COUNT(*) FROM wms.pallets
         WHERE disposition = N'refurbish')             AS [Pallet con dau refurbish],
        (SELECT definition FROM sys.check_constraints
         WHERE parent_object_id = OBJECT_ID(N'wms.return_instructions')
           AND name = N'ck_return_instructions_goods_type') AS [Rang buoc hien tai];

PRINT N'';
PRINT N'=== Het ===';

SET NOEXEC OFF;
