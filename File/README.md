Msg 102, Level 15, State 1, Line 39
Incorrect syntax near 'DB_NAME'.
=== Database: SWMS_FINISH_GOODS_DEV ===
 
### MUC 1: Hai cot co ton tai khong
   -> Rong = da xoa roi, script nay khong con viec gi.
 
### Chi muc dang dung cot is_active (phai rong)
 
### MUC 2: Chot an toan
   master.racks       co 0 dong is_active = 0 (can 0)
   master.locator_map co 0 dong is_active = 0 (can 0)
   chi muc dang dung cot: 0 (can 0)
 
### MUC 3: Xoa cot
   Chot an toan: DAT. Xoa duoc.
   @Apply = 0 -> CHI XEM, khong xoa gi. Dat @Apply = 1 (dong 92) roi chay lai.
   NHAC LAI: phai bung code moi TRUOC, va nen sao luu database.
 
### MUC 4: Xac nhan
 
-> Dung nhat la chi con is_deleted o ca hai bang.
-> master.locators.is_active KHONG dong toi: cot do van dung, va la
   thu quyet dinh mot o con quet vao duoc hay khong.
 
=== Xong ===

Completion time: 2026-12-04T16:23:31.2377033+07:00
