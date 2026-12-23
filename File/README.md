/* ============================================================================
   STOP SHIPMENT — BẢNG PHIẾU, LOẠI EVENT, SỰ KIỆN MAIL
   ----------------------------------------------------------------------------
   Nền đã có sẵn trong CSDL, script này KHÔNG dựng lại:
     • wms.pallets.stop_shipment (bit, mặc định 0) đã tồn tại;
     • lệnh xuất đã loại pallet có cờ này khi phân bổ (FIFO và chỉ định);
     • báo cáo Thiếu hàng đã xếp nó vào nhóm không xuất được;
     • mặt cắt kệ (Web + PDA) đã hiện dấu Stop shipment.
   Cái thiếu là QUY TRÌNH: không chỗ nào ghi vào cờ đó. Script này tạo phần
   thiếu ở tầng dữ liệu.

   PHIẾU LÀ MỘT LUẬT, KHÔNG PHẢI DANH SÁCH PALLET CHỐT CỨNG
   --------------------------------------------------------
   Mỗi phiếu giữ một luật: "model X" hoặc "lot_name Y". Cờ của một pallet bằng 1
   khi và chỉ khi pallet đó khớp ÍT NHẤT MỘT phiếu đang hiệu lực. Ba hệ quả, cả
   ba đều là lý do chọn cách này:

     • Hàng nhập SAU khớp luật thì tự khoá — đúng nhánh Jupiter của flow, nơi
       thông tin stop về trước khi hàng về.
     • Hai phiếu chồng nhau: gỡ một phiếu, pallet VẪN khoá vì còn phiếu kia.
     • Tách pallet tự chạy đúng: pallet con chứa model tốt không khớp luật nên
       tự mở; pallet gốc còn model lỗi vẫn khoá. Không phải viết logic riêng
       cho việc tách.

   "ĐANG HIỆU LỰC" GỒM CẢ pending_release
   --------------------------------------
   OQC xin gỡ xong, hàng VẪN khoá cho tới khi SCS duyệt gỡ. Nên tập luật đang
   hiệu lực là doc_status IN ('active', 'pending_release') — không phải chỉ
   'active'. Bỏ sót chỗ này là hàng tự mở ngay khi OQC bấm xin gỡ.

   MODEL ĐỌC QUA wms.v_box_qty, KHÔNG ĐỌC wms.boxes.model
   ------------------------------------------------------
   Model nằm ở ba bảng (pallets.model, boxes.model, box_lines.model). Lệnh xuất
   khớp model qua view wms.v_box_qty — view này gộp thùng có box_lines và thùng
   GTIN (số lượng + model nằm ngay trên thùng). Khoá theo boxes.model mà xuất
   theo v_box_qty là hai định nghĩa khác nhau: thùng GTIN sẽ khoá không được.
   Còn lot_name thì đọc thẳng wms.boxes.lot_name.

   AN TOÀN:
     • Chỉ CREATE bảng mới và INSERT danh mục. Không sửa, không xoá dữ liệu cũ.
     • Không chạm vào wms.pallets — cờ do API ghi, không phải script.
     • Chạy lại nhiều lần đều được (kiểm tra tồn tại trước mỗi bước).
     • Mục 4 CHỈ ĐỌC: xem trước phiếu sẽ khoá bao nhiêu pallet.

   HOÀN TÁC:
     DROP TABLE wms.stop_shipments;
     DELETE FROM mail.email_events WHERE code LIKE N'STOP_SHIPMENT%';
     DELETE FROM master.stock_event_types WHERE code LIKE N'STOP_SHIPMENT%';

   Chạy trên DEV. Sai database thì script tự dừng.
   ========================================================================== */

SET NOCOUNT ON;
GO

DECLARE @db sysname = DB_NAME();
IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay chi chay tren database _DEV. Dang o [%s].',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

PRINT N'=== Database: ' + DB_NAME() + N' ===';
GO


/* ========================================================================
   MUC 1 — Bang wms.stop_shipments
   ======================================================================== */
IF OBJECT_ID(N'wms.stop_shipments', N'U') IS NULL
BEGIN
    CREATE TABLE wms.stop_shipments
    (
        id                      bigint         IDENTITY(1,1) NOT NULL,

        /* STOP-yyyyMMdd-nnn, nnn chay lai moi ngay — cung quy uoc voi phieu NG. */
        doc_no                  nvarchar(50)   NOT NULL,

        /* Luat cua phieu. scope_type quyet dinh doc scope_value o dau:
             'model'    -> wms.v_box_qty.model
             'lot_name' -> wms.boxes.lot_name                                */
        scope_type              nvarchar(10)   NOT NULL,
        scope_value             nvarchar(50)   NOT NULL,

        /* Ly do OQC yeu cau dung xuat. Bat buoc: phieu khong co ly do thi
           nguoi duyet khong co can cu, va nguoi doc lai sau 3 thang khong hieu
           vi sao hang bi khoa.                                              */
        reason                  nvarchar(500)  NOT NULL,

        /*  pending_scs      OQC da lap, cho SCS duyet. Hang CHUA khoa.
            active           SCS da duyet. Hang KHOA.
            pending_release  OQC xin go, cho SCS duyet. Hang VAN KHOA.
            released         SCS da duyet go. Hang mo.
            cancelled        OQC/SCS huy phieu khi chua duyet. Hang chua tung khoa. */
        doc_status              nvarchar(20)   NOT NULL
            CONSTRAINT df_stsh_status DEFAULT (N'pending_scs'),

        /* Anh chup luc SCS duyet, de doi chieu va de canh bao — KHONG dung de
           tinh co. Co luon tinh lai tu luat, xem ghi chu dau file.
             pallet_count        so pallet khop luat luc duyet;
             picked_pallet_count trong do bao nhieu pallet DA bi PDA lay ra khu
                                 vanning -> can nguoi kho tra ve, he thong
                                 khong tu lam;
             released_task_count so dong giao viec pending da bi huy phan bo.  */
        pallet_count            int            NULL,
        picked_pallet_count     int            NULL,
        released_task_count     int            NULL,

        created_at              datetime2      NOT NULL
            CONSTRAINT df_stsh_created DEFAULT (SYSDATETIME()),
        created_by              nvarchar(100)  NULL,

        confirmed_at            datetime2      NULL,
        confirmed_by            nvarchar(100)  NULL,
        confirm_comment         nvarchar(500)  NULL,

        release_requested_at    datetime2      NULL,
        release_requested_by    nvarchar(100)  NULL,
        release_reason          nvarchar(500)  NULL,

        released_at             datetime2      NULL,
        released_by             nvarchar(100)  NULL,
        release_comment         nvarchar(500)  NULL,

        cancelled_at            datetime2      NULL,
        cancelled_by            nvarchar(100)  NULL,
        cancel_reason           nvarchar(500)  NULL,

        is_deleted              bit            NOT NULL
            CONSTRAINT df_stsh_deleted DEFAULT ((0)),
        updated_at              datetime2      NULL,
        updated_by              nvarchar(100)  NULL,

        CONSTRAINT pk_stop_shipments PRIMARY KEY CLUSTERED (id),

        CONSTRAINT ck_stsh_scope CHECK (scope_type IN (N'model', N'lot_name')),

        CONSTRAINT ck_stsh_status CHECK (doc_status IN
            (N'pending_scs', N'active', N'pending_release', N'released', N'cancelled'))
    );

    PRINT N'   DA TAO bang wms.stop_shipments.';
END
ELSE
    PRINT N'   Bang wms.stop_shipments da co san, khong lam gi.';
GO


/* ------------------------------------------------------------------------
   Chi muc
   ------------------------------------------------------------------------
   doc_no duy nhat KHONG LOC is_deleted — co y khac voi ux_racks_code va
   ux_locators_new_code (hai cai do loc [is_deleted]=0 nen ma chi duy nhat
   trong so dong con song, va moi cau tra theo ma phai nho them is_deleted=0,
   rat de quen). So phieu thi khong bao gio dung lai, nen rang buoc tuyet doi
   vua dung nghiep vu vua khoi mot lop bay.
   ------------------------------------------------------------------------ */
IF OBJECT_ID(N'wms.stop_shipments', N'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE object_id = OBJECT_ID(N'wms.stop_shipments')
                     AND name = N'ux_stop_shipments_doc_no')
BEGIN
    CREATE UNIQUE INDEX ux_stop_shipments_doc_no
        ON wms.stop_shipments (doc_no);
    PRINT N'   DA TAO chi muc ux_stop_shipments_doc_no.';
END
GO

/* Chi muc cho cau tinh lai co: no quet cac phieu dang hieu luc theo
   (scope_type, scope_value) va chay moi lan nhap pallet moi. */
IF OBJECT_ID(N'wms.stop_shipments', N'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes
                   WHERE object_id = OBJECT_ID(N'wms.stop_shipments')
                     AND name = N'ix_stop_shipments_rule')
BEGIN
    CREATE INDEX ix_stop_shipments_rule
        ON wms.stop_shipments (scope_type, scope_value)
        INCLUDE (doc_no, doc_status)
        WHERE is_deleted = 0;
    PRINT N'   DA TAO chi muc ix_stop_shipments_rule.';
END
GO


/* ========================================================================
   MUC 2 — Hai loai event trong master.stock_event_types
   ------------------------------------------------------------------------
   Ma STOP_SHIPMENT_SET / STOP_SHIPMENT_CLEARED da duoc KHAI SAN trong code
   (StockEventCodes) va da co san nhan 4 ngon ngu trong resx cua Web lan ban
   dich cua PDA — nhung chua bao gio duoc ghi, va danh muc nay co the chua co
   dong. Them vao de timeline hien dung nhan va dung mau.
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 2: Loai event';
GO

IF NOT EXISTS (SELECT 1 FROM master.stock_event_types WHERE code = 'STOP_SHIPMENT_SET')
BEGIN
    INSERT INTO master.stock_event_types
        (code, name_key, subject_type, group_code, color_token, icon, sort_order, is_active)
    VALUES
        ('STOP_SHIPMENT_SET', N'stock_event.STOP_SHIPMENT_SET', 'pallet', 'SYSTEM',
         /* icon = NULL: khong tu dat ten icon moi. Bo icon cua du an nam o
            Web/PDA, khong tra cuu duoc tu day, ma dat sai ten thi o do trong
            y nhu de NULL. Muon co icon thi sua tay o man danh muc event.    */
         'danger', NULL,
         (SELECT ISNULL(MAX(sort_order), 0) + 1 FROM master.stock_event_types WHERE group_code = 'SYSTEM'),
         1);
    PRINT N'   + Da them STOP_SHIPMENT_SET.';
END
ELSE
    PRINT N'   STOP_SHIPMENT_SET da co.';
GO

IF NOT EXISTS (SELECT 1 FROM master.stock_event_types WHERE code = 'STOP_SHIPMENT_CLEARED')
BEGIN
    INSERT INTO master.stock_event_types
        (code, name_key, subject_type, group_code, color_token, icon, sort_order, is_active)
    VALUES
        ('STOP_SHIPMENT_CLEARED', N'stock_event.STOP_SHIPMENT_CLEARED', 'pallet', 'SYSTEM',
         'success', NULL,
         (SELECT ISNULL(MAX(sort_order), 0) + 1 FROM master.stock_event_types WHERE group_code = 'SYSTEM'),
         1);
    PRINT N'   + Da them STOP_SHIPMENT_CLEARED.';
END
ELSE
    PRINT N'   STOP_SHIPMENT_CLEARED da co.';
GO


/* ========================================================================
   MUC 3 — Bon su kien mail
   ------------------------------------------------------------------------
   Nguoi nhan KHONG liet ke trong script nay: ho duoc khai o man Cau hinh
   email (mail.email_config, khoa theo event_code). Quan li kho Jupiter them
   bang dia chi email truc tiep — cot department cua email_config chi nhan
   FA/OQC/VP/SCS/SEC/IT theo CK_email_config_dept, khong co 'JUPITER', nhung
   email_config cho phep khai thang dia chi (CK_email_config_target) nen khong
   phai sua rang buoc.

   Mau viet bang MARKDOWN (MarkdownMail dung HTML co khung khi gui). The HTML
   go trong mau se hien thanh chu, khong thanh the.

   Bien thay the duoc — PHAI khop danh sach trong StopShipmentService.Fill():
     {DocNo} {ScopeType} {ScopeValue} {PalletCount} {PickedCount} {Pallets}
     {Reason} {ReleaseReason}
     {CreatedBy} {ConfirmedBy} {ReleasedBy} {RequestedBy} {Now} {Link}

   ⚠ MOI CON MOT NGHIA, KHONG doi theo trang thai phieu (sua 23/12):
     {Reason}        ly do DUNG XUAT (OQC nhap luc lap phieu)
     {ReleaseReason} ly do XIN GO    (OQC nhap luc de nghi go)
     {ConfirmedBy}   nguoi SCS xac nhan khoa
     {ReleasedBy}    nguoi SCS duyet go
     {RequestedBy}   nguoi OQC de nghi go
   Ban truoc 23/12: {Reason} tu doi thanh ReleaseReason khi phieu dang
   pending_release, va {ConfirmedBy} tu doi thanh ReleasedBy khi phieu da
   released. Hong vi mot bien doi nghia theo thoi diem gui mail — mail xin go
   hien ra ly do dung xuat. Da bo phep re do.
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 3: Su kien mail';
GO

DECLARE @sort int = (SELECT ISNULL(MAX(sort_order), 0) FROM mail.email_events WHERE module = N'SHIP');

/* ---- 1/4: OQC lap phieu -> bao SCS vao duyet ---- */
IF NOT EXISTS (SELECT 1 FROM mail.email_events WHERE code = N'STOP_SHIPMENT_REQUESTED')
BEGIN
    INSERT INTO mail.email_events
        (code, module, name_key, description, subject_template, body_template, is_active, sort_order)
    VALUES
        (N'STOP_SHIPMENT_REQUESTED', N'SHIP', N'email.STOP_SHIPMENT_REQUESTED',
         N'OQC lap phieu Stop shipment — bao SCS vao xac nhan. Hang CHUA bi khoa o buoc nay.',
         N'[SWMS] Dừng xuất hàng {DocNo} — chờ SCS xác nhận: {ScopeType} {ScopeValue}',
         N'## Yêu cầu dừng xuất hàng' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'OQC vừa lập phiếu **{DocNo}**, đang chờ SCS xác nhận.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'| | |' + CHAR(13) + CHAR(10)
         + N'|---|---|' + CHAR(13) + CHAR(10)
         + N'| Phạm vi | {ScopeType} **{ScopeValue}** |' + CHAR(13) + CHAR(10)
         + N'| Lý do | {Reason} |' + CHAR(13) + CHAR(10)
         + N'| Người lập | {CreatedBy} |' + CHAR(13) + CHAR(10)
         + N'| Lúc | {Now} |' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Hàng **chưa bị khoá**. Chỉ khi SCS xác nhận thì pallet khớp phạm vi mới dừng xuất được.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'{Link}',
         1, @sort + 1);
    PRINT N'   + Da them STOP_SHIPMENT_REQUESTED.';
END
ELSE
    PRINT N'   STOP_SHIPMENT_REQUESTED da co.';

/* ---- 2/4: SCS xac nhan -> hang KHOA, bao SCS + Jupiter ---- */
IF NOT EXISTS (SELECT 1 FROM mail.email_events WHERE code = N'STOP_SHIPMENT_CONFIRMED')
BEGIN
    INSERT INTO mail.email_events
        (code, module, name_key, description, subject_template, body_template, is_active, sort_order)
    VALUES
        (N'STOP_SHIPMENT_CONFIRMED', N'SHIP', N'email.STOP_SHIPMENT_CONFIRMED',
         N'SCS xac nhan Stop shipment — hang da bi khoa. Khai them Quan li kho Jupiter vao nguoi nhan su kien nay.',
         N'[SWMS] Dừng xuất hàng {DocNo} — ĐÃ KHOÁ: {ScopeType} {ScopeValue} ({PalletCount} pallet)',
         N'## Đã dừng xuất hàng' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Phiếu **{DocNo}** đã được SCS xác nhận. Hàng khớp phạm vi dưới đây **không xuất được** và **không chuyển sang khu vanning được**.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'| | |' + CHAR(13) + CHAR(10)
         + N'|---|---|' + CHAR(13) + CHAR(10)
         + N'| Phạm vi | {ScopeType} **{ScopeValue}** |' + CHAR(13) + CHAR(10)
         + N'| Lý do | {Reason} |' + CHAR(13) + CHAR(10)
         + N'| Số pallet bị khoá | **{PalletCount}** |' + CHAR(13) + CHAR(10)
         + N'| Trong đó đã lấy ra vanning | **{PickedCount}** |' + CHAR(13) + CHAR(10)
         + N'| Người xác nhận | {ConfirmedBy} |' + CHAR(13) + CHAR(10)
         + N'| Lúc | {Now} |' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Pallet **đã lấy ra khu vanning** cần người kho trả về — hệ thống không tự chuyển, '
         + N'vì hàng đã di chuyển thật ngoài kho. Những pallet này đã bị chặn ở bước xếp lên container.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'{Link}',
         1, @sort + 2);
    PRINT N'   + Da them STOP_SHIPMENT_CONFIRMED.';
END
ELSE
    PRINT N'   STOP_SHIPMENT_CONFIRMED da co.';

/* ---- 3/4: OQC xin go -> bao SCS. Hang VAN KHOA ---- */
IF NOT EXISTS (SELECT 1 FROM mail.email_events WHERE code = N'STOP_SHIPMENT_RELEASE_REQUESTED')
BEGIN
    INSERT INTO mail.email_events
        (code, module, name_key, description, subject_template, body_template, is_active, sort_order)
    VALUES
        (N'STOP_SHIPMENT_RELEASE_REQUESTED', N'SHIP', N'email.STOP_SHIPMENT_RELEASE_REQUESTED',
         N'OQC xin go Stop shipment — bao SCS vao duyet. Hang VAN con khoa cho toi khi SCS duyet.',
         N'[SWMS] Dừng xuất hàng {DocNo} — xin gỡ, chờ SCS duyệt: {ScopeType} {ScopeValue}',
         N'## Xin gỡ dừng xuất hàng' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'OQC xin gỡ phiếu **{DocNo}**, đang chờ SCS duyệt.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'| | |' + CHAR(13) + CHAR(10)
         + N'|---|---|' + CHAR(13) + CHAR(10)
         + N'| Phạm vi | {ScopeType} **{ScopeValue}** |' + CHAR(13) + CHAR(10)
         + N'| Lý do xin gỡ | {ReleaseReason} |' + CHAR(13) + CHAR(10)
         + N'| Người xin | {RequestedBy} |' + CHAR(13) + CHAR(10)
         + N'| Lúc | {Now} |' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Hàng **vẫn đang khoá**. Chỉ khi SCS duyệt gỡ thì mới xuất được.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'{Link}',
         1, @sort + 3);
    PRINT N'   + Da them STOP_SHIPMENT_RELEASE_REQUESTED.';
END
ELSE
    PRINT N'   STOP_SHIPMENT_RELEASE_REQUESTED da co.';

/* ---- 4/4: SCS duyet go -> hang MO, bao SCS + Jupiter ---- */
IF NOT EXISTS (SELECT 1 FROM mail.email_events WHERE code = N'STOP_SHIPMENT_RELEASED')
BEGIN
    INSERT INTO mail.email_events
        (code, module, name_key, description, subject_template, body_template, is_active, sort_order)
    VALUES
        (N'STOP_SHIPMENT_RELEASED', N'SHIP', N'email.STOP_SHIPMENT_RELEASED',
         N'SCS duyet go Stop shipment — hang da mo. Khai them Quan li kho Jupiter vao nguoi nhan su kien nay.',
         N'[SWMS] Dừng xuất hàng {DocNo} — ĐÃ GỠ: {ScopeType} {ScopeValue}',
         N'## Đã gỡ dừng xuất hàng' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Phiếu **{DocNo}** đã được SCS duyệt gỡ. Hàng khớp phạm vi dưới đây **xuất lại được bình thường**.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'| | |' + CHAR(13) + CHAR(10)
         + N'|---|---|' + CHAR(13) + CHAR(10)
         + N'| Phạm vi | {ScopeType} **{ScopeValue}** |' + CHAR(13) + CHAR(10)
         + N'| Số pallet được mở | **{PalletCount}** |' + CHAR(13) + CHAR(10)
         + N'| Người duyệt gỡ | {ReleasedBy} |' + CHAR(13) + CHAR(10)
         + N'| Lúc | {Now} |' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'Pallet còn khớp một phiếu Stop shipment khác thì **vẫn khoá** — gỡ phiếu này không mở những pallet đó.'
         + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
         + N'{Link}',
         1, @sort + 4);
    PRINT N'   + Da them STOP_SHIPMENT_RELEASED.';
END
ELSE
    PRINT N'   STOP_SHIPMENT_RELEASED da co.';
GO


/* ========================================================================
   MUC 4 — CHI DOC: xem truoc mot luat se khoa bao nhieu pallet
   ------------------------------------------------------------------------
   Dien @ScopeType + @ScopeValue roi chay de uoc luong truoc khi OQC lap phieu
   that. Dung dung cau nay voi cau tinh lai co cua API.
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 4: Xem truoc pham vi mot luat (chi doc)';
GO

DECLARE @ScopeType  nvarchar(10) = N'';          -- <<< N'model' hoac N'lot_name'
DECLARE @ScopeValue nvarchar(50) = N'';          -- <<< vd N'ABC-123'

IF @ScopeType <> N'' AND @ScopeValue <> N''
BEGIN
    SELECT  RTRIM(p.pallet_id)      AS [PalletId],
            RTRIM(l.locator_code)   AS [ViTri],
            a.area_code             AS [Khu],
            a.map_type              AS [LoaiKhu],
            p.stop_shipment         AS [DangKhoa],
            p.inspection_status     AS [TrangThaiKiem],
            (SELECT MIN(b.production_date) FROM wms.boxes b
              WHERE b.lot_id = p.id AND b.is_deleted = 0)         AS [NgaySX],
            (SELECT COUNT(*) FROM wms.boxes b
              WHERE b.lot_id = p.id AND b.is_deleted = 0)         AS [SoThung],
            /* Dong giao viec cua SI dang giu pallet nay. 'picked' = PDA da lay
               ra khu vanning -> nguoi kho phai tra ve, he thong khong tu lam. */
            (SELECT COUNT(*) FROM wms.shipment_instruction_pallets sp
              WHERE sp.pallet_id = p.id AND sp.shipment_status = N'pending')  AS [SI_ChoLay],
            (SELECT COUNT(*) FROM wms.shipment_instruction_pallets sp
              WHERE sp.pallet_id = p.id AND sp.shipment_status = N'picked')   AS [SI_DaLay]
    FROM    wms.pallets p
    LEFT JOIN master.locators l          ON l.id = p.locator_id
    LEFT JOIN master.warehouse_areas a   ON a.id = l.area_id
    WHERE   p.is_deleted = 0
      AND ( (@ScopeType = N'model'
             AND EXISTS (SELECT 1 FROM wms.v_box_qty v
                         WHERE v.lot_id = p.id AND v.model = @ScopeValue))
         OR (@ScopeType = N'lot_name'
             AND EXISTS (SELECT 1 FROM wms.boxes b
                         WHERE b.lot_id = p.id AND b.is_deleted = 0
                           AND b.lot_name = @ScopeValue)) )
    ORDER   BY a.area_code, l.locator_code, p.pallet_id;
END
ELSE
    PRINT N'   Bo qua: chua dien @ScopeType / @ScopeValue.';
GO

PRINT N'   -> Cot SI_DaLay > 0 la pallet DA ra khu vanning. Lap phieu stop se';
PRINT N'      chan no o buoc xep len container, nhung nguoi kho phai tu tra ve.';
PRINT N'   -> Cot DangKhoa = 1 la pallet da bi mot phieu khac khoa san.';
GO


/* ========================================================================
   MUC 5 — Xac nhan
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 5: Xac nhan';
GO

SELECT  N'bang'         AS [Thu],
        N'wms.stop_shipments' AS [Ten],
        CASE WHEN OBJECT_ID(N'wms.stop_shipments', N'U') IS NULL
             THEN N'THIEU' ELSE N'co' END AS [TrangThai]
UNION ALL
SELECT  N'loai event', code,
        CASE WHEN EXISTS (SELECT 1 FROM master.stock_event_types t WHERE t.code = v.code)
             THEN N'co' ELSE N'THIEU' END
FROM    (VALUES ('STOP_SHIPMENT_SET'), ('STOP_SHIPMENT_CLEARED')) v(code)
UNION ALL
SELECT  N'su kien mail', code,
        CASE WHEN EXISTS (SELECT 1 FROM mail.email_events e WHERE e.code = v.code)
             THEN N'co' ELSE N'THIEU' END
FROM    (VALUES (N'STOP_SHIPMENT_REQUESTED'), (N'STOP_SHIPMENT_CONFIRMED'),
                (N'STOP_SHIPMENT_RELEASE_REQUESTED'), (N'STOP_SHIPMENT_RELEASED')) v(code);
GO

PRINT N'';
PRINT N'-> Can du 7 dong, tat ca deu "co".';
PRINT N'-> Buoc tiep: vao man Cau hinh email, khai nguoi nhan cho 4 su kien';
PRINT N'   STOP_SHIPMENT_*. Rieng 2 su kien CONFIRMED va RELEASED can them';
PRINT N'   Quan li kho Jupiter (khai thang dia chi email).';
PRINT N'-> Va vao man Vai tro, gan 5 quyen moi stop_shipment.* cho OQC va SCS.';
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
