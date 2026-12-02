INDEX_cua_inventory_count_lines
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PK__inventor__3213E83FC4F49AC8 | CLUSTERED | PRIMARY KEY | UNIQUE | KEY(id)
uq_count_line | NONCLUSTERED | UNIQUE CONSTRAINT | KEY(count_id, line_no)
ix_icl_count_required | NONCLUSTERED | KEY(count_id, is_required) | WHERE ([is_deleted]=(0))

 
-> Co dong nao UNIQUE ma KEY chua ca count_id lan lot_id  => KHONG the tao
   nhieu dong cho cung mot pallet  => phai them cot model.
-> Khong co dong nao nhu vay => tao duoc nhieu dong, nhung van phai can
   nhac: khong co cot model thi khong biet dong nao la model nao.

Completion time: 2026-12-02T14:46:09.9517709+07:00
