CSDL: SWMS_FINISH_GOODS_DEV
Che do: @WhatIf = 0 (CHAY THAT)
 
=== 1. Hien trang ===
So cot back_* con tren return_instructions Phieu co luong back Dong return_back_rounds Dong return_back_lines Dong return_back_deliveries
------------------------------------------ ------------------- ----------------------- ---------------------- ---------------------------
16                                         9                   10                      27                     9

 
--- Cot back_* se bi xoa ---
Cot                                                                                                                              Kieu                                                                                                                                         Null     Default constraint
-------------------------------------------------------------------------------------------------------------------------------- -------------------------------------------------------------------------------------------------------------------------------------------- -------- --------------------------------------------------------------------------------------------------------------------------------
back_status                                                                                                                      nvarchar(20)                                                                                                                                 NULL     (khong co)
back_note                                                                                                                        nvarchar(500)                                                                                                                                NULL     (khong co)
back_requested_by                                                                                                                nvarchar(100)                                                                                                                                NULL     (khong co)
back_requested_at                                                                                                                datetime2                                                                                                                                    NULL     (khong co)
back_approved_by                                                                                                                 nvarchar(100)                                                                                                                                NULL     (khong co)
back_approved_at                                                                                                                 datetime2                                                                                                                                    NULL     (khong co)
back_fa_comment                                                                                                                  nvarchar(500)                                                                                                                                NULL     (khong co)
back_delivered_by                                                                                                                nvarchar(100)                                                                                                                                NULL     (khong co)
back_delivered_at                                                                                                                datetime2                                                                                                                                    NULL     (khong co)
back_scs_comment                                                                                                                 nvarchar(500)                                                                                                                                NULL     (khong co)
back_cancelled_by                                                                                                                nvarchar(100)                                                                                                                                NULL     (khong co)
back_cancelled_at                                                                                                                datetime2                                                                                                                                    NULL     (khong co)
back_cancel_reason                                                                                                               nvarchar(500)                                                                                                                                NULL     (khong co)
back_scs_approved_by                                                                                                             nvarchar(100)                                                                                                                                NULL     (khong co)
back_scs_approved_at                                                                                                             datetime2                                                                                                                                    NULL     (khong co)
back_round                                                                                                                       int                                                                                                                                          NOT NULL df_ri_back_round

 
=== 2. Tao 4 bang wms.fa_back_* ===
   DA TAO wms.fa_back_docs.
   DA TAO wms.fa_back_rounds.
   DA TAO wms.fa_back_lines.
   DA TAO wms.fa_back_moves.
 
=== 3. Chuyen du lieu cu ===
   fa_back_docs: +9 dong.
   fa_back_rounds: +10 dong.
   fa_back_rounds (phieu khong co dong rounds): +0 dong.
   fa_back_lines: +27 dong.
   fa_back_moves: +9 dong.
 
=== 4. Xoa do cu ===
   DA XOA wms.return_back_deliveries.
   DA XOA wms.return_back_lines.
   DA XOA wms.return_back_rounds.
   Chay:
DROP INDEX [ix_ri_back_status] ON wms.return_instructions;
ALTER TABLE wms.return_instructions DROP CONSTRAINT [df_ri_back_round];
ALTER TABLE wms.return_instructions DROP CONSTRAINT [ck_ri_back_status];
ALTER TABLE wms.return_instructions DROP COLUMN [back_approved_at];
ALTER TABLE wms.return_instructions DROP COLUMN [back_approved_by];
ALTER TABLE wms.return_instructions DROP COLUMN [back_cancel_reason];
ALTER TABLE wms.return_instructions DROP COLUMN [back_cancelled_at];
ALTER TABLE wms.return_instructions DROP COLUMN [back_cancelled_by];
ALTER TABLE wms.return_instructions DROP COLUMN [back_delivered_at];
ALTER TABLE wms.return_instructions DROP COLUMN [back_delivered_by];
ALTER TABLE wms.return_instructions DROP COLUMN [back_fa_comment];
ALTER TABLE wms.return_instructions DROP COLUMN [back_note];
ALTER TABLE wms.return_instructions DROP COLUMN [back_requested_at];
ALTER TABLE wms.return_instructions DROP COLUMN [back_requested_by];
ALTER TABLE wms.return_instructions DROP COLUMN [back_round];
ALTER TABLE wms.return_instructions DROP COLUMN [back_scs_approved_at];
ALTER TABLE wms.return_instructions DROP COLUMN [back_scs_approved_by];
ALTER TABLE wms.return_instructions DROP COLUMN [back_scs_comment];
ALTER TABLE wms.return_instructions DROP COLUMN [back_status];
   DA XOA rang buoc + cot back_*.
 
=== DA COMMIT ===
 
=== 5. Doi chieu ===
fa_back_docs fa_back_rounds fa_back_lines fa_back_moves Cot back_* con lai 3 bang cu
------------ -------------- ------------- ------------- ------------------ ----------
9            10             27            9             0                  da xoa het

 
--- Phieu co current_round ma THIEU dong round (phai rong) ---
back_doc_id          source_type                    source_id            current_round
-------------------- ------------------------------ -------------------- -------------

 
=== Het ===

Completion time: 2026-12-21T09:57:03.1831901+07:00
