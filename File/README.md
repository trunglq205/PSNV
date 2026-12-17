Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


/* ============================================================================
   2. STORE CONFIRM

   SUA:
     - Luu them WorkDate (truoc day @date duoc truyen vao nhung khong he duoc insert)
     - Cap nhat CA ESD_MASTER_HISTORY  <-- cho thung chinh
     - ESD_MASTER: bo loc GETDATE(), dung @date. Ban cu luon sua ban ghi cua
       HOM NAY du dang confirm cho ngay cu.
     - Boc transaction: ba cau UPDATE/INSERT phai cung thanh hoac cung bai
     - TRY_CAST cho @date vi no la chuoi den tu o input tren web
============================================================================ */

CREATE PROC [dbo].[ESD_HISTORYCONFIRM_INSERT]
@userid      nvarchar(50),
@reason      nvarchar(50),
@reasontext  nvarchar(500),
@userconfirm nvarchar(50),
@date        nvarchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @wd date = TRY_CAST(@date AS date);
    IF @wd IS NULL SET @wd = CAST(GETDATE() AS date);

    BEGIN TRANSACTION;

    INSERT INTO ESD_HISTORYCONFIRM (UserID, Reason, ReasonText, ConfirmBy, WorkDate)
    VALUES (@userid, @reason, @reasontext, @userconfirm, @wd);

    UPDATE ESD_MASTER
    SET Final_Judge = 'OK'
    WHERE CodeEmp = @userid
      AND CAST(Insert_DT AS date) = @wd;

    -- THEM MOI: khong co cau nay thi ESD_JOB_JUDGE_BYDAY van cham lai nguoi do
    UPDATE ESD_MASTER_HISTORY
    SET Final_Judge = 'OK'
    WHERE CodeEmp = @userid
      AND Work_Date = @wd;

    UPDATE ESD_RESULT
    SET ResultAM = 'OK', ResultPM = 'OK', FinalResult = 'OK'
    WHERE EmpCode = @userid
      AND CAST(WorkDate AS date) = @wd;

    COMMIT TRANSACTION;

    SELECT 1;
END

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/* ============================================================================
   ESD_LIST_NG_1  -  danh sach NG cho man hinh ESD_CONFIRM.aspx

   TONG HOP CAC SUA DOI:

   1. Loi "Subquery returned more than 1 value"
      ESD_MEALTIME da duoc them cot Department, nen 8/12 shift co 2 dong
      (mot dong NULL mac dinh + mot dong 'CNBD & Service'). Cac subquery
      vo huong chi loc theo Shift tra ve 2 gia tri -> SQL Server bao loi.
      -> Thay bang OUTER APPLY ... TOP 1 + ORDER BY uu tien dong khop Department.

   2. Loi "The wait operation timed out"
      Ban cu co 8 subquery TUONG QUAN, chay lai cho TUNG dong cua ESD_MASTER
      (6 trong so do vao ESD_RESULT). ~700 nguoi -> ~4200 luot do.
      -> Thay bang JOIN: doc ESD_RESULT mot lan duy nhat. Tu 30s xuong vai ms.

   3. So lieu khong khop mail
      Mail lay goc tu ESD_RESULT va BAT BUOC join ESD_ATTENDANCE.
      Ban cu lay goc tu ESD_MASTER va khong join -> lot ca nguoi NGHI LAM vao
      danh sach NG (do 26/10 ca 2.4: web 42 nguoi, mail 11 nguoi; 32 nguoi
      chenh lech la nguoi khong co gio vao).
      -> INNER JOIN ESD_ATTENDANCE, dung chung mau voi mail.

   4. Shift lay sai nguon
      Ban cu loc theo ESD_MASTER.Shift - bang nay dung lai luc 4h sang moi ngay
      nen giu phan ca HIEN TAI. Xem ngay cu se loc nham.
      -> Loc theo ESD_RESULT.Shift (phan ca cua dung ngay do), giong mail.
      Alias cua ESD_RESULT dat la 'A' de chuoi " AND A.Shift IN (...) " ma trang
      truyen xuong van chay nguyen, khong phai sua C#.

   5. Thong tin nhan vien lay tu ESD_MASTER_HISTORY (anh chup theo ngay)
      thay vi ESD_MASTER, de Department/Position dung voi ngay dang xem.
      Khoa: CodeEmp + Work_Date.

   6. Them tham so @dept (NULL/rong = tat ca), co gop PAPVN + PAPVN FA
      giong het cach mail dang lam.

   7. Them cot Valid1st / Valid2nd / LoaiNG:
      - Valid1st : khung gio hop le lan 1 = StartTime +/- 1 gio
      - Valid2nd : khung gio hop le lan 2 = MealTime_Start -> MealTime_End
      - LoaiNG   : NG vi ly do gi (cot JUDGE cu vo nghia, luon = 'NG'
                   vi WHERE da loc FinalResult = 'NG')
============================================================================ */

CREATE PROCEDURE [dbo].[ESD_LIST_NG_1]
    @shift nvarchar(200),
    @date  nvarchar(20),
    @dept  nvarchar(100) = NULL      -- NULL hoac rong = tat ca bo phan
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sql nvarchar(max);

    SET @sql = N'
    SELECT ROW_NUMBER() OVER (ORDER BY A.AM DESC)                   AS Row,
           A.EmpCode                                                AS CodeEmp,
           ISNULL(M.Profilename,'''') + ''-'' + ISNULL(M.Line,'''') AS Name,
           M.Position                                               AS Position,
           M.Department                                             AS Department,
           A.IDCard                                                 AS IDCard,
           A.[Shift]                                                AS [Shift],
           LEFT(CONVERT(varchar(8), ATT.InTime1, 108),5)            AS InTime,

           LEFT(CONVERT(varchar(8), DATEADD(HOUR,-1, CAST(MT.StartTime AS time)), 108),5)
           + '' - '' +
           LEFT(CONVERT(varchar(8), DATEADD(HOUR, 1, CAST(MT.StartTime AS time)), 108),5)
                                                                    AS Valid1st,
           CONVERT(varchar(19), A.AM, 120)                          AS FIRSTCHECK,

           LEFT(CONVERT(varchar(8), CAST(MT.MealTime_Start AS time), 108),5)
           + '' - '' +
           LEFT(CONVERT(varchar(8), CAST(MT.MealTime_End   AS time), 108),5)
                                                                    AS Valid2nd,
           CONVERT(varchar(19), A.PM, 120)                          AS FIRSTCHECKMEALTIME,

           CASE
               WHEN A.AM IS NULL                        THEN N''Chưa quẹt lần 1''
               WHEN ISNULL(A.ResultAM,''NG'') <> ''OK'' THEN N''Lần 1 ngoài khung giờ''
               WHEN A.PM IS NULL                        THEN N''Chưa quẹt lần 2''
               WHEN ISNULL(A.ResultPM,''NG'') <> ''OK'' THEN N''Lần 2 ngoài khung giờ''
               ELSE N''Khác''
           END                                                      AS LoaiNG

    FROM [CELL_MANAGEMENT].[dbo].[ESD_RESULT] A

    /* Bat buoc co cham cong -> cung mau voi mail, loai nguoi nghi lam */
    INNER JOIN [CELL_MANAGEMENT].[dbo].[ESD_ATTENDANCE] ATT
            ON  ATT.CodeEmp  = A.EmpCode
            AND ATT.WorkDate = CAST(A.WorkDate AS date)

    /* Thong tin nhan vien theo dung ngay dang xem. TOP 1 de khong nhan doi dong. */
    OUTER APPLY (
        SELECT TOP 1 h.Profilename, h.Line, h.Position, h.Department
        FROM [CELL_MANAGEMENT].[dbo].[ESD_MASTER_HISTORY] h
        WHERE h.CodeEmp   = A.EmpCode
          AND h.Work_Date = CAST(A.WorkDate AS date)
    ) M

    /* Khung gio hop le. Co dong rieng cho Department thi uu tien, khong thi lay dong NULL. */
    OUTER APPLY (
        SELECT TOP 1 b.StartTime, b.MealTime_Start, b.MealTime_End
        FROM [CELL_MANAGEMENT].[dbo].[ESD_MEALTIME] b
        WHERE b.[Shift] = A.[Shift]
          AND (b.Department = M.Department OR b.Department IS NULL)
        ORDER BY CASE WHEN b.Department IS NOT NULL THEN 0 ELSE 1 END
    ) MT

    WHERE CAST(A.WorkDate AS date) = ''' + @date + N'''
      AND A.FinalResult = ''NG''
      AND A.[Shift] <> ''1'' '

    /* Loc bo phan, co gop PAPVN FA vao PAPVN giong mail */
    + CASE WHEN ISNULL(@dept,'') = '' THEN N''
           ELSE N' AND (M.Department = ''' + @dept + N'''
                        OR (''' + @dept + N''' = ''PAPVN'' AND M.Department = ''PAPVN FA'')) '
      END

    /* Chuoi shift do trang truyen xuong, dang:  AND A.Shift IN ( +2.4+,+2.K12A+ )  */
    + REPLACE(@shift, '+', '''')

    + N'
    ORDER BY A.AM DESC';

    PRINT @sql;
    EXEC(@sql);
END


Completion time: 2026-12-17T14:29:57.9915086+07:00
