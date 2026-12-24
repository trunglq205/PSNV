/* ============================================================================
   MỤC 1a — BẢNG PALLET OQC BỎ CHỌN LÚC LẬP PHIẾU DỪNG XUẤT
   ----------------------------------------------------------------------------
   OQC lập phiếu theo LUẬT (model / lot name), nhưng không phải lúc nào cũng
   muốn khoá hết mọi pallet khớp luật. Bảng này ghi những con họ BỎ CHỌN.

   VÌ SAO KHÔNG DÙNG wms.stop_shipment_pallet_releases ĐANG CÓ:
   Hai chuyện khác hẳn nhau, dù hệ quả trước mắt giống nhau —
     · gỡ riêng  = ĐÃ TỪNG khoá, nay mở ra, có người duyệt, có lý do;
     · bỏ chọn   = CHƯA BAO GIỜ khoá, OQC loại nó ngay từ lúc lập phiếu.
   Nhét chung một bảng thì nhật ký phiếu đọc ra "đã gỡ 30 pallet" trong khi
   thật ra chưa con nào từng bị khoá, và báo cáo đếm số lần gỡ sẽ sai.

   QUAN TRỌNG — BẢNG NÀY KHÔNG ĐỔI LUẬT KHOÁ:
   Phiếu vẫn khoá theo luật, nên pallet NHẬP VỀ SAU mà khớp model VẪN TỰ KHOÁ,
   vì nó không nằm trong bảng này (chốt E4 của anh Gnurt, 24/12). Bảng chỉ thu
   hẹp danh sách ban đầu.

   CHẠY TRƯỚC KHI DEPLOY CODE. Thiếu bảng thì mọi câu khoá hàng đều lỗi
   "Invalid object name", vì MatchesActiveRule tra thẳng vào nó.
   ========================================================================== */

/* ── CHỐT CHẶN: chỉ cho chạy trên CSDL _DEV ──────────────────────────────── */
IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR (N'TU CHOI: script nay chi duoc chay tren CSDL _DEV. CSDL hien tai khong phai _DEV.', 16, 1);
    SET NOEXEC ON;
END
GO

SET NOCOUNT ON;
GO

/* ── Tham số: đặt @WhatIf = 1 để xem trước, = 0 để ghi thật ──────────────── */
IF OBJECT_ID('tempdb..#cfg_stopexcl') IS NOT NULL DROP TABLE #cfg_stopexcl;
GO
CREATE TABLE #cfg_stopexcl (WhatIf bit NOT NULL);
INSERT INTO #cfg_stopexcl (WhatIf) VALUES (1);   /* <<< ĐỔI THÀNH 0 ĐỂ GHI THẬT */
GO

DECLARE @WhatIf bit = (SELECT TOP 1 WhatIf FROM #cfg_stopexcl);

IF @WhatIf = 1
    PRINT N'=== CHE DO XEM TRUOC (@WhatIf = 1) — khong ghi gi ===';
ELSE
    PRINT N'=== CHE DO GHI THAT (@WhatIf = 0) ===';

IF OBJECT_ID('wms.stop_shipment_pallet_excludes', 'U') IS NOT NULL
BEGIN
    PRINT N'   Bang wms.stop_shipment_pallet_excludes da co — khong dong vao.';
END
ELSE IF @WhatIf = 1
BEGIN
    PRINT N'   [xem truoc] SE TAO bang wms.stop_shipment_pallet_excludes.';
END
ELSE
BEGIN
    CREATE TABLE wms.stop_shipment_pallet_excludes
    (
        id          bigint         IDENTITY(1,1) NOT NULL,
        stop_doc_id bigint         NOT NULL,
        pallet_id   bigint         NOT NULL,
        created_at  datetime2      NOT NULL
            CONSTRAINT df_stpe_created DEFAULT (SYSDATETIME()),
        created_by  nvarchar(100)  NULL,

        CONSTRAINT pk_stop_pallet_excludes PRIMARY KEY CLUSTERED (id),

        /* KHÔNG có is_deleted: bỏ chọn là một QUYẾT ĐỊNH LÚC LẬP PHIẾU, không
           phải một trạng thái sống rồi chết. Muốn khoá lại con đã bỏ chọn thì
           lập phiếu mới — đúng như muốn đổi phạm vi thì lập phiếu mới. Thêm cờ
           xoá mềm là mở ra một đường sửa phạm vi sau lưng người duyệt. */

        /* Một pallet chỉ bỏ chọn MỘT LẦN cho mỗi phiếu. Khoá này cũng là thứ
           chặn danh sách gửi lên bị trùng id làm sinh dòng rác. */
        CONSTRAINT uq_stop_pallet_excludes UNIQUE (stop_doc_id, pallet_id),

        CONSTRAINT fk_stpe_doc FOREIGN KEY (stop_doc_id)
            REFERENCES wms.stop_shipments (id)
    );

    /* MatchesActiveRule tra theo CẶP (phiếu, pallet) trong một NOT EXISTS tương
       quan, chạy trên MỌI pallet mỗi lần tính lại cờ. Khoá UNIQUE ở trên đã phủ
       đúng cặp đó theo thứ tự này nên không cần thêm index. */

    PRINT N'   + Da tao wms.stop_shipment_pallet_excludes.';
END
GO

/* ── Đối chiếu ───────────────────────────────────────────────────────────── */
IF OBJECT_ID('wms.stop_shipment_pallet_excludes', 'U') IS NOT NULL
BEGIN
    PRINT N'';
    PRINT N'=== Cot cua bang ===';

    SELECT  c.name                AS [Cot],
            t.name                AS [Kieu],
            c.max_length          AS [Dai],
            c.is_nullable         AS [ChoNull]
    FROM    sys.columns c
    JOIN    sys.types   t ON t.user_type_id = c.user_type_id
    WHERE   c.object_id = OBJECT_ID('wms.stop_shipment_pallet_excludes')
    ORDER BY c.column_id;

    DECLARE @n int = (SELECT COUNT(*) FROM wms.stop_shipment_pallet_excludes);
    PRINT N'   So dong hien co: ' + CAST(@n AS nvarchar(20));
END
GO

IF OBJECT_ID('tempdb..#cfg_stopexcl') IS NOT NULL DROP TABLE #cfg_stopexcl;
GO

SET NOEXEC OFF;
GO
