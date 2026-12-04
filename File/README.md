/* ============================================================================
   KIEM TRANG THAI MOT KE SAU KHI GO KHOI KHOI BAN DO
   ----------------------------------------------------------------------------
   Dung de phan biet HAI tinh huong khac han nhau:

     (A) Ban dang chay CHUA co code moi
         -> locator_map.is_deleted = 1, nhung locators.is_active VAN = 1.
            Day la hanh vi CU. Bung delta roi build lai la xong.

     (B) Code moi DA chay nhung khong khop dong nao
         -> locator_map.is_deleted = 1 VA locators.is_active = 0.
            Neu thay van la 1 thi bao lai, do la loi that.

   LUU Y — dieu nay la DUNG, khong phai thieu sot:
     • master.racks KHONG doi gi. Go khoi khoi BAN VE khong phai la xoa ke.
       Ke van ton tai, van co o con, hang trong do van kiem ke duoc. Muon xoa
       han ke thi la thao tac khac (DeleteRack), va thao tac do moi set
       racks.is_deleted = 1.
     • racks.is_active khong con nua — da xoa cot.

   Script nay CHI DOC, khong ghi gi. Chay duoc ca ngoai _DEV neu can.
   ========================================================================== */

SET NOCOUNT ON;
GO

DECLARE @RackCode nvarchar(50) = N'';   -- <<< dien MA KE vua go, vd N'A-01'
DECLARE @AllowNonDev bit = 1;           -- script chi doc nen mac dinh cho chay

DECLARE @db sysname = DB_NAME();

IF RIGHT(@db, 4) <> N'_DEV' AND @AllowNonDev = 0
BEGIN
    RAISERROR(N'DUNG: dang o [%s]. Dat @AllowNonDev = 1 neu co y chay o day.',
              16, 1, @db);
    SET NOEXEC ON;
END

PRINT N'=== Database: ' + @db + N' ===';

IF @RackCode = N''
BEGIN
    PRINT N'';
    PRINT N'   Chua dien @RackCode. Duoi day la 20 ke co o vua bi TAT gan nhat';
    PRINT N'   (neu rong thi chua co o nao bi tat -> code moi chua chay).';
END
GO


/* ========================================================================
   MUC 1 — O da bi TAT gan day (dau hieu code moi dang chay)
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 1: O dang bi tat (is_active = 0, chua xoa)';
GO

SELECT  TOP (20)
        r.rack_code         AS [MaKe],
        a.area_code         AS [Khu],
        COUNT(*)            AS [SoOBiTat],
        MAX(l.updated_at)   AS [TatLucNao],
        MAX(l.updated_by)   AS [TatBoi]
FROM    master.locators l
LEFT JOIN master.racks r           ON r.id = l.rack_id
LEFT JOIN master.warehouse_areas a ON a.id = l.area_id
WHERE   l.is_deleted = 0 AND l.is_active = 0
GROUP   BY r.rack_code, a.area_code
ORDER   BY MAX(l.updated_at) DESC;
GO

PRINT N'   -> RONG = chua o nao bi tat. Gan nhu chac chan la ban chay chua co';
PRINT N'      code moi. Bung delta roi build lai API.';
GO


/* ========================================================================
   MUC 2 — Chi tiet mot ke
   ======================================================================== */
PRINT N'';
PRINT N'### MUC 2: Chi tiet ke duoc chon';
GO

DECLARE @RackCode nvarchar(50) = N'';   -- <<< dien giong tren

IF @RackCode <> N''
BEGIN
    SELECT  r.rack_code     AS [MaKe],
            r.is_deleted    AS [Ke_DaXoa],
            r.updated_at    AS [Ke_SuaLuc],
            r.updated_by    AS [Ke_SuaBoi]
    FROM    master.racks r
    WHERE   r.rack_code = @RackCode;

    /* Ke_DaXoa = 0 la DUNG khi chi go khoi khoi ban ve. */

    SELECT  l.locator_code  AS [MaO],
            l.is_deleted    AS [O_DaXoa],
            l.is_active     AS [O_ConHoatDong],
            l.updated_at    AS [O_SuaLuc],
            l.updated_by    AS [O_SuaBoi],
            (SELECT COUNT(*) FROM wms.pallets p
              WHERE p.locator_id = l.id AND p.is_deleted = 0) AS [SoPalletDangCo]
    FROM    master.locators l
    JOIN    master.racks r ON r.id = l.rack_id
    WHERE   r.rack_code = @RackCode
    ORDER   BY l.locator_code;

    SELECT  m.id            AS [KhoiTrenBanDo],
            m.parent_type   AS [ThuocVe],
            m.target_type   AS [LoaiKhoi],
            m.is_deleted    AS [Khoi_DaGo],
            m.updated_at    AS [Khoi_SuaLuc],
            m.updated_by    AS [Khoi_SuaBoi]
    FROM    master.locator_map m
    JOIN    master.racks r ON r.id = m.rack_id
    WHERE   r.rack_code = @RackCode
    ORDER   BY m.id;
END
ELSE
    PRINT N'   Bo qua: chua dien @RackCode o MUC 2.';
GO

PRINT N'';
PRINT N'### Doc ket qua';
PRINT N'   Khoi_DaGo = 1  va  O_ConHoatDong = 1  -> CODE CU dang chay.';
PRINT N'   Khoi_DaGo = 1  va  O_ConHoatDong = 0  -> code moi da chay, dung nhu mong doi.';
PRINT N'   Ke_DaXoa  = 0                         -> DUNG. Go khoi ban ve khong xoa ke.';
GO

SET NOEXEC OFF;
PRINT N'';
PRINT N'=== Xong ===';
GO
