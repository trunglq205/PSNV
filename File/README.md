/* ============================================================================
   THÊM CỘT model VÀO wms.inventory_count_lines
   ----------------------------------------------------------------------------
   Vì sao: kiểm kê shipment đếm THEO MODEL mà SI lấy trong một vị trí, nên một
   dòng phiếu là (ô, pallet, model). Bảng hiện không có chỗ nào ghi model:

     • cột product_id nghe như mã sản phẩm nhưng code đang nhét category_id;
     • cột Model mà màn hình kiểm kê đang hiện được TÍNH SỐNG lúc đọc
       (STRING_AGG mọi model trên pallet), không lưu ở đâu cả.

   Không mượn được cách suy ngược từ SI: một pallet bị SI lấy hai model sẽ cần
   hai dòng, mà hai dòng đó giống hệt nhau ở mọi cột trừ line_no — line_no chỉ
   là số thứ tự nên không cho biết dòng nào ứng với model nào.

   AN TOÀN:
     • Chỉ ADD một cột NULL. Không sửa, không xoá dữ liệu sẵn có.
     • SQL Server thêm cột NULL là thao tác metadata — không viết lại 23.636
       dòng hiện có, chạy tức thì, không khoá bảng lâu.
     • Phiếu buổi sáng / cuối tháng để NULL, hành vi không đổi một chút nào.
     • Chạy lại nhiều lần cũng được (kiểm tra tồn tại trước khi thêm).

   HOÀN TÁC:  ALTER TABLE wms.inventory_count_lines DROP COLUMN model;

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

/* --- Thêm cột --------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.columns
               WHERE object_id = OBJECT_ID(N'wms.inventory_count_lines')
                 AND name = N'model')
BEGIN
    /* nvarchar(50): bằng đúng wms.shipment_instruction_lines.model, vì giá trị
       của cột này được chép từ đó. Để rộng hơn là mời dữ liệu không khớp vào. */
    ALTER TABLE wms.inventory_count_lines
        ADD model nvarchar(50) NULL;

    PRINT N'   DA THEM cot model nvarchar(50) NULL.';
END
ELSE
    PRINT N'   Cot model da co san, khong lam gi.';
GO

/* --- Xác nhận --------------------------------------------------------- */
PRINT N'';
PRINT N'--- Xac nhan ---';
GO

SELECT  c.name COLLATE DATABASE_DEFAULT AS [Cot],
        t.name COLLATE DATABASE_DEFAULT AS [Kieu],
        c.max_length / 2                AS [DoDai],
        c.is_nullable                   AS [ChoNull]
FROM    sys.columns c
JOIN    sys.types   t ON t.user_type_id = c.user_type_id
WHERE   c.object_id = OBJECT_ID(N'wms.inventory_count_lines')
  AND   c.name = N'model';
GO

/* Cố ý KHÔNG đếm model IS NULL ở đây: câu đó tham chiếu cột vừa thêm, mà nếu
   chạy nhầm database thì NOEXEC ON vẫn BIÊN DỊCH batch và báo "Invalid column
   name 'model'" — lỗi đó nhìn như script hỏng, trong khi thực ra guard đã chặn
   đúng. Dòng cũ đương nhiên NULL hết, không có gì phải đếm. */

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
