=== RW-20261222-002 (doc_id=18) ===
 
--- 1. Tat ca dong fa_back_docs cua phieu nay (ke ca da xoa mem) ---
back_doc_id          source_type                    current_round is_deleted created_at
-------------------- ------------------------------ ------------- ---------- ---------------------------
10                   return_instruction             1             0          2026-12-22 11:02:31.8824870

 
--- 2. fa_back_rounds ---
back_doc_id          round       status
-------------------- ----------- --------------------
10                   1           scs_approved

 
--- 3. Doi chieu tung dong move voi lan tuong ung ---
move_id              kind                 move.back_doc_id     move.round  round.back_doc_id    round.round KHOP                         qty         locator_code                                       moved_at
-------------------- -------------------- -------------------- ----------- -------------------- ----------- ---------------------------- ----------- -------------------------------------------------- ---------------------------
10                   handover             10                   1           10                   1           KHOP                         3           PL30                                               2026-12-22 11:30:27.6211836

 
--- 4. Dung CHINH cau cua man hinh ---
back_doc_id          round       HandoverQty HandoverAt                  HandoverBy
-------------------- ----------- ----------- --------------------------- ----------------------------------------------------------------------------------------------------
10                   1           3           2026-12-22 11:30:27.6211836 Lê Quang Trung

 
=== Het ===

Completion time: 2026-12-22T11:37:09.4087805+07:00
