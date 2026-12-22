/* ============================================================================
   MƯỢN MỘT PALLET SẴN CÓ TRONG DEV ĐỂ THỬ CỔNG CHẶN CHIỀU VỀ
   ----------------------------------------------------------------------------
   Ý tưởng của anh Gnurt: lấy một pallet đã có sẵn trong SWMS_DEV (đã có thùng,
   có serial) rồi đổi tạm mã của nó thành Pallet ID trắng vừa cấp. KHÔNG đụng
   Foss — mà Foss là production nên đây là đường sạch nhất.

   THÊM MỘT MẸO cho khỏi phải sửa serial: thay vì sửa serial của pallet cho khớp
   file chuyển đổi, ta GHI FILE CHUYỂN ĐỔI khớp với serial sẵn có của pallet.
   Cổng chặn coi serial là hợp lệ khi nó có trong fa_serial_conversions.serial_new
   — nên chỉ cần một câu INSERT, không phải động vào box_lines.

   CHẠY BA BƯỚC
     1. Buoc = 1 — xem phiếu, mã trắng, và DANH SÁCH PALLET ỨNG VIÊN. Không ghi.
     2. Chọn một pallet trong danh sách, điền id vào @palletId, đặt Buoc = 2.
        Vẫn chưa ghi — nó chỉ in ra sẽ làm gì.
     3. Buoc = 3 — ghi thật.
     Buoc = 9 — trả pallet về mã cũ, xoá dữ liệu thử.

   An toàn: chặn chạy ngoài _DEV. Mã cũ của pallet được cất vào note của dòng
   cấp phát, nên bước 9 trả lại được.
   ========================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

IF OBJECT_ID(N'tempdb..#cfg') IS NOT NULL DROP TABLE #cfg;
CREATE TABLE #cfg
(
    Buoc      tinyint       NOT NULL,
    DocNo     nvarchar(50)  NOT NULL,
    LotNo     nvarchar(50)  NOT NULL,
    PalletId  bigint        NULL
);

/*  ↓↓↓  SỬA DUY NHẤT DÒNG NÀY  ↓↓↓
    (Buoc, so phieu, ma Pallet ID trang, id pallet muon — de NULL o buoc 1)  */
INSERT INTO #cfg (Buoc, DocNo, LotNo, PalletId)
VALUES (1, N'RW-20261222-002', N'914261222003', NULL);

/* @db phai la BIEN: RAISERROR KHONG nhan loi goi ham lam tham so thay the
   -> RAISERROR(..., DB_NAME()) bao "Incorrect syntax near 'DB_NAME'". */
DECLARE @db sysname = DB_NAME();
IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG LAI: script nay ghi du lieu, chi chay tren DB _DEV. Dang o [%s].',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

/* ══════════════════════════════════════════════════════════════════════
   0. HIỆN TRẠNG
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @docNo nvarchar(50), @lotNo nvarchar(50), @buoc tinyint, @palletId bigint;
SELECT @buoc = Buoc, @docNo = DocNo, @lotNo = LotNo, @palletId = PalletId FROM #cfg;

DECLARE @docId bigint, @backId bigint, @round int, @roundSt nvarchar(20),
        @issueKind nvarchar(20), @issuePal bigint, @model nvarchar(100),
        @modelCate int, @cate int, @soAtFa int;

SELECT @docId = id FROM wms.return_instructions WHERE doc_no = @docNo AND is_deleted = 0;

SELECT @backId = f.id, @round = f.current_round
FROM   wms.fa_back_docs f
WHERE  f.source_type = N'return_instruction' AND f.source_id = @docId AND f.is_deleted = 0;

SELECT @roundSt = r.status FROM wms.fa_back_rounds r
WHERE  r.back_doc_id = @backId AND r.round = @round;

SELECT @issueKind = i.kind, @issuePal = i.pallet_id
FROM   wms.pallet_id_issues i WHERE i.lot_no = @lotNo;

SELECT TOP 1 @model = s.model
FROM   wms.return_instruction_serials s
WHERE  s.doc_id = @docId AND s.is_deleted = 0 AND s.model IS NOT NULL
GROUP BY s.model ORDER BY COUNT(*) DESC;

SELECT @modelCate = m.category_id FROM master.models m
WHERE  m.code = @model AND m.is_deleted = 0;

SET @cate = TRY_CAST(LEFT(@lotNo, 3) AS int);

SELECT @soAtFa = COUNT(*) FROM wms.return_instruction_serials s
WHERE  s.doc_id = @docId AND s.is_deleted = 0 AND s.status = N'at_fa';

PRINT N'=== HIEN TRANG ===';
PRINT N'Phieu            : ' + @docNo + N' -> id ' + ISNULL(CAST(@docId AS nvarchar(20)), N'KHONG THAY');
PRINT N'Phieu back / lan : ' + ISNULL(CAST(@backId AS nvarchar(20)), N'(chua co)')
    + N' / ' + ISNULL(CAST(@round AS nvarchar(10)), N'?')
    + N' -> ' + ISNULL(@roundSt, N'(khong co lan nao)');
PRINT N'Serial dang o FA : ' + CAST(ISNULL(@soAtFa, 0) AS nvarchar(10));
PRINT N'Ma Pallet ID     : ' + @lotNo + N' -> kind = ' + ISNULL(@issueKind, N'CHUA CAP PHAT')
    + N', da gan pallet = ' + ISNULL(CAST(@issuePal AS nvarchar(20)), N'chua');
PRINT N'Model cua phieu  : ' + ISNULL(@model, N'(khong co)')
    + N' -> category ' + ISNULL(CAST(@modelCate AS nvarchar(10)), N'(chua khai)');
PRINT N'Category tu ma   : ' + ISNULL(CAST(@cate AS nvarchar(10)), N'?');
PRINT N'';

DECLARE @chan bit = 0;
IF @docId IS NULL      BEGIN PRINT N'  !! Khong thay phieu.'; SET @chan = 1; END
IF @issueKind IS NULL  BEGIN PRINT N'  !! Ma Pallet ID chua duoc cap phat.'; SET @chan = 1; END
IF @issueKind IS NOT NULL AND @issueKind <> N'rework'
    BEGIN PRINT N'  !! Ma mang kind = ' + @issueKind + N', khong phai rework.'; SET @chan = 1; END
IF @roundSt IS NULL    BEGIN PRINT N'  !! Phieu chua co lan de nghi nao.'; SET @chan = 1; END
IF @roundSt IS NOT NULL AND @roundSt <> N'scs_approved'
    BEGIN PRINT N'  ! Lan de nghi dang o ' + @roundSt
        + N' — cong chieu VE van chay, nhung chieu DI se bi chan.'; END
IF @soAtFa = 0
    BEGIN PRINT N'  ! Khong co serial nao o at_fa. Van thu duoc neu dung duong'
        + N' file chuyen doi (script tu ghi), chi la khong giong thuc te.'; END

/* ⚠ Điểm hay vấp nhất — category nhúng trong mã phải khớp category của model */
IF @modelCate IS NOT NULL AND @cate IS NOT NULL AND @modelCate <> @cate
BEGIN
    PRINT N'  !! LECH CATEGORY: ma pallet mang ' + CAST(@cate AS nvarchar(10))
        + N' nhung model ' + @model + N' thuoc ' + CAST(@modelCate AS nvarchar(10)) + N'.';
    PRINT N'     Cong chan se bao "khong khop phieu TNTX nao dang mo".';
    PRINT N'     Script van chay duoc (no dat category_id cua pallet = '
        + CAST(@cate AS nvarchar(10)) + N'), nhung khi do model';
    PRINT N'     tren pallet phai la model thuoc category ' + CAST(@cate AS nvarchar(10)) + N'.';
END
IF @chan = 1 BEGIN PRINT N''; PRINT N'=> Sua roi chay lai.'; SET NOEXEC ON; END
GO

/* ══════════════════════════════════════════════════════════════════════
   1. PALLET ỨNG VIÊN — chọn một con, điền id vào @palletId
      Ưu tiên: cùng category với mã trắng, có serial, chưa đi đâu cả.
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @buoc tinyint, @lotNo nvarchar(50), @docNo nvarchar(50);
SELECT @buoc = Buoc, @lotNo = LotNo, @docNo = DocNo FROM #cfg;
DECLARE @cate int = TRY_CAST(LEFT(@lotNo, 3) AS int);

/* Model của phiếu — ĐIỀU KIỆN QUYẾT ĐỊNH, không phải category.
   MatchReworkManyAsync khớp phiếu THEO MODEL (category chỉ là phép đối chiếu
   chéo). Bản đầu của script này chỉ lọc category nên liệt kê ra 30 pallet mà
   không con nào mang model của phiếu — chọn con nào quét xong cũng nhận
   "khong khop phieu TNTX nao dang mo". */
DECLARE @docId bigint, @model nvarchar(100);
SELECT @docId = id FROM wms.return_instructions WHERE doc_no = @docNo AND is_deleted = 0;
SELECT TOP 1 @model = s.model
FROM   wms.return_instruction_serials s
WHERE  s.doc_id = @docId AND s.is_deleted = 0 AND s.model IS NOT NULL
GROUP BY s.model ORDER BY COUNT(*) DESC;

IF @buoc = 1
BEGIN
    PRINT N'1. Model phieu can khop: ' + ISNULL(@model, N'(khong co)');
    PRINT N'   Cot [Khop model] = KHOP thi quet la chay thang.';
    PRINT N'   = can doi model  thi script se DOI model cua thung/serial tren';
    PRINT N'     pallet muon thanh ' + ISNULL(@model, N'?') + N' o buoc 3 (co duong tra lai).';
    PRINT N'';

    SELECT TOP 30
            p.id                        AS [id — chep vao PalletId],
            CASE WHEN x.cacModel = @model THEN N'KHOP' ELSE N'can doi model' END
                                        AS [Khop model],
            p.pallet_id                 AS [Ma hien tai],
            p.category_id               AS [Cate],
            p.inspection_status         AS [Trang thai kiem],
            loc.locator_code            AS [Vi tri],
            a.map_type                  AS [Khu],
            x.soThung                   AS [So thung],
            x.soSerial                  AS [So serial],
            x.cacModel                  AS [Model tren pallet]
    FROM    wms.pallets p
    LEFT JOIN map.locators         loc ON loc.id = p.locator_id AND loc.is_deleted = 0
    LEFT JOIN map.warehouse_areas  a   ON a.id = loc.area_id AND a.is_deleted = 0
    CROSS APPLY (
        SELECT  COUNT(DISTINCT b.id)                        AS soThung,
                COUNT(bl.id)                                AS soSerial,
                STRING_AGG(CONVERT(nvarchar(100), bl.model), N', ') AS cacModel
        FROM    wms.boxes b
        LEFT JOIN wms.box_lines bl ON bl.box_id = b.id AND bl.is_deleted = 0
                                  AND bl.serial_no IS NOT NULL
        WHERE   b.lot_id = p.id AND b.is_deleted = 0 AND b.is_virtual = 0
    ) x
    WHERE   p.is_deleted = 0
      AND   x.soSerial BETWEEN 1 AND 50          -- đủ để thử, không quá to
      AND   p.category_id = @cate                -- cùng category với mã trắng
      AND   NOT EXISTS (SELECT 1 FROM wms.pallet_id_issues i WHERE i.pallet_id = p.id)
      AND   (a.map_type IS NULL OR a.map_type <> N'receiving')  -- chưa ở khu nhận hàng
    /* Pallet ĐÚNG MODEL lên đầu — chọn được con như vậy thì không phải đổi gì.
       Rồi tới pallet MỘT model duy nhất: đổi model một thùng đơn giản hơn
       nhiều so với pallet trộn nhiều model. */
    ORDER BY CASE WHEN x.cacModel = @model THEN 0 ELSE 1 END,
             CASE WHEN x.cacModel LIKE N'%,%' THEN 1 ELSE 0 END,
             x.soSerial, p.id DESC;

    PRINT N'   Chon MOT dong o tren, chep cot [id] vao @palletId trong #cfg,';
    PRINT N'   roi doi Buoc = 2 va chay lai.';
    SET NOEXEC ON;
END
GO

/* ══════════════════════════════════════════════════════════════════════
   2 & 3. ĐỔI MÃ + GHI FILE CHUYỂN ĐỔI
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @buoc tinyint, @docNo nvarchar(50), @lotNo nvarchar(50), @palletId bigint;
SELECT @buoc = Buoc, @docNo = DocNo, @lotNo = LotNo, @palletId = PalletId FROM #cfg;

IF @buoc = 9 SET NOEXEC ON;     -- bước dọn nằm ở cuối file

IF @palletId IS NULL
BEGIN
    PRINT N'DUNG LAI: chua dien @palletId. Quay lai Buoc = 1 de chon pallet.';
    SET NOEXEC ON;
END

DECLARE @maCu nvarchar(50), @cateCu int, @modelCu nvarchar(100);
SELECT @maCu = RTRIM(p.pallet_id), @cateCu = p.category_id
FROM   wms.pallets p WHERE p.id = @palletId AND p.is_deleted = 0;

/* Model dang co tren pallet muon — lay tu THUNG, vi v_box_qty lay tu do */
SELECT TOP 1 @modelCu = b.model
FROM   wms.boxes b
WHERE  b.lot_id = @palletId AND b.is_deleted = 0 AND b.model IS NOT NULL
GROUP BY b.model ORDER BY COUNT(*) DESC;

IF @maCu IS NULL
BEGIN
    PRINT N'DUNG LAI: khong thay pallet id = ' + CAST(@palletId AS nvarchar(20));
    SET NOEXEC ON;
END

DECLARE @cate int = TRY_CAST(LEFT(@lotNo, 3) AS int);
DECLARE @docId bigint, @backId bigint, @round int;
SELECT @docId = id FROM wms.return_instructions WHERE doc_no = @docNo AND is_deleted = 0;
SELECT @backId = f.id, @round = f.current_round FROM wms.fa_back_docs f
WHERE  f.source_type = N'return_instruction' AND f.source_id = @docId AND f.is_deleted = 0;

DECLARE @model nvarchar(100);
SELECT TOP 1 @model = s.model
FROM   wms.return_instruction_serials s
WHERE  s.doc_id = @docId AND s.is_deleted = 0 AND s.model IS NOT NULL
GROUP BY s.model ORDER BY COUNT(*) DESC;

/* Serial đang nằm trên pallet mượn — chúng sẽ thành "serial mới sau rework" */
DECLARE @serialMoi table (rn int IDENTITY(1,1) PRIMARY KEY, serial_no nvarchar(100));
INSERT INTO @serialMoi (serial_no)
SELECT   bl.serial_no
FROM     wms.box_lines bl
JOIN     wms.boxes b ON b.id = bl.box_id AND b.is_deleted = 0
WHERE    b.lot_id = @palletId AND bl.is_deleted = 0 AND bl.serial_no IS NOT NULL
GROUP BY bl.serial_no
ORDER BY bl.serial_no;

/* Serial cũ của phiếu, ghép cặp theo thứ tự */
DECLARE @serialCu table (rn int IDENTITY(1,1) PRIMARY KEY, serial_no nvarchar(100), model nvarchar(100));
INSERT INTO @serialCu (serial_no, model)
SELECT   s.serial_no, s.model
FROM     wms.return_instruction_serials s
WHERE    s.doc_id = @docId AND s.is_deleted = 0 AND s.status = N'at_fa'
         AND s.serial_no IS NOT NULL
ORDER BY s.serial_no;

DECLARE @nMoi int = (SELECT COUNT(*) FROM @serialMoi);
DECLARE @nCu  int = (SELECT COUNT(*) FROM @serialCu);
DECLARE @nCap int = CASE WHEN @nMoi < @nCu THEN @nMoi ELSE @nCu END;

PRINT N'=== SE LAM GI ===';
PRINT N'Pallet muon      : id ' + CAST(@palletId AS nvarchar(20))
    + N', ma hien tai ' + @maCu + N', category ' + CAST(@cateCu AS nvarchar(10));
PRINT N'Doi ma thanh     : ' + @lotNo
    + CASE WHEN @cateCu <> @cate
           THEN N'  (va doi category ' + CAST(@cateCu AS nvarchar(10))
                + N' -> ' + CAST(@cate AS nvarchar(10)) + N')'
           ELSE N'' END;
PRINT N'Serial tren pallet: ' + CAST(@nMoi AS nvarchar(10));
PRINT N'Serial o at_fa    : ' + CAST(@nCu AS nvarchar(10));
PRINT N'Se ghi file chuyen doi: ' + CAST(@nCap AS nvarchar(10)) + N' cap';
PRINT N'Model tren pallet : ' + ISNULL(@modelCu, N'(null)')
    + CASE WHEN @modelCu IS NULL OR @modelCu <> @model
           THEN N'  -> SE DOI thanh ' + @model + N' (dieu kien cong chan tra phieu)'
           ELSE N'  (da khop phieu)' END;
PRINT N'';

IF @nMoi = 0
BEGIN
    PRINT N'DUNG LAI: pallet muon khong co serial nao -> khong thu duoc gi.';
    SET NOEXEC ON;
END

IF @nCap < @nMoi
BEGIN
    PRINT N'  ! Pallet co ' + CAST(@nMoi AS nvarchar(10)) + N' serial nhung chi ghep duoc '
        + CAST(@nCap AS nvarchar(10)) + N' cap.';
    PRINT N'    ' + CAST(@nMoi - @nCap AS nvarchar(10))
        + N' con con lai se bi coi la KHONG HOP LE -> cong chan se chan.';
    PRINT N'    Muon thu duong CHO QUA thi chon pallet it serial hon so con o at_fa.';
    PRINT N'    Muon thu duong CHAN thi cu de vay — do la ca thu dung.';
    PRINT N'';
END

IF @buoc = 2
BEGIN
    PRINT N'(Buoc 2) Doc ky phan tren. Doi Buoc = 3 de ghi that.';
    SET NOEXEC ON;
END

/* ── GHI ─────────────────────────────────────────────────────────────── */
BEGIN TRAN;

/* Cất mã cũ + category cũ + MODEL cũ vào note — bước 9 đọc lại để trả về */
UPDATE wms.pallet_id_issues
SET    pallet_id = @palletId,
       note      = N'TEST muon pallet · ma cu=' + @maCu
                 + N' · cate cu=' + CAST(@cateCu AS nvarchar(10))
                 + N' · model cu=' + ISNULL(@modelCu, N'(null)')
WHERE  lot_no = @lotNo;

/* ĐỔI MODEL nếu pallet mượn không mang model của phiếu.
   Đây là điều kiện cổng chặn dùng để tra phiếu, nên không đổi thì quét xong
   chỉ nhận "khong khop phieu". Đổi cả wms.boxes.model lẫn wms.box_lines.model:
   MatchReworkManyAsync đọc wms.v_box_qty, mà view đó lấy model từ THÙNG. */
IF @modelCu IS NULL OR @modelCu <> @model
BEGIN
    UPDATE bl
    SET    bl.model = @model
    FROM   wms.box_lines bl
    JOIN   wms.boxes b ON b.id = bl.box_id AND b.is_deleted = 0
    WHERE  b.lot_id = @palletId AND bl.is_deleted = 0;

    UPDATE wms.boxes
    SET    model = @model
    WHERE  lot_id = @palletId AND is_deleted = 0;

    /* KHONG dong vao wms.pallets: bang do KHONG CO cot model. Model chi nam o
       wms.boxes / wms.box_lines; Pallet.Model ben C# la property denormalize,
       dung tu box chu khong phai cot. */

    PRINT N'  · Da doi model tren pallet: ' + ISNULL(@modelCu, N'(null)') + N' -> ' + @model;
END

UPDATE wms.pallets
SET    pallet_id   = @lotNo,
       category_id = @cate,
       updated_at  = SYSDATETIME(),
       updated_by  = N'TEST-MUON-PALLET'
WHERE  id = @palletId;

/* File chuyển đổi: serial cũ của phiếu -> serial sẵn có trên pallet mượn.
   Đây là chỗ thay cho việc sửa box_lines. */
INSERT INTO wms.fa_serial_conversions
    (back_doc_id, round, batch_no, serial_old, serial_new, model,
     pallet_id, is_deleted, created_at, created_by)
SELECT  @backId, @round, 99,
        c.serial_no, m.serial_no, c.model,
        NULL, 0, SYSDATETIME(), N'TEST-MUON-PALLET'
FROM    @serialCu c
JOIN    @serialMoi m ON m.rn = c.rn
WHERE   c.rn <= @nCap
  AND   NOT EXISTS (SELECT 1 FROM wms.fa_serial_conversions x
                    WHERE x.back_doc_id = @backId AND x.serial_new = m.serial_no
                      AND x.is_deleted = 0);

COMMIT;

PRINT N'=== DA GHI ===';
PRINT N'Pallet id ' + CAST(@palletId AS nvarchar(20)) + N' nay mang ma ' + @lotNo;
PRINT N'';
PRINT N'TIEP THEO:';
PRINT N'  1. Len PDA, chuc nang chuyen vi tri.';
PRINT N'  2. Quet ' + @lotNo + N' roi quet mot o thuoc khu Nhan hang.';
PRINT N'  3. Ky vong:';
PRINT N'     · Khop het serial -> CHO QUA, ghi fa_back_moves kind = return';
PRINT N'     · Con serial thua -> CHAN, bao dung nhung con khong co trong file';
PRINT N'  4. Doi chieu bang cau SELECT o cuoi file nay.';
GO

/* ══════════════════════════════════════════════════════════════════════
   4. ĐỐI CHIẾU SAU KHI QUÉT
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @lotNo nvarchar(50) = (SELECT LotNo FROM #cfg);

SELECT   p.pallet_id          AS [Pallet],
         p.inspection_status  AS [Trang thai kiem],
         loc.locator_code     AS [Vi tri],
         m.kind               AS [So giao nhan],
         m.model              AS [Model],
         m.qty                AS [SL],
         m.moved_at           AS [Luc],
         m.moved_by           AS [Nguoi]
FROM        wms.pallets p
LEFT JOIN   map.locators loc ON loc.id = p.locator_id AND loc.is_deleted = 0
LEFT JOIN   wms.fa_back_moves m ON m.pallet_id = p.id AND m.kind = N'return'
WHERE       RTRIM(p.pallet_id) = @lotNo AND p.is_deleted = 0
ORDER BY    m.id;
GO

/* ══════════════════════════════════════════════════════════════════════
   9. DỌN — trả pallet về mã cũ, xoá dữ liệu thử
   ══════════════════════════════════════════════════════════════════════ */

/* ⚠ PHẢI mở lại NOEXEC ở đây. Các mục trên bật NOEXEC ON để tự dừng, mà cờ đó
   sống XUYÊN BATCH — không mở lại thì chính phần dọn này không bao giờ chạy,
   tức là cái nút trả pallet về mã cũ nằm đó cho có.
   Mở xong phải CHỐT LẠI _DEV ngay: chốt ở đầu file đã bị chính dòng này huỷ. */
SET NOEXEC OFF;
GO

DECLARE @db sysname = DB_NAME();   -- bien, khong phai ham — xem ghi chu o chot dau
IF RIGHT(@db, 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG LAI: phan don cung ghi du lieu, chi chay tren DB _DEV. Dang o [%s].',
              16, 1, @db);
    SET NOEXEC ON;
END
GO

DECLARE @buoc tinyint, @lotNo nvarchar(50);
SELECT @buoc = Buoc, @lotNo = LotNo FROM #cfg;

IF @buoc <> 9
BEGIN
    PRINT N'(Muon tra pallet ve ma cu: dat Buoc = 9 roi chay lai.)';
    SET NOEXEC ON;
END

DECLARE @palletId bigint, @note nvarchar(500);
SELECT @palletId = i.pallet_id, @note = i.note
FROM   wms.pallet_id_issues i WHERE i.lot_no = @lotNo;

DECLARE @maCu nvarchar(50), @cateCu int;
SET @maCu  = SUBSTRING(@note, CHARINDEX(N'ma cu=', @note) + 6,
                       CHARINDEX(N' · cate cu=', @note) - CHARINDEX(N'ma cu=', @note) - 6);
SET @cateCu = TRY_CAST(SUBSTRING(@note, CHARINDEX(N'cate cu=', @note) + 8,
                       CHARINDEX(N' · model cu=', @note) - CHARINDEX(N'cate cu=', @note) - 8) AS int);
DECLARE @modelCu nvarchar(100) =
    NULLIF(SUBSTRING(@note, CHARINDEX(N'model cu=', @note) + 9, 100), N'(null)');

IF @palletId IS NULL OR @maCu IS NULL OR @cateCu IS NULL
BEGIN
    PRINT N'DUNG LAI: khong doc duoc ma cu tu note cua dong cap phat.';
    PRINT N'Note dang la: ' + ISNULL(@note, N'(rong)');
    PRINT N'Tra tay: UPDATE wms.pallets SET pallet_id = N''<ma cu>'' WHERE id = ...';
    SET NOEXEC ON;
END

BEGIN TRAN;

DELETE FROM wms.fa_back_moves
WHERE  pallet_id = @palletId AND kind = N'return';

DELETE FROM wms.fa_serial_conversions
WHERE  created_by = N'TEST-MUON-PALLET' AND batch_no = 99;

UPDATE wms.pallets
SET    pallet_id   = @maCu,
       category_id = @cateCu,
       locator_id  = NULL,
       updated_at  = SYSDATETIME(),
       updated_by  = N'TEST-MUON-PALLET-UNDO'
WHERE  id = @palletId;

/* Tra model cu cho thung/serial — chi khi note co ghi lai duoc */
IF @modelCu IS NOT NULL
BEGIN
    UPDATE bl SET bl.model = @modelCu
    FROM   wms.box_lines bl
    JOIN   wms.boxes b ON b.id = bl.box_id AND b.is_deleted = 0
    WHERE  b.lot_id = @palletId AND bl.is_deleted = 0;

    UPDATE wms.boxes SET model = @modelCu
    WHERE  lot_id = @palletId AND is_deleted = 0;
END

UPDATE wms.pallet_id_issues
SET    pallet_id = NULL,
       note      = NULL
WHERE  lot_no = @lotNo;

COMMIT;

PRINT N'=== DA TRA VE ===';
PRINT N'Pallet id ' + CAST(@palletId AS nvarchar(20)) + N' ve lai ma ' + @maCu
    + N', category ' + CAST(@cateCu AS nvarchar(10)) + N', vi tri da xoa.';
PRINT N'Ma ' + @lotNo + N' tro lai la ma trang chua gan pallet.';
GO

SET NOEXEC OFF;
GO
