MaKe	Khu	SoOBiTat	TatLucNao	TatBoi
H1	VANNING	16	2026-12-04 16:44:29.7985551	Lê Quang Trung

=== Database: SWMS_FINISH_GOODS_DEV ===
 
   Chua dien @RackCode. Duoi day la 20 ke co o vua bi TAT gan nhat
   (neu rong thi chua co o nao bi tat -> code moi chua chay).
 
### MUC 1: O dang bi tat (is_active = 0, chua xoa)
   -> RONG = chua o nao bi tat. Gan nhu chac chan la ban chay chua co
      code moi. Bung delta roi build lai API.
 
### MUC 2: Chi tiet ke duoc chon
   Bo qua: chua dien @RackCode o MUC 2.
 
### Doc ket qua
   Khoi_DaGo = 1  va  O_ConHoatDong = 1  -> CODE CU dang chay.
   Khoi_DaGo = 1  va  O_ConHoatDong = 0  -> code moi da chay, dung nhu mong doi.
   Ke_DaXoa  = 0                         -> DUNG. Go khoi ban ve khong xoa ke.
 
=== Xong ===

Completion time: 2026-12-04T16:56:08.9043164+07:00
