/* =====================================================================
   PHIẾU KIỂM KÊ BUỔI SÁNG — XEM STORE CỦA JOB ĐANG LỌC NHỮNG GÌ
   ---------------------------------------------------------------------
   Vì sao có script này: bản vá code ngày 30/11 mở phạm vi kiểm kê ra MỌI
   bản đồ, nhưng nó chỉ sửa đường C# (xem trước + tạo tay). Phiếu buổi
   sáng thật thì do JOB 6h gọi

       wms.usp_stocktake_create_morning

   sinh ra, và store đó nằm TRONG DB, không nằm trong source. Nên nếu
   store còn lọc map_type = 'storing' thì phiếu sáng vẫn chỉ quét khu lưu
   kho y như trước, dù code đã deploy.

   Script này CHỈ ĐỌC, KHÔNG sửa gì.

   Vì sao không vá luôn: tôi chưa thấy nội dung store, nên muốn vá cũng
   phải đoán nó viết điều kiện lọc thế nào (bí danh bảng là a hay wa,
   N'storing' hay 'storing', nằm ở JOIN hay ở WHERE). Cắt dán chuỗi vào
   một store đang chạy thật mà đoán sai thì hỏng cả job 6h sáng. Chạy
   script này, gửi tôi kết quả MỤC 1, tôi viết lệnh ALTER đúng từng chữ.

   Chạy được trên DB THẬT: nó không ghi gì. Mặc định vẫn chặn cho đúng
   lệ; đổi @AllowNonDev = 1 để xem store trên prod — đó mới là chỗ job
   đang chạy.
   ===================================================================== */

SET NOCOUNT ON;
GO

DECLARE @AllowNonDev bit = 0;   -- đổi 1 để xem trên DB thật (vẫn chỉ đọc)

IF RIGHT(DB_NAME(), 4) <> N'_DEV' AND @AllowNonDev = 0
BEGIN
    PRINT N'==========================================================';
    PRINT CONCAT(N'DUNG LAI: dang o DB [', DB_NAME(), N'], khong phai _DEV.');
    PRINT N'Script nay CHI DOC, khong sua gi. Job 6h sang chay tren DB';
    PRINT N'that, nen can xem store o DB that: doi @AllowNonDev = 1.';
    PRINT N'==========================================================';
    SET NOEXEC ON;
END
GO

/* =====================================================================
   MỤC 0 — CÓ NHỮNG STORE NÀO LIÊN QUAN KIỂM KÊ
   ===================================================================== */
SELECT  N'0. Store lien quan kiem ke' AS section,
        ten        = SCHEMA_NAME(o.schema_id) + N'.' + o.name,
        loai       = o.type_desc,
        tao_luc    = o.create_date,
        sua_luc    = o.modify_date,
        so_dong    = LEN(OBJECT_DEFINITION(o.object_id))
                     - LEN(REPLACE(OBJECT_DEFINITION(o.object_id), CHAR(10), N'')) + 1
FROM    sys.objects o
WHERE   o.type IN ('P', 'FN', 'IF', 'TF', 'V')
  AND  (o.name LIKE N'%stocktake%' OR o.name LIKE N'%kiemke%'
        OR o.name LIKE N'%inventory_count%')
ORDER   BY o.name;
GO

/* =====================================================================
   MỤC 1 — NỘI DUNG usp_stocktake_create_morning
   ---------------------------------------------------------------------
   Gửi tôi đúng kết quả của mục này.

   Cắt thành nhiều ô 3000 ký tự chứ không in một ô: SSMS cắt ô text ở
   8192 ký tự, mà store sinh phiếu thì dài hơn thế, nên in một ô là mất
   đuôi — đúng đoạn cuối hay chứa câu INSERT cần xem.

   Cắt bằng SUBSTRING theo số thứ tự, KHÔNG dùng STRING_SPLIT: trước
   SQL Server 2022 hàm đó không có cột ordinal và không bảo đảm thứ tự
   trả về, nên bản dump có thể bị xáo dòng — mà một store bị xáo dòng thì
   đọc không ra gì. Ghép lại theo cột `phan` tăng dần là đúng nguyên văn.
   ===================================================================== */
SELECT N'1. Noi dung store' AS section;

IF OBJECT_ID(N'wms.usp_stocktake_create_morning', N'P') IS NULL
BEGIN
    PRINT N'*** KHONG CO wms.usp_stocktake_create_morning trong DB nay.';
    PRINT N'    Co the job goi ten khac — xem lai danh sach o MUC 0,';
    PRINT N'    hoac job dang chay cau SQL viet thang trong buoc job';
    PRINT N'    (xem MUC 3).';
END
ELSE
BEGIN
    DECLARE @d nvarchar(max) =
        OBJECT_DEFINITION(OBJECT_ID(N'wms.usp_stocktake_create_morning'));
    DECLARE @len int = LEN(@d), @step int = 3000;

    ;WITH n AS (
        SELECT 1 AS i
        UNION ALL
        SELECT i + 1 FROM n WHERE i * @step < @len
    )
    SELECT  phan     = i,
            tu_ky_tu = (i - 1) * @step + 1,
            noi_dung = SUBSTRING(@d, (i - 1) * @step + 1, @step)
    FROM    n
    ORDER   BY i
    OPTION  (MAXRECURSION 1000);
END
GO

/* =====================================================================
   MỤC 2 — STORE CÓ LỌC THEO LOẠI BẢN ĐỒ KHÔNG
   ---------------------------------------------------------------------
   Câu trả lời ngắn cho câu hỏi "có phải sửa store không".
   ===================================================================== */
SELECT N'2. Ket luan nhanh' AS section;

DECLARE @def nvarchar(max) = OBJECT_DEFINITION(OBJECT_ID(N'wms.usp_stocktake_create_morning'));

SELECT  co_store          = IIF(@def IS NULL, N'KHONG', N'co'),
        co_loc_map_type   = IIF(@def IS NULL, N'(khong biet)',
                                IIF(@def LIKE N'%map_type%',
                                    N'*** CO — PHAI SUA STORE ***',
                                    N'khong loc — khong phai sua')),
        co_chu_storing    = IIF(@def IS NULL, N'(khong biet)',
                                IIF(@def LIKE N'%storing%', N'co', N'khong')),
        co_doc_stock_events = IIF(@def IS NULL, N'(khong biet)',
                                IIF(@def LIKE N'%stock_events%', N'co (ban v2)',
                                    N'khong — con doc bang cu?'));

/* Đếm xem chữ map_type xuất hiện mấy lần — một lần thì vá gọn, nhiều lần
   thì phải xem từng chỗ mới biết chỗ nào là bộ lọc phạm vi. */
IF @def IS NOT NULL
BEGIN
    DECLARE @n int =
        (LEN(@def) - LEN(REPLACE(@def, N'map_type', N''))) / LEN(N'map_type');
    PRINT CONCAT(N'2. Chu "map_type" xuat hien ', @n, N' lan trong store.');
END
GO

/* =====================================================================
   MỤC 3 — JOB NÀO ĐANG GỌI NÓ
   ---------------------------------------------------------------------
   Có khi job không gọi store mà viết thẳng câu SQL vào bước job — lúc đó
   phải sửa bước job, không phải sửa store. Cần quyền đọc msdb; không có
   thì mục này bỏ qua, không làm script đổ.
   ===================================================================== */
SELECT N'3. Job lien quan' AS section;

BEGIN TRY
    SELECT  job      = j.name,
            bat      = IIF(j.enabled = 1, N'co', N'khong'),
            buoc     = s.step_id,
            ten_buoc = s.step_name,
            db       = s.database_name,
            lenh     = LEFT(s.command, 2000)
    FROM    msdb.dbo.sysjobs j
    JOIN    msdb.dbo.sysjobsteps s ON s.job_id = j.job_id
    WHERE   s.command LIKE N'%stocktake%'
       OR   s.command LIKE N'%inventory_count%'
       OR   j.name LIKE N'%kiem%'
       OR   j.name LIKE N'%stocktake%'
    ORDER   BY j.name, s.step_id;
END TRY
BEGIN CATCH
    PRINT CONCAT(N'3. Khong doc duoc msdb: ', ERROR_MESSAGE());
    PRINT N'3. Khong sao — nho DBA xem job nao goi usp_stocktake_create_morning.';
END CATCH
GO

/* =====================================================================
   MỤC 4 — PHIẾU SÁNG GẦN ĐÂY QUÉT NHỮNG BẢN ĐỒ NÀO
   ---------------------------------------------------------------------
   Bằng chứng từ dữ liệu, không phải từ đọc code: nếu mọi phiếu sáng lâu
   nay chỉ có dòng thuộc bản đồ storing thì store đang lọc, khỏi cần đọc
   nội dung store cũng biết.
   ===================================================================== */
SELECT N'4. Pham vi thuc te cua phieu sang gan day' AS section;

SELECT TOP (200)
        so_phieu  = c.doc_no,
        ngay      = c.count_date,
        ban_do    = a.area_code,
        loai_map  = a.map_type,
        so_dong   = COUNT(*)
FROM    wms.inventory_counts c
JOIN    wms.inventory_count_lines cl ON cl.count_id = c.id AND cl.is_deleted = 0
JOIN    master.locators l            ON l.id = cl.locator_id
JOIN    master.warehouse_areas a     ON a.id = l.area_id
WHERE   c.is_deleted = 0
  AND   c.count_type = N'morning'
GROUP   BY c.doc_no, c.count_date, a.area_code, a.map_type
ORDER   BY c.count_date DESC, a.area_code;

/* Gộp lại: phiếu sáng đã bao giờ chạm tới receiving / vanning chưa. */
SELECT  N'4b. Tong hop' AS section,
        loai_map = a.map_type,
        so_phieu = COUNT(DISTINCT c.id),
        so_dong  = COUNT(*)
FROM    wms.inventory_counts c
JOIN    wms.inventory_count_lines cl ON cl.count_id = c.id AND cl.is_deleted = 0
JOIN    master.locators l            ON l.id = cl.locator_id
JOIN    master.warehouse_areas a     ON a.id = l.area_id
WHERE   c.is_deleted = 0
  AND   c.count_type = N'morning'
GROUP   BY a.map_type
ORDER   BY a.map_type;
GO

PRINT N'';
PRINT N'=== XONG — khong sua gi ===';
PRINT N'Gui lai ket qua MUC 1 va MUC 2, toi viet lenh ALTER dung tung chu.';
PRINT N'';
GO

SET NOEXEC OFF;
GO
