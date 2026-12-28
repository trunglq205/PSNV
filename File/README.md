/* ============================================================================
   BỐN MẪU THƯ "FA ĐỀ NGHỊ LẤY HÀNG" — mỗi loại hàng một mẫu
   ----------------------------------------------------------------------------
   Anh Gnurt 28/12: "chia làm 4 tab mẫu mail tương ứng với 4 tab đang có trong
   màn hình FA back hàng. Nhưng 4 tab sẽ chung người nhận mail nhé. Chỉ khác
   nội dung thôi."

   ── VÌ SAO PHẢI TÁCH MÃ ─────────────────────────────────────────────────────
   mail.email_events (MẪU) và mail.email_config (NGƯỜI NHẬN) cùng khoá bằng một
   mã sự kiện. Muốn 4 mẫu nhưng 1 danh sách người nhận thì buộc phải tách đôi:

       · 4 mã MẪU       -> FA_BACK_FA_APPROVED_TNTX / _STOP / _NG / _OTHER
       · 1 mã NGƯỜI NHẬN -> FA_BACK_FA_APPROVED  (GIỮ NGUYÊN, đã khai người nhận)

   Code phía API đã sửa đúng theo lối đó: tra mẫu bằng mã riêng, tra người nhận
   bằng mã chung.

   ⚠ KHÔNG XOÁ dòng FA_BACK_FA_APPROVED. Thân thư của nó từ nay không còn dùng,
   nhưng người nhận anh đã khai thì GẮN VÀO CHÍNH MÃ ĐÓ. Xoá là mất sạch cấu
   hình người nhận của cả bốn loại.

   ── VÌ SAO MỖI MẪU MỘT BỘ BIẾN KHÁC NHAU ────────────────────────────────────
   Bốn luồng do ba lớp khác nhau điền mẫu, và mỗi lớp cấp một bộ biến khác nhau.
   Dùng biến của luồng khác thì thư hiện nguyên chữ "{TenBien}". Bộ biến dùng
   được của từng mẫu ghi ngay trong phần mô tả của mẫu đó.

   BA BIẾN CÓ Ở CẢ BỐN (thêm 28/12, đúng thứ anh nêu là đang thiếu):
       {ReqPalletsTable}  bảng: Pallet ID · Model · SL · Ô đang đứng · dòng tổng
       {ReqPalletCount}   số pallet FA đã tích
       {ReqQty}           tổng số lượng FA đã tích

   CHẠY LẠI ĐƯỢC NHIỀU LẦN: chỉ thêm mã còn thiếu, không đụng mẫu đã có (anh sửa
   tay trên màn hình thì giữ nguyên). Muốn ghi đè về mẫu gốc thì đặt @GhiDe = 1.
============================================================================ */

SET NOCOUNT ON;
SET XACT_ABORT ON;

/* ---- CHỐT DEV: script này GHI, nên từ chối chạy ngoài DB _DEV ----------- */
IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'TU CHOI: script nay chi duoc chay tren database _DEV. DB hien tai = %s', 16, 1, DB_NAME());
    SET NOEXEC ON;
END;
GO

DECLARE @WhatIf bit = 1;   /* 1 = chỉ xem trước, 0 = ghi thật */
DECLARE @GhiDe  bit = 0;   /* 1 = ghi đè mẫu đã tồn tại về bản gốc */

DECLARE @nl nvarchar(4) = CHAR(13) + CHAR(10);
DECLARE @br nvarchar(8) = CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10);

DECLARE @mau TABLE
(
    code      nvarchar(50)  NOT NULL PRIMARY KEY,
    mo_ta     nvarchar(1000) NOT NULL,
    subject_t nvarchar(400) NOT NULL,
    body_t    nvarchar(MAX) NOT NULL
);

/* ───────────────────────── 1. TẠM NHẬP TÁI XUẤT ───────────────────────────
   Điền bởi ReturnBackFlowService.Fill — bộ biến rộng nhất, có sẵn cả bảng gộp
   theo model ({ReqLinesTable}) lẫn số liệu tồn của phiếu.                     */
INSERT INTO @mau (code, mo_ta, subject_t, body_t) VALUES
(N'FA_BACK_FA_APPROVED_TNTX',
 N'FA back hang - TAM NHAP TAI XUAT. Quan ly FA da duyet, cho quan ly SCS duyet. Nguoi nhan lay theo ma chung FA_BACK_FA_APPROVED. Bien dung duoc: {DocNo} {GoodsType} {Customer} {ModelCount} {TotalQty} {ReceivedQty} {RemainQty} {BackNote} {RequestedBy} {RequestedAt} {ApprovedBy} {ApprovedAt} {FaComment} {LinesTable} {ReqLinesTable} {ReqPalletsTable} {ReqPalletCount} {ReqQty} {Now} {Link}',
 N'[SWMS] Tạm nhập tái xuất {DocNo} — FA đã duyệt, chờ SCS duyệt',
 N'## FA đã duyệt đề nghị lấy hàng về' + @br
 + N'Quản lý FA đã duyệt đề nghị lấy hàng về của chỉ thị tạm nhập tái xuất **{DocNo}**. '
 + N'Hàng **chưa được giao** — chờ quản lý SCS duyệt thì kho mới đưa ra khu Nhận hàng.' + @br
 + N'| | |' + @nl
 + N'|---|---|' + @nl
 + N'| Số phiếu | **{DocNo}** |' + @nl
 + N'| Khách hàng | {Customer} |' + @nl
 + N'| Người đề nghị | {RequestedBy} |' + @nl
 + N'| Quản lý FA duyệt | {ApprovedBy} — {ApprovedAt} |' + @nl
 + N'| FA xin | **{ReqPalletCount}** pallet · **{ReqQty}** pcs |' + @br
 + N'### Pallet FA xin lấy' + @nl
 + N'{ReqPalletsTable}' + @nl
 + N'Cột **Ô đang đứng** cho biết con nào đã ra khu Nhận hàng, con nào còn trong kho phải kéo ra.' + @br
 + N'### Gộp theo model' + @nl
 + N'{ReqLinesTable}' + @br
 + N'Ghi chú của FA: {FaComment}' + @br
 + N'{Link}'),

/* ───────────────────────── 2. DỪNG XUẤT HÀNG ──────────────────────────────
   Điền bởi StopShipmentService.Fill. KHÔNG có {Customer} hay {ReqLinesTable};
   bù lại có phạm vi khoá và lý do dừng.                                       */
(N'FA_BACK_FA_APPROVED_STOP',
 N'FA back hang - DUNG XUAT HANG. Quan ly FA da duyet, cho quan ly SCS duyet. Nguoi nhan lay theo ma chung FA_BACK_FA_APPROVED. Bien dung duoc: {DocNo} {GoodsType} {ScopeType} {ScopeValue} {Reason} {PalletCount} {CreatedBy} {ConfirmedBy} {RequestedBy} {ReqPalletsTable} {ReqPalletCount} {ReqQty} {Now} {Link}. KHONG co {Customer} va {ReqLinesTable}.',
 N'[SWMS] Dừng xuất hàng {DocNo} — FA đã duyệt, chờ SCS duyệt',
 N'## FA đã duyệt đề nghị lấy hàng về' + @br
 + N'Quản lý FA đã duyệt đề nghị lấy hàng về của lệnh dừng xuất **{DocNo}**. '
 + N'Hàng **chưa được giao** — chờ quản lý SCS duyệt thì kho mới đưa ra khu Nhận hàng.' + @br
 + N'| | |' + @nl
 + N'|---|---|' + @nl
 + N'| Số phiếu | **{DocNo}** |' + @nl
 + N'| Phạm vi khoá | {ScopeType} **{ScopeValue}** |' + @nl
 + N'| Lý do dừng | {Reason} |' + @nl
 + N'| Pallet trong phạm vi | {PalletCount} |' + @nl
 + N'| FA xin | **{ReqPalletCount}** pallet · **{ReqQty}** pcs |' + @br
 + N'### Pallet FA xin lấy' + @nl
 + N'{ReqPalletsTable}' + @nl
 + N'Cột **Ô đang đứng** cho biết con nào đã ra khu Nhận hàng, con nào còn trong kho phải kéo ra.' + @br
 + N'{Link}'),

/* ───────────────────────── 3. HÀNG BẤT THƯỜNG (NG) ────────────────────────
   Điền bởi FaBackHubService.DienMau — bộ biến HẸP NHẤT. Trước 28/12 loại này
   KHÔNG gửi thư nào.                                                          */
(N'FA_BACK_FA_APPROVED_NG',
 N'FA back hang - HANG BAT THUONG (NG). Quan ly FA da duyet, cho quan ly SCS duyet. Nguoi nhan lay theo ma chung FA_BACK_FA_APPROVED. Bien dung duoc CHI GOM: {DocNo} {GoodsType} {ReqPalletsTable} {ReqPalletCount} {ReqQty} {ApprovedBy} {Now} {Link}.',
 N'[SWMS] Hàng bất thường {DocNo} — FA đã duyệt, chờ SCS duyệt',
 N'## FA đã duyệt đề nghị lấy hàng về' + @br
 + N'Quản lý FA đã duyệt đề nghị lấy hàng về của phiếu hàng bất thường **{DocNo}**. '
 + N'Hàng **chưa được giao** — chờ quản lý SCS duyệt thì kho mới đưa ra khu Nhận hàng.' + @br
 + N'| | |' + @nl
 + N'|---|---|' + @nl
 + N'| Số phiếu | **{DocNo}** |' + @nl
 + N'| Loại hàng | {GoodsType} |' + @nl
 + N'| Quản lý FA duyệt | {ApprovedBy} — {Now} |' + @nl
 + N'| FA xin | **{ReqPalletCount}** pallet · **{ReqQty}** pcs |' + @br
 + N'### Pallet FA xin lấy' + @nl
 + N'{ReqPalletsTable}' + @nl
 + N'Cột **Ô đang đứng** cho biết con nào đã ra khu Nhận hàng, con nào còn trong kho phải kéo ra.' + @br
 + N'{Link}'),

/* ───────────────────────── 4. OTHER ───────────────────────────────────────
   FA tự phát hiện pallet có vấn đề và tự nhập mã. Không có phiếu nguồn, nên
   thư KHÔNG nói gì về phạm vi hay khách hàng — chỉ danh sách pallet.           */
(N'FA_BACK_FA_APPROVED_OTHER',
 N'FA back hang - OTHER (FA tu de nghi). Quan ly FA da duyet, cho quan ly SCS duyet. Nguoi nhan lay theo ma chung FA_BACK_FA_APPROVED. Bien dung duoc CHI GOM: {DocNo} {GoodsType} {ReqPalletsTable} {ReqPalletCount} {ReqQty} {ApprovedBy} {Now} {Link}.',
 N'[SWMS] Other {DocNo} — FA đã duyệt, chờ SCS duyệt',
 N'## FA đã duyệt đề nghị lấy hàng về' + @br
 + N'FA tự đề nghị lấy một số pallet về kiểm, và quản lý FA đã duyệt (**{DocNo}**). '
 + N'Hàng **chưa được giao** — chờ quản lý SCS duyệt thì kho mới đưa ra khu Nhận hàng.' + @br
 + N'| | |' + @nl
 + N'|---|---|' + @nl
 + N'| Số đề nghị | **{DocNo}** |' + @nl
 + N'| Quản lý FA duyệt | {ApprovedBy} — {Now} |' + @nl
 + N'| FA xin | **{ReqPalletCount}** pallet · **{ReqQty}** pcs |' + @br
 + N'### Pallet FA xin lấy' + @nl
 + N'{ReqPalletsTable}' + @nl
 + N'Đây là đề nghị KHÔNG theo phiếu nguồn nào — danh sách dưới là toàn bộ phạm vi.' + @br
 + N'{Link}');

/* ---- XEM TRƯỚC -------------------------------------------------------- */
PRINT N'=== BON MAU THU FA BACK HANG ===';
IF @WhatIf = 1 PRINT N'=== CHE DO XEM TRUOC (@WhatIf = 1) — khong ghi gi ===';

SELECT  m.code,
        CASE WHEN e.code IS NULL THEN N'SE THEM MOI'
             WHEN @GhiDe = 1     THEN N'SE GHI DE'
             ELSE N'da co — BO QUA' END AS [hanh_dong],
        m.subject_t AS [tieu_de],
        LEN(m.body_t) AS [do_dai_than_thu]
FROM    @mau m
LEFT JOIN mail.email_events e ON e.code = m.code
ORDER BY m.code;

/* Mã người nhận dùng chung — phải CÒN và phải CÓ người nhận. */
SELECT  N'MA NGUOI NHAN DUNG CHUNG' AS [muc],
        N'FA_BACK_FA_APPROVED' AS [code],
        CASE WHEN EXISTS (SELECT 1 FROM mail.email_events
                          WHERE code = N'FA_BACK_FA_APPROVED')
             THEN N'co' ELSE N'THIEU — chay fa_back_mail_chung.sql truoc' END AS [co_trong_email_events],
        (SELECT COUNT(*) FROM mail.email_config
         WHERE event_code = N'FA_BACK_FA_APPROVED'
           AND is_active = 1 AND is_deleted = 0)  AS [so_dong_nguoi_nhan];

IF @WhatIf = 1
BEGIN
    PRINT N'';
    PRINT N'Dat @WhatIf = 0 roi chay lai de ghi that.';
    RETURN;
END;

/* ---- GHI --------------------------------------------------------------- */
BEGIN TRY
    BEGIN TRAN;

    DECLARE @sort int;
    SELECT @sort = ISNULL(MAX(sort_order), 0) FROM mail.email_events;

    /* Thêm mã còn thiếu */
    INSERT INTO mail.email_events
        (code, module, name_key, description, subject_template, body_template,
         is_active, sort_order)
    SELECT  m.code, N'SHIP', N'email.' + m.code, m.mo_ta, m.subject_t, m.body_t,
            1,
            @sort + ROW_NUMBER() OVER (ORDER BY m.code)
    FROM    @mau m
    WHERE   NOT EXISTS (SELECT 1 FROM mail.email_events e WHERE e.code = m.code);

    PRINT N'   + Da them ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' ma moi.';

    /* Ghi đè nếu được yêu cầu */
    IF @GhiDe = 1
    BEGIN
        UPDATE  e
        SET     e.description      = m.mo_ta,
                e.subject_template = m.subject_t,
                e.body_template    = m.body_t,
                e.is_active        = 1
        FROM    mail.email_events e
        JOIN    @mau m ON m.code = e.code;

        PRINT N'   + Da ghi de ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' mau ve ban goc.';
    END;

    COMMIT;
    PRINT N'=== XONG ===';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO

SET NOEXEC OFF;
GO
