/* ============================================================================
   LÙI TRẠNG THÁI PALLET TEST, RỒI LÀM SERIAL THÀNH KHÔNG HỢP LỆ
   ----------------------------------------------------------------------------
   Dùng sau khi đã thử xong ca CHO QUA, để thử tiếp ca BỊ CHẶN.

   Nó làm hai việc:
     A. LÙI về trước khi nhận — xoá dòng fa_back_moves kind='return', trả serial
        đã 'returned' về 'at_fa', xoá vị trí pallet (để lượt quét sau lại là
        null -> khu Nhận hàng).
     B. LÀM SERIAL SAI — xoá cặp trong fa_serial_conversions ứng với serial đang
        nằm trên pallet. Sau đó serial đó không còn ở cả hai đường hợp lệ:
          · không có trong file chuyển đổi;
          · không phải serial của phiếu đang ở at_fa.
        -> VerifyBeforeMoveAsync phải CHẶN và nêu đúng serial đó.

   ⚠ TRẢ LẠI SỔ SERIAL: lượt nạp file THẬT còn đổi
      wms.return_instruction_serials.serial_no thành serial mới (xem
      FaSerialConversionRepository, "Đổi serial TẠI CHỖ trong sổ TNTX").
      Script mượn pallet trước đó KHÔNG làm bước này, nên tuỳ tình trạng DB mà
      sổ serial đang mang serial cũ hay serial mới — script dưới đây xử lý CẢ
      HAI: nếu sổ đang mang serial mới thì đổi ngược về serial cũ, lấy từ chính
      cặp chuyển đổi trước khi xoá.

   CHẠY
     Buoc = 1 — chỉ xem hiện trạng, không ghi.
     Buoc = 2 — làm thật (A + B).
   ========================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

IF OBJECT_ID(N'tempdb..#cfg2') IS NOT NULL DROP TABLE #cfg2;
CREATE TABLE #cfg2
(
    Buoc  tinyint      NOT NULL,
    DocNo nvarchar(50) NOT NULL,
    LotNo nvarchar(50) NOT NULL
);

/*  ↓↓↓  SỬA DUY NHẤT DÒNG NÀY  ↓↓↓  */
INSERT INTO #cfg2 (Buoc, DocNo, LotNo)
VALUES (1, N'RW-20261222-002', N'914261222003');

/* @db phải là BIẾN: RAISERROR không nhận lời gọi hàm làm tham số thay thế */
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
DECLARE @buoc tinyint, @docNo nvarchar(50), @lotNo nvarchar(50);
SELECT @buoc = Buoc, @docNo = DocNo, @lotNo = LotNo FROM #cfg2;

DECLARE @palId bigint, @docId bigint, @backId bigint;
SELECT @palId = p.id FROM wms.pallets p
WHERE  RTRIM(p.pallet_id) = @lotNo AND p.is_deleted = 0;
SELECT @docId = d.id FROM wms.return_instructions d
WHERE  d.doc_no = @docNo AND d.is_deleted = 0;
SELECT @backId = f.id FROM wms.fa_back_docs f
WHERE  f.source_type = N'return_instruction' AND f.source_id = @docId AND f.is_deleted = 0;

IF @palId IS NULL OR @backId IS NULL
BEGIN
    PRINT N'DUNG LAI: khong thay pallet ' + @lotNo + N' hoac phieu back cua ' + @docNo;
    SET NOEXEC ON;
END

DECLARE @soReturn int = (SELECT COUNT(*) FROM wms.fa_back_moves m
                         WHERE m.pallet_id = @palId AND m.kind = N'return');
DECLARE @viTri nvarchar(100) = (SELECT loc.locator_code FROM wms.pallets p
                                LEFT JOIN map.locators loc ON loc.id = p.locator_id
                                WHERE p.id = @palId);

PRINT N'=== HIEN TRANG ===';
PRINT N'Pallet        : ' + @lotNo + N' -> id ' + CAST(@palId AS nvarchar(20));
PRINT N'Vi tri        : ' + ISNULL(@viTri, N'(khong co)');
PRINT N'Dong return   : ' + CAST(@soReturn AS nvarchar(10))
    + CASE WHEN @soReturn > 0 THEN N'  -> da nhan hang, se xoa de lui'
           ELSE N'  -> chua nhan, chi can lam serial sai' END;
PRINT N'';

/* Serial trên pallet, và hiện cổng chặn đánh giá ra sao */
SELECT   bl.serial_no AS [Serial tren pallet],
         CASE
           WHEN EXISTS (SELECT 1 FROM wms.fa_serial_conversions c
                        WHERE c.back_doc_id = @backId AND c.is_deleted = 0
                          AND c.serial_new = bl.serial_no)
                THEN N'HOP LE — co trong file chuyen doi'
           WHEN EXISTS (SELECT 1 FROM wms.return_instruction_serials s
                        WHERE s.doc_id = @docId AND s.is_deleted = 0
                          AND s.status = N'at_fa' AND s.serial_no = bl.serial_no)
                THEN N'HOP LE — serial cua phieu con o at_fa'
           ELSE N'KHONG HOP LE -> se bi chan'
         END          AS [Cong chan danh gia BAY GIO]
FROM     wms.box_lines bl
JOIN     wms.boxes b ON b.id = bl.box_id AND b.is_deleted = 0
WHERE    b.lot_id = @palId AND bl.is_deleted = 0
ORDER BY bl.serial_no;

/* Sổ serial của phiếu theo trạng thái */
SELECT   s.status AS [Trang thai], COUNT(*) AS [SL],
         STRING_AGG(CONVERT(nvarchar(100), s.serial_no), N', ') AS [Serial]
FROM     wms.return_instruction_serials s
WHERE    s.doc_id = @docId AND s.is_deleted = 0
GROUP BY s.status;
GO

DECLARE @buoc tinyint = (SELECT Buoc FROM #cfg2);
IF @buoc = 1
BEGIN
    PRINT N'';
    PRINT N'(Buoc 1) Chi xem. Doi Buoc = 2 roi chay lai de lui trang thai.';
    SET NOEXEC ON;
END
GO

/* ══════════════════════════════════════════════════════════════════════
   LÀM THẬT
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @docNo nvarchar(50), @lotNo nvarchar(50);
SELECT @docNo = DocNo, @lotNo = LotNo FROM #cfg2;

DECLARE @palId bigint, @docId bigint, @backId bigint;
SELECT @palId = p.id FROM wms.pallets p
WHERE  RTRIM(p.pallet_id) = @lotNo AND p.is_deleted = 0;
SELECT @docId = d.id FROM wms.return_instructions d
WHERE  d.doc_no = @docNo AND d.is_deleted = 0;
SELECT @backId = f.id FROM wms.fa_back_docs f
WHERE  f.source_type = N'return_instruction' AND f.source_id = @docId AND f.is_deleted = 0;

/* Cất lại các cặp chuyển đổi SẼ XOÁ — cần serial_old để trả sổ serial về */
DECLARE @cap table (serial_old nvarchar(100), serial_new nvarchar(100));
INSERT INTO @cap (serial_old, serial_new)
SELECT   c.serial_old, c.serial_new
FROM     wms.fa_serial_conversions c
WHERE    c.back_doc_id = @backId AND c.is_deleted = 0
  AND    EXISTS (SELECT 1
                 FROM   wms.box_lines bl
                 JOIN   wms.boxes b ON b.id = bl.box_id AND b.is_deleted = 0
                 WHERE  b.lot_id = @palId AND bl.is_deleted = 0
                   AND  bl.serial_no = c.serial_new);

DECLARE @nCap int = (SELECT COUNT(*) FROM @cap);

BEGIN TRAN;

/* ── A. LÙI VỀ TRƯỚC KHI NHẬN ─────────────────────────────────────────── */

/* A1. Xoá dòng ghi sổ chiều về. Không xoá thì chính cổng chặn tự bỏ qua
       pallet (no thay "da ghi lan tra roi") va khong kiem serial nua. */
DELETE FROM wms.fa_back_moves
WHERE  pallet_id = @palId AND kind = N'return';
DECLARE @xoaMove int = @@ROWCOUNT;

/* A2. Serial đã lật sang 'returned' -> trả về 'at_fa'.
       pallet_id cũng trả về NULL: lúc ở at_fa, serial chưa thuộc pallet nào
       của SCS. */
UPDATE wms.return_instruction_serials
SET    status     = N'at_fa',
       pallet_id  = NULL,
       updated_at = SYSDATETIME(),
       updated_by = N'TEST-LUI-TRANG-THAI'
WHERE  doc_id = @docId AND is_deleted = 0
  AND  status = N'returned' AND pallet_id = @palId;
DECLARE @traSerial int = @@ROWCOUNT;

/* A3. Xoá vị trí pallet -> lượt quét sau lại là null -> khu Nhận hàng,
       đúng lối đi thẳng cần thử. */
UPDATE wms.pallets
SET    locator_id = NULL,
       updated_at = SYSDATETIME(),
       updated_by = N'TEST-LUI-TRANG-THAI'
WHERE  id = @palId;

/* ── B. LÀM SERIAL THÀNH KHÔNG HỢP LỆ ─────────────────────────────────── */

/* B1. Nếu sổ serial ĐANG MANG serial mới (do lượt nạp thật đã đổi tại chỗ),
       đổi ngược về serial cũ. Không làm bước này thì serial trên pallet vẫn
       hợp lệ theo đường (b) "serial cua phieu con o at_fa", và cổng sẽ CHO QUA
       dù đã xoá file chuyển đổi. */
UPDATE s
SET    s.serial_no  = c.serial_old,
       s.updated_at = SYSDATETIME(),
       s.updated_by = N'TEST-LUI-TRANG-THAI'
FROM   wms.return_instruction_serials s
JOIN   @cap c ON c.serial_new = s.serial_no
WHERE  s.doc_id = @docId AND s.is_deleted = 0 AND s.status = N'at_fa';
DECLARE @doiNguoc int = @@ROWCOUNT;

/* B2. Xoá cặp chuyển đổi ứng với serial đang nằm trên pallet.
       XOÁ HẲN chứ không đặt is_deleted = 1: cổng chặn lọc is_deleted = 0 nên
       đánh dấu xoá cũng đủ, nhưng để lại dòng rác thì lần thử sau đọc hiện
       trạng sẽ rối. */
DELETE c
FROM   wms.fa_serial_conversions c
JOIN   @cap x ON x.serial_new = c.serial_new
WHERE  c.back_doc_id = @backId;
DECLARE @xoaCap int = @@ROWCOUNT;

COMMIT;

PRINT N'=== DA LUI ===';
PRINT N'Xoa dong return      : ' + CAST(@xoaMove AS nvarchar(10));
PRINT N'Tra serial ve at_fa  : ' + CAST(@traSerial AS nvarchar(10));
PRINT N'Doi nguoc serial so  : ' + CAST(@doiNguoc AS nvarchar(10));
PRINT N'Xoa cap chuyen doi   : ' + CAST(@xoaCap AS nvarchar(10));
PRINT N'Vi tri pallet        : da xoa';
PRINT N'';
PRINT N'TIEP THEO: quet lai ' + @lotNo + N' vao mot o khu Nhan hang.';
PRINT N'KY VONG: BI CHAN, cau bao neu dung serial dang nam tren pallet.';
GO

/* ══════════════════════════════════════════════════════════════════════
   ĐỐI CHIẾU — chạy lại sau khi lùi, phải thấy "KHONG HOP LE"
   ══════════════════════════════════════════════════════════════════════ */
DECLARE @docNo nvarchar(50), @lotNo nvarchar(50);
SELECT @docNo = DocNo, @lotNo = LotNo FROM #cfg2;

DECLARE @palId bigint, @docId bigint, @backId bigint;
SELECT @palId = p.id FROM wms.pallets p
WHERE  RTRIM(p.pallet_id) = @lotNo AND p.is_deleted = 0;
SELECT @docId = d.id FROM wms.return_instructions d
WHERE  d.doc_no = @docNo AND d.is_deleted = 0;
SELECT @backId = f.id FROM wms.fa_back_docs f
WHERE  f.source_type = N'return_instruction' AND f.source_id = @docId AND f.is_deleted = 0;

SELECT   bl.serial_no AS [Serial tren pallet],
         CASE
           WHEN EXISTS (SELECT 1 FROM wms.fa_serial_conversions c
                        WHERE c.back_doc_id = @backId AND c.is_deleted = 0
                          AND c.serial_new = bl.serial_no)
                THEN N'HOP LE — co trong file chuyen doi'
           WHEN EXISTS (SELECT 1 FROM wms.return_instruction_serials s
                        WHERE s.doc_id = @docId AND s.is_deleted = 0
                          AND s.status = N'at_fa' AND s.serial_no = bl.serial_no)
                THEN N'HOP LE — serial cua phieu con o at_fa'
           ELSE N'KHONG HOP LE -> se bi chan'
         END          AS [Cong chan danh gia]
FROM     wms.box_lines bl
JOIN     wms.boxes b ON b.id = bl.box_id AND b.is_deleted = 0
WHERE    b.lot_id = @palId AND bl.is_deleted = 0
ORDER BY bl.serial_no;
GO

SET NOEXEC OFF;
GO
