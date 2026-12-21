=== DB: SWMS_FINISH_GOODS_DEV | WhatIf = 0 ===
 
1. DOI TEN wms.fa_pallet_origin -> wms.pallet_id_issues (0 dong)
Caution: Changing any part of an object name could break scripts and stored procedures.
 
!!! LOI — da ROLLBACK, DB khong doi gi !!!
Msg 15225, Level 11, State 1, Procedure sp_rename, Line 436 [Batch Start Line 54]
No item by the name of 'pk_fa_pallet_origin' could be found in the current database 'SWMS_FINISH_GOODS_DEV', given that @itemtype was input as '(null)'.
 
=== HET ===
