/* ============================================================================
   SUA 4 MAU MAIL CUA DUNG XUAT HANG
   ----------------------------------------------------------------------------
   Ba loi anh Gnurt bao 23/12:

     1. Subject khong theo quy uoc. Dang la "[Stop shipment] ..." trong khi moi
        mail khac dung "[SWMS] ...".
     2. Subject KHONG CO DAU tieng Viet ("cho SCS xac nhan", "DA KHOA", "xin go",
        "DA GO"). Than mail thi CO dau san, va bo gui mail dung UTF-8 day du
        (SubjectEncoding / BodyEncoding / HeadersEncoding) nen day KHONG phai loi
        ma hoa — chinh mau subject viet khong dau.
     3. Mail xin go hien LY DO DUNG XUAT thay vi ly do xin go.

   VI SAO CHAY LAI stop_shipment_schema.sql KHONG SUA DUOC
   -------------------------------------------------------
   Script do dung "IF NOT EXISTS ... INSERT". CSDL cua anh DA CO du 4 su kien nen
   no bo qua ca 4, khong doi mot chu nao. Phai UPDATE, va day la script do.

   LOI 3 SUA O HAI NOI
   -------------------
   Tang code (StopShipmentService.Fill, delta 23/12): bo phep re theo trang thai.
   Ban cu {Reason} tra ReleaseReason khi phieu dang pending_release, con lai tra
   Reason — mot BIEN doi nghia theo trang thai phieu tai thoi diem gui. Nay moi
   cot mot bien: {Reason} = ly do dung xuat, {ReleaseReason} = ly do xin go.
   Script nay doi mau cho khop.

   ⚠ PHAI CHAY CUNG DOT voi code. Chay script truoc khi deploy thi mau dung
     {ReleaseReason} ma code chua biet bien do -> mail hien nguyen chu
     "{ReleaseReason}". Deploy code truoc khi chay script thi mau con {Reason} ->
     mail hien ly do dung xuat (nhu hien nay, khong te hon).

   ----------------------------------------------------------------------------
   AN TOAN
   - CHI CHAY TREN CSDL _DEV. Ngoai _DEV la dung han.
   - @WhatIf = 1 (MAC DINH): chi IN RA, KHONG ghi mot dong nao.
   - Chay lai duoc nhieu lan (idempotent).
   - THAN MAIL: chi doi DUNG placeholder sai bang REPLACE, KHONG ghi de ca mau —
     de khong xoa mat chinh sua anh da lam tren man soan mau ben Web.
     SUBJECT thi ghi de, vi do chinh la thu can sua.
   ========================================================================== */

SET NOCOUNT ON;

DECLARE @db sysname = DB_NAME();

IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay chi duoc chay tren CSDL _DEV. Dang o [%s].',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

/* Ten bang tam RIENG cho script nay, va DROP o BATCH RIENG.
   Bang tam song het PHIEN lam viec; SQL Server bien dich ca batch truoc khi
   chay, nen neu bang dang ton tai voi cot khac thi cau INSERT hong ngay luc
   bien dich -> cau DROP khong bao gio chay. Dinh loi nay 23/12 voi #cfg.        */
IF OBJECT_ID('tempdb..#cfg_stopmail') IS NOT NULL DROP TABLE #cfg_stopmail;
GO

CREATE TABLE #cfg_stopmail (WhatIf bit NOT NULL);
INSERT INTO #cfg_stopmail (WhatIf) VALUES (1);     -- <<< DAT 0 DE CHAY THAT
GO

DECLARE @WhatIf bit = (SELECT TOP 1 WhatIf FROM #cfg_stopmail);

PRINT N'=== SUA MAU MAIL DUNG XUAT HANG ===';
PRINT N'CSDL: ' + DB_NAME();
PRINT N'Che do: ' + CASE WHEN @WhatIf = 1
                         THEN N'@WhatIf = 1 — CHI IN, KHONG GHI'
                         ELSE N'@WhatIf = 0 — GHI THAT' END;
PRINT N'';

IF OBJECT_ID('mail.email_events') IS NULL
BEGIN
    RAISERROR(N'Khong thay bang mail.email_events — chay stop_shipment_schema.sql truoc.',
              16, 1);
    SET NOEXEC ON;
END
GO

DECLARE @WhatIf bit = (SELECT TOP 1 WhatIf FROM #cfg_stopmail);

/* ---------------------------------------------------------------------------
   Bon subject moi. Theo dung quy uoc cua cac module khac:
       [SWMS] Hang bat thuong {DocNo} — ...
   nen o day la:
       [SWMS] Dung xuat hang {DocNo} — ...
   --------------------------------------------------------------------------- */
DECLARE @subj table (code nvarchar(100) PRIMARY KEY, s nvarchar(400));

INSERT INTO @subj (code, s) VALUES
    (N'STOP_SHIPMENT_REQUESTED',
     N'[SWMS] Dừng xuất hàng {DocNo} — chờ SCS xác nhận: {ScopeType} {ScopeValue}'),
    (N'STOP_SHIPMENT_CONFIRMED',
     N'[SWMS] Dừng xuất hàng {DocNo} — ĐÃ KHOÁ: {ScopeType} {ScopeValue} ({PalletCount} pallet)'),
    (N'STOP_SHIPMENT_RELEASE_REQUESTED',
     N'[SWMS] Dừng xuất hàng {DocNo} — xin gỡ, chờ SCS duyệt: {ScopeType} {ScopeValue}'),
    (N'STOP_SHIPMENT_RELEASED',
     N'[SWMS] Dừng xuất hàng {DocNo} — ĐÃ GỠ: {ScopeType} {ScopeValue}');

PRINT N'--- 1. SUBJECT: truoc -> sau ---';

SELECT  e.code                                   AS [Su kien],
        e.subject_template                       AS [Subject dang co],
        v.s                                      AS [Subject moi],
        CASE WHEN e.subject_template = v.s THEN N'da dung'
             ELSE N'SE DOI' END                  AS [Ket qua]
FROM    mail.email_events e
JOIN    @subj v ON v.code = e.code
ORDER BY e.code;

PRINT N'';
PRINT N'--- 2. THAN MAIL: placeholder can doi ---';

SELECT  e.code                                    AS [Su kien],
        CASE WHEN e.body_template LIKE N'%{Reason}%'
             THEN N'co {Reason} -> doi thanh {ReleaseReason}'
             ELSE N'khong co {Reason}, bo qua' END AS [Ly do xin go],
        CASE WHEN e.body_template LIKE N'%{ConfirmedBy}%'
             THEN N'co {ConfirmedBy} -> doi thanh {ReleasedBy}'
             ELSE N'khong co {ConfirmedBy}, bo qua' END AS [Nguoi duyet go]
FROM    mail.email_events e
WHERE   e.code IN (N'STOP_SHIPMENT_RELEASE_REQUESTED', N'STOP_SHIPMENT_RELEASED')
ORDER BY e.code;

PRINT N'';

IF @WhatIf = 1
BEGIN
    PRINT N'   [WhatIf] CHUA GHI GI. Doc hai bang tren, roi dat @WhatIf = 0';
    PRINT N'            (dong INSERT INTO #cfg_stopmail o tren) de chay that.';
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        /* 2a. Subject — GHI DE, day la thu can sua. */
        UPDATE  e
        SET     e.subject_template = v.s,
                e.updated_at       = SYSDATETIME(),
                e.updated_by       = N'stop_mail_sua_mau.sql'
        FROM    mail.email_events e
        JOIN    @subj v ON v.code = e.code
        WHERE   e.subject_template <> v.s OR e.subject_template IS NULL;

        PRINT N'   Subject: ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong doi.';

        /* 2b. Than mail xin go: {Reason} -> {ReleaseReason}.
               Mau nay chi co DUNG MOT cho dung {Reason}, la dong
               "| Ly do xin go | {Reason} |" — da doi chieu trong script goc. */
        UPDATE  mail.email_events
        SET     body_template = REPLACE(body_template, N'{Reason}', N'{ReleaseReason}'),
                updated_at    = SYSDATETIME(),
                updated_by    = N'stop_mail_sua_mau.sql'
        WHERE   code = N'STOP_SHIPMENT_RELEASE_REQUESTED'
          AND   body_template LIKE N'%{Reason}%';

        PRINT N'   Than mail xin go: ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong doi.';

        /* 2c. Than mail da go: {ConfirmedBy} -> {ReleasedBy}.
               Mau nay in nguoi DUYET GO, ma bien {ConfirmedBy} truoc day tu doi
               nghia thanh ReleasedBy khi phieu da released. Bo phep re do o tang
               code roi nen phai goi dung ten bien. */
        UPDATE  mail.email_events
        SET     body_template = REPLACE(body_template, N'{ConfirmedBy}', N'{ReleasedBy}'),
                updated_at    = SYSDATETIME(),
                updated_by    = N'stop_mail_sua_mau.sql'
        WHERE   code = N'STOP_SHIPMENT_RELEASED'
          AND   body_template LIKE N'%{ConfirmedBy}%';

        PRINT N'   Than mail da go: ' + CAST(@@ROWCOUNT AS nvarchar(10)) + N' dong doi.';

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
PRINT N'--- 3. DOI CHIEU SAU KHI CHAY ---';

SELECT  e.code                     AS [Su kien],
        e.subject_template         AS [Subject],
        CASE WHEN e.subject_template LIKE N'[[]SWMS]%' THEN N'OK'
             ELSE N'VAN SAI TIEN TO' END AS [Tien to],
        CASE WHEN e.body_template LIKE N'%{ReleaseReason}%' THEN N'co'
             ELSE N'-' END         AS [Than co ReleaseReason],
        CASE WHEN e.body_template LIKE N'%{ReleasedBy}%' THEN N'co'
             ELSE N'-' END         AS [Than co ReleasedBy],
        e.updated_at               AS [Sua luc],
        e.updated_by               AS [Sua boi]
FROM    mail.email_events e
WHERE   e.code LIKE N'STOP[_]SHIPMENT%'
ORDER BY e.sort_order, e.code;

PRINT N'';
PRINT N'--- 4. Nguoi nhan cua 4 su kien (phai co du, neu khong mail khong di dau) ---';

SELECT  e.code                      AS [Su kien],
        COUNT(c.id)                 AS [So dong nguoi nhan]
FROM    mail.email_events e
LEFT JOIN mail.email_config c ON c.event_code = e.code
WHERE   e.code LIKE N'STOP[_]SHIPMENT%'
GROUP BY e.code
ORDER BY e.code;

PRINT N'';
PRINT N'=== Het ===';
GO

SET NOEXEC OFF;
