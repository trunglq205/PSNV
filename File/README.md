/* ============================================================================
   SOI LỖI 500 Ở NÚT "LỊCH SỬ CÁC LƯỢT ĐỀ NGHỊ"
   ----------------------------------------------------------------------------
   CHỈ ĐỌC — 0 câu ghi.

   Script chạy CHÍNH câu truy vấn mà API đang chạy (FaBackHubRepository
   .GetRoundsAsync), để SQL Server tự nói ra lỗi thật thay vì tôi đoán tiếp.

   Tôi đã kiểm tĩnh và loại được: tên cột (khớp fa_back_merge_schema.sql và
   fa_other_requests.sql), kiểu dữ liệu của FaBackRoundRow, STRING_AGG (dùng
   khắp dự án nên server hỗ trợ), và nhánh ném ArgumentOutOfRangeException
   (IsValid đã đủ cả bốn loại). Nên lỗi nằm ở chỗ chỉ dữ liệu thật mới lộ ra.

   CÁCH DÙNG: sửa 2 biến dưới cho đúng phiếu anh vừa bấm, rồi chạy.
============================================================================ */

SET NOCOUNT ON;

DECLARE @sourceType NVARCHAR(30) = N'stop_shipment';   -- hoặc return_instruction / abnormal_report / other
DECLARE @docNo      NVARCHAR(50) = N'STOP-20261226-002';

DECLARE @sourceId BIGINT;

/* Tra sourceId theo loại — mỗi loại một bảng gốc khác nhau. */
IF @sourceType = N'stop_shipment'
    SELECT @sourceId = id FROM wms.stop_shipments    WHERE doc_no = @docNo AND is_deleted = 0;
ELSE IF @sourceType = N'return_instruction'
    SELECT @sourceId = id FROM wms.return_instructions WHERE doc_no = @docNo AND is_deleted = 0;
ELSE IF @sourceType = N'abnormal_report'
    SELECT @sourceId = id FROM qc.ng_inspections     WHERE doc_no = @docNo AND is_deleted = 0;
ELSE IF @sourceType = N'other'
    SELECT @sourceId = id FROM wms.fa_other_requests WHERE doc_no = @docNo AND is_deleted = 0;

SELECT N'0. THAM SO' AS [muc], @sourceType AS [source_type], @docNo AS [doc_no],
       @sourceId AS [source_id],
       CASE WHEN @sourceId IS NULL THEN N'KHONG TIM THAY PHIEU' ELSE N'ok' END AS [ghi_chu];

/* ---- 1. Hai bảng có tồn tại không -------------------------------------- */
SELECT N'1. BANG CO TON TAI' AS [muc],
       OBJECT_ID('wms.fa_back_docs')       AS [fa_back_docs],
       OBJECT_ID('wms.fa_back_rounds')     AS [fa_back_rounds],
       OBJECT_ID('wms.fa_back_req_pallets') AS [fa_back_req_pallets];
-- NULL ở cột nào = bảng đó chưa được tạo -> mọi câu chạm vào nó sẽ lỗi.

/* ---- 2. CHÍNH CÂU API ĐANG CHẠY ---------------------------------------
   Nếu câu này lỗi, thông báo của SQL Server chính là nguyên nhân của 500.    */
SELECT   r.round          AS [Round],
         r.status         AS [Status],
         r.note           AS [Note],
         r.requested_by   AS [RequestedBy],
         r.requested_at   AS [RequestedAt],
         r.fa_approved_by AS [FaApprovedBy],
         r.fa_approved_at AS [FaApprovedAt],
         r.scs_approved_by AS [ScsApprovedBy],
         r.scs_approved_at AS [ScsApprovedAt],
         r.cancelled_by   AS [CancelledBy],
         r.cancelled_at   AS [CancelledAt],
         r.cancel_reason  AS [CancelReason],
         pl.codes         AS [PalletCodes],
         ISNULL(pl.cnt, 0) AS [PalletCount]
FROM     wms.fa_back_docs f
JOIN     wms.fa_back_rounds r ON r.back_doc_id = f.id
OUTER APPLY (
    SELECT STRING_AGG(RTRIM(p.pallet_id), N', ')
               WITHIN GROUP (ORDER BY p.pallet_id) AS codes,
           COUNT(*) AS cnt
    FROM   wms.fa_back_req_pallets rq
    JOIN   wms.pallets p ON p.id = rq.pallet_id
    WHERE  rq.back_doc_id = f.id AND rq.round_no = r.round
) pl
WHERE    f.source_type = @sourceType
  AND    f.source_id   = @sourceId
  AND    f.is_deleted  = 0
ORDER BY r.round DESC;

/* ---- 3. Kiểu dữ liệu thật của pallet_id -------------------------------
   STRING_AGG trên cột KHÔNG phải (n)varchar(max) trả về nvarchar(4000); nối
   quá 8000 byte là lỗi runtime. Dự án đã CAST sang nvarchar(max) ở
   StowagePlanRepository và ShipmentInstructionRepository vì đúng lý do này,
   còn câu của tôi thì KHÔNG cast — nên cần biết cột rộng bao nhiêu.          */
SELECT  N'3. KIEU pallet_id' AS [muc],
        c.name, t.name AS [kieu], c.max_length, c.precision
FROM    sys.columns c
JOIN    sys.types   t ON t.user_type_id = c.user_type_id
WHERE   c.object_id = OBJECT_ID('wms.pallets') AND c.name = N'pallet_id';

/* ---- 4. Lượt nào đang có, và tích bao nhiêu con ------------------------ */
SELECT  N'4. CAC LUOT' AS [muc],
        r.round, r.status,
        (SELECT COUNT(*) FROM wms.fa_back_req_pallets rq
         WHERE rq.back_doc_id = f.id AND rq.round_no = r.round) AS [so_con_tich],
        (SELECT COUNT(*) FROM wms.fa_back_req_pallets rq
         LEFT JOIN wms.pallets p ON p.id = rq.pallet_id
         WHERE rq.back_doc_id = f.id AND rq.round_no = r.round
           AND p.id IS NULL) AS [tich_nhung_pallet_khong_ton_tai]
FROM    wms.fa_back_docs f
JOIN    wms.fa_back_rounds r ON r.back_doc_id = f.id
WHERE   f.source_type = @sourceType AND f.source_id = @sourceId AND f.is_deleted = 0
ORDER BY r.round DESC;
