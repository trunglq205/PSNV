/* ============================================================================
   MỤC 1 (25/12) — MỘT SỰ KIỆN MAIL DÙNG CHUNG CHO CẢ BỐN LOẠI HÀNG BACK
   ----------------------------------------------------------------------------
   Trước đây lá thư "quản lý FA đã duyệt đề nghị back" có HAI mã sự kiện:
     RETURN_BACK_FA_APPROVED  (tạm nhập tái xuất)
     STOP_BACK_FA_APPROVED    (dừng xuất hàng)
   và hàng bất thường / FA tự đề nghị thì KHÔNG có mã nào cả.

   Từ mục 3 (24/12) cả bốn loại đi chung MỘT luồng duyệt trên MỘT màn, và người
   nhận lá thư này luôn là quản lý SCS — cùng nhóm người, cùng một việc. Nên gộp
   về một mã: FA_BACK_FA_APPROVED. Loại hàng nằm trong thân thư qua {GoodsType}.

   ⚠ RÀNG BUỘC QUAN TRỌNG VỀ BIẾN CỦA MẪU
   Một mẫu dùng chung thì được HAI BỘ ĐIỀN khác nhau điền: StopShipmentService
   (phiếu dừng xuất) và ReturnBackFlowService (TNTX). Mỗi bộ chỉ biết biến của
   nó. Mẫu dưới đây CHỈ dùng bốn biến mà CẢ HAI bộ đều có:
       {DocNo}  {GoodsType}  {Link}  {Now}
   Thêm biến riêng của một bên — ví dụ {ScopeValue} của phiếu dừng xuất hay
   {ReqQty} của TNTX — thì thư gửi từ luồng kia sẽ hiện NGUYÊN CHỮ "{ScopeValue}"
   trong thân thư. Sửa mẫu trên màn Cấu hình email thì nhớ điều này.

   HAI MÃ CŨ GIỮ NGUYÊN trong CSDL: không xoá, để không mất lịch sử đã gửi.
   Chúng chỉ không còn được dùng để gửi nữa.

   CHẠY TRƯỚC KHI DEPLOY. Chưa chạy thì luồng duyệt back KHÔNG gửi thư nào —
   dịch vụ ghi cảnh báo "chưa khai sự kiện mail" rồi bỏ qua, phiếu vẫn ghi xong.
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

/* ── Tham số: @WhatIf = 1 xem trước, = 0 ghi thật ────────────────────────── */
IF OBJECT_ID('tempdb..#cfg_fabackmail') IS NOT NULL DROP TABLE #cfg_fabackmail;
GO
CREATE TABLE #cfg_fabackmail (WhatIf bit NOT NULL);
GO
INSERT INTO #cfg_fabackmail (WhatIf) VALUES (1);   /* <<< ĐỔI THÀNH 0 ĐỂ GHI THẬT */
GO

DECLARE @WhatIf bit = (SELECT TOP 1 WhatIf FROM #cfg_fabackmail);

IF @WhatIf = 1
    PRINT N'=== CHE DO XEM TRUOC (@WhatIf = 1) — khong ghi gi ===';
ELSE
    PRINT N'=== CHE DO GHI THAT (@WhatIf = 0) ===';

DECLARE @sort int =
    ISNULL((SELECT MAX(sort_order) FROM mail.email_events WHERE code LIKE N'FA[_]%'), 0) + 1;

IF EXISTS (SELECT 1 FROM mail.email_events WHERE code = N'FA_BACK_FA_APPROVED')
BEGIN
    PRINT N'   FA_BACK_FA_APPROVED da co san — bo qua, KHONG ghi de mau dang dung.';
END
ELSE IF @WhatIf = 1
BEGIN
    PRINT N'   [xem truoc] SE THEM su kien FA_BACK_FA_APPROVED voi sort_order = '
          + CAST(@sort AS nvarchar(10));
END
ELSE
BEGIN
    INSERT INTO mail.email_events
        (code, module, name_key, description, subject_template, body_template, is_active, sort_order)
    VALUES
        (N'FA_BACK_FA_APPROVED', N'SHIP', N'email.FA_BACK_FA_APPROVED',
         N'Quan ly FA da duyet de nghi lay hang ve — bao quan ly SCS vao duyet tiep. Dung chung cho ca bon loai hang (TNTX, dung xuat, hang bat thuong, FA tu de nghi). Nguoi nhan: quan ly SCS.',
         N'[SWMS] {GoodsType} {DocNo} — FA đã duyệt, chờ SCS duyệt',
         N'## FA đã duyệt đề nghị lấy hàng về' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Quản lý FA đã duyệt đề nghị lấy hàng về của phiếu **{DocNo}** ({GoodsType}). '
         + N'Hàng **chưa được giao** — chờ quản lý SCS duyệt thì kho mới đưa ra khu Nhận hàng.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'| | |' + CHAR(13) + CHAR(10)
         + N'|---|---|' + CHAR(13) + CHAR(10)
         + N'| Loại hàng | **{GoodsType}** |' + CHAR(13) + CHAR(10)
         + N'| Số phiếu | **{DocNo}** |' + CHAR(13) + CHAR(10)
         + N'| Lúc | {Now} |' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'{Link}',
         1, @sort);

    PRINT N'   + Da them FA_BACK_FA_APPROVED (sort_order = ' + CAST(@sort AS nvarchar(10)) + N').';
END
GO

/* ── Cảnh báo người nhận ─────────────────────────────────────────────────── */
/* mail.email_config khoá theo event_code (CHUỖI), không phải event_id — bản
   đầu 25/12 tôi đoán là khoá số và script lỗi "Invalid column name 'event_id'".
   Đối chiếu từ StopShipmentRepository: WHERE c.event_code = @eventCode. */
IF NOT EXISTS (SELECT 1 FROM mail.email_config c
               WHERE c.event_code = N'FA_BACK_FA_APPROVED'
                 AND c.is_active = 1 AND c.is_deleted = 0)
BEGIN
    PRINT N'';
    PRINT N'⚠ FA_BACK_FA_APPROVED CHUA KHAI NGUOI NHAN NAO.';
    PRINT N'  Khai o: man "FA back hang" -> nut "Cau hinh email" -> tab duy nhat.';
    PRINT N'  Chua khai thi dich vu ghi canh bao roi BO QUA, thu khong di.';
END
GO

/* Hai ma cu KHONG bi dung toi. Kiem lai cho chac: */
PRINT N'';
PRINT N'--- Hai ma cu (giu lai cho lich su, khong con dung de gui) ---';
SELECT  e.code, e.is_active,
        (SELECT COUNT(*)
         FROM   mail.email_config c
         WHERE  c.event_code = e.code
           AND  c.is_active = 1 AND c.is_deleted = 0) AS [So_nguoi_nhan]
FROM    mail.email_events e
WHERE   e.code IN (N'RETURN_BACK_FA_APPROVED', N'STOP_BACK_FA_APPROVED');
GO

IF OBJECT_ID('tempdb..#cfg_fabackmail') IS NOT NULL DROP TABLE #cfg_fabackmail;
GO
SET NOEXEC OFF;
GO
PRINT N'=== XONG ===';
GO
