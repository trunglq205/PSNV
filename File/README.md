/* ============================================================================
   THÊM CỘT qty_shipment VÀO wms.inventory_count_lines
   ----------------------------------------------------------------------------
   Vì sao: phiếu kiểm kê shipment cần giữ BA con số khác nhau cho một dòng:

     • qty_shipment  — SL mà SI ĐÃ LẤY khỏi vị trí đó (cột mới này);
     • qty_system    — SL hệ thống nói CÒN LẠI ở vị trí đó sau khi SI lấy;
     • qty_count     — SL người đi kiểm đếm được, tức còn lại THỰC TẾ.

   Bảng hiện chỉ có hai cột sau. Bản đầu của phiếu shipment ghi qty_system =
   SL SI đã lấy, nên chênh lệch (qty_count - qty_system) đang là
   "còn lại thực tế trừ đi lượng SI lấy" — hai số không liên quan nhau, và mọi
   dòng đều hiện lệch. Sau script này qty_system mang đúng một nghĩa ở cả ba
   loại phiếu: SL hệ thống nói có ở vị trí đó.

   LƯU Ý VỀ DỮ LIỆU CŨ: phiếu shipment TẠO TRƯỚC bản cập nhật này vẫn đang để
   qty_system = SL SI lấy và qty_shipment = NULL. Mục 2 chỉ ra chúng. Không tự
   sửa: không có cách nào biết lại tồn tại thời điểm tạo phiếu, mà đoán ra một
   con số rồi ghi đè vào phiếu đã đóng thì tệ hơn là để nguyên. Phiếu cũ cứ đọc
   theo nghĩa cũ; phiếu mới tạo sau khi cập nhật code sẽ đúng.

   AN TOÀN:
     • Chỉ ADD một cột NULL. Không sửa, không xoá dữ liệu sẵn có.
     • SQL Server thêm cột NULL là thao tác metadata — không viết lại các dòng
       hiện có, chạy tức thì, không khoá bảng lâu.
     • Phiếu buổi sáng / cuối tháng để NULL, hành vi không đổi một chút nào.
     • Chạy lại nhiều lần cũng được (kiểm tra tồn tại trước khi thêm).

   HOÀN TÁC:  ALTER TABLE wms.inventory_count_lines DROP COLUMN qty_shipment;

   Chạy trên DEV. Sai database thì script tự dừng.
   ========================================================================== */

SET NOCOUNT ON;
GO

IF RIGHT(DB_NAME(), 4) <> N'_DEV'
BEGIN
    RAISERROR(N'DUNG: script nay chi chay tren database _DEV. Dang o [%s].',
              16, 1, DB_NAME());
    SET NOEXEC ON;
END
GO

PRINT N'=== Database: ' + DB_NAME() + N' ===';
GO


/* ========================================================================
   MUC 1 — Them cot
   ======================================================================== */
IF NOT EXISTS (SELECT 1 FROM sys.columns
               WHERE object_id = OBJECT_ID(N'wms.inventory_count_lines')
                 AND name = N'qty_shipment')
BEGIN
    /* int, giong qty_system / qty_count cung bang. NULL = dong nay khong phai
       phieu shipment (hoac phieu shipment tao truoc ban cap nhat nay). */
    ALTER TABLE wms.inventory_count_lines
        ADD qty_shipment int NULL;

    PRINT N'   DA THEM cot qty_shipment int NULL.';
END
ELSE
    PRINT N'   Cot qty_shipment da co san, khong lam gi.';
GO


/* ========================================================================
   MUC 2 — Phieu shipment CU (chi doc)
   ------------------------------------------------------------------------
   Nhung phieu o day van dang hieu qty_system theo nghia cu. Script khong sua.
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 2: Phieu shipment tao truoc ban cap nhat';
GO

SELECT  c.doc_no        AS [SoPhieu],
        c.source_ref    AS [SiNo],
        c.count_date    AS [NgayKiem],
        c.doc_status    AS [TrangThai],
        COUNT(cl.id)    AS [SoDong]
FROM    wms.inventory_counts c
JOIN    wms.inventory_count_lines cl
            ON cl.count_id = c.id AND cl.is_deleted = 0
WHERE   c.is_deleted = 0
  AND   c.count_type = N'shipment'
  AND   cl.qty_shipment IS NULL
GROUP   BY c.doc_no, c.source_ref, c.count_date, c.doc_status
ORDER   BY c.count_date DESC, c.doc_no;
GO

PRINT N'   -> Rong = chua co phieu shipment nao, hoac tat ca da theo nghia moi.';
PRINT N'   -> Co dong = phieu do doc theo nghia CU (qty_system la SL SI lay).';
PRINT N'      De nguyen. Muon xem theo nghia moi thi tao phieu kiem ke moi.';
GO


/* ========================================================================
   MUC 3 — Xac nhan
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 3: Xac nhan cot';
GO

SELECT  c.name          AS [Cot],
        t.name          AS [Kieu],
        c.is_nullable   AS [ChoPhepNull]
FROM    sys.columns c
JOIN    sys.types   t ON t.user_type_id = c.user_type_id
WHERE   c.object_id = OBJECT_ID(N'wms.inventory_count_lines')
  AND   c.name IN (N'qty_shipment', N'qty_system', N'qty_count', N'model')
ORDER   BY c.column_id;
GO

PRINT N'';
PRINT N'-> Can du 4 dong: model, qty_system, qty_count, qty_shipment.';
PRINT N'   Thieu model thi chay icl_add_model.sql truoc.';
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
