section                    ten                                                                                                                                                                                                                                                              loai                                                         tao_luc                 sua_luc                 so_dong
-------------------------- ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- ------------------------------------------------------------ ----------------------- ----------------------- --------------------
0. Store lien quan kiem ke wms.usp_stocktake_create_morning                                                                                                                                                                                                                                 SQL_STORED_PROCEDURE                                         2026-09-16 09:28:12.587 2026-09-16 09:28:12.587 120

section
-----------------
1. Noi dung store

phan        tu_ky_tu    noi_dung
----------- ----------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
1           1           /* ============================================================
   SWMS · SP tạo phiếu KIỂM KÊ BUỔI SÁNG (morning) — v2
   Nguồn biến động: wms.stock_events (thay cho wms.locator_status_history).

   Vị trí "biến động hôm qua" = hợp của:
     (a) from
2           3001        ed int = (SELECT COUNT(*) FROM @locs);

    /* ---- doc_no: KKM-yyyyMMdd-001 ---- */
    DECLARE @seq int = (SELECT COUNT(*) + 1 FROM wms.inventory_counts
                        WHERE count_date = @t0 AND count_type = N'morning');
    DECLARE @docNo 

section
-----------------
2. Ket luan nhanh

co_store co_loc_map_type             co_chu_storing co_doc_stock_events
-------- --------------------------- -------------- ------------------------
co       khong loc — khong phai sua  khong          co (ban v2)

2. Chu "map_type" xuat hien 0 lan trong store.
section
----------------
3. Job lien quan

job                                                                                                                              bat   buoc        ten_buoc                                                                                                                         db                                                                                                                               lenh
-------------------------------------------------------------------------------------------------------------------------------- ----- ----------- -------------------------------------------------------------------------------------------------------------------------------- -------------------------------------------------------------------------------------------------------------------------------- ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
SWMS_Stocktake_Morning_6AM                                                                                                       co    1           CreateMorning                                                                                                                    SWMS_FINISH_GOODS_DEV                                                                                                            EXEC wms.usp_stocktake_create_morning;

section
-----------------------------------------
4. Pham vi thuc te cua phieu sang gan day

so_phieu                                           ngay       ban_do                                             loai_map             so_dong
-------------------------------------------------- ---------- -------------------------------------------------- -------------------- -----------
KKM-20261128-001                                   2026-11-28 FA                                                 storing              657
KKM-20261128-001                                   2026-11-28 RECEIVING                                          receiving            76
KKM-20261128-001                                   2026-11-28 STORAGE                                            storing              151
KKM-20261128-001                                   2026-11-28 VANNING                                            vanning              7
KKM-20261127-001                                   2026-11-27 RECEIVING                                          receiving            54
KKM-20261127-001                                   2026-11-27 STORAGE                                            storing              2
KKM-20261127-001                                   2026-11-27 VANNING                                            vanning              4
KKM-20261126-001                                   2026-11-26 FA                                                 storing              661
KKM-20261126-001                                   2026-11-26 RECEIVING                                          receiving            54
KKM-20261126-001                                   2026-11-26 STORAGE                                            storing              137
KKM-20261126-001                                   2026-11-26 VANNING                                            vanning              6
KKM-20261124-001                                   2026-11-24 FA                                                 storing              638
KKM-20261124-001                                   2026-11-24 RECEIVING                                          receiving            57
KKM-20261124-001                                   2026-11-24 STORAGE                                            storing              94
KKM-20261124-001                                   2026-11-24 VANNING                                            vanning              1
KKM-20261120-001                                   2026-11-20 FA                                                 storing              448
KKM-20261120-001                                   2026-11-20 MCS                                                storing              5
KKM-20261120-001                                   2026-11-20 RECEIVING                                          receiving            58
KKM-20261120-001                                   2026-11-20 STORAGE                                            storing              109
KKM-20261118-001                                   2026-11-18 FA                                                 storing              648
KKM-20261118-001                                   2026-11-18 RECEIVING                                          receiving            40
KKM-20261118-001                                   2026-11-18 STORAGE                                            storing              112
KKM-20261117-001                                   2026-11-17 FA                                                 storing              232
KKM-20261117-001                                   2026-11-17 RECEIVING                                          receiving            41
KKM-20261117-001                                   2026-11-17 STORAGE                                            storing              72

section      loai_map             so_phieu    so_dong
------------ -------------------- ----------- -----------
4b. Tong hop receiving            7           380
4b. Tong hop storing              7           3966
4b. Tong hop vanning              4           18

 
=== XONG — khong sua gi ===
Gui lai ket qua MUC 1 va MUC 2, toi viet lenh ALTER dung tung chu.
 

Completion time: 2026-11-30T15:52:57.1837579+07:00
