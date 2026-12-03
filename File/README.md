/* ============================================================================
   SUA NOI DUNG MAIL "HANG BAT THUONG" — phan THU TU XU LY
   ----------------------------------------------------------------------------
   Vi sao: mail nay gui MOT LAN, luc Leader SCS duyet phieu, toi ca OQC va FA
   (nguoi nhan lay tu master.email_config). Noi dung dang mo ta luong CU — con
   buoc "FA ket luan OK/NG" va khong noi OQC dat la dong phieu ngay. Doc theo
   do thi OQC va FA lam sai thu tu.

   Mau nam o master.email_events, ma su kien RECEIVING_ABNORMAL:
       subject_template  nvarchar(300)
       body_template     nvarchar(max)   — viet bang MARKDOWN

   MAC DINH CHI XEM. Dat @Apply = 1 moi ghi.
   Muc 1 in ra noi dung HIEN TAI truoc khi ghi de, de con duong lui.

   BIEN DUNG DUOC (dung 9 cai nay, chep tu NgReportService.Fill):
       {Link} {DocNo} {PalletCode} {Model} {NgType}
       {Description} {LeaderBy} {DiscoveredAt} {Now}
   Go sai ten bien thi mail gui ra nguyen chu {TenBien} — khong bao loi.

   Markdig dang bat: bang, danh sach dau dong, danh sach danh so, blockquote,
   h1-h3, link. The HTML go trong mau se hien thanh CHU (DisableHtml).

   Chay tren DEV. Sai database thi script tu dung.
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
   MUC 1 — NOI DUNG HIEN TAI (chi doc)
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 1: Noi dung dang co';
GO

SELECT  e.code              AS [MaSuKien],
        e.module            AS [PhanHe],
        e.is_active         AS [DangBat],
        e.subject_template  AS [TieuDe],
        e.updated_at        AS [SuaLanCuoi],
        e.updated_by        AS [SuaBoi]
FROM    master.email_events e
WHERE   e.code = N'RECEIVING_ABNORMAL';
GO

/* body_template la nvarchar(max) — de rieng mot cot cho de doc.
   Trong SSMS nen bat "Results To Text" (Ctrl+T) thi moi thay het. */
SELECT  e.body_template AS [ThanMail_HienTai]
FROM    master.email_events e
WHERE   e.code = N'RECEIVING_ABNORMAL';
GO

PRINT N'   -> Rong = chua khai su kien. Luc do code bo qua, KHONG gui mail nao';
PRINT N'      (NgReportService ghi canh bao vao log chu khong gui mail trang).';
GO


/* ========================================================================
   MUC 2 — GHI NOI DUNG MOI
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 2: Ghi noi dung moi';
GO

DECLARE @Apply bit = 0;        -- <<< dat 1 de GHI THAT

DECLARE @subject nvarchar(300) =
    N'[SWMS] Hàng bất thường {DocNo} — {NgType} — pallet {PalletCode}';

/* Than mail. Luu y khi sua tay: trong T-SQL, dau nhay don phai go HAI LAN.
   Noi dung duoi day co y khong dung dau nhay don nao. */
DECLARE @body nvarchar(max) = N'Phiếu **{DocNo}** đã được {LeaderBy} duyệt lúc {Now}.

| Phiếu | **{DocNo}** |
|---|---|
| **Pallet** | {PalletCode} |
| **Model** | {Model} |
| **Loại bất thường** | {NgType} |
| **Phát hiện lúc** | {DiscoveredAt} |

**Mô tả:** {Description}

Pallet đã bị đánh dấu NG nên **không lên được phiếu xuất** cho tới khi phiếu này đóng.

### Thứ tự xử lý

1. **OQC đánh giá**
2. **FA xử lý và xác nhận**
3. **OQC đánh giá lại**

[Mở phiếu trên SWMS]({Link})';

/* Chan go sai ten bien: mail gui ra nguyen chu {TenBien} chu khong bao loi,
   nen phai kiem truoc khi ghi. */
DECLARE @bad nvarchar(max) = N'';
DECLARE @t nvarchar(max) = @subject + @body;
DECLARE @i int = 1, @j int;
WHILE 1 = 1
BEGIN
    SET @i = CHARINDEX(N'{', @t, @i);
    IF @i = 0 BREAK;
    SET @j = CHARINDEX(N'}', @t, @i);
    IF @j = 0 BREAK;
    DECLARE @v nvarchar(100) = SUBSTRING(@t, @i, @j - @i + 1);
    IF @v NOT IN (N'{Link}', N'{DocNo}', N'{PalletCode}', N'{Model}', N'{NgType}',
                  N'{Description}', N'{LeaderBy}', N'{DiscoveredAt}', N'{Now}')
       AND CHARINDEX(@v, @bad) = 0
        SET @bad = @bad + @v + N' ';
    SET @i = @j + 1;
END

IF @bad <> N''
BEGIN
    PRINT N'   DUNG: mau co bien KHONG dung duoc: ' + @bad;
    PRINT N'   Sua lai trong script roi chay lai. Khong ghi gi.';
END
ELSE IF NOT EXISTS (SELECT 1 FROM master.email_events WHERE code = N'RECEIVING_ABNORMAL')
BEGIN
    PRINT N'   DUNG: chua khai su kien RECEIVING_ABNORMAL trong master.email_events.';
    PRINT N'   Khai su kien truoc (man Cau hinh email), roi chay lai script nay.';
END
ELSE IF @Apply = 0
BEGIN
    PRINT N'   Moi bien trong mau deu hop le.';
    PRINT N'   @Apply = 0 -> CHI XEM, khong ghi gi. Dat @Apply = 1 roi chay lai.';
END
ELSE
BEGIN
    UPDATE  master.email_events
    SET     subject_template = @subject,
            body_template    = @body,
            updated_at       = SYSDATETIME(),
            updated_by       = N'ng-flow-0312'
    WHERE   code = N'RECEIVING_ABNORMAL';

    PRINT N'   DA GHI noi dung moi (' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong).';
END
GO


/* ========================================================================
   MUC 3 — XAC NHAN (chi doc)
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 3: Xac nhan';
GO

SELECT  e.subject_template AS [TieuDe_SauKhiGhi],
        e.updated_at       AS [SuaLanCuoi],
        e.updated_by       AS [SuaBoi]
FROM    master.email_events e
WHERE   e.code = N'RECEIVING_ABNORMAL';
GO

SELECT  e.body_template AS [ThanMail_SauKhiGhi]
FROM    master.email_events e
WHERE   e.code = N'RECEIVING_ABNORMAL';
GO

PRINT N'';
PRINT N'-> Xem thu that: vao man Hang bat thuong > Cau hinh > tab Mail,';
PRINT N'   o do co o Xem truoc dung chinh bo render cua he thong.';
PRINT N'-> Mail chi gui khi Leader SCS DUYET phieu. Muon thu thi can mot phieu';
PRINT N'   dang nhap — chay dummy_ng_1_nhap.sql de tao.';
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
