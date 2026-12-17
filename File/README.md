-- 1. Reset ESD_RESULT về NG
UPDATE ESD_RESULT
SET ResultAM = 'NG', ResultPM = 'NG', FinalResult = 'NG'
WHERE EmpCode = '2000767'
  AND CAST(WorkDate AS date) = '2026-12-17'

-- 2. Reset ESD_MASTER
UPDATE ESD_MASTER
SET Final_Judge = 'NG'
WHERE CodeEmp = '2000767'
  AND CAST(Insert_DT AS date) = '2026-12-17'

-- 3. Reset ESD_MASTER_HISTORY
UPDATE ESD_MASTER_HISTORY
SET Final_Judge = 'NG'
WHERE CodeEmp = '2000767'
  AND Work_Date = '2026-12-17'

-- 4. Xoá record history thừa
DELETE FROM ESD_HISTORYCONFIRM
WHERE UserID = '2000767'
  AND CAST(WorkDate AS date) = '2026-12-17'
