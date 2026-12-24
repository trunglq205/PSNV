/* ============================================================================
   MỤC 6 — MAIL BÁO SCS KHI QUẢN LÝ FA DUYỆT ĐỀ NGHỊ LẤY HÀNG VỀ
   ----------------------------------------------------------------------------
   Khai sự kiện mail STOP_BACK_FA_APPROVED cho luồng back của phiếu dừng xuất.

   Vì sao cần: luồng TNTX vốn đã bắn mail ở đúng bước này
   (RETURN_BACK_FA_APPROVED), còn luồng dừng xuất thì KHÔNG có lá nào — SCS chỉ
   biết có việc khi tình cờ mở phiếu ra xem. Đây là bước duy nhất trong luồng
   back mà người phải hành động tiếp nằm ở bộ phận khác.

   CHẠY SCRIPT NÀY TRƯỚC KHI DEPLOY CODE. Thiếu nó thì code vẫn chạy bình
   thường, chỉ ghi một dòng cảnh báo vào log và không gửi mail — StopShipment
   Service.NotifyAsync cố ý không ném khi chưa khai sự kiện.

   SAU KHI CHẠY: phải vào màn Cấu hình email khai NGƯỜI NHẬN cho sự kiện này,
   nếu không vẫn chưa ai nhận được thư. Script chỉ tạo mẫu, không đoán người
   nhận hộ.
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
IF OBJECT_ID('tempdb..#cfg_stopbackmail') IS NOT NULL DROP TABLE #cfg_stopbackmail;
GO
CREATE TABLE #cfg_stopbackmail (WhatIf bit NOT NULL);
INSERT INTO #cfg_stopbackmail (WhatIf) VALUES (1);   /* <<< ĐỔI THÀNH 0 ĐỂ GHI THẬT */
GO

DECLARE @WhatIf bit = (SELECT TOP 1 WhatIf FROM #cfg_stopbackmail);

IF @WhatIf = 1
    PRINT N'=== CHE DO XEM TRUOC (@WhatIf = 1) — khong ghi gi ===';
ELSE
    PRINT N'=== CHE DO GHI THAT (@WhatIf = 0) ===';

/* Xếp ngay sau 4 sự kiện stop đang có, để nó đứng cùng nhóm trên màn cấu hình. */
DECLARE @sort int =
    ISNULL((SELECT MAX(sort_order) FROM mail.email_events WHERE code LIKE N'STOP[_]%'), 0) + 1;

IF EXISTS (SELECT 1 FROM mail.email_events WHERE code = N'STOP_BACK_FA_APPROVED')
BEGIN
    PRINT N'   STOP_BACK_FA_APPROVED da co — khong dong vao (giu nguyen noi dung anh da soan).';
END
ELSE IF @WhatIf = 1
BEGIN
    PRINT N'   [xem truoc] SE THEM su kien STOP_BACK_FA_APPROVED voi sort_order = ' + CAST(@sort AS nvarchar(10));
END
ELSE
BEGIN
    INSERT INTO mail.email_events
        (code, module, name_key, description, subject_template, body_template, is_active, sort_order)
    VALUES
        (N'STOP_BACK_FA_APPROVED', N'SHIP', N'email.STOP_BACK_FA_APPROVED',
         N'Quan ly FA da duyet de nghi lay hang ve cua phieu dung xuat — bao SCS vao duyet tiep. Nguoi nhan: quan ly SCS.',
         N'[SWMS] Dừng xuất hàng {DocNo} — FA đã duyệt, chờ SCS duyệt',
         N'## FA đã duyệt đề nghị lấy hàng về' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Quản lý FA đã duyệt đề nghị lấy hàng về của phiếu **{DocNo}**. '
         + N'Hàng **vẫn đang khoá** và **chưa được giao** — chờ quản lý SCS duyệt thì kho mới đưa ra khu Nhận hàng.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'| | |' + CHAR(13) + CHAR(10)
         + N'|---|---|' + CHAR(13) + CHAR(10)
         + N'| Phạm vi | {ScopeType} **{ScopeValue}** |' + CHAR(13) + CHAR(10)
         + N'| Lý do dừng | {Reason} |' + CHAR(13) + CHAR(10)
         + N'| Số pallet đang khớp | **{PalletCount}** |' + CHAR(13) + CHAR(10)
         + N'| Lúc | {Now} |' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'{Link}',
         1, @sort);

    PRINT N'   + Da them STOP_BACK_FA_APPROVED (sort_order = ' + CAST(@sort AS nvarchar(10)) + N').';
END
GO

/* ── Nhắc việc còn lại: khai người nhận ──────────────────────────────────── */
IF EXISTS (SELECT 1 FROM mail.email_events WHERE code = N'STOP_BACK_FA_APPROVED')
BEGIN
    DECLARE @n int =
        (SELECT COUNT(*) FROM mail.email_config WHERE event_code = N'STOP_BACK_FA_APPROVED');

    IF @n = 0
        PRINT N'!! CHUA KHAI NGUOI NHAN cho STOP_BACK_FA_APPROVED. Vao man Cau hinh email '
            + N'them it nhat mot dong TO (quan ly SCS), neu khong mail se khong duoc gui.';
    ELSE
        PRINT N'   Da co ' + CAST(@n AS nvarchar(10)) + N' dong nguoi nhan.';
END
GO

/* ── Đối chiếu: các sự kiện mail của nhóm dừng xuất ─────────────────────── */
PRINT N'';
PRINT N'=== Cac su kien mail nhom STOP ===';

SELECT  e.code                AS [Ma],
        e.sort_order          AS [ThuTu],
        e.is_active           AS [Bat],
        LEFT(e.subject_template, 60) AS [TieuDe],
        (SELECT COUNT(*) FROM mail.email_config c
         WHERE c.event_code = e.code)  AS [SoNguoiNhan]
FROM    mail.email_events e
WHERE   e.code LIKE N'STOP[_]%'
ORDER BY e.sort_order;
GO

IF OBJECT_ID('tempdb..#cfg_stopbackmail') IS NOT NULL DROP TABLE #cfg_stopbackmail;
GO

SET NOEXEC OFF;
GO
