/* ============================================================================
   MỤC 3 — BẢNG "FA TỰ ĐỀ NGHỊ BACK HÀNG" (loại Other)
   ----------------------------------------------------------------------------
   Ba loại kia (TNTX / Stop / Bất thường) đều đã có phiếu nguồn sẵn, FA chỉ việc
   chọn phiếu rồi chọn pallet trong đó. Loại Other thì KHÔNG CÓ phiếu nguồn nào:
   theo ví dụ anh Gnurt đưa, FA tự phát hiện mấy pallet có vấn đề và muốn back
   lại để kiểm. Chính lời đề nghị đó là "phiếu".

   VÌ SAO KHÔNG ĐỂ source_id = NULL CHO GỌN:
   wms.fa_back_docs khoá theo cặp (source_type, source_id). NULL trong một khoá
   kép hỏng ngay ba chỗ: UNIQUE không chặn được hai đề nghị trùng (SQL Server
   coi mỗi NULL là một giá trị riêng... nhưng chỉ ở UNIQUE index, còn ở
   NOT EXISTS thì NULL = NULL cho ra UNKNOWN), mọi câu JOIN về nguồn phải viết
   thêm nhánh, và FaBackSourceSql.For() mất chỗ bấu víu. Cho nó một id thật thì
   toàn bộ máy móc đang chạy dùng lại được y nguyên, không phải sửa một dòng nào
   trong luồng duyệt.

   KHÔNG CÓ CỘT TRẠNG THÁI:
   Lời đề nghị sống đúng bằng vòng đời của wms.fa_back_docs gắn vào nó — trạng
   thái duyệt nằm ở đó rồi. Thêm doc_status ở đây là có hai nguồn sự thật cho
   cùng một câu hỏi, rồi sớm muộn chúng lệch nhau.

   CHẠY TRƯỚC KHI DEPLOY CODE: thiếu bảng thì màn "FA back hàng" lỗi ngay khi
   mở, vì FaBackSourceSql.For('other') tra thẳng vào hai bảng này.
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

/* ── 1. BẢNG ĐỀ NGHỊ ─────────────────────────────────────────────────────── */
IF OBJECT_ID('wms.fa_other_requests', 'U') IS NULL
BEGIN
    CREATE TABLE wms.fa_other_requests
    (
        id          bigint        IDENTITY(1,1) NOT NULL,
        doc_no      nvarchar(40)  NOT NULL,
        reason      nvarchar(500) NULL,
        created_at  datetime2(0)  NOT NULL CONSTRAINT DF_fa_other_req_created DEFAULT (SYSDATETIME()),
        created_by  nvarchar(100) NULL,
        is_deleted  bit           NOT NULL CONSTRAINT DF_fa_other_req_del     DEFAULT (0),

        CONSTRAINT PK_fa_other_requests PRIMARY KEY CLUSTERED (id)
    );

    /* doc_no để người ta gọi tên khi trao đổi, dạng FAOT-yyyyMMdd-nnn.
       UNIQUE lọc theo is_deleted: xoá mềm rồi thì số đó dùng lại được. */
    CREATE UNIQUE INDEX UX_fa_other_requests_docno
        ON wms.fa_other_requests (doc_no)
        WHERE is_deleted = 0;

    PRINT N'Da tao wms.fa_other_requests';
END
ELSE
    PRINT N'wms.fa_other_requests da co san — bo qua';
GO

/* ── 2. DANH SÁCH PALLET CỦA ĐỀ NGHỊ ─────────────────────────────────────── */
IF OBJECT_ID('wms.fa_other_request_pallets', 'U') IS NULL
BEGIN
    CREATE TABLE wms.fa_other_request_pallets
    (
        id          bigint        IDENTITY(1,1) NOT NULL,
        request_id  bigint        NOT NULL,
        pallet_id   bigint        NOT NULL,
        created_at  datetime2(0)  NOT NULL CONSTRAINT DF_fa_other_reqp_created DEFAULT (SYSDATETIME()),
        created_by  nvarchar(100) NULL,

        CONSTRAINT PK_fa_other_request_pallets PRIMARY KEY CLUSTERED (id),
        CONSTRAINT FK_fa_other_reqp_req FOREIGN KEY (request_id)
            REFERENCES wms.fa_other_requests (id),
        /* Một pallet chỉ nằm một lần trong cùng đề nghị. */
        CONSTRAINT UQ_fa_other_reqp UNIQUE (request_id, pallet_id)
    );

    CREATE INDEX IX_fa_other_reqp_pallet
        ON wms.fa_other_request_pallets (pallet_id);

    PRINT N'Da tao wms.fa_other_request_pallets';
END
ELSE
    PRINT N'wms.fa_other_request_pallets da co san — bo qua';
GO

/* Không có is_deleted ở bảng con, CÓ CHỦ Ý: danh sách pallet là NỘI DUNG của
   lời đề nghị, không phải sổ nhật ký. Muốn bỏ một pallet khỏi đề nghị thì xoá
   hẳn dòng — chưa có gì xảy ra với nó cả. Còn khi hàng đã đi rồi thì dấu vết
   nằm ở wms.fa_back_moves, nơi không bao giờ xoá. */

/* ── 3. PALLET FA ĐỀ NGHỊ TRONG MỘT LƯỢT ─────────────────────────────────── */
/*
   Tới trước 24/12, một lời đề nghị back hàng KHÔNG nói rõ pallet nào: TNTX đếm
   theo sổ serial, Stop thì StopBackFlowService truyền thẳng lines = [] nghĩa là
   "xin cả phiếu". Mục 3 đổi điều đó — FA chọn một, nhiều, hoặc toàn bộ mã
   pallet. Bảng này giữ đúng lựa chọn ấy.

   GẮN THEO LƯỢT, KHÔNG THEO PHIẾU:
   Một phiếu back đi nhiều lượt (xin → duyệt → giao → xin lượt tiếp). Lượt sau
   FA thường chọn khác lượt trước. Nếu chỉ khoá theo back_doc_id thì lượt 2 ghi
   đè mất dấu vết lượt 1, mà đó lại chính là thứ cần tra khi đối soát.

   KHÔNG ĐỤNG VÀO TRẦN CỦA TNTX:
   Với TNTX, số lượng vẫn do SỔ SERIAL quyết định, y như cũ. Bảng này chỉ ghi
   "FA đã bấm chọn những con nào" để màn hình mới hiện lại cho đúng. Đổi trần
   của một luồng đang chạy là việc không ai yêu cầu.
*/
IF OBJECT_ID('wms.fa_back_req_pallets', 'U') IS NULL
BEGIN
    CREATE TABLE wms.fa_back_req_pallets
    (
        id           bigint        IDENTITY(1,1) NOT NULL,
        back_doc_id  bigint        NOT NULL,
        round_no     int           NOT NULL,
        pallet_id    bigint        NOT NULL,
        created_at   datetime2(0)  NOT NULL CONSTRAINT DF_fa_back_reqp_created DEFAULT (SYSDATETIME()),
        created_by   nvarchar(100) NULL,

        CONSTRAINT PK_fa_back_req_pallets PRIMARY KEY CLUSTERED (id),
        CONSTRAINT UQ_fa_back_reqp UNIQUE (back_doc_id, round_no, pallet_id)
    );

    CREATE INDEX IX_fa_back_reqp_pallet
        ON wms.fa_back_req_pallets (pallet_id);

    PRINT N'Da tao wms.fa_back_req_pallets';
END
ELSE
    PRINT N'wms.fa_back_req_pallets da co san — bo qua';
GO

/* Không đặt FK sang wms.fa_back_docs, CÙNG LÝ DO với các bảng nhật ký khác của
   luồng này: dòng ở đây là dấu vết FA đã bấm, phải còn lại kể cả khi phiếu back
   bị dọn. Ràng buộc thật nằm ở UNIQUE ba cột phía trên. */

SET NOEXEC OFF;
GO
PRINT N'=== XONG: bang cho loai Other da san sang ===';
GO
