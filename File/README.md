===== SCHEMA DUMP: SWMS_FINISH_GOODS_DEV @ 2026-12-21T10:40:30 =====
 
===== 1. COLUMNS =====
COLUMNS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
auth.api_keys | 001 | id | bigint | NOT NULL | IDENTITY
auth.api_keys | 002 | client_name | nvarchar(100) | NOT NULL
auth.api_keys | 003 | key_prefix | char(12) | NOT NULL
auth.api_keys | 004 | key_hash | nvarchar(256) | NOT NULL
auth.api_keys | 005 | permissions_csv | nvarchar(2000) | NOT NULL | DEFAULT ('')
auth.api_keys | 006 | is_active | bit | NOT NULL | DEFAULT ((1))
auth.api_keys | 007 | expires_at | datetime2 | NULL
auth.api_keys | 008 | last_used_at | datetime2 | NULL
auth.api_keys | 009 | revoked_at | datetime2 | NULL
auth.api_keys | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
auth.api_keys | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
auth.api_keys | 012 | created_by | nvarchar(100) | NULL
auth.api_keys | 013 | updated_at | datetime2 | NULL
auth.api_keys | 014 | updated_by | nvarchar(100) | NULL
auth.integration_systems | 001 | id | bigint | NOT NULL | IDENTITY
auth.integration_systems | 002 | code | nvarchar(50) | NOT NULL
auth.integration_systems | 003 | name | nvarchar(200) | NOT NULL
auth.integration_systems | 004 | description | nvarchar(500) | NULL
auth.integration_systems | 005 | logo_url | nvarchar(300) | NULL
auth.integration_systems | 006 | permissions_csv | nvarchar(2000) | NOT NULL | DEFAULT ('')
auth.integration_systems | 007 | is_deleted | bit | NOT NULL | DEFAULT ((0))
auth.integration_systems | 008 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
auth.integration_systems | 009 | created_by | nvarchar(100) | NULL
auth.integration_systems | 010 | updated_at | datetime2 | NULL
auth.integration_systems | 011 | updated_by | nvarchar(100) | NULL
auth.permission_modules | 001 | id | bigint | NOT NULL | IDENTITY
auth.permission_modules | 002 | code | nvarchar(50) | NOT NULL
auth.permission_modules | 003 | sort_order | int | NOT NULL | DEFAULT ((0))
auth.permission_modules | 004 | is_deleted | bit | NOT NULL | DEFAULT ((0))
auth.permission_modules | 005 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
auth.permission_modules | 006 | created_by | nvarchar(200) | NULL
auth.permission_modules | 007 | updated_at | datetime | NULL
auth.permission_modules | 008 | updated_by | nvarchar(200) | NULL
auth.permission_screens | 001 | id | bigint | NOT NULL | IDENTITY
auth.permission_screens | 002 | module_id | bigint | NOT NULL
auth.permission_screens | 003 | code | nvarchar(50) | NOT NULL
auth.permission_screens | 004 | sort_order | int | NOT NULL | DEFAULT ((0))
auth.permission_screens | 005 | is_deleted | bit | NOT NULL | DEFAULT ((0))
auth.permission_screens | 006 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
auth.permission_screens | 007 | created_by | nvarchar(200) | NULL
auth.permission_screens | 008 | updated_at | datetime | NULL
auth.permission_screens | 009 | updated_by | nvarchar(200) | NULL
auth.permissions | 001 | id | bigint | NOT NULL | IDENTITY
auth.permissions | 002 | screen_id | bigint | NOT NULL
auth.permissions | 003 | action | nvarchar(50) | NOT NULL
auth.permissions | 004 | code | nvarchar(100) | NOT NULL
auth.permissions | 005 | sort_order | int | NOT NULL | DEFAULT ((0))
auth.permissions | 006 | is_deleted | bit | NOT NULL | DEFAULT ((0))
auth.permissions | 007 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
auth.permissions | 008 | created_by | nvarchar(200) | NULL
auth.permissions | 009 | updated_at | datetime | NULL
auth.permissions | 010 | updated_by | nvarchar(200) | NULL
auth.role_permissions | 001 | id | bigint | NOT NULL | IDENTITY
auth.role_permissions | 002 | role_id | bigint | NOT NULL
auth.role_permissions | 003 | permission_id | bigint | NOT NULL
auth.role_permissions | 004 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
auth.role_permissions | 005 | created_by | nvarchar(200) | NULL
auth.roles | 001 | id | bigint | NOT NULL | IDENTITY
auth.roles | 002 | code | nvarchar(50) | NOT NULL
auth.roles | 003 | name | nvarchar(200) | NOT NULL
auth.roles | 004 | description | nvarchar(500) | NULL
auth.roles | 005 | dot | nvarchar(20) | NOT NULL | DEFAULT ('info')
auth.roles | 006 | is_system | bit | NOT NULL | DEFAULT ((0))
auth.roles | 007 | is_deleted | bit | NOT NULL | DEFAULT ((0))
auth.roles | 008 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
auth.roles | 009 | created_by | nvarchar(200) | NULL
auth.roles | 010 | updated_at | datetime | NULL
auth.roles | 011 | updated_by | nvarchar(200) | NULL
auth.user_roles | 001 | id | bigint | NOT NULL | IDENTITY
auth.user_roles | 002 | user_id | bigint | NOT NULL
auth.user_roles | 003 | role_id | bigint | NOT NULL
auth.user_roles | 004 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
auth.user_roles | 005 | created_by | nvarchar(200) | NULL
auth.users | 001 | id | bigint | NOT NULL | IDENTITY
auth.users | 002 | full_name | nvarchar(200) | NOT NULL
auth.users | 003 | email | nvarchar(200) | NULL
auth.users | 004 | department | nvarchar(50) | NOT NULL
auth.users | 005 | employee_code | nvarchar(50) | NOT NULL
auth.users | 006 | password_hash | nvarchar(256) | NOT NULL
auth.users | 007 | is_active | bit | NOT NULL | DEFAULT ((1))
auth.users | 008 | is_deleted | bit | NOT NULL | DEFAULT ((0))
auth.users | 009 | last_login_at | datetime2 | NULL
auth.users | 010 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
auth.users | 011 | created_by | nvarchar(50) | NULL
auth.users | 012 | updated_at | datetime2 | NULL
auth.users | 013 | updated_by | nvarchar(50) | NULL
inv.balance_docs | 001 | id | bigint | NOT NULL | IDENTITY
inv.balance_docs | 002 | doc_no | nvarchar(50) | NOT NULL
inv.balance_docs | 003 | count_id | bigint | NOT NULL
inv.balance_docs | 004 | doc_status | nvarchar(20) | NOT NULL
inv.balance_docs | 005 | fa_ref | nvarchar(50) | NULL
inv.balance_docs | 006 | issued_at | datetime2 | NULL
inv.balance_docs | 007 | issued_by | nvarchar(200) | NULL
inv.balance_docs | 008 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
inv.balance_docs | 009 | created_by | nvarchar(200) | NULL
inv.balance_docs | 010 | updated_at | datetime2 | NULL
inv.balance_docs | 011 | updated_by | nvarchar(200) | NULL
inv.balance_docs | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
inv.inventory_count_lines | 001 | id | bigint | NOT NULL | IDENTITY
inv.inventory_count_lines | 002 | count_id | bigint | NOT NULL
inv.inventory_count_lines | 003 | line_no | int | NOT NULL
inv.inventory_count_lines | 004 | product_id | bigint | NULL
inv.inventory_count_lines | 005 | locator_id | bigint | NOT NULL
inv.inventory_count_lines | 006 | lot_id | bigint | NULL
inv.inventory_count_lines | 007 | qty_system | int | NOT NULL | DEFAULT ((0))
inv.inventory_count_lines | 008 | qty_count | int | NULL
inv.inventory_count_lines | 010 | is_adjusted | bit | NOT NULL | DEFAULT ((0))
inv.inventory_count_lines | 011 | note | nvarchar(500) | NULL
inv.inventory_count_lines | 012 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_count_lines | 013 | created_by | bigint | NULL
inv.inventory_count_lines | 014 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_count_lines | 015 | updated_by | bigint | NULL
inv.inventory_count_lines | 016 | is_deleted | bit | NOT NULL | DEFAULT ((0))
inv.inventory_count_lines | 017 | qty_diff | int | NULL | COMPUTED
inv.inventory_count_lines | 018 | resolution | nvarchar(20) | NULL
inv.inventory_count_lines | 019 | is_found | bit | NOT NULL | DEFAULT ((0))
inv.inventory_count_lines | 020 | system_locator_id | bigint | NULL
inv.inventory_count_lines | 021 | box_count_system | int | NULL
inv.inventory_count_lines | 022 | box_count_counted | int | NULL
inv.inventory_count_lines | 023 | standard_packing | int | NULL
inv.inventory_count_lines | 024 | is_required | bit | NOT NULL | DEFAULT ((1))
inv.inventory_count_lines | 025 | model | nvarchar(50) | NULL
inv.inventory_count_lines | 026 | qty_shipment | int | NULL
inv.inventory_counts | 001 | id | bigint | NOT NULL | IDENTITY
inv.inventory_counts | 002 | doc_no | nvarchar(50) | NOT NULL
inv.inventory_counts | 003 | warehouse_id | bigint | NOT NULL
inv.inventory_counts | 004 | count_date | date | NOT NULL
inv.inventory_counts | 005 | doc_status | nvarchar(20) | NOT NULL | DEFAULT ('draft')
inv.inventory_counts | 006 | description | nvarchar(max) | NULL
inv.inventory_counts | 007 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_counts | 008 | created_by | bigint | NULL
inv.inventory_counts | 009 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_counts | 010 | updated_by | bigint | NULL
inv.inventory_counts | 011 | confirmed_at | datetime2 | NULL
inv.inventory_counts | 012 | confirmed_by | bigint | NULL
inv.inventory_counts | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
inv.inventory_counts | 014 | count_type | nvarchar(20) | NULL
inv.inventory_counts | 015 | source_ref | nvarchar(50) | NULL
inv.inventory_move_lines | 001 | id | bigint | NOT NULL | IDENTITY
inv.inventory_move_lines | 002 | move_id | bigint | NOT NULL
inv.inventory_move_lines | 003 | line_no | int | NOT NULL
inv.inventory_move_lines | 004 | product_id | bigint | NOT NULL
inv.inventory_move_lines | 005 | lot_id | bigint | NULL
inv.inventory_move_lines | 006 | from_locator_id | bigint | NOT NULL
inv.inventory_move_lines | 007 | to_locator_id | bigint | NOT NULL
inv.inventory_move_lines | 008 | qty | decimal(18,4) | NOT NULL
inv.inventory_move_lines | 009 | note | nvarchar(500) | NULL
inv.inventory_move_lines | 010 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_move_lines | 011 | created_by | bigint | NULL
inv.inventory_move_lines | 012 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_move_lines | 013 | updated_by | bigint | NULL
inv.inventory_move_lines | 014 | is_deleted | bit | NOT NULL | DEFAULT ((0))
inv.inventory_moves | 001 | id | bigint | NOT NULL | IDENTITY
inv.inventory_moves | 002 | doc_no | nvarchar(50) | NOT NULL
inv.inventory_moves | 003 | move_date | date | NOT NULL
inv.inventory_moves | 004 | move_type | nvarchar(50) | NOT NULL | DEFAULT ('internal')
inv.inventory_moves | 005 | doc_status | nvarchar(20) | NOT NULL | DEFAULT ('draft')
inv.inventory_moves | 006 | description | nvarchar(max) | NULL
inv.inventory_moves | 007 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_moves | 008 | created_by | bigint | NULL
inv.inventory_moves | 009 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
inv.inventory_moves | 010 | updated_by | bigint | NULL
inv.inventory_moves | 011 | confirmed_at | datetime2 | NULL
inv.inventory_moves | 012 | confirmed_by | bigint | NULL
inv.inventory_moves | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
mail.email_config | 001 | id | bigint | NOT NULL | IDENTITY
mail.email_config | 002 | event_code | nvarchar(40) | NOT NULL
mail.email_config | 003 | department | nvarchar(10) | NULL
mail.email_config | 004 | sub_code | nvarchar(30) | NULL
mail.email_config | 005 | category | nvarchar(20) | NULL
mail.email_config | 006 | model | nvarchar(50) | NULL
mail.email_config | 007 | area_code | nvarchar(50) | NULL
mail.email_config | 008 | recipient_type | nvarchar(3) | NOT NULL | DEFAULT (N'TO')
mail.email_config | 009 | user_id | bigint | NULL
mail.email_config | 010 | email | nvarchar(200) | NULL
mail.email_config | 011 | display_name | nvarchar(200) | NULL
mail.email_config | 012 | is_active | bit | NOT NULL | DEFAULT ((1))
mail.email_config | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
mail.email_config | 014 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
mail.email_config | 015 | created_by | nvarchar(100) | NULL
mail.email_config | 016 | updated_at | datetime2 | NULL
mail.email_config | 017 | updated_by | nvarchar(100) | NULL
mail.email_event_subtypes | 001 | event_code | nvarchar(40) | NOT NULL
mail.email_event_subtypes | 002 | sub_code | nvarchar(30) | NOT NULL
mail.email_event_subtypes | 003 | name_key | nvarchar(100) | NOT NULL
mail.email_event_subtypes | 004 | severity | nvarchar(10) | NOT NULL | DEFAULT (N'info')
mail.email_event_subtypes | 005 | sort_order | int | NOT NULL | DEFAULT ((0))
mail.email_event_subtypes | 006 | is_active | bit | NOT NULL | DEFAULT ((1))
mail.email_events | 001 | code | nvarchar(40) | NOT NULL
mail.email_events | 002 | module | nvarchar(20) | NOT NULL
mail.email_events | 003 | name_key | nvarchar(100) | NOT NULL
mail.email_events | 004 | description | nvarchar(500) | NULL
mail.email_events | 005 | subject_template | nvarchar(300) | NULL
mail.email_events | 006 | ref_type | nvarchar(30) | NULL
mail.email_events | 007 | sort_order | int | NOT NULL | DEFAULT ((0))
mail.email_events | 008 | is_active | bit | NOT NULL | DEFAULT ((1))
mail.email_events | 009 | body_template | nvarchar(max) | NULL
mail.email_events | 010 | updated_at | datetime2 | NULL
mail.email_events | 011 | updated_by | nvarchar(100) | NULL
map.locator_map | 001 | id | bigint | NOT NULL | IDENTITY
map.locator_map | 002 | parent_type | nvarchar(20) | NOT NULL
map.locator_map | 003 | parent_id | bigint | NOT NULL
map.locator_map | 004 | target_type | nvarchar(20) | NOT NULL
map.locator_map | 005 | locator_id | bigint | NULL
map.locator_map | 006 | rack_id | bigint | NULL
map.locator_map | 007 | grid_x | int | NOT NULL
map.locator_map | 008 | grid_y | int | NOT NULL
map.locator_map | 009 | grid_w | int | NOT NULL | DEFAULT ((1))
map.locator_map | 010 | grid_h | int | NOT NULL | DEFAULT ((1))
map.locator_map | 011 | arrow | nvarchar(20) | NULL
map.locator_map | 012 | color | nvarchar(40) | NULL
map.locator_map | 013 | label | nvarchar(400) | NULL
map.locator_map | 014 | sort_order | int | NOT NULL | DEFAULT ((0))
map.locator_map | 016 | is_deleted | bit | NOT NULL | DEFAULT ((0))
map.locator_map | 017 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
map.locator_map | 018 | created_by | nvarchar(100) | NULL
map.locator_map | 019 | updated_at | datetime2 | NULL
map.locator_map | 020 | updated_by | nvarchar(100) | NULL
map.locators | 001 | id | bigint | NOT NULL | IDENTITY
map.locators | 002 | locator_code | nvarchar(100) | NOT NULL
map.locators | 005 | area_id | bigint | NULL
map.locators | 006 | rack_id | bigint | NULL
map.locators | 007 | rack_row | int | NULL
map.locators | 008 | rack_col | int | NULL
map.locators | 009 | rack_level | nvarchar(10) | NULL
map.locators | 010 | current_status | nvarchar(40) | NOT NULL | DEFAULT (N'empty')
map.locators | 011 | status_updated_at | datetime2 | NULL
map.locators | 012 | status_updated_by | nvarchar(100) | NULL
map.locators | 013 | sort_order | int | NOT NULL | DEFAULT ((0))
map.locators | 014 | is_active | bit | NOT NULL | DEFAULT ((1))
map.locators | 015 | is_deleted | bit | NOT NULL | DEFAULT ((0))
map.locators | 016 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
map.locators | 017 | created_by | nvarchar(100) | NULL
map.locators | 018 | updated_at | datetime2 | NULL
map.locators | 019 | updated_by | nvarchar(100) | NULL
map.locators | 020 | slot_kind | nvarchar(20) | NULL
map.racks | 001 | id | bigint | NOT NULL | IDENTITY
map.racks | 002 | rack_code | nvarchar(100) | NOT NULL
map.racks | 003 | rack_name | nvarchar(400) | NOT NULL
map.racks | 004 | area_id | bigint | NOT NULL
map.racks | 005 | rows | int | NOT NULL
map.racks | 006 | cols | int | NOT NULL
map.racks | 007 | sort_order | int | NOT NULL | DEFAULT ((0))
map.racks | 009 | is_deleted | bit | NOT NULL | DEFAULT ((0))
map.racks | 010 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
map.racks | 011 | created_by | nvarchar(100) | NULL
map.racks | 012 | updated_at | datetime2 | NULL
map.racks | 013 | updated_by | nvarchar(100) | NULL
map.warehouse_areas | 001 | id | bigint | NOT NULL | IDENTITY
map.warehouse_areas | 002 | area_code | nvarchar(50) | NOT NULL
map.warehouse_areas | 003 | area_name | nvarchar(200) | NOT NULL
map.warehouse_areas | 004 | cols | int | NOT NULL
map.warehouse_areas | 005 | rows | int | NOT NULL
map.warehouse_areas | 006 | cell_meters | decimal(5,3) | NOT NULL | DEFAULT ((0.2))
map.warehouse_areas | 007 | is_active | bit | NOT NULL | DEFAULT ((1))
map.warehouse_areas | 008 | is_deleted | bit | NOT NULL | DEFAULT ((0))
map.warehouse_areas | 009 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
map.warehouse_areas | 010 | created_by | nvarchar(50) | NULL
map.warehouse_areas | 011 | updated_at | datetime2 | NULL
map.warehouse_areas | 012 | updated_by | nvarchar(50) | NULL
map.warehouse_areas | 013 | warehouse_id | bigint | NULL
map.warehouse_areas | 014 | map_type | nvarchar(20) | NOT NULL | DEFAULT (N'storing')
map.warehouses | 001 | id | bigint | NOT NULL | IDENTITY
map.warehouses | 002 | code | nvarchar(50) | NOT NULL
map.warehouses | 003 | name | nvarchar(200) | NOT NULL
map.warehouses | 004 | address | nvarchar(500) | NULL
map.warehouses | 005 | is_active | bit | NOT NULL | DEFAULT ((1))
map.warehouses | 006 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
map.warehouses | 007 | created_by | bigint | NULL
map.warehouses | 008 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
map.warehouses | 009 | updated_by | bigint | NULL
map.warehouses | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.categories | 001 | code | int | NOT NULL
master.categories | 002 | name | nvarchar(100) | NOT NULL
master.categories | 003 | description | nvarchar(255) | NULL
master.categories | 004 | bd | nvarchar(20) | NULL
master.categories | 005 | plant_code | nvarchar(20) | NULL
master.categories | 006 | product | nvarchar(20) | NULL
master.categories | 007 | slock_pmd | nvarchar(20) | NULL
master.categories | 008 | slock_fa | nvarchar(20) | NULL
master.categories | 009 | slock_scs | nvarchar(20) | NULL
master.categories | 010 | slock_jpt | nvarchar(20) | NULL
master.categories | 011 | slock_port | nvarchar(20) | NULL
master.categories | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.categories | 013 | created_at | datetime | NOT NULL | DEFAULT (getdate())
master.categories | 014 | created_by | nvarchar(50) | NULL
master.categories | 015 | updated_at | datetime | NULL
master.categories | 016 | updated_by | nvarchar(50) | NULL
master.categories | 017 | production_version | varchar(20) | NULL
master.configs | 001 | id | bigint | NOT NULL | IDENTITY
master.configs | 002 | config_key | varchar(100) | NOT NULL
master.configs | 003 | config_value | nvarchar(max) | NULL
master.configs | 004 | description | nvarchar(500) | NULL
master.configs | 005 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.configs | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
master.configs | 007 | created_by | nvarchar(100) | NULL
master.configs | 008 | updated_at | datetime2 | NULL
master.configs | 009 | updated_by | nvarchar(100) | NULL
master.models | 001 | id | bigint | NOT NULL | IDENTITY
master.models | 002 | code | nvarchar(100) | NOT NULL
master.models | 003 | category_id | int | NULL
master.models | 004 | length | int | NOT NULL
master.models | 005 | width | int | NOT NULL
master.models | 006 | height | int | NOT NULL
master.models | 008 | standard_packing | int | NOT NULL
master.models | 009 | is_active | bit | NOT NULL | DEFAULT ((1))
master.models | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.models | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.models | 012 | created_by | nvarchar(200) | NULL
master.models | 013 | updated_at | datetime2 | NULL
master.models | 014 | updated_by | nvarchar(200) | NULL
master.models | 015 | gtin | varchar(14) | NULL
master.models | 017 | suggest_area | bigint | NULL
master.models | 018 | suggest_rack_row | varchar(20) | NULL
master.models | 019 | layer_limit | int | NULL
master.models | 020 | layer_count | int | NULL
master.models | 021 | stacking_length | int | NULL
master.models | 022 | stacking_width | int | NULL
master.models | 023 | origin | char(2) | NULL
master.models | 024 | weight | decimal(9,3) | NULL
master.pda_app_versions | 001 | id | bigint | NOT NULL | IDENTITY
master.pda_app_versions | 002 | version | nvarchar(50) | NOT NULL
master.pda_app_versions | 003 | version_code | int | NOT NULL
master.pda_app_versions | 004 | release_note | nvarchar(1000) | NOT NULL | DEFAULT (N'')
master.pda_app_versions | 005 | apk_path | nvarchar(500) | NOT NULL
master.pda_app_versions | 006 | apk_url | nvarchar(500) | NOT NULL
master.pda_app_versions | 007 | size_bytes | bigint | NOT NULL
master.pda_app_versions | 008 | force_update | bit | NOT NULL | DEFAULT ((0))
master.pda_app_versions | 009 | is_current | bit | NOT NULL | DEFAULT ((0))
master.pda_app_versions | 010 | published_at | datetime2 | NOT NULL
master.pda_app_versions | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.pda_app_versions | 012 | created_by | nvarchar(100) | NULL
master.pda_app_versions | 013 | updated_at | datetime2 | NULL
master.pda_app_versions | 014 | updated_by | nvarchar(100) | NULL
master.pda_app_versions | 015 | is_deleted | bit | NOT NULL | DEFAULT ((0))
qc.ng_inspection_approvals | 001 | id | bigint | NOT NULL | IDENTITY
qc.ng_inspection_approvals | 002 | ng_id | bigint | NOT NULL
qc.ng_inspection_approvals | 003 | step | nvarchar(20) | NOT NULL
qc.ng_inspection_approvals | 004 | action | nvarchar(20) | NOT NULL
qc.ng_inspection_approvals | 005 | resolution | nvarchar(20) | NULL
qc.ng_inspection_approvals | 006 | comment | nvarchar(1000) | NULL
qc.ng_inspection_approvals | 007 | acted_by | nvarchar(100) | NULL
qc.ng_inspection_approvals | 008 | acted_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
qc.ng_inspection_items | 001 | id | bigint | NOT NULL | IDENTITY
qc.ng_inspection_items | 002 | ng_id | bigint | NOT NULL
qc.ng_inspection_items | 003 | scope | nvarchar(10) | NOT NULL | DEFAULT (N'serial')
qc.ng_inspection_items | 004 | pallet_id | bigint | NULL
qc.ng_inspection_items | 005 | box_id | bigint | NULL
qc.ng_inspection_items | 006 | box_line_id | bigint | NULL
qc.ng_inspection_items | 007 | code | nvarchar(100) | NULL
qc.ng_inspection_items | 008 | qty_affected | int | NOT NULL | DEFAULT ((0))
qc.ng_inspection_items | 009 | note | nvarchar(500) | NULL
qc.ng_inspection_items | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
qc.ng_inspection_items | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
qc.ng_inspection_items | 012 | created_by | nvarchar(100) | NULL
qc.ng_inspection_photos | 001 | id | bigint | NOT NULL | IDENTITY
qc.ng_inspection_photos | 002 | ng_id | bigint | NOT NULL
qc.ng_inspection_photos | 003 | item_id | bigint | NULL
qc.ng_inspection_photos | 004 | file_path | nvarchar(400) | NOT NULL
qc.ng_inspection_photos | 005 | file_name | nvarchar(260) | NOT NULL
qc.ng_inspection_photos | 006 | content_type | nvarchar(100) | NULL
qc.ng_inspection_photos | 007 | size_bytes | bigint | NULL
qc.ng_inspection_photos | 008 | caption | nvarchar(300) | NULL
qc.ng_inspection_photos | 009 | sort_order | int | NOT NULL | DEFAULT ((0))
qc.ng_inspection_photos | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
qc.ng_inspection_photos | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
qc.ng_inspection_photos | 012 | created_by | nvarchar(100) | NULL
qc.ng_inspections | 001 | id | bigint | NOT NULL | IDENTITY
qc.ng_inspections | 002 | doc_no | nvarchar(30) | NOT NULL
qc.ng_inspections | 003 | lot_id | bigint | NULL
qc.ng_inspections | 004 | ng_type | nvarchar(30) | NOT NULL
qc.ng_inspections | 005 | description | nvarchar(1000) | NULL
qc.ng_inspections | 006 | discovered_at | datetime2 | NOT NULL
qc.ng_inspections | 007 | doc_status | nvarchar(30) | NOT NULL | DEFAULT (N'draft')
qc.ng_inspections | 008 | current_step | nvarchar(30) | NOT NULL | DEFAULT (N'created')
qc.ng_inspections | 009 | leader_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
qc.ng_inspections | 010 | leader_by | nvarchar(100) | NULL
qc.ng_inspections | 011 | leader_by_code | nvarchar(50) | NULL
qc.ng_inspections | 012 | leader_at | datetime2 | NULL
qc.ng_inspections | 013 | leader_comment | nvarchar(1000) | NULL
qc.ng_inspections | 014 | fa_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
qc.ng_inspections | 015 | fa_resolution | nvarchar(500) | NULL
qc.ng_inspections | 016 | fa_by | nvarchar(100) | NULL
qc.ng_inspections | 017 | fa_at | datetime2 | NULL
qc.ng_inspections | 018 | fa_comment | nvarchar(1000) | NULL
qc.ng_inspections | 019 | oqc_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
qc.ng_inspections | 020 | oqc_by | nvarchar(100) | NULL
qc.ng_inspections | 021 | oqc_at | datetime2 | NULL
qc.ng_inspections | 022 | oqc_comment | nvarchar(1000) | NULL
qc.ng_inspections | 023 | resolution | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
qc.ng_inspections | 024 | finalized_by | nvarchar(100) | NULL
qc.ng_inspections | 025 | finalized_at | datetime2 | NULL
qc.ng_inspections | 026 | final_comment | nvarchar(1000) | NULL
qc.ng_inspections | 027 | cancelled_by | nvarchar(100) | NULL
qc.ng_inspections | 028 | cancelled_at | datetime2 | NULL
qc.ng_inspections | 029 | cancel_reason | nvarchar(500) | NULL
qc.ng_inspections | 030 | is_deleted | bit | NOT NULL | DEFAULT ((0))
qc.ng_inspections | 031 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
qc.ng_inspections | 032 | created_by | nvarchar(100) | NULL
qc.ng_inspections | 033 | updated_at | datetime2 | NULL
qc.ng_inspections | 034 | updated_by | nvarchar(100) | NULL
qc.ng_inspections | 035 | fa_result | nvarchar(20) | NULL
qc.ng_inspections | 036 | review_round | int | NOT NULL | DEFAULT ((1))
qc.ng_inspections | 037 | pallet_status_before | nvarchar(30) | NULL
qc.ng_types | 001 | code | nvarchar(30) | NOT NULL
qc.ng_types | 002 | name_vi | nvarchar(200) | NOT NULL
qc.ng_types | 003 | name_en | nvarchar(200) | NULL
qc.ng_types | 004 | name_ja | nvarchar(200) | NULL
qc.ng_types | 005 | name_zh | nvarchar(200) | NULL
qc.ng_types | 006 | note_vi | nvarchar(500) | NULL
qc.ng_types | 007 | note_en | nvarchar(500) | NULL
qc.ng_types | 008 | note_ja | nvarchar(500) | NULL
qc.ng_types | 009 | note_zh | nvarchar(500) | NULL
qc.ng_types | 010 | requires_oqc | bit | NOT NULL | DEFAULT ((1))
qc.ng_types | 011 | sort_order | int | NOT NULL | DEFAULT ((0))
qc.ng_types | 012 | is_active | bit | NOT NULL | DEFAULT ((1))
qc.ng_types | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
qc.ng_types | 014 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
qc.ng_types | 015 | created_by | nvarchar(100) | NULL
qc.ng_types | 016 | updated_at | datetime2 | NULL
qc.ng_types | 017 | updated_by | nvarchar(100) | NULL
si.consignee_requirement_modes | 001 | requirement_id | bigint | NOT NULL
si.consignee_requirement_modes | 002 | ship_mode | varchar(10) | NOT NULL
si.consignee_requirement_modes | 003 | pod | nvarchar(300) | NULL
si.consignee_requirement_modes | 004 | packing_type | nvarchar(60) | NULL
si.consignee_requirement_modes | 005 | stretch_film | nvarchar(30) | NULL
si.consignee_requirement_modes | 006 | thick_corner_guard | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirement_modes | 007 | hard_corner_guard | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirement_modes | 008 | empty_boxes | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 001 | id | bigint | NOT NULL | IDENTITY
si.consignee_requirements | 002 | category_code | int | NOT NULL
si.consignee_requirements | 003 | region | nvarchar(60) | NULL
si.consignee_requirements | 004 | country | nvarchar(60) | NOT NULL
si.consignee_requirements | 005 | ship_to_code | nvarchar(30) | NOT NULL
si.consignee_requirements | 006 | ship_to_name | nvarchar(150) | NULL
si.consignee_requirements | 007 | sold_to_code | nvarchar(30) | NULL
si.consignee_requirements | 008 | sold_to_name | nvarchar(150) | NULL
si.consignee_requirements | 009 | case_mark_each_carton | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 010 | serial_required | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 011 | is_required | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 012 | green_line | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 013 | co_required | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 014 | inspection | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 015 | eta_request | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 016 | is_edi | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 017 | division_pad | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 018 | eu_label | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 019 | india_label | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 020 | carton_unfull_no | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 021 | send_picture | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 022 | combine_other_cat | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 023 | separate_delivery_note | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 024 | wrapping_between_pallets | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 025 | block_cargo | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 026 | wire_band | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 027 | wire_band_lock | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 028 | follow_standard_wrapping | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 029 | carton_stacking_standard | bit | NOT NULL | DEFAULT ((0))
si.consignee_requirements | 030 | remark | nvarchar(2000) | NULL
si.consignee_requirements | 031 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
si.consignee_requirements | 032 | created_by | nvarchar(100) | NULL
si.consignee_requirements | 033 | updated_at | datetime2 | NULL
si.consignee_requirements | 034 | updated_by | nvarchar(100) | NULL
si.shipment_instruction_boxes | 001 | id | bigint | NOT NULL | IDENTITY
si.shipment_instruction_boxes | 002 | line_id | bigint | NOT NULL
si.shipment_instruction_boxes | 003 | si_pallet_id | bigint | NULL
si.shipment_instruction_boxes | 004 | box_no | nvarchar(50) | NOT NULL
si.shipment_instruction_boxes | 005 | box_id | bigint | NULL
si.shipment_instruction_boxes | 006 | assign_source | nvarchar(12) | NOT NULL | DEFAULT (N'fifo')
si.shipment_instruction_boxes | 007 | match_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
si.shipment_instruction_boxes | 008 | matched_at | datetime2 | NULL
si.shipment_instruction_boxes | 009 | picked_at | datetime2 | NULL
si.shipment_instruction_boxes | 010 | picked_by | nvarchar(100) | NULL
si.shipment_instruction_boxes | 011 | via_serial | bit | NOT NULL | DEFAULT ((0))
si.shipment_instruction_boxes | 012 | needs_relabel | bit | NOT NULL | DEFAULT ((0))
si.shipment_instruction_boxes | 013 | relabeled_at | datetime2 | NULL
si.shipment_instruction_case_marks | 001 | id | bigint | NOT NULL | IDENTITY
si.shipment_instruction_case_marks | 002 | si_id | bigint | NOT NULL
si.shipment_instruction_case_marks | 003 | packing_list_no | nvarchar(30) | NOT NULL
si.shipment_instruction_case_marks | 004 | mark_text | nvarchar(1000) | NOT NULL
si.shipment_instruction_case_marks | 005 | unit | nvarchar(10) | NOT NULL
si.shipment_instruction_case_marks | 006 | total | int | NOT NULL
si.shipment_instruction_case_marks | 007 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
si.shipment_instruction_case_marks | 008 | created_by | nvarchar(100) | NULL
si.shipment_instruction_case_marks | 009 | updated_at | datetime2 | NULL
si.shipment_instruction_case_marks | 010 | updated_by | nvarchar(100) | NULL
si.shipment_instruction_lines | 001 | id | bigint | NOT NULL | IDENTITY
si.shipment_instruction_lines | 002 | si_id | bigint | NOT NULL
si.shipment_instruction_lines | 003 | line_no | int | NOT NULL
si.shipment_instruction_lines | 004 | model | nvarchar(50) | NOT NULL
si.shipment_instruction_lines | 005 | customer_material | nvarchar(50) | NULL
si.shipment_instruction_lines | 006 | po_no | nvarchar(50) | NULL
si.shipment_instruction_lines | 007 | packing_list_no | nvarchar(30) | NULL
si.shipment_instruction_lines | 008 | packing_item_no | nvarchar(10) | NULL
si.shipment_instruction_lines | 009 | invoice_no | nvarchar(30) | NULL
si.shipment_instruction_lines | 010 | so_no | nvarchar(30) | NULL
si.shipment_instruction_lines | 011 | so_item_no | nvarchar(10) | NULL
si.shipment_instruction_lines | 012 | qty_required | int | NOT NULL
si.shipment_instruction_lines | 013 | uom | nvarchar(10) | NULL
si.shipment_instruction_lines | 014 | package_plt | int | NULL
si.shipment_instruction_lines | 015 | package_ctn | int | NULL
si.shipment_instruction_lines | 016 | volume_m3 | decimal(18,6) | NULL
si.shipment_instruction_lines | 017 | weight_kg | decimal(18,4) | NULL
si.shipment_instruction_lines | 018 | unit_price | decimal(18,4) | NULL
si.shipment_instruction_lines | 019 | amount | decimal(18,4) | NULL
si.shipment_instruction_lines | 020 | qty_delivered_erp | int | NULL
si.shipment_instruction_lines | 021 | qty_cut | int | NULL
si.shipment_instruction_lines | 022 | cut_by | nvarchar(100) | NULL
si.shipment_instruction_lines | 023 | cut_at | datetime2 | NULL
si.shipment_instruction_pallets | 001 | id | bigint | NOT NULL | IDENTITY
si.shipment_instruction_pallets | 002 | line_id | bigint | NOT NULL
si.shipment_instruction_pallets | 003 | pallet_id | bigint | NOT NULL
si.shipment_instruction_pallets | 004 | unit_type | nvarchar(10) | NOT NULL
si.shipment_instruction_pallets | 005 | box_planned | int | NOT NULL
si.shipment_instruction_pallets | 006 | qty_planned | int | NOT NULL
si.shipment_instruction_pallets | 007 | to_locator_id | bigint | NULL
si.shipment_instruction_pallets | 008 | assigned_to | nvarchar(100) | NULL
si.shipment_instruction_pallets | 009 | pick_mode | nvarchar(12) | NOT NULL | DEFAULT (N'fifo')
si.shipment_instruction_pallets | 010 | is_fifo | bit | NOT NULL | DEFAULT ((1))
si.shipment_instruction_pallets | 011 | approved_by | nvarchar(100) | NULL
si.shipment_instruction_pallets | 012 | approved_at | datetime2 | NULL
si.shipment_instruction_pallets | 013 | shipment_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
si.shipment_instruction_pallets | 014 | picked_at | datetime2 | NULL
si.shipment_instruction_pallets | 015 | picked_by | nvarchar(100) | NULL
si.shipment_instruction_pallets | 016 | skip_reason | nvarchar(500) | NULL
si.shipment_instruction_pallets | 017 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
si.shipment_instruction_pallets | 018 | created_by | nvarchar(100) | NULL
si.shipment_instruction_shortages | 001 | id | bigint | NOT NULL | IDENTITY
si.shipment_instruction_shortages | 002 | line_id | bigint | NOT NULL
si.shipment_instruction_shortages | 003 | reason_code | nvarchar(20) | NOT NULL
si.shipment_instruction_shortages | 004 | qty_short | int | NOT NULL
si.shipment_instruction_shortages | 005 | notified_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
si.shipment_instruction_shortages | 006 | due_at | datetime2 | NULL
si.shipment_instruction_shortages | 007 | eta_at | datetime2 | NULL
si.shipment_instruction_shortages | 008 | confirmed_by | nvarchar(100) | NULL
si.shipment_instruction_shortages | 009 | confirmed_at | datetime2 | NULL
si.shipment_instruction_shortages | 010 | reason | nvarchar(500) | NULL
si.shipment_instructions | 001 | id | bigint | NOT NULL | IDENTITY
si.shipment_instructions | 002 | doc_no | nvarchar(60) | NOT NULL
si.shipment_instructions | 003 | si_no | nvarchar(30) | NOT NULL
si.shipment_instructions | 004 | revision | nvarchar(20) | NULL
si.shipment_instructions | 005 | category | nvarchar(20) | NULL
si.shipment_instructions | 006 | ship_mode | nvarchar(20) | NULL
si.shipment_instructions | 007 | etd_date | date | NOT NULL
si.shipment_instructions | 008 | eta_date | date | NULL
si.shipment_instructions | 009 | vanning_date | date | NULL
si.shipment_instructions | 010 | cut_off_at | datetime2 | NULL
si.shipment_instructions | 011 | port_of_loading | nvarchar(50) | NULL
si.shipment_instructions | 012 | port_of_discharge | nvarchar(50) | NULL
si.shipment_instructions | 013 | country_code | nvarchar(50) | NULL
si.shipment_instructions | 014 | forwarder_code | nvarchar(50) | NULL
si.shipment_instructions | 015 | carrier_code | nvarchar(50) | NULL
si.shipment_instructions | 016 | consignee_code | nvarchar(50) | NULL
si.shipment_instructions | 017 | packing_type | nvarchar(50) | NULL
si.shipment_instructions | 018 | is_white_film | bit | NULL
si.shipment_instructions | 019 | is_case_mark | bit | NULL
si.shipment_instructions | 020 | is_serial_required | bit | NULL
si.shipment_instructions | 021 | pic_name | nvarchar(100) | NULL
si.shipment_instructions | 022 | to_area_id | bigint | NULL
si.shipment_instructions | 023 | doc_status | nvarchar(20) | NOT NULL | DEFAULT (N'draft')
si.shipment_instructions | 024 | description | nvarchar(500) | NULL
si.shipment_instructions | 025 | header_note | nvarchar(max) | NULL
si.shipment_instructions | 026 | is_deleted | bit | NOT NULL | DEFAULT ((0))
si.shipment_instructions | 027 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
si.shipment_instructions | 028 | created_by | nvarchar(100) | NULL
si.shipment_instructions | 029 | updated_at | datetime2 | NULL
si.shipment_instructions | 030 | updated_by | nvarchar(100) | NULL
si.shipment_instructions | 031 | row_version | timestamp | NOT NULL
si.shipment_instructions | 032 | realloc_required | bit | NOT NULL | DEFAULT ((0))
si.shipment_instructions | 033 | realloc_note | nvarchar(1000) | NULL
si.shipment_instructions | 034 | realloc_at | datetime2 | NULL
si.shipment_instructions | 035 | category_id | int | NULL
si.shortage_reasons | 001 | code | nvarchar(20) | NOT NULL
si.shortage_reasons | 002 | name_key | nvarchar(100) | NOT NULL
si.shortage_reasons | 003 | department | nvarchar(10) | NOT NULL
si.shortage_reasons | 004 | color_token | nvarchar(20) | NOT NULL
si.shortage_reasons | 005 | lead_time_minutes | int | NOT NULL
si.shortage_reasons | 006 | is_plan_only | bit | NOT NULL
si.shortage_reasons | 007 | sort_order | int | NOT NULL
si.shortage_reasons | 008 | is_active | bit | NOT NULL | DEFAULT ((1))
stw.stowage_columns | 001 | id | bigint | NOT NULL | IDENTITY
stw.stowage_columns | 002 | plan_id | bigint | NOT NULL
stw.stowage_columns | 003 | code | nvarchar(10) | NOT NULL
stw.stowage_columns | 004 | container_index | int | NULL
stw.stowage_columns | 005 | row_no | int | NULL
stw.stowage_columns | 006 | lane_no | tinyint | NULL
stw.stowage_columns | 007 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
stw.stowage_columns | 008 | created_by | nvarchar(100) | NULL
stw.stowage_columns | 009 | rotated | bit | NOT NULL | DEFAULT ((0))
stw.stowage_pallet_boxes | 001 | id | bigint | NOT NULL | IDENTITY
stw.stowage_pallet_boxes | 002 | plan_id | bigint | NOT NULL
stw.stowage_pallet_boxes | 003 | stowage_pallet_id | bigint | NOT NULL
stw.stowage_pallet_boxes | 004 | si_box_id | bigint | NULL
stw.stowage_pallet_boxes | 005 | si_line_id | bigint | NULL
stw.stowage_pallet_boxes | 006 | carton_seq | int | NULL
stw.stowage_pallet_boxes | 007 | pos_x | decimal(7,1) | NULL
stw.stowage_pallet_boxes | 008 | pos_y | decimal(7,1) | NULL
stw.stowage_pallet_boxes | 009 | pos_z | decimal(7,1) | NULL
stw.stowage_pallet_boxes | 010 | dim_l | decimal(7,1) | NULL
stw.stowage_pallet_boxes | 011 | dim_w | decimal(7,1) | NULL
stw.stowage_pallet_boxes | 012 | dim_h | decimal(7,1) | NULL
stw.stowage_pallets | 001 | id | bigint | NOT NULL | IDENTITY
stw.stowage_pallets | 002 | plan_id | bigint | NOT NULL
stw.stowage_pallets | 003 | column_id | bigint | NOT NULL
stw.stowage_pallets | 004 | tier | tinyint | NOT NULL
stw.stowage_pallets | 005 | code | nvarchar(10) | NOT NULL
stw.stowage_pallets | 006 | si_id | bigint | NOT NULL
stw.stowage_pallets | 007 | pallet_size | nvarchar(10) | NOT NULL | DEFAULT (N'S1210')
stw.stowage_pallets | 008 | length_cm | decimal(6,1) | NOT NULL | DEFAULT ((120))
stw.stowage_pallets | 009 | width_cm | decimal(6,1) | NOT NULL | DEFAULT ((100))
stw.stowage_pallets | 010 | wms_pallet_id | bigint | NULL
stw.stowage_pallets | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
stw.stowage_pallets | 012 | created_by | nvarchar(100) | NULL
stw.stowage_plan_containers | 001 | id | bigint | NOT NULL | IDENTITY
stw.stowage_plan_containers | 002 | plan_id | bigint | NOT NULL
stw.stowage_plan_containers | 003 | container_index | int | NOT NULL
stw.stowage_plan_containers | 004 | trip_id | bigint | NULL
stw.stowage_plan_containers | 005 | unit_no | nvarchar(20) | NULL
stw.stowage_plan_containers | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
stw.stowage_plan_containers | 007 | created_by | nvarchar(100) | NULL
stw.stowage_plan_sis | 001 | id | bigint | NOT NULL | IDENTITY
stw.stowage_plan_sis | 002 | plan_id | bigint | NOT NULL
stw.stowage_plan_sis | 003 | si_id | bigint | NOT NULL
stw.stowage_plan_sis | 004 | color | char(7) | NULL
stw.stowage_plan_sis | 005 | sort_order | int | NOT NULL | DEFAULT ((0))
stw.stowage_plan_sis | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
stw.stowage_plan_sis | 007 | created_by | nvarchar(100) | NULL
stw.stowage_plans | 001 | id | bigint | NOT NULL | IDENTITY
stw.stowage_plans | 002 | plan_no | nvarchar(30) | NOT NULL
stw.stowage_plans | 003 | unit_kind | nvarchar(10) | NOT NULL | DEFAULT (N'CONT')
stw.stowage_plans | 004 | ship_mode | nvarchar(10) | NOT NULL
stw.stowage_plans | 005 | container_type | nvarchar(20) | NOT NULL
stw.stowage_plans | 006 | forwarder_code | nvarchar(50) | NULL
stw.stowage_plans | 007 | vanning_date | date | NULL
stw.stowage_plans | 008 | etd_date | date | NULL
stw.stowage_plans | 009 | destination | nvarchar(100) | NULL
stw.stowage_plans | 010 | base_type | nvarchar(10) | NOT NULL | DEFAULT (N'no_base')
stw.stowage_plans | 011 | status | nvarchar(12) | NOT NULL | DEFAULT (N'not_started')
stw.stowage_plans | 012 | total_boxes | int | NOT NULL | DEFAULT ((0))
stw.stowage_plans | 013 | total_pallets | int | NOT NULL | DEFAULT ((0))
stw.stowage_plans | 014 | total_columns | int | NOT NULL | DEFAULT ((0))
stw.stowage_plans | 015 | placed_columns | int | NOT NULL | DEFAULT ((0))
stw.stowage_plans | 016 | total_weight_kg | decimal(12,3) | NULL
stw.stowage_plans | 017 | saved_at | datetime2 | NULL
stw.stowage_plans | 018 | saved_by | nvarchar(100) | NULL
stw.stowage_plans | 019 | note | nvarchar(500) | NULL
stw.stowage_plans | 020 | is_deleted | bit | NOT NULL | DEFAULT ((0))
stw.stowage_plans | 021 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
stw.stowage_plans | 022 | created_by | nvarchar(100) | NULL
stw.stowage_plans | 023 | updated_at | datetime2 | NULL
stw.stowage_plans | 024 | updated_by | nvarchar(100) | NULL
stw.stowage_plans | 025 | row_version | timestamp | NOT NULL
trace.sap_import_error_log | 001 | id | int | NOT NULL | IDENTITY
trace.sap_import_error_log | 002 | job_name | nvarchar(50) | NOT NULL
trace.sap_import_error_log | 003 | plant | nvarchar(10) | NOT NULL
trace.sap_import_error_log | 004 | source_file_name | nvarchar(255) | NOT NULL
trace.sap_import_error_log | 005 | material_number | nvarchar(50) | NULL
trace.sap_import_error_log | 006 | prod_ver | nvarchar(20) | NULL
trace.sap_import_error_log | 007 | posting_date | nvarchar(20) | NULL
trace.sap_import_error_log | 008 | quantity | nvarchar(20) | NULL
trace.sap_import_error_log | 009 | doc_header_text | nvarchar(255) | NULL
trace.sap_import_error_log | 010 | planned_order_receive_sloc | nvarchar(50) | NULL
trace.sap_import_error_log | 011 | comment | nvarchar(500) | NULL
trace.sap_import_error_log | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
trace.sap_import_error_log | 013 | created_at | datetime | NOT NULL | DEFAULT (getdate())
trace.sap_import_error_log | 014 | created_by | nvarchar(50) | NULL
trace.sap_import_error_log | 015 | updated_at | datetime | NULL
trace.sap_import_error_log | 016 | updated_by | nvarchar(50) | NULL
trace.sap_inbound_logs | 001 | id | bigint | NOT NULL | IDENTITY
trace.sap_inbound_logs | 002 | endpoint | nvarchar(200) | NOT NULL
trace.sap_inbound_logs | 003 | doc_no | nvarchar(60) | NULL
trace.sap_inbound_logs | 004 | si_no | nvarchar(30) | NULL
trace.sap_inbound_logs | 005 | request_body | nvarchar(max) | NULL
trace.sap_inbound_logs | 006 | http_status | int | NOT NULL
trace.sap_inbound_logs | 007 | result | nvarchar(20) | NOT NULL
trace.sap_inbound_logs | 008 | si_id | bigint | NULL
trace.sap_inbound_logs | 009 | error_message | nvarchar(2000) | NULL
trace.sap_inbound_logs | 010 | remote_ip | nvarchar(45) | NULL
trace.sap_inbound_logs | 011 | duration_ms | int | NOT NULL
trace.sap_inbound_logs | 012 | received_at | datetime2 | NOT NULL
trace.sap_inbound_logs | 013 | changed_by | nvarchar(100) | NULL
trace.sap_inbound_logs | 014 | change_summary | nvarchar(500) | NULL
trace.sap_inbound_logs | 015 | changes | nvarchar(max) | NULL
trace.sync_queue_dev | 001 | queue_id | bigint | NOT NULL | IDENTITY
trace.sync_queue_dev | 002 | table_name | varchar(10) | NOT NULL
trace.sync_queue_dev | 003 | row_id | bigint | NOT NULL
trace.sync_queue_dev | 004 | queued_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.pallet_list_lines | 001 | id | bigint | NOT NULL | IDENTITY
trip.pallet_list_lines | 002 | pallet_list_id | bigint | NOT NULL
trip.pallet_list_lines | 003 | pallet_id | bigint | NOT NULL
trip.pallet_list_lines | 004 | tier | tinyint | NOT NULL
trip.pallet_list_lines | 005 | plan_pallet_code | nvarchar(10) | NULL
trip.pallet_list_lines | 006 | source | nvarchar(10) | NOT NULL | DEFAULT (N'pallet')
trip.pallet_list_lines | 007 | is_deleted | bit | NOT NULL | DEFAULT ((0))
trip.pallet_list_lines | 008 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.pallet_list_lines | 009 | created_by | nvarchar(100) | NULL
trip.pallet_list_lines | 010 | deleted_at | datetime2 | NULL
trip.pallet_list_lines | 011 | deleted_by | nvarchar(100) | NULL
trip.pallet_lists | 001 | id | bigint | NOT NULL | IDENTITY
trip.pallet_lists | 002 | trip_id | bigint | NOT NULL
trip.pallet_lists | 003 | column_code | nvarchar(10) | NOT NULL
trip.pallet_lists | 004 | box_total | int | NULL
trip.pallet_lists | 005 | status | nvarchar(12) | NOT NULL | DEFAULT (N'open')
trip.pallet_lists | 006 | completed_at | datetime2 | NULL
trip.pallet_lists | 007 | completed_by | nvarchar(100) | NULL
trip.pallet_lists | 008 | stacked_at | datetime2 | NULL
trip.pallet_lists | 009 | stacked_by | nvarchar(100) | NULL
trip.pallet_lists | 010 | placed_at | datetime2 | NULL
trip.pallet_lists | 011 | placed_by | nvarchar(100) | NULL
trip.pallet_lists | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
trip.pallet_lists | 013 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.pallet_lists | 014 | created_by | nvarchar(100) | NULL
trip.pallet_lists | 015 | deleted_at | datetime2 | NULL
trip.pallet_lists | 016 | deleted_by | nvarchar(100) | NULL
trip.pallet_lists | 017 | bottom_pallet_id | bigint | NULL
trip.pallet_lists | 018 | top_pallet_id | bigint | NULL
trip.shipment_trip_inspections | 001 | id | bigint | NOT NULL | IDENTITY
trip.shipment_trip_inspections | 002 | trip_id | bigint | NOT NULL
trip.shipment_trip_inspections | 003 | result | nvarchar(10) | NOT NULL
trip.shipment_trip_inspections | 004 | passed_conditions | nvarchar(200) | NULL
trip.shipment_trip_inspections | 005 | note | nvarchar(1000) | NULL
trip.shipment_trip_inspections | 006 | container_no | nvarchar(20) | NULL
trip.shipment_trip_inspections | 007 | inspected_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.shipment_trip_inspections | 008 | inspected_by | nvarchar(100) | NULL
trip.shipment_trip_photos | 001 | id | bigint | NOT NULL | IDENTITY
trip.shipment_trip_photos | 002 | trip_id | bigint | NOT NULL
trip.shipment_trip_photos | 003 | item_key | nvarchar(40) | NOT NULL
trip.shipment_trip_photos | 004 | unit_no | int | NULL
trip.shipment_trip_photos | 005 | slot_no | int | NOT NULL | DEFAULT ((1))
trip.shipment_trip_photos | 006 | file_path | nvarchar(400) | NOT NULL
trip.shipment_trip_photos | 007 | file_name | nvarchar(200) | NOT NULL
trip.shipment_trip_photos | 008 | content_type | nvarchar(100) | NULL
trip.shipment_trip_photos | 009 | size_bytes | bigint | NULL
trip.shipment_trip_photos | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
trip.shipment_trip_photos | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.shipment_trip_photos | 012 | created_by | nvarchar(100) | NULL
trip.shipment_trip_photos | 013 | deleted_at | datetime2 | NULL
trip.shipment_trip_photos | 014 | deleted_by | nvarchar(100) | NULL
trip.shipment_trip_photos | 015 | pallet_id | bigint | NULL
trip.shipment_trip_sis | 001 | id | bigint | NOT NULL | IDENTITY
trip.shipment_trip_sis | 002 | trip_id | bigint | NOT NULL
trip.shipment_trip_sis | 003 | si_id | bigint | NOT NULL
trip.shipment_trip_sis | 004 | plt_planned | int | NULL
trip.shipment_trip_sis | 005 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.shipment_trip_sis | 006 | created_by | nvarchar(100) | NULL
trip.shipment_trips | 001 | id | bigint | NOT NULL | IDENTITY
trip.shipment_trips | 002 | vehicle_type | nvarchar(10) | NOT NULL
trip.shipment_trips | 003 | plate_no | nvarchar(20) | NULL
trip.shipment_trips | 004 | container_no | nvarchar(20) | NULL
trip.shipment_trips | 005 | container_size | nvarchar(10) | NULL
trip.shipment_trips | 006 | seal_no | nvarchar(30) | NULL
trip.shipment_trips | 007 | driver_name | nvarchar(100) | NULL
trip.shipment_trips | 008 | driver_phone | nvarchar(20) | NULL
trip.shipment_trips | 009 | driver_id_type | nvarchar(10) | NULL
trip.shipment_trips | 010 | driver_id_no | nvarchar(20) | NULL
trip.shipment_trips | 011 | forwarder_code | nvarchar(50) | NULL
trip.shipment_trips | 012 | planned_arrival_at | datetime2 | NULL
trip.shipment_trips | 013 | status | nvarchar(20) | NOT NULL | DEFAULT (N'planned')
trip.shipment_trips | 014 | arrived_at | datetime2 | NULL
trip.shipment_trips | 015 | arrived_by | nvarchar(100) | NULL
trip.shipment_trips | 016 | sealed_at | datetime2 | NULL
trip.shipment_trips | 017 | sealed_by | nvarchar(100) | NULL
trip.shipment_trips | 018 | departed_at | datetime2 | NULL
trip.shipment_trips | 019 | departed_by | nvarchar(100) | NULL
trip.shipment_trips | 020 | cancelled_at | datetime2 | NULL
trip.shipment_trips | 021 | cancelled_by | nvarchar(100) | NULL
trip.shipment_trips | 022 | cancel_reason | nvarchar(400) | NULL
trip.shipment_trips | 023 | note | nvarchar(500) | NULL
trip.shipment_trips | 024 | is_deleted | bit | NOT NULL | DEFAULT ((0))
trip.shipment_trips | 025 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.shipment_trips | 026 | created_by | nvarchar(100) | NULL
trip.shipment_trips | 027 | updated_at | datetime2 | NULL
trip.shipment_trips | 028 | updated_by | nvarchar(100) | NULL
trip.shipment_trips | 029 | row_version | timestamp | NOT NULL
trip.shipment_trips | 030 | driver_license_no | nvarchar(20) | NULL
trip.shipment_trips | 031 | trip_no | nvarchar(20) | NOT NULL
trip.trip_gate_passes | 001 | id | bigint | NOT NULL | IDENTITY
trip.trip_gate_passes | 002 | trip_id | bigint | NOT NULL
trip.trip_gate_passes | 003 | serial_no | nvarchar(50) | NULL
trip.trip_gate_passes | 004 | deliverer | nvarchar(100) | NULL
trip.trip_gate_passes | 005 | deliverer_id | nvarchar(50) | NULL
trip.trip_gate_passes | 006 | section | nvarchar(100) | NULL
trip.trip_gate_passes | 007 | receiver | nvarchar(100) | NULL
trip.trip_gate_passes | 008 | receiver_id | nvarchar(50) | NULL
trip.trip_gate_passes | 009 | company | nvarchar(200) | NULL
trip.trip_gate_passes | 010 | car_no | nvarchar(100) | NULL
trip.trip_gate_passes | 011 | out_date | nvarchar(20) | NULL
trip.trip_gate_passes | 012 | time_out | nvarchar(10) | NULL
trip.trip_gate_passes | 013 | purpose | nvarchar(200) | NULL
trip.trip_gate_passes | 014 | items_json | nvarchar(max) | NOT NULL | DEFAULT (N'[]')
trip.trip_gate_passes | 015 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
trip.trip_gate_passes | 016 | created_by | nvarchar(100) | NULL
trip.trip_gate_passes | 017 | updated_at | datetime2 | NULL
trip.trip_gate_passes | 018 | updated_by | nvarchar(100) | NULL
wms.box_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.box_lines | 002 | box_id | bigint | NOT NULL
wms.box_lines | 003 | qty | int | NOT NULL
wms.box_lines | 004 | serial_no | nvarchar(50) | NULL
wms.box_lines | 005 | production_date | date | NULL
wms.box_lines | 006 | carton_qty | int | NULL
wms.box_lines | 007 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.box_lines | 008 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.box_lines | 009 | created_by | nvarchar(50) | NULL
wms.box_lines | 010 | updated_at | datetime2 | NULL
wms.box_lines | 011 | updated_by | nvarchar(50) | NULL
wms.box_lines | 012 | model | nvarchar(50) | NOT NULL | DEFAULT ('')
wms.boxes | 001 | id | bigint | NOT NULL | IDENTITY
wms.boxes | 002 | lot_id | bigint | NOT NULL
wms.boxes | 003 | box_no | nvarchar(50) | NOT NULL
wms.boxes | 004 | psnv_po | nvarchar(50) | NULL
wms.boxes | 005 | customer_po | nvarchar(50) | NULL
wms.boxes | 006 | production_date | date | NULL
wms.boxes | 007 | raw_payload | nvarchar(2000) | NULL
wms.boxes | 008 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.boxes | 009 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.boxes | 010 | created_by | nvarchar(50) | NULL
wms.boxes | 011 | updated_at | datetime2 | NULL
wms.boxes | 012 | updated_by | nvarchar(50) | NULL
wms.boxes | 013 | oqc_status | tinyint | NULL
wms.boxes | 014 | line | nvarchar(20) | NULL
wms.boxes | 015 | lot_name | nvarchar(50) | NULL
wms.boxes | 016 | model | nvarchar(50) | NULL
wms.boxes | 018 | weight | decimal(9,3) | NULL
wms.boxes | 019 | is_virtual | bit | NOT NULL | DEFAULT ((0))
wms.boxes | 020 | qty | int | NULL
wms.fa_back_docs | 001 | id | bigint | NOT NULL | IDENTITY
wms.fa_back_docs | 002 | source_type | nvarchar(30) | NOT NULL
wms.fa_back_docs | 003 | source_id | bigint | NOT NULL
wms.fa_back_docs | 004 | current_round | int | NOT NULL | DEFAULT ((0))
wms.fa_back_docs | 005 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.fa_back_docs | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.fa_back_docs | 007 | created_by | nvarchar(100) | NULL
wms.fa_back_docs | 008 | updated_at | datetime2 | NULL
wms.fa_back_docs | 009 | updated_by | nvarchar(100) | NULL
wms.fa_back_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.fa_back_lines | 002 | back_doc_id | bigint | NOT NULL
wms.fa_back_lines | 003 | round | int | NOT NULL
wms.fa_back_lines | 004 | model | nvarchar(50) | NOT NULL
wms.fa_back_lines | 005 | req_qty | int | NOT NULL
wms.fa_back_lines | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.fa_back_lines | 007 | created_by | nvarchar(100) | NULL
wms.fa_back_moves | 001 | id | bigint | NOT NULL | IDENTITY
wms.fa_back_moves | 002 | back_doc_id | bigint | NOT NULL
wms.fa_back_moves | 003 | round | int | NOT NULL
wms.fa_back_moves | 004 | kind | nvarchar(20) | NOT NULL
wms.fa_back_moves | 005 | pallet_id | bigint | NULL
wms.fa_back_moves | 006 | lot_no | nvarchar(20) | NULL
wms.fa_back_moves | 007 | locator_code | nvarchar(50) | NULL
wms.fa_back_moves | 008 | model | nvarchar(50) | NULL
wms.fa_back_moves | 009 | qty | int | NOT NULL | DEFAULT ((0))
wms.fa_back_moves | 010 | moved_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.fa_back_moves | 011 | moved_by | nvarchar(100) | NULL
wms.fa_back_rounds | 001 | id | bigint | NOT NULL | IDENTITY
wms.fa_back_rounds | 002 | back_doc_id | bigint | NOT NULL
wms.fa_back_rounds | 003 | round | int | NOT NULL
wms.fa_back_rounds | 004 | status | nvarchar(20) | NOT NULL | DEFAULT (N'fa_requested')
wms.fa_back_rounds | 005 | note | nvarchar(500) | NULL
wms.fa_back_rounds | 006 | requested_at | datetime2 | NULL
wms.fa_back_rounds | 007 | requested_by | nvarchar(100) | NULL
wms.fa_back_rounds | 008 | fa_approved_at | datetime2 | NULL
wms.fa_back_rounds | 009 | fa_approved_by | nvarchar(100) | NULL
wms.fa_back_rounds | 010 | fa_comment | nvarchar(500) | NULL
wms.fa_back_rounds | 011 | scs_approved_at | datetime2 | NULL
wms.fa_back_rounds | 012 | scs_approved_by | nvarchar(100) | NULL
wms.fa_back_rounds | 013 | scs_comment | nvarchar(500) | NULL
wms.fa_back_rounds | 014 | delivered_at | datetime2 | NULL
wms.fa_back_rounds | 015 | delivered_by | nvarchar(100) | NULL
wms.fa_back_rounds | 016 | cancelled_at | datetime2 | NULL
wms.fa_back_rounds | 017 | cancelled_by | nvarchar(100) | NULL
wms.fa_back_rounds | 018 | cancel_reason | nvarchar(500) | NULL
wms.fa_back_rounds | 019 | closed_short_at | datetime2 | NULL
wms.fa_back_rounds | 020 | closed_short_by | nvarchar(100) | NULL
wms.fa_back_rounds | 021 | closed_short_reason | nvarchar(500) | NULL
wms.pallets | 001 | id | bigint | NOT NULL | IDENTITY
wms.pallets | 002 | pallet_id | char(12) | NOT NULL
wms.pallets | 003 | category_id | int | NULL
wms.pallets | 004 | lot_type | nvarchar(20) | NOT NULL
wms.pallets | 005 | locator_id | bigint | NULL
wms.pallets | 006 | detail_level | nvarchar(20) | NOT NULL
wms.pallets | 008 | inspection_status | nvarchar(20) | NOT NULL | DEFAULT ('not_required')
wms.pallets | 009 | is_urgent | bit | NOT NULL | DEFAULT ((0))
wms.pallets | 011 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.pallets | 012 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.pallets | 013 | created_by | nvarchar(50) | NULL
wms.pallets | 014 | updated_at | datetime2 | NULL
wms.pallets | 015 | updated_by | nvarchar(50) | NULL
wms.pallets | 017 | stocky_code | nvarchar(50) | NULL
wms.pallets | 018 | even_lot | bit | NULL
wms.pallets | 019 | sap_status | tinyint | NOT NULL | DEFAULT ((0))
wms.pallets | 020 | sap_pushed_at | datetime2 | NULL
wms.pallets | 021 | disposition | nvarchar(20) | NULL
wms.pallets | 022 | stop_shipment | bit | NOT NULL | DEFAULT ((0))
wms.pallets | 024 | si_no | nvarchar(20) | NULL
wms.pallets | 025 | sub_code | varchar(2) | NULL
wms.pallets | 026 | pallet_full_id | varchar(15) | NULL | COMPUTED
wms.part_card_lineage | 001 | id | bigint | NOT NULL | IDENTITY
wms.part_card_lineage | 002 | part_card_id | bigint | NOT NULL
wms.part_card_lineage | 003 | source_part_card_id | bigint | NOT NULL
wms.part_card_lineage | 004 | source_payload | varchar(500) | NULL
wms.part_card_lineage | 005 | action | varchar(10) | NOT NULL
wms.part_card_lineage | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
wms.part_card_lineage | 007 | created_by | nvarchar(200) | NULL
wms.part_card_rows | 001 | id | bigint | NOT NULL | IDENTITY
wms.part_card_rows | 002 | part_card_id | bigint | NOT NULL
wms.part_card_rows | 003 | line_no | int | NOT NULL
wms.part_card_rows | 004 | g21_part | nvarchar(200) | NULL
wms.part_card_rows | 005 | model | nvarchar(200) | NOT NULL
wms.part_card_rows | 006 | inner_box | nvarchar(100) | NULL
wms.part_card_rows | 007 | qty | int | NOT NULL | DEFAULT ((0))
wms.part_card_rows | 008 | origin | nvarchar(100) | NULL
wms.part_card_rows | 009 | oqc_checked | bit | NOT NULL | DEFAULT ((0))
wms.part_card_rows | 010 | inner_length | decimal(18,4) | NULL
wms.part_card_rows | 011 | inner_width | decimal(18,4) | NULL
wms.part_card_rows | 012 | inner_height | decimal(18,4) | NULL
wms.part_card_rows | 013 | inner_weight | decimal(18,4) | NULL
wms.part_cards | 001 | id | bigint | NOT NULL | IDENTITY
wms.part_cards | 002 | po_no | nvarchar(100) | NULL
wms.part_cards | 003 | customer_po_no | nvarchar(100) | NULL
wms.part_cards | 004 | production_date | date | NOT NULL
wms.part_cards | 005 | packer | nvarchar(100) | NULL
wms.part_cards | 006 | checker | nvarchar(100) | NULL
wms.part_cards | 007 | length | decimal(18,4) | NULL
wms.part_cards | 008 | width | decimal(18,4) | NULL
wms.part_cards | 009 | height | decimal(18,4) | NULL
wms.part_cards | 010 | weight | decimal(18,4) | NULL
wms.part_cards | 011 | is_oversea_service | bit | NOT NULL | DEFAULT ((0))
wms.part_cards | 012 | printed_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
wms.part_cards | 013 | printed_by | nvarchar(200) | NULL
wms.part_cards | 014 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
wms.part_cards | 015 | created_by | nvarchar(200) | NULL
wms.part_cards | 016 | updated_at | datetime2 | NULL
wms.part_cards | 017 | updated_by | nvarchar(200) | NULL
wms.part_cards | 018 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.part_cards | 019 | payload | varchar(500) | NULL
wms.part_cards | 020 | model | varchar(50) | NULL
wms.part_cards | 021 | origin | varchar(50) | NULL
wms.part_cards | 022 | qty | int | NULL
wms.part_cards | 023 | category | smallint | NULL
wms.part_cards | 024 | LotName | nvarchar(50) | NULL
wms.part_cards | 025 | Status_OQC | tinyint | NULL | DEFAULT ((0))
wms.part_cards | 026 | BoxNo | nvarchar(10) | NULL
wms.part_cards | 027 | PackingStock | nvarchar(50) | NULL
wms.part_cards | 028 | Flag_print | tinyint | NULL | DEFAULT ((0))
wms.part_cards | 029 | is_locked | bit | NOT NULL | DEFAULT ((0))
wms.part_cards | 030 | locked_at | datetime2 | NULL
wms.part_cards | 031 | locked_by | nvarchar(200) | NULL
wms.part_cards | 032 | payload_hash | binary(32) | NULL | COMPUTED
wms.production_plans | 001 | id | bigint | NOT NULL | IDENTITY
wms.production_plans | 002 | plan_no | nvarchar(50) | NULL
wms.production_plans | 003 | model | nvarchar(50) | NOT NULL
wms.production_plans | 004 | line | nvarchar(20) | NULL
wms.production_plans | 005 | plan_date | date | NULL
wms.production_plans | 006 | planned_qty | int | NOT NULL
wms.production_plans | 007 | produced_qty | int | NOT NULL | DEFAULT ((0))
wms.production_plans | 008 | status | nvarchar(20) | NOT NULL | DEFAULT (N'planned')
wms.production_plans | 009 | note | nvarchar(500) | NULL
wms.production_plans | 010 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.production_plans | 011 | created_by | nvarchar(100) | NULL
wms.production_plans | 012 | updated_at | datetime2 | NULL
wms.production_plans | 013 | updated_by | nvarchar(100) | NULL
wms.return_instruction_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.return_instruction_lines | 002 | doc_id | bigint | NOT NULL
wms.return_instruction_lines | 003 | line_no | int | NOT NULL | DEFAULT ((1))
wms.return_instruction_lines | 004 | model | nvarchar(100) | NOT NULL
wms.return_instruction_lines | 005 | qty | int | NOT NULL
wms.return_instruction_lines | 006 | note | nvarchar(500) | NULL
wms.return_instruction_lines | 007 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.return_instruction_lines | 008 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_instruction_lines | 009 | created_by | nvarchar(100) | NULL
wms.return_instruction_lines | 010 | updated_at | datetime2 | NULL
wms.return_instruction_lines | 011 | updated_by | nvarchar(100) | NULL
wms.return_instruction_serials | 001 | id | bigint | NOT NULL | IDENTITY
wms.return_instruction_serials | 002 | doc_id | bigint | NOT NULL
wms.return_instruction_serials | 003 | model | nvarchar(100) | NOT NULL
wms.return_instruction_serials | 004 | serial_no | nvarchar(100) | NOT NULL
wms.return_instruction_serials | 005 | box_no | nvarchar(50) | NULL
wms.return_instruction_serials | 006 | pallet_id | bigint | NULL
wms.return_instruction_serials | 007 | status | nvarchar(20) | NOT NULL | DEFAULT (N'received')
wms.return_instruction_serials | 008 | received_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_instruction_serials | 009 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.return_instruction_serials | 010 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_instruction_serials | 011 | created_by | nvarchar(100) | NULL
wms.return_instruction_serials | 012 | updated_at | datetime2 | NULL
wms.return_instruction_serials | 013 | updated_by | nvarchar(100) | NULL
wms.return_instruction_serials | 014 | sent_fa_at | datetime2 | NULL
wms.return_instruction_serials | 015 | returned_at | datetime2 | NULL
wms.return_instruction_serials | 016 | back_round | int | NULL
wms.return_instructions | 001 | id | bigint | NOT NULL | IDENTITY
wms.return_instructions | 002 | doc_no | nvarchar(30) | NOT NULL
wms.return_instructions | 003 | goods_type | nvarchar(20) | NOT NULL
wms.return_instructions | 004 | customer | nvarchar(200) | NULL
wms.return_instructions | 005 | expected_date | date | NULL
wms.return_instructions | 006 | doc_status | nvarchar(20) | NOT NULL | DEFAULT (N'open')
wms.return_instructions | 007 | note | nvarchar(500) | NULL
wms.return_instructions | 008 | mail_sent_at | datetime2 | NULL
wms.return_instructions | 009 | mail_sent_to | nvarchar(2000) | NULL
wms.return_instructions | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.return_instructions | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_instructions | 012 | created_by | nvarchar(100) | NULL
wms.return_instructions | 013 | updated_at | datetime2 | NULL
wms.return_instructions | 014 | updated_by | nvarchar(100) | NULL
wms.return_instructions | 015 | closed_at | datetime2 | NULL
wms.return_instructions | 016 | closed_by | nvarchar(100) | NULL
wms.return_instructions | 017 | actual_mail_sent_at | datetime2 | NULL
wms.return_instructions | 018 | actual_mail_sent_to | nvarchar(2000) | NULL
wms.return_serial_mismatches | 001 | id | bigint | NOT NULL | IDENTITY
wms.return_serial_mismatches | 002 | doc_id | bigint | NOT NULL
wms.return_serial_mismatches | 003 | pallet_id | bigint | NULL
wms.return_serial_mismatches | 004 | serial_no | nvarchar(100) | NOT NULL
wms.return_serial_mismatches | 005 | model | nvarchar(100) | NULL
wms.return_serial_mismatches | 006 | reason | nvarchar(20) | NOT NULL
wms.return_serial_mismatches | 007 | found_status | nvarchar(20) | NULL
wms.return_serial_mismatches | 008 | other_doc_no | nvarchar(30) | NULL
wms.return_serial_mismatches | 009 | scanned_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_serial_mismatches | 010 | scanned_by | nvarchar(100) | NULL
wms.return_serial_mismatches | 011 | resolved_at | datetime2 | NULL
wms.return_serial_mismatches | 012 | resolved_by | nvarchar(100) | NULL
wms.return_serial_mismatches | 013 | resolve_note | nvarchar(500) | NULL
wms.return_serial_mismatches | 014 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.return_serial_mismatches | 015 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_serial_mismatches | 016 | created_by | nvarchar(100) | NULL
wms.return_serial_mismatches | 017 | updated_at | datetime2 | NULL
wms.return_serial_mismatches | 018 | updated_by | nvarchar(100) | NULL
wms.stock_event_types | 001 | id | int | NOT NULL | IDENTITY
wms.stock_event_types | 002 | code | varchar(40) | NOT NULL
wms.stock_event_types | 003 | name_key | nvarchar(100) | NOT NULL
wms.stock_event_types | 004 | subject_type | varchar(10) | NOT NULL
wms.stock_event_types | 005 | group_code | varchar(20) | NOT NULL
wms.stock_event_types | 006 | color_token | varchar(20) | NOT NULL
wms.stock_event_types | 007 | icon | varchar(40) | NULL
wms.stock_event_types | 008 | sort_order | int | NOT NULL | DEFAULT ((0))
wms.stock_event_types | 009 | is_active | bit | NOT NULL | DEFAULT ((1))
wms.stock_events | 001 | id | bigint | NOT NULL | IDENTITY
wms.stock_events | 002 | subject_type | varchar(10) | NOT NULL | DEFAULT ('pallet')
wms.stock_events | 003 | pallet_id | bigint | NULL
wms.stock_events | 004 | pallet_code | nvarchar(50) | NULL
wms.stock_events | 005 | stocky_code | nvarchar(50) | NULL
wms.stock_events | 006 | box_id | bigint | NULL
wms.stock_events | 007 | box_no | nvarchar(50) | NULL
wms.stock_events | 008 | event_code | varchar(40) | NOT NULL
wms.stock_events | 009 | event_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stock_events | 010 | actor | nvarchar(100) | NULL
wms.stock_events | 011 | source | varchar(10) | NOT NULL | DEFAULT ('WEB')
wms.stock_events | 012 | from_locator_id | bigint | NULL
wms.stock_events | 013 | from_locator_code | nvarchar(50) | NULL
wms.stock_events | 014 | from_map_type | varchar(20) | NULL
wms.stock_events | 015 | from_area_code | nvarchar(30) | NULL
wms.stock_events | 016 | to_locator_id | bigint | NULL
wms.stock_events | 017 | to_locator_code | nvarchar(50) | NULL
wms.stock_events | 018 | to_map_type | varchar(20) | NULL
wms.stock_events | 019 | to_area_code | nvarchar(30) | NULL
wms.stock_events | 020 | ref_type | varchar(30) | NULL
wms.stock_events | 021 | ref_id | bigint | NULL
wms.stock_events | 022 | ref_no | nvarchar(50) | NULL
wms.stock_events | 023 | related_pallet_id | bigint | NULL
wms.stock_events | 024 | box_count_before | int | NULL
wms.stock_events | 025 | box_count_after | int | NULL
wms.stock_events | 026 | note | nvarchar(500) | NULL
wms.stock_events | 027 | payload | nvarchar(max) | NULL
wms.stocky_carts | 001 | id | bigint | NOT NULL | IDENTITY
wms.stocky_carts | 002 | code | nvarchar(50) | NOT NULL
wms.stocky_carts | 003 | name | nvarchar(100) | NULL
wms.stocky_carts | 004 | vendor | nvarchar(100) | NULL
wms.stocky_carts | 005 | status | nvarchar(20) | NOT NULL | DEFAULT (N'in_warehouse')
wms.stocky_carts | 006 | locator_id | bigint | NULL
wms.stocky_carts | 007 | received_at | datetime2 | NULL
wms.stocky_carts | 008 | received_by | nvarchar(100) | NULL
wms.stocky_carts | 009 | returned_at | datetime2 | NULL
wms.stocky_carts | 010 | returned_by | nvarchar(100) | NULL
wms.stocky_carts | 011 | note | nvarchar(500) | NULL
wms.stocky_carts | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.stocky_carts | 013 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stocky_carts | 014 | created_by | nvarchar(100) | NULL
wms.stocky_carts | 015 | updated_at | datetime2 | NULL
wms.stocky_carts | 016 | updated_by | nvarchar(100) | NULL
wms.stop_shipments | 001 | id | bigint | NOT NULL | IDENTITY
wms.stop_shipments | 002 | doc_no | nvarchar(50) | NOT NULL
wms.stop_shipments | 003 | scope_type | nvarchar(10) | NOT NULL
wms.stop_shipments | 004 | scope_value | nvarchar(50) | NOT NULL
wms.stop_shipments | 005 | reason | nvarchar(500) | NOT NULL
wms.stop_shipments | 006 | doc_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending_scs')
wms.stop_shipments | 007 | pallet_count | int | NULL
wms.stop_shipments | 008 | picked_pallet_count | int | NULL
wms.stop_shipments | 009 | released_task_count | int | NULL
wms.stop_shipments | 010 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stop_shipments | 011 | created_by | nvarchar(100) | NULL
wms.stop_shipments | 012 | confirmed_at | datetime2 | NULL
wms.stop_shipments | 013 | confirmed_by | nvarchar(100) | NULL
wms.stop_shipments | 014 | confirm_comment | nvarchar(500) | NULL
wms.stop_shipments | 015 | release_requested_at | datetime2 | NULL
wms.stop_shipments | 016 | release_requested_by | nvarchar(100) | NULL
wms.stop_shipments | 017 | release_reason | nvarchar(500) | NULL
wms.stop_shipments | 018 | released_at | datetime2 | NULL
wms.stop_shipments | 019 | released_by | nvarchar(100) | NULL
wms.stop_shipments | 020 | release_comment | nvarchar(500) | NULL
wms.stop_shipments | 021 | cancelled_at | datetime2 | NULL
wms.stop_shipments | 022 | cancelled_by | nvarchar(100) | NULL
wms.stop_shipments | 023 | cancel_reason | nvarchar(500) | NULL
wms.stop_shipments | 024 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.stop_shipments | 025 | updated_at | datetime2 | NULL
wms.stop_shipments | 026 | updated_by | nvarchar(100) | NULL

 
===== 2. CHECK CONSTRAINTS =====
CHECKS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
auth.users | CK_users_department | ([department]='SCS' OR [department]='FA' OR [department]='OQC' OR [department]='SEC' OR [department]='IT')
inv.balance_docs | ck_balance_status | ([doc_status]=N'pending' OR [doc_status]=N'processing' OR [doc_status]=N'issued')
inv.inventory_count_lines | ck_icl_resolution | ([resolution] IS NULL OR ([resolution]=N'count' OR [resolution]=N'system'))
mail.email_config | CK_email_config_dept | ([department] IS NULL OR ([department]=N'FA' OR [department]=N'OQC' OR [department]=N'VP' OR [department]=N'SCS' OR [department]=N'SEC' OR [department]=N'IT'))
mail.email_config | CK_email_config_mail | ([email] IS NULL OR [email] like N'%_@_%._%')
mail.email_config | CK_email_config_target | ([user_id] IS NOT NULL AND [email] IS NULL OR [user_id] IS NULL AND [email] IS NOT NULL)
mail.email_config | CK_email_config_type | ([recipient_type]=N'BCC' OR [recipient_type]=N'CC' OR [recipient_type]=N'TO')
mail.email_event_subtypes | CK_email_sub_severity | ([severity]=N'info' OR [severity]=N'warning' OR [severity]=N'danger')
mail.email_events | CK_email_events_module | ([module]=N'SHIP' OR [module]=N'RECEIVING' OR [module]=N'OQC' OR [module]=N'INVENTORY' OR [module]=N'SYSTEM')
map.locator_map | ck_map_parent | ([parent_type]=N'rack' OR [parent_type]=N'area')
map.locator_map | ck_map_target | ([target_type]=N'zone' OR [target_type]=N'locator' OR [target_type]=N'rack')
map.locator_map | ck_map_target_xor | ([target_type]=N'rack' AND [rack_id] IS NOT NULL AND [locator_id] IS NULL OR [target_type]=N'locator' AND [locator_id] IS NOT NULL AND [rack_id] IS NULL OR [target_type]=N'zone' AND [rack_id] IS NULL AND [locator_id] I
map.locators | ck_locators_new_level | ([rack_level] IS NULL OR ([rack_level]=N'B' OR [rack_level]=N'A'))
map.locators | ck_locators_new_rack_pos | ([rack_id] IS NULL OR [rack_row] IS NOT NULL AND [rack_col] IS NOT NULL)
map.racks | ck_racks_dims | ([rows]>(0) AND [cols]>(0))
map.warehouse_areas | ck_warehouse_areas_map_type | ([map_type]=N'vanning' OR [map_type]=N'receiving' OR [map_type]=N'storing')
master.models | CK_models_layer_count | ([layer_count] IS NULL OR [layer_count]>(0))
master.models | CK_models_layer_count_le_limit | ([layer_count] IS NULL OR [layer_limit] IS NULL OR [layer_count]<=[layer_limit])
master.models | CK_models_layer_limit | ([layer_limit] IS NULL OR [layer_limit]>(0))
master.models | CK_models_origin | ([origin] IS NULL OR ([origin]) collate Latin1_General_BIN2 like '[A-Z][A-Z]')
master.models | CK_models_stacking_length | ([stacking_length] IS NULL OR [stacking_length]>(0))
master.models | CK_models_stacking_width | ([stacking_width] IS NULL OR [stacking_width]>(0))
master.models | CK_models_suggest_rack_row | ([suggest_rack_row] IS NULL OR len([suggest_rack_row])>(0) AND NOT [suggest_rack_row] like '%[^1-4,]%' AND NOT [suggest_rack_row] like ',%' AND NOT [suggest_rack_row] like '%,' AND NOT [suggest_rack_row] like '%
qc.ng_inspection_approvals | ck_ngap_step | ([step]=N'finalize' OR [step]=N'oqc' OR [step]=N'fa_fix' OR [step]=N'fa' OR [step]=N'leader')
qc.ng_inspection_items | ck_ngit_scope | ([scope]=N'serial' OR [scope]=N'box' OR [scope]=N'pallet')
qc.ng_inspections | ck_ngi_doc_status | ([doc_status]=N'cancelled' OR [doc_status]=N'finalized' OR [doc_status]=N'ready_to_finalize' OR [doc_status]=N'in_review' OR [doc_status]=N'submitted' OR [doc_status]=N'draft')
qc.ng_inspections | ck_ngi_fa | ([fa_status]=N'approved' OR [fa_status]=N'pending')
qc.ng_inspections | ck_ngi_fa_result | ([fa_result] IS NULL OR ([fa_result]=N'ng' OR [fa_result]=N'ok'))
qc.ng_inspections | ck_ngi_leader | ([leader_status]=N'cancelled' OR [leader_status]=N'submitted' OR [leader_status]=N'pending')
qc.ng_inspections | ck_ngi_oqc | ([oqc_status]=N'ng' OR [oqc_status]=N'ok' OR [oqc_status]=N'skipped' OR [oqc_status]=N'pending')
qc.ng_inspections | ck_ngi_res | ([resolution]=N'scrap' OR [resolution]=N'return' OR [resolution]=N'accept' OR [resolution]=N'replace' OR [resolution]=N'pending')
qc.ng_inspections | ck_ngi_step | ([current_step]=N'done' OR [current_step]=N'scs_finalize' OR [current_step]=N'fa_fix' OR [current_step]=N'fa_confirm' OR [current_step]=N'oqc_confirm' OR [current_step]=N'created')
si.consignee_requirement_modes | CK_creq_modes_mode | ([ship_mode]='TRUCK' OR [ship_mode]='FCL' OR [ship_mode]='LCL' OR [ship_mode]='AIR')
si.shipment_instruction_boxes | CK_si_boxes_match | ([match_status]=N'pending' OR [match_status]=N'matched' OR [match_status]=N'not_found' OR [match_status]=N'ambiguous' OR [match_status]=N'taken' OR [match_status]=N'po_mismatch')
si.shipment_instruction_boxes | CK_si_boxes_picked | ([picked_at] IS NULL OR [box_id] IS NOT NULL AND [match_status]=N'matched' AND [picked_by] IS NOT NULL)
si.shipment_instruction_boxes | CK_si_boxes_src | ([assign_source]=N'designated' OR [assign_source]=N'fifo')
si.shipment_instruction_case_marks | CK_si_case_marks_total | ([total]>=(1) AND [total]<=(9999))
si.shipment_instruction_case_marks | CK_si_case_marks_unit | ([unit]=N'box' OR [unit]=N'pallet')
si.shipment_instruction_lines | CK_si_lines_qty | ([qty_required]>=(0))
si.shipment_instruction_lines | CK_si_lines_qty_required | ([qty_required]>=(0))
si.shipment_instruction_pallets | CK_si_pallets_done | ([shipment_status]=N'pending' AND [picked_at] IS NULL AND [skip_reason] IS NULL OR [shipment_status]=N'picked' AND [picked_at] IS NOT NULL AND [skip_reason] IS NULL OR [shipment_status]=N'skipped' AND 
si.shipment_instruction_pallets | CK_si_pallets_fifo | ([is_fifo]=(1) OR [approved_at] IS NOT NULL OR [shipment_status]<>N'picked')
si.shipment_instruction_pallets | CK_si_pallets_mode | ([pick_mode]=N'pallet' OR [pick_mode]=N'fifo' OR [pick_mode]=N'designated')
si.shipment_instruction_pallets | CK_si_pallets_mode_fifo | ([pick_mode]<>N'designated' OR [is_fifo]=(0))
si.shipment_instruction_pallets | CK_si_pallets_qty | ([box_planned]>(0) AND [qty_planned]>(0))
si.shipment_instruction_pallets | CK_si_pallets_status | ([shipment_status]=N'pending' OR [shipment_status]=N'picked' OR [shipment_status]=N'skipped')
si.shipment_instruction_pallets | CK_si_pallets_unit | ([unit_type]=N'pallet' OR [unit_type]=N'box')
si.shipment_instruction_shortages | CK_si_shortages_qty | ([qty_short]>(0))
si.shipment_instructions | CK_si_note | ([header_note] IS NULL OR isjson([header_note])=(1))
si.shipment_instructions | CK_si_status | ([doc_status]=N'cancelled' OR [doc_status]=N'completed' OR [doc_status]=N'picking' OR [doc_status]=N'allocated' OR [doc_status]=N'draft')
si.shortage_reasons | CK_shortage_reasons_dept | ([department]=N'FA' OR [department]=N'OQC')
stw.stowage_columns | CK_stw_columns_place | ([container_index] IS NULL AND [row_no] IS NULL AND [lane_no] IS NULL OR [container_index]>=(0) AND [row_no]>=(0) AND [lane_no] IS NOT NULL)
stw.stowage_pallet_boxes | CK_stw_boxes_source | ([si_box_id] IS NOT NULL AND [si_line_id] IS NULL AND [carton_seq] IS NULL OR [si_box_id] IS NULL AND [si_line_id] IS NOT NULL AND [carton_seq]>=(1))
stw.stowage_pallets | CK_stw_pallets_dims | ([length_cm]>(0) AND [width_cm]>(0))
stw.stowage_pallets | CK_stw_pallets_tier | ([tier]=(2) OR [tier]=(1))
stw.stowage_plan_containers | CK_stw_containers_index | ([container_index]>=(0))
stw.stowage_plan_sis | CK_stw_plan_sis_color | ([color] IS NULL OR [color] like '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]')
stw.stowage_plans | CK_stw_plans_base | ([base_type]=N'loose' OR [base_type]=N'no_base' OR [base_type]=N'paper' OR [base_type]=N'plastic' OR [base_type]=N'wood')
stw.stowage_plans | CK_stw_plans_counts | ([placed_columns]>=(0) AND [placed_columns]<=[total_columns])
stw.stowage_plans | CK_stw_plans_kind | ([unit_kind]=N'LOT' OR [unit_kind]=N'ULD' OR [unit_kind]=N'CONT')
stw.stowage_plans | CK_stw_plans_mode | ([ship_mode]=N'AIR' OR [ship_mode]=N'LCL' OR [ship_mode]=N'FCL')
stw.stowage_plans | CK_stw_plans_saved | ([status]<>N'saved' OR [saved_at] IS NOT NULL)
stw.stowage_plans | CK_stw_plans_status | ([status]=N'saved' OR [status]=N'draft' OR [status]=N'not_started')
trip.pallet_list_lines | CK_pallet_list_lines_source | ([source]=N'stack' OR [source]=N'box' OR [source]=N'pallet' OR [source]=N'base')
trip.pallet_list_lines | CK_pallet_list_lines_tier | ([tier]=(2) OR [tier]=(1))
trip.pallet_lists | CK_pallet_lists_done | ([status]<>N'completed' OR [completed_at] IS NOT NULL)
trip.pallet_lists | CK_pallet_lists_placed | ([placed_at] IS NULL OR [stacked_at] IS NOT NULL)
trip.pallet_lists | CK_pallet_lists_status | ([status]=N'completed' OR [status]=N'open')
trip.shipment_trip_inspections | CK_trip_inspections_result | ([result]=N'fail' OR [result]=N'pass')
trip.shipment_trip_photos | CK_trip_photos_slot | ([slot_no]>=(1))
trip.shipment_trip_photos | CK_trip_photos_unit | ([unit_no] IS NULL OR [unit_no]>=(1))
trip.shipment_trip_sis | CK_trip_sis_plt | ([plt_planned] IS NULL OR [plt_planned]>(0))
trip.shipment_trips | CK_trips_driver_id_type | ([driver_id_type] IS NULL OR ([driver_id_type]=N'gplx' OR [driver_id_type]=N'cccd'))
trip.shipment_trips | CK_trips_sealed_data | ([vehicle_type]<>N'container' OR NOT ([status]=N'departed' OR [status]=N'sealed') OR [container_no] IS NOT NULL AND [seal_no] IS NOT NULL)
trip.shipment_trips | CK_trips_status | ([status]=N'cancelled' OR [status]=N'departed' OR [status]=N'sealed' OR [status]=N'arrived' OR [status]=N'planned')
trip.shipment_trips | CK_trips_truck_no_container | ([vehicle_type]=N'container' OR [container_no] IS NULL AND [seal_no] IS NULL AND [sealed_at] IS NULL AND ([vehicle_type]=N'truck' OR [container_size] IS NULL))
trip.shipment_trips | CK_trips_vehicle_type | ([vehicle_type]=N'motorbike' OR [vehicle_type]=N'truck' OR [vehicle_type]=N'container')
trip.trip_gate_passes | CK_trip_gate_passes_items | (isjson([items_json])=(1))
wms.box_lines | CK_box_lines_carton_qty | ([carton_qty] IS NULL OR [carton_qty]>(0))
wms.box_lines | CK_box_lines_qty | ([qty]>(0))
wms.box_lines | CK_box_lines_serial_qty | ([serial_no] IS NULL OR [qty]=(1))
wms.boxes | CK_boxes_qty | ([qty] IS NULL OR [qty]>=(0))
wms.fa_back_docs | ck_fabd_source | ([source_type]=N'stop_shipment' OR [source_type]=N'return_instruction')
wms.fa_back_lines | ck_fabl_qty | ([req_qty]>(0))
wms.fa_back_moves | ck_fabm_kind | ([kind]=N'return' OR [kind]=N'pickup' OR [kind]=N'handover')
wms.fa_back_rounds | ck_fabr_status | ([status]=N'cancelled' OR [status]=N'delivered' OR [status]=N'scs_approved' OR [status]=N'fa_approved' OR [status]=N'fa_requested')
wms.pallets | CK_lots_detail_level | ([detail_level]='box_count' OR [detail_level]='box_line' OR [detail_level]='serial')
wms.pallets | CK_lots_inspection | ([inspection_status]='inspection_exempt' OR [inspection_status]='ng' OR [inspection_status]='pass' OR [inspection_status]='pending_result' OR [inspection_status]='under_inspection' OR [inspection_status]='not_inspected')
wms.pallets | CK_lots_lot_no_fmt | ([pallet_id] like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
wms.pallets | ck_lots_stocky_code | ([lot_type]='stocky' AND [stocky_code] IS NOT NULL OR [lot_type]<>'stocky' AND [stocky_code] IS NULL)
wms.pallets | CK_lots_type | ([lot_type]='stocky' OR [lot_type]='pallet')
wms.pallets | CK_pallets_sap_status | ([sap_status]>=(0) AND [sap_status]<=(4))
wms.pallets | CK_pallets_sub_code | ([sub_code] IS NULL OR len([sub_code])>=(1) AND NOT [sub_code] like '%[^A-Z]%')
wms.part_card_lineage | CK_part_card_lineage_action | ([action]='merge' OR [action]='split' OR [action]='edit')
wms.production_plans | CK_production_plans_qty | ([planned_qty]>=(0) AND [produced_qty]>=(0))
wms.production_plans | CK_production_plans_status | ([status]=N'cancelled' OR [status]=N'completed' OR [status]=N'producing' OR [status]=N'planned')
wms.return_instruction_lines | ck_ri_lines_qty | ([qty]>(0))
wms.return_instruction_serials | ck_ris_status | ([status]=N'ng' OR [status]=N'shipped' OR [status]=N'returned' OR [status]=N'at_fa' OR [status]=N'received')
wms.return_instructions | ck_return_instructions_goods_type | ([goods_type]=N'refurbish' OR [goods_type]=N'rework')
wms.return_instructions | ck_return_instructions_status | ([doc_status]=N'cancelled' OR [doc_status]=N'completed' OR [doc_status]=N'open')
wms.return_serial_mismatches | ck_rsm_reason | ([reason]=N'other_doc' OR [reason]=N'wrong_status' OR [reason]=N'not_in_doc')
wms.stock_events | CK_stock_events_payload | ([payload] IS NULL OR isjson([payload])=(1))
wms.stock_events | CK_stock_events_subject | (([subject_type]='box' OR [subject_type]='pallet') AND ([subject_type]<>'box' OR [box_id] IS NOT NULL) AND ([subject_type]<>'pallet' OR [pallet_id] IS NOT NULL))
wms.stocky_carts | ck_stc_status | ([status]=N'returned' OR [status]=N'in_warehouse')
wms.stop_shipments | ck_stsh_scope | ([scope_type]=N'lot_name' OR [scope_type]=N'model')
wms.stop_shipments | ck_stsh_status | ([doc_status]=N'cancelled' OR [doc_status]=N'released' OR [doc_status]=N'pending_release' OR [doc_status]=N'active' OR [doc_status]=N'pending_scs')

 
===== 3. INDEXES =====
Msg 451, Level 16, State 1, Line 92
Cannot resolve collation conflict between "Latin1_General_CI_AS_KS_WS" and "SQL_Latin1_General_CP1_CI_AS" in add operator occurring in SELECT statement column 1.
 
===== 4. FOREIGN KEYS =====
Msg 451, Level 16, State 1, Line 143
Cannot resolve collation conflict between "Latin1_General_CI_AS_KS_WS" and "SQL_Latin1_General_CP1_CI_AS" in add operator occurring in SELECT statement column 1.
 
===== 5. PROGRAMMABILITY =====
Msg 451, Level 16, State 1, Line 160
Cannot resolve collation conflict between "Latin1_General_CI_AS_KS_WS" and "SQL_Latin1_General_CP1_CI_AS" in add operator occurring in SELECT statement column 1.
 
===== 6. ROW COUNTS =====
ROW_COUNTS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
wms.box_lines | 248853 dong
wms.stock_events | 92555 dong
wms.boxes | 71129 dong
inv.inventory_count_lines | 23652 dong
stw.stowage_pallet_boxes | 12900 dong
wms.part_cards | 7076 dong
wms.pallets | 5239 dong
wms.part_card_rows | 3210 dong
si.shipment_instruction_lines | 2128 dong
map.locators | 2075 dong
trace.sync_queue_dev | 1846 dong
master.models | 1177 dong
map.locator_map | 1022 dong
wms.return_instruction_serials | 900 dong
auth.role_permissions | 667 dong
stw.stowage_pallets | 630 dong
stw.stowage_columns | 345 dong
si.shipment_instruction_pallets | 270 dong
trace.sap_inbound_logs | 267 dong
si.shipment_instructions | 257 dong
trip.shipment_trip_photos | 181 dong
wms.part_card_lineage | 175 dong
auth.permissions | 175 dong
si.consignee_requirement_modes | 171 dong
trip.pallet_list_lines | 123 dong
trip.shipment_trip_sis | 91 dong
trip.shipment_trips | 91 dong
auth.user_roles | 67 dong
auth.users | 67 dong
si.consignee_requirements | 65 dong
si.shipment_instruction_boxes | 53 dong
wms.return_instruction_lines | 48 dong
map.racks | 46 dong
wms.stock_event_types | 44 dong
qc.ng_inspection_approvals | 42 dong
master.pda_app_versions | 36 dong
mail.email_event_subtypes | 36 dong
auth.permission_screens | 35 dong
trip.pallet_lists | 31 dong
qc.ng_inspection_items | 30 dong
wms.fa_back_lines | 27 dong
inv.inventory_counts | 26 dong
stw.stowage_plan_containers | 26 dong
stw.stowage_plan_sis | 25 dong
stw.stowage_plans | 25 dong
master.categories | 20 dong
qc.ng_inspection_photos | 19 dong
wms.return_instructions | 16 dong
qc.ng_inspections | 14 dong
mail.email_events | 14 dong
si.shipment_instruction_shortages | 13 dong
auth.roles | 12 dong
si.shipment_instruction_case_marks | 11 dong
map.warehouse_areas | 11 dong
trip.shipment_trip_inspections | 10 dong
wms.fa_back_rounds | 10 dong
wms.fa_back_docs | 9 dong
wms.fa_back_moves | 9 dong
wms.stocky_carts | 9 dong
mail.email_config | 8 dong
qc.ng_types | 7 dong
auth.permission_modules | 7 dong
si.shortage_reasons | 5 dong
map.warehouses | 4 dong
auth.integration_systems | 4 dong
auth.api_keys | 4 dong
trip.trip_gate_passes | 3 dong
wms.return_serial_mismatches | 3 dong
wms.stop_shipments | 2 dong
master.configs | 1 dong
inv.balance_docs | 0 dong
inv.inventory_move_lines | 0 dong
inv.inventory_moves | 0 dong
wms.production_plans | 0 dong
trace.sap_import_error_log | 0 dong

 
===== HET =====

Completion time: 2026-12-21T10:40:30.3483193+07:00
