===== SCHEMA DUMP: SWMS_FINISH_GOODS_DEV @ 2026-12-02T14:32:44 =====
 
===== 1. COLUMNS =====
COLUMNS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
master.api_keys | 001 | id | bigint | NOT NULL | IDENTITY
master.api_keys | 002 | client_name | nvarchar(100) | NOT NULL
master.api_keys | 003 | key_prefix | char(12) | NOT NULL
master.api_keys | 004 | key_hash | nvarchar(256) | NOT NULL
master.api_keys | 005 | permissions_csv | nvarchar(2000) | NOT NULL | DEFAULT ('')
master.api_keys | 006 | is_active | bit | NOT NULL | DEFAULT ((1))
master.api_keys | 007 | expires_at | datetime2 | NULL
master.api_keys | 008 | last_used_at | datetime2 | NULL
master.api_keys | 009 | revoked_at | datetime2 | NULL
master.api_keys | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.api_keys | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.api_keys | 012 | created_by | nvarchar(100) | NULL
master.api_keys | 013 | updated_at | datetime2 | NULL
master.api_keys | 014 | updated_by | nvarchar(100) | NULL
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
master.email_config | 001 | id | bigint | NOT NULL | IDENTITY
master.email_config | 002 | event_code | nvarchar(40) | NOT NULL
master.email_config | 003 | department | nvarchar(10) | NULL
master.email_config | 004 | sub_code | nvarchar(30) | NULL
master.email_config | 005 | category | nvarchar(20) | NULL
master.email_config | 006 | model | nvarchar(50) | NULL
master.email_config | 007 | area_code | nvarchar(50) | NULL
master.email_config | 008 | recipient_type | nvarchar(3) | NOT NULL | DEFAULT (N'TO')
master.email_config | 009 | user_id | bigint | NULL
master.email_config | 010 | email | nvarchar(200) | NULL
master.email_config | 011 | display_name | nvarchar(200) | NULL
master.email_config | 012 | is_active | bit | NOT NULL | DEFAULT ((1))
master.email_config | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.email_config | 014 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
master.email_config | 015 | created_by | nvarchar(100) | NULL
master.email_config | 016 | updated_at | datetime2 | NULL
master.email_config | 017 | updated_by | nvarchar(100) | NULL
master.email_event_subtypes | 001 | event_code | nvarchar(40) | NOT NULL
master.email_event_subtypes | 002 | sub_code | nvarchar(30) | NOT NULL
master.email_event_subtypes | 003 | name_key | nvarchar(100) | NOT NULL
master.email_event_subtypes | 004 | severity | nvarchar(10) | NOT NULL | DEFAULT (N'info')
master.email_event_subtypes | 005 | sort_order | int | NOT NULL | DEFAULT ((0))
master.email_event_subtypes | 006 | is_active | bit | NOT NULL | DEFAULT ((1))
master.email_events | 001 | code | nvarchar(40) | NOT NULL
master.email_events | 002 | module | nvarchar(20) | NOT NULL
master.email_events | 003 | name_key | nvarchar(100) | NOT NULL
master.email_events | 004 | description | nvarchar(500) | NULL
master.email_events | 005 | subject_template | nvarchar(300) | NULL
master.email_events | 006 | ref_type | nvarchar(30) | NULL
master.email_events | 007 | sort_order | int | NOT NULL | DEFAULT ((0))
master.email_events | 008 | is_active | bit | NOT NULL | DEFAULT ((1))
master.email_events | 009 | body_template | nvarchar(max) | NULL
master.email_events | 010 | updated_at | datetime2 | NULL
master.email_events | 011 | updated_by | nvarchar(100) | NULL
master.locator_map | 001 | id | bigint | NOT NULL | IDENTITY
master.locator_map | 002 | parent_type | nvarchar(20) | NOT NULL
master.locator_map | 003 | parent_id | bigint | NOT NULL
master.locator_map | 004 | target_type | nvarchar(20) | NOT NULL
master.locator_map | 005 | locator_id | bigint | NULL
master.locator_map | 006 | rack_id | bigint | NULL
master.locator_map | 007 | grid_x | int | NOT NULL
master.locator_map | 008 | grid_y | int | NOT NULL
master.locator_map | 009 | grid_w | int | NOT NULL | DEFAULT ((1))
master.locator_map | 010 | grid_h | int | NOT NULL | DEFAULT ((1))
master.locator_map | 011 | arrow | nvarchar(20) | NULL
master.locator_map | 012 | color | nvarchar(40) | NULL
master.locator_map | 013 | label | nvarchar(400) | NULL
master.locator_map | 014 | sort_order | int | NOT NULL | DEFAULT ((0))
master.locator_map | 015 | is_active | bit | NOT NULL | DEFAULT ((1))
master.locator_map | 016 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.locator_map | 017 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.locator_map | 018 | created_by | nvarchar(100) | NULL
master.locator_map | 019 | updated_at | datetime2 | NULL
master.locator_map | 020 | updated_by | nvarchar(100) | NULL
master.locators | 001 | id | bigint | NOT NULL | IDENTITY
master.locators | 002 | locator_code | nvarchar(100) | NOT NULL
master.locators | 005 | area_id | bigint | NULL
master.locators | 006 | rack_id | bigint | NULL
master.locators | 007 | rack_row | int | NULL
master.locators | 008 | rack_col | int | NULL
master.locators | 009 | rack_level | nvarchar(10) | NULL
master.locators | 010 | current_status | nvarchar(40) | NOT NULL | DEFAULT (N'empty')
master.locators | 011 | status_updated_at | datetime2 | NULL
master.locators | 012 | status_updated_by | nvarchar(100) | NULL
master.locators | 013 | sort_order | int | NOT NULL | DEFAULT ((0))
master.locators | 014 | is_active | bit | NOT NULL | DEFAULT ((1))
master.locators | 015 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.locators | 016 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.locators | 017 | created_by | nvarchar(100) | NULL
master.locators | 018 | updated_at | datetime2 | NULL
master.locators | 019 | updated_by | nvarchar(100) | NULL
master.locators | 020 | slot_kind | nvarchar(20) | NULL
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
master.models_bak_20261012 | 001 | id | bigint | NOT NULL | IDENTITY
master.models_bak_20261012 | 002 | code | nvarchar(100) | NOT NULL
master.models_bak_20261012 | 003 | category_id | int | NULL
master.models_bak_20261012 | 004 | length | int | NOT NULL
master.models_bak_20261012 | 005 | width | int | NOT NULL
master.models_bak_20261012 | 006 | height | int | NOT NULL
master.models_bak_20261012 | 007 | standard_packing | int | NOT NULL
master.models_bak_20261012 | 008 | is_active | bit | NOT NULL
master.models_bak_20261012 | 009 | is_deleted | bit | NOT NULL
master.models_bak_20261012 | 010 | created_at | datetime2 | NOT NULL
master.models_bak_20261012 | 011 | created_by | nvarchar(200) | NULL
master.models_bak_20261012 | 012 | updated_at | datetime2 | NULL
master.models_bak_20261012 | 013 | updated_by | nvarchar(200) | NULL
master.models_bak_20261012 | 014 | gtin | varchar(14) | NULL
master.models_bak_20261012 | 015 | suggest_area | bigint | NULL
master.models_bak_20261012 | 016 | suggest_rack_row | varchar(20) | NULL
master.models_bak_20261012 | 017 | layer_limit | int | NULL
master.models_bak_20261012 | 018 | layer_count | int | NULL
master.models_bak_20261012 | 019 | stacking_length | int | NULL
master.models_bak_20261012 | 020 | stacking_width | int | NULL
master.models_bak_20261012 | 021 | origin | char(2) | NULL
master.ng_types | 001 | code | nvarchar(30) | NOT NULL
master.ng_types | 002 | name_vi | nvarchar(200) | NOT NULL
master.ng_types | 003 | name_en | nvarchar(200) | NULL
master.ng_types | 004 | name_ja | nvarchar(200) | NULL
master.ng_types | 005 | name_zh | nvarchar(200) | NULL
master.ng_types | 006 | note_vi | nvarchar(500) | NULL
master.ng_types | 007 | note_en | nvarchar(500) | NULL
master.ng_types | 008 | note_ja | nvarchar(500) | NULL
master.ng_types | 009 | note_zh | nvarchar(500) | NULL
master.ng_types | 010 | requires_oqc | bit | NOT NULL | DEFAULT ((1))
master.ng_types | 011 | sort_order | int | NOT NULL | DEFAULT ((0))
master.ng_types | 012 | is_active | bit | NOT NULL | DEFAULT ((1))
master.ng_types | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.ng_types | 014 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
master.ng_types | 015 | created_by | nvarchar(100) | NULL
master.ng_types | 016 | updated_at | datetime2 | NULL
master.ng_types | 017 | updated_by | nvarchar(100) | NULL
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
master.permission_modules | 001 | id | bigint | NOT NULL | IDENTITY
master.permission_modules | 002 | code | nvarchar(50) | NOT NULL
master.permission_modules | 003 | sort_order | int | NOT NULL | DEFAULT ((0))
master.permission_modules | 004 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.permission_modules | 005 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
master.permission_modules | 006 | created_by | nvarchar(200) | NULL
master.permission_modules | 007 | updated_at | datetime | NULL
master.permission_modules | 008 | updated_by | nvarchar(200) | NULL
master.permission_screens | 001 | id | bigint | NOT NULL | IDENTITY
master.permission_screens | 002 | module_id | bigint | NOT NULL
master.permission_screens | 003 | code | nvarchar(50) | NOT NULL
master.permission_screens | 004 | sort_order | int | NOT NULL | DEFAULT ((0))
master.permission_screens | 005 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.permission_screens | 006 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
master.permission_screens | 007 | created_by | nvarchar(200) | NULL
master.permission_screens | 008 | updated_at | datetime | NULL
master.permission_screens | 009 | updated_by | nvarchar(200) | NULL
master.permissions | 001 | id | bigint | NOT NULL | IDENTITY
master.permissions | 002 | screen_id | bigint | NOT NULL
master.permissions | 003 | action | nvarchar(50) | NOT NULL
master.permissions | 004 | code | nvarchar(100) | NOT NULL
master.permissions | 005 | sort_order | int | NOT NULL | DEFAULT ((0))
master.permissions | 006 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.permissions | 007 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
master.permissions | 008 | created_by | nvarchar(200) | NULL
master.permissions | 009 | updated_at | datetime | NULL
master.permissions | 010 | updated_by | nvarchar(200) | NULL
master.racks | 001 | id | bigint | NOT NULL | IDENTITY
master.racks | 002 | rack_code | nvarchar(100) | NOT NULL
master.racks | 003 | rack_name | nvarchar(400) | NOT NULL
master.racks | 004 | area_id | bigint | NOT NULL
master.racks | 005 | rows | int | NOT NULL
master.racks | 006 | cols | int | NOT NULL
master.racks | 007 | sort_order | int | NOT NULL | DEFAULT ((0))
master.racks | 008 | is_active | bit | NOT NULL | DEFAULT ((1))
master.racks | 009 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.racks | 010 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.racks | 011 | created_by | nvarchar(100) | NULL
master.racks | 012 | updated_at | datetime2 | NULL
master.racks | 013 | updated_by | nvarchar(100) | NULL
master.role_permissions | 001 | id | bigint | NOT NULL | IDENTITY
master.role_permissions | 002 | role_id | bigint | NOT NULL
master.role_permissions | 003 | permission_id | bigint | NOT NULL
master.role_permissions | 004 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
master.role_permissions | 005 | created_by | nvarchar(200) | NULL
master.roles | 001 | id | bigint | NOT NULL | IDENTITY
master.roles | 002 | code | nvarchar(50) | NOT NULL
master.roles | 003 | name | nvarchar(200) | NOT NULL
master.roles | 004 | description | nvarchar(500) | NULL
master.roles | 005 | dot | nvarchar(20) | NOT NULL | DEFAULT ('info')
master.roles | 006 | is_system | bit | NOT NULL | DEFAULT ((0))
master.roles | 007 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.roles | 008 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
master.roles | 009 | created_by | nvarchar(200) | NULL
master.roles | 010 | updated_at | datetime | NULL
master.roles | 011 | updated_by | nvarchar(200) | NULL
master.shortage_reasons | 001 | code | nvarchar(20) | NOT NULL
master.shortage_reasons | 002 | name_key | nvarchar(100) | NOT NULL
master.shortage_reasons | 003 | department | nvarchar(10) | NOT NULL
master.shortage_reasons | 004 | color_token | nvarchar(20) | NOT NULL
master.shortage_reasons | 005 | lead_time_minutes | int | NOT NULL
master.shortage_reasons | 006 | is_plan_only | bit | NOT NULL
master.shortage_reasons | 007 | sort_order | int | NOT NULL
master.shortage_reasons | 008 | is_active | bit | NOT NULL | DEFAULT ((1))
master.stock_event_types | 001 | id | int | NOT NULL | IDENTITY
master.stock_event_types | 002 | code | varchar(40) | NOT NULL
master.stock_event_types | 003 | name_key | nvarchar(100) | NOT NULL
master.stock_event_types | 004 | subject_type | varchar(10) | NOT NULL
master.stock_event_types | 005 | group_code | varchar(20) | NOT NULL
master.stock_event_types | 006 | color_token | varchar(20) | NOT NULL
master.stock_event_types | 007 | icon | varchar(40) | NULL
master.stock_event_types | 008 | sort_order | int | NOT NULL | DEFAULT ((0))
master.stock_event_types | 009 | is_active | bit | NOT NULL | DEFAULT ((1))
master.user_roles | 001 | id | bigint | NOT NULL | IDENTITY
master.user_roles | 002 | user_id | bigint | NOT NULL
master.user_roles | 003 | role_id | bigint | NOT NULL
master.user_roles | 004 | created_at | datetime | NOT NULL | DEFAULT (sysutcdatetime())
master.user_roles | 005 | created_by | nvarchar(200) | NULL
master.users | 001 | id | bigint | NOT NULL | IDENTITY
master.users | 002 | full_name | nvarchar(200) | NOT NULL
master.users | 003 | email | nvarchar(200) | NULL
master.users | 004 | department | nvarchar(50) | NOT NULL
master.users | 005 | employee_code | nvarchar(50) | NOT NULL
master.users | 006 | password_hash | nvarchar(256) | NOT NULL
master.users | 007 | is_active | bit | NOT NULL | DEFAULT ((1))
master.users | 008 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.users | 009 | last_login_at | datetime2 | NULL
master.users | 010 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.users | 011 | created_by | nvarchar(50) | NULL
master.users | 012 | updated_at | datetime2 | NULL
master.users | 013 | updated_by | nvarchar(50) | NULL
master.warehouse_areas | 001 | id | bigint | NOT NULL | IDENTITY
master.warehouse_areas | 002 | area_code | nvarchar(50) | NOT NULL
master.warehouse_areas | 003 | area_name | nvarchar(200) | NOT NULL
master.warehouse_areas | 004 | cols | int | NOT NULL
master.warehouse_areas | 005 | rows | int | NOT NULL
master.warehouse_areas | 006 | cell_meters | decimal(5,3) | NOT NULL | DEFAULT ((0.2))
master.warehouse_areas | 007 | is_active | bit | NOT NULL | DEFAULT ((1))
master.warehouse_areas | 008 | is_deleted | bit | NOT NULL | DEFAULT ((0))
master.warehouse_areas | 009 | created_at | datetime2 | NOT NULL | DEFAULT (sysutcdatetime())
master.warehouse_areas | 010 | created_by | nvarchar(50) | NULL
master.warehouse_areas | 011 | updated_at | datetime2 | NULL
master.warehouse_areas | 012 | updated_by | nvarchar(50) | NULL
master.warehouse_areas | 013 | warehouse_id | bigint | NULL
master.warehouse_areas | 014 | map_type | nvarchar(20) | NOT NULL | DEFAULT (N'storing')
master.warehouses | 001 | id | bigint | NOT NULL | IDENTITY
master.warehouses | 002 | code | nvarchar(50) | NOT NULL
master.warehouses | 003 | name | nvarchar(200) | NOT NULL
master.warehouses | 004 | address | nvarchar(500) | NULL
master.warehouses | 005 | is_active | bit | NOT NULL | DEFAULT ((1))
master.warehouses | 006 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
master.warehouses | 007 | created_by | bigint | NULL
master.warehouses | 008 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
master.warehouses | 009 | updated_by | bigint | NULL
master.warehouses | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.balance_docs | 001 | id | bigint | NOT NULL | IDENTITY
wms.balance_docs | 002 | doc_no | nvarchar(50) | NOT NULL
wms.balance_docs | 003 | count_id | bigint | NOT NULL
wms.balance_docs | 004 | doc_status | nvarchar(20) | NOT NULL
wms.balance_docs | 005 | fa_ref | nvarchar(50) | NULL
wms.balance_docs | 006 | issued_at | datetime2 | NULL
wms.balance_docs | 007 | issued_by | nvarchar(200) | NULL
wms.balance_docs | 008 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.balance_docs | 009 | created_by | nvarchar(200) | NULL
wms.balance_docs | 010 | updated_at | datetime2 | NULL
wms.balance_docs | 011 | updated_by | nvarchar(200) | NULL
wms.balance_docs | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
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
wms.boxes | 017 | raw_payload_hash | binary(32) | NULL | COMPUTED
wms.boxes | 018 | weight | decimal(9,3) | NULL
wms.inventory_count_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.inventory_count_lines | 002 | count_id | bigint | NOT NULL
wms.inventory_count_lines | 003 | line_no | int | NOT NULL
wms.inventory_count_lines | 004 | product_id | bigint | NULL
wms.inventory_count_lines | 005 | locator_id | bigint | NOT NULL
wms.inventory_count_lines | 006 | lot_id | bigint | NULL
wms.inventory_count_lines | 007 | qty_system | int | NOT NULL | DEFAULT ((0))
wms.inventory_count_lines | 008 | qty_count | int | NULL
wms.inventory_count_lines | 010 | is_adjusted | bit | NOT NULL | DEFAULT ((0))
wms.inventory_count_lines | 011 | note | nvarchar(500) | NULL
wms.inventory_count_lines | 012 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_count_lines | 013 | created_by | bigint | NULL
wms.inventory_count_lines | 014 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_count_lines | 015 | updated_by | bigint | NULL
wms.inventory_count_lines | 016 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.inventory_count_lines | 017 | qty_diff | int | NULL | COMPUTED
wms.inventory_count_lines | 018 | resolution | nvarchar(20) | NULL
wms.inventory_count_lines | 019 | is_found | bit | NOT NULL | DEFAULT ((0))
wms.inventory_count_lines | 020 | system_locator_id | bigint | NULL
wms.inventory_count_lines | 021 | box_count_system | int | NULL
wms.inventory_count_lines | 022 | box_count_counted | int | NULL
wms.inventory_count_lines | 023 | standard_packing | int | NULL
wms.inventory_count_lines | 024 | is_required | bit | NOT NULL | DEFAULT ((1))
wms.inventory_counts | 001 | id | bigint | NOT NULL | IDENTITY
wms.inventory_counts | 002 | doc_no | nvarchar(50) | NOT NULL
wms.inventory_counts | 003 | warehouse_id | bigint | NOT NULL
wms.inventory_counts | 004 | count_date | date | NOT NULL
wms.inventory_counts | 005 | doc_status | nvarchar(20) | NOT NULL | DEFAULT ('draft')
wms.inventory_counts | 006 | description | nvarchar(max) | NULL
wms.inventory_counts | 007 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_counts | 008 | created_by | bigint | NULL
wms.inventory_counts | 009 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_counts | 010 | updated_by | bigint | NULL
wms.inventory_counts | 011 | confirmed_at | datetime2 | NULL
wms.inventory_counts | 012 | confirmed_by | bigint | NULL
wms.inventory_counts | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.inventory_counts | 014 | count_type | nvarchar(20) | NULL
wms.inventory_counts | 015 | source_ref | nvarchar(50) | NULL
wms.inventory_move_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.inventory_move_lines | 002 | move_id | bigint | NOT NULL
wms.inventory_move_lines | 003 | line_no | int | NOT NULL
wms.inventory_move_lines | 004 | product_id | bigint | NOT NULL
wms.inventory_move_lines | 005 | lot_id | bigint | NULL
wms.inventory_move_lines | 006 | from_locator_id | bigint | NOT NULL
wms.inventory_move_lines | 007 | to_locator_id | bigint | NOT NULL
wms.inventory_move_lines | 008 | qty | decimal(18,4) | NOT NULL
wms.inventory_move_lines | 009 | note | nvarchar(500) | NULL
wms.inventory_move_lines | 010 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_move_lines | 011 | created_by | bigint | NULL
wms.inventory_move_lines | 012 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_move_lines | 013 | updated_by | bigint | NULL
wms.inventory_move_lines | 014 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.inventory_moves | 001 | id | bigint | NOT NULL | IDENTITY
wms.inventory_moves | 002 | doc_no | nvarchar(50) | NOT NULL
wms.inventory_moves | 003 | move_date | date | NOT NULL
wms.inventory_moves | 004 | move_type | nvarchar(50) | NOT NULL | DEFAULT ('internal')
wms.inventory_moves | 005 | doc_status | nvarchar(20) | NOT NULL | DEFAULT ('draft')
wms.inventory_moves | 006 | description | nvarchar(max) | NULL
wms.inventory_moves | 007 | created_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_moves | 008 | created_by | bigint | NULL
wms.inventory_moves | 009 | updated_at | datetime2 | NOT NULL | DEFAULT (getdate())
wms.inventory_moves | 010 | updated_by | bigint | NULL
wms.inventory_moves | 011 | confirmed_at | datetime2 | NULL
wms.inventory_moves | 012 | confirmed_by | bigint | NULL
wms.inventory_moves | 013 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.ng_inspection_approvals | 001 | id | bigint | NOT NULL | IDENTITY
wms.ng_inspection_approvals | 002 | ng_id | bigint | NOT NULL
wms.ng_inspection_approvals | 003 | step | nvarchar(20) | NOT NULL
wms.ng_inspection_approvals | 004 | action | nvarchar(20) | NOT NULL
wms.ng_inspection_approvals | 005 | resolution | nvarchar(20) | NULL
wms.ng_inspection_approvals | 006 | comment | nvarchar(1000) | NULL
wms.ng_inspection_approvals | 007 | acted_by | nvarchar(100) | NULL
wms.ng_inspection_approvals | 008 | acted_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.ng_inspection_items | 001 | id | bigint | NOT NULL | IDENTITY
wms.ng_inspection_items | 002 | ng_id | bigint | NOT NULL
wms.ng_inspection_items | 003 | scope | nvarchar(10) | NOT NULL | DEFAULT (N'serial')
wms.ng_inspection_items | 004 | pallet_id | bigint | NULL
wms.ng_inspection_items | 005 | box_id | bigint | NULL
wms.ng_inspection_items | 006 | box_line_id | bigint | NULL
wms.ng_inspection_items | 007 | code | nvarchar(100) | NULL
wms.ng_inspection_items | 008 | qty_affected | int | NOT NULL | DEFAULT ((0))
wms.ng_inspection_items | 009 | note | nvarchar(500) | NULL
wms.ng_inspection_items | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.ng_inspection_items | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.ng_inspection_items | 012 | created_by | nvarchar(100) | NULL
wms.ng_inspection_photos | 001 | id | bigint | NOT NULL | IDENTITY
wms.ng_inspection_photos | 002 | ng_id | bigint | NOT NULL
wms.ng_inspection_photos | 003 | item_id | bigint | NULL
wms.ng_inspection_photos | 004 | file_path | nvarchar(400) | NOT NULL
wms.ng_inspection_photos | 005 | file_name | nvarchar(260) | NOT NULL
wms.ng_inspection_photos | 006 | content_type | nvarchar(100) | NULL
wms.ng_inspection_photos | 007 | size_bytes | bigint | NULL
wms.ng_inspection_photos | 008 | caption | nvarchar(300) | NULL
wms.ng_inspection_photos | 009 | sort_order | int | NOT NULL | DEFAULT ((0))
wms.ng_inspection_photos | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.ng_inspection_photos | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.ng_inspection_photos | 012 | created_by | nvarchar(100) | NULL
wms.ng_inspections | 001 | id | bigint | NOT NULL | IDENTITY
wms.ng_inspections | 002 | doc_no | nvarchar(30) | NOT NULL
wms.ng_inspections | 003 | lot_id | bigint | NULL
wms.ng_inspections | 004 | ng_type | nvarchar(30) | NOT NULL
wms.ng_inspections | 005 | description | nvarchar(1000) | NULL
wms.ng_inspections | 006 | discovered_at | datetime2 | NOT NULL
wms.ng_inspections | 007 | doc_status | nvarchar(30) | NOT NULL | DEFAULT (N'draft')
wms.ng_inspections | 008 | current_step | nvarchar(30) | NOT NULL | DEFAULT (N'created')
wms.ng_inspections | 009 | leader_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
wms.ng_inspections | 010 | leader_by | nvarchar(100) | NULL
wms.ng_inspections | 011 | leader_by_code | nvarchar(50) | NULL
wms.ng_inspections | 012 | leader_at | datetime2 | NULL
wms.ng_inspections | 013 | leader_comment | nvarchar(1000) | NULL
wms.ng_inspections | 014 | fa_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
wms.ng_inspections | 015 | fa_resolution | nvarchar(500) | NULL
wms.ng_inspections | 016 | fa_by | nvarchar(100) | NULL
wms.ng_inspections | 017 | fa_at | datetime2 | NULL
wms.ng_inspections | 018 | fa_comment | nvarchar(1000) | NULL
wms.ng_inspections | 019 | oqc_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
wms.ng_inspections | 020 | oqc_by | nvarchar(100) | NULL
wms.ng_inspections | 021 | oqc_at | datetime2 | NULL
wms.ng_inspections | 022 | oqc_comment | nvarchar(1000) | NULL
wms.ng_inspections | 023 | resolution | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
wms.ng_inspections | 024 | finalized_by | nvarchar(100) | NULL
wms.ng_inspections | 025 | finalized_at | datetime2 | NULL
wms.ng_inspections | 026 | final_comment | nvarchar(1000) | NULL
wms.ng_inspections | 027 | cancelled_by | nvarchar(100) | NULL
wms.ng_inspections | 028 | cancelled_at | datetime2 | NULL
wms.ng_inspections | 029 | cancel_reason | nvarchar(500) | NULL
wms.ng_inspections | 030 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.ng_inspections | 031 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.ng_inspections | 032 | created_by | nvarchar(100) | NULL
wms.ng_inspections | 033 | updated_at | datetime2 | NULL
wms.ng_inspections | 034 | updated_by | nvarchar(100) | NULL
wms.ng_inspections | 035 | fa_result | nvarchar(20) | NULL
wms.ng_inspections | 036 | review_round | int | NOT NULL | DEFAULT ((1))
wms.ng_inspections | 037 | pallet_status_before | nvarchar(30) | NULL
wms.pallet_list_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.pallet_list_lines | 002 | pallet_list_id | bigint | NOT NULL
wms.pallet_list_lines | 003 | pallet_id | bigint | NOT NULL
wms.pallet_list_lines | 004 | tier | tinyint | NOT NULL
wms.pallet_list_lines | 005 | plan_pallet_code | nvarchar(10) | NULL
wms.pallet_list_lines | 006 | source | nvarchar(10) | NOT NULL | DEFAULT (N'pallet')
wms.pallet_list_lines | 007 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.pallet_list_lines | 008 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.pallet_list_lines | 009 | created_by | nvarchar(100) | NULL
wms.pallet_list_lines | 010 | deleted_at | datetime2 | NULL
wms.pallet_list_lines | 011 | deleted_by | nvarchar(100) | NULL
wms.pallet_lists | 001 | id | bigint | NOT NULL | IDENTITY
wms.pallet_lists | 002 | trip_id | bigint | NOT NULL
wms.pallet_lists | 003 | column_code | nvarchar(10) | NOT NULL
wms.pallet_lists | 004 | box_total | int | NULL
wms.pallet_lists | 005 | status | nvarchar(12) | NOT NULL | DEFAULT (N'open')
wms.pallet_lists | 006 | completed_at | datetime2 | NULL
wms.pallet_lists | 007 | completed_by | nvarchar(100) | NULL
wms.pallet_lists | 008 | stacked_at | datetime2 | NULL
wms.pallet_lists | 009 | stacked_by | nvarchar(100) | NULL
wms.pallet_lists | 010 | placed_at | datetime2 | NULL
wms.pallet_lists | 011 | placed_by | nvarchar(100) | NULL
wms.pallet_lists | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.pallet_lists | 013 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.pallet_lists | 014 | created_by | nvarchar(100) | NULL
wms.pallet_lists | 015 | deleted_at | datetime2 | NULL
wms.pallet_lists | 016 | deleted_by | nvarchar(100) | NULL
wms.pallet_lists | 017 | bottom_pallet_id | bigint | NULL
wms.pallet_lists | 018 | top_pallet_id | bigint | NULL
wms.pallets | 001 | id | bigint | NOT NULL | IDENTITY
wms.pallets | 002 | pallet_id | char(12) | NOT NULL
wms.pallets | 003 | category_id | int | NULL
wms.pallets | 004 | lot_type | nvarchar(20) | NOT NULL
wms.pallets | 005 | locator_id | bigint | NULL
wms.pallets | 006 | detail_level | nvarchar(20) | NOT NULL
wms.pallets | 007 | box_count | int | NULL
wms.pallets | 008 | inspection_status | nvarchar(20) | NOT NULL | DEFAULT ('not_required')
wms.pallets | 009 | is_urgent | bit | NOT NULL | DEFAULT ((0))
wms.pallets | 010 | production_date | date | NULL
wms.pallets | 011 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.pallets | 012 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.pallets | 013 | created_by | nvarchar(50) | NULL
wms.pallets | 014 | updated_at | datetime2 | NULL
wms.pallets | 015 | updated_by | nvarchar(50) | NULL
wms.pallets | 016 | model | nvarchar(50) | NULL
wms.pallets | 017 | stocky_code | nvarchar(50) | NULL
wms.pallets | 018 | even_lot | bit | NULL
wms.pallets | 019 | sap_status | tinyint | NOT NULL | DEFAULT ((0))
wms.pallets | 020 | sap_pushed_at | datetime2 | NULL
wms.pallets | 021 | disposition | nvarchar(20) | NULL
wms.pallets | 022 | stop_shipment | bit | NOT NULL | DEFAULT ((0))
wms.pallets | 023 | standard_packing | int | NULL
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
wms.production_plans | 002 | plant_code | nvarchar(20) | NOT NULL
wms.production_plans | 003 | model | nvarchar(50) | NOT NULL
wms.production_plans | 004 | order_no | nvarchar(30) | NULL
wms.production_plans | 005 | plan_date | date | NOT NULL
wms.production_plans | 006 | planned_qty | int | NOT NULL
wms.production_plans | 007 | produced_qty | int | NOT NULL | DEFAULT ((0))
wms.production_plans | 008 | status | nvarchar(20) | NOT NULL
wms.production_plans | 009 | synced_at | datetime2 | NULL
wms.return_back_deliveries | 001 | id | bigint | NOT NULL | IDENTITY
wms.return_back_deliveries | 002 | doc_id | bigint | NOT NULL
wms.return_back_deliveries | 003 | pallet_id | bigint | NULL
wms.return_back_deliveries | 004 | lot_no | nvarchar(30) | NOT NULL
wms.return_back_deliveries | 005 | serial_count | int | NOT NULL | DEFAULT ((0))
wms.return_back_deliveries | 006 | delivered_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_back_deliveries | 007 | delivered_by | nvarchar(100) | NULL
wms.return_back_deliveries | 008 | round | int | NOT NULL | DEFAULT ((1))
wms.return_back_deliveries | 009 | kind | nvarchar(10) | NOT NULL | DEFAULT (N'handover')
wms.return_back_deliveries | 010 | locator_code | nvarchar(50) | NULL
wms.return_back_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.return_back_lines | 002 | doc_id | bigint | NOT NULL
wms.return_back_lines | 003 | model | nvarchar(100) | NOT NULL
wms.return_back_lines | 004 | req_qty | int | NOT NULL
wms.return_back_lines | 005 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.return_back_lines | 006 | created_by | nvarchar(100) | NULL
wms.return_back_lines | 007 | updated_at | datetime2 | NULL
wms.return_back_lines | 008 | updated_by | nvarchar(100) | NULL
wms.return_back_lines | 009 | round | int | NOT NULL | DEFAULT ((1))
wms.return_back_rounds | 001 | id | bigint | NOT NULL | IDENTITY
wms.return_back_rounds | 002 | doc_id | bigint | NOT NULL
wms.return_back_rounds | 003 | round | int | NOT NULL
wms.return_back_rounds | 004 | asked_qty | int | NULL
wms.return_back_rounds | 005 | note | nvarchar(500) | NULL
wms.return_back_rounds | 006 | requested_by | nvarchar(100) | NULL
wms.return_back_rounds | 007 | requested_at | datetime2 | NULL
wms.return_back_rounds | 008 | fa_approved_by | nvarchar(100) | NULL
wms.return_back_rounds | 009 | fa_approved_at | datetime2 | NULL
wms.return_back_rounds | 010 | fa_comment | nvarchar(500) | NULL
wms.return_back_rounds | 011 | scs_approved_by | nvarchar(100) | NULL
wms.return_back_rounds | 012 | scs_approved_at | datetime2 | NULL
wms.return_back_rounds | 013 | scs_comment | nvarchar(500) | NULL
wms.return_back_rounds | 014 | delivered_by | nvarchar(100) | NULL
wms.return_back_rounds | 015 | delivered_at | datetime2 | NULL
wms.return_back_rounds | 016 | cancelled_by | nvarchar(100) | NULL
wms.return_back_rounds | 017 | cancelled_at | datetime2 | NULL
wms.return_back_rounds | 018 | cancel_reason | nvarchar(500) | NULL
wms.return_back_rounds | 019 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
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
wms.return_instructions | 019 | back_status | nvarchar(20) | NULL
wms.return_instructions | 020 | back_note | nvarchar(500) | NULL
wms.return_instructions | 021 | back_requested_by | nvarchar(100) | NULL
wms.return_instructions | 022 | back_requested_at | datetime2 | NULL
wms.return_instructions | 023 | back_approved_by | nvarchar(100) | NULL
wms.return_instructions | 024 | back_approved_at | datetime2 | NULL
wms.return_instructions | 025 | back_fa_comment | nvarchar(500) | NULL
wms.return_instructions | 026 | back_delivered_by | nvarchar(100) | NULL
wms.return_instructions | 027 | back_delivered_at | datetime2 | NULL
wms.return_instructions | 028 | back_scs_comment | nvarchar(500) | NULL
wms.return_instructions | 029 | back_cancelled_by | nvarchar(100) | NULL
wms.return_instructions | 030 | back_cancelled_at | datetime2 | NULL
wms.return_instructions | 031 | back_cancel_reason | nvarchar(500) | NULL
wms.return_instructions | 032 | back_scs_approved_by | nvarchar(100) | NULL
wms.return_instructions | 033 | back_scs_approved_at | datetime2 | NULL
wms.return_instructions | 034 | back_round | int | NOT NULL | DEFAULT ((0))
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
wms.sap_import_error_log | 001 | id | int | NOT NULL | IDENTITY
wms.sap_import_error_log | 002 | job_name | nvarchar(50) | NOT NULL
wms.sap_import_error_log | 003 | plant | nvarchar(10) | NOT NULL
wms.sap_import_error_log | 004 | source_file_name | nvarchar(255) | NOT NULL
wms.sap_import_error_log | 005 | material_number | nvarchar(50) | NULL
wms.sap_import_error_log | 006 | prod_ver | nvarchar(20) | NULL
wms.sap_import_error_log | 007 | posting_date | nvarchar(20) | NULL
wms.sap_import_error_log | 008 | quantity | nvarchar(20) | NULL
wms.sap_import_error_log | 009 | doc_header_text | nvarchar(255) | NULL
wms.sap_import_error_log | 010 | planned_order_receive_sloc | nvarchar(50) | NULL
wms.sap_import_error_log | 011 | comment | nvarchar(500) | NULL
wms.sap_import_error_log | 012 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.sap_import_error_log | 013 | created_at | datetime | NOT NULL | DEFAULT (getdate())
wms.sap_import_error_log | 014 | created_by | nvarchar(50) | NULL
wms.sap_import_error_log | 015 | updated_at | datetime | NULL
wms.sap_import_error_log | 016 | updated_by | nvarchar(50) | NULL
wms.sap_inbound_logs | 001 | id | bigint | NOT NULL | IDENTITY
wms.sap_inbound_logs | 002 | endpoint | nvarchar(200) | NOT NULL
wms.sap_inbound_logs | 003 | doc_no | nvarchar(60) | NULL
wms.sap_inbound_logs | 004 | si_no | nvarchar(30) | NULL
wms.sap_inbound_logs | 005 | request_body | nvarchar(max) | NULL
wms.sap_inbound_logs | 006 | http_status | int | NOT NULL
wms.sap_inbound_logs | 007 | result | nvarchar(20) | NOT NULL
wms.sap_inbound_logs | 008 | si_id | bigint | NULL
wms.sap_inbound_logs | 009 | error_message | nvarchar(2000) | NULL
wms.sap_inbound_logs | 010 | remote_ip | nvarchar(45) | NULL
wms.sap_inbound_logs | 011 | duration_ms | int | NOT NULL
wms.sap_inbound_logs | 012 | received_at | datetime2 | NOT NULL
wms.sap_inbound_logs | 013 | changed_by | nvarchar(100) | NULL
wms.sap_inbound_logs | 014 | change_summary | nvarchar(500) | NULL
wms.sap_inbound_logs | 015 | changes | nvarchar(max) | NULL
wms.shipment_instruction_boxes | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_instruction_boxes | 002 | line_id | bigint | NOT NULL
wms.shipment_instruction_boxes | 003 | si_pallet_id | bigint | NULL
wms.shipment_instruction_boxes | 004 | box_no | nvarchar(50) | NOT NULL
wms.shipment_instruction_boxes | 005 | box_id | bigint | NULL
wms.shipment_instruction_boxes | 006 | assign_source | nvarchar(12) | NOT NULL | DEFAULT (N'fifo')
wms.shipment_instruction_boxes | 007 | match_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
wms.shipment_instruction_boxes | 008 | matched_at | datetime2 | NULL
wms.shipment_instruction_boxes | 009 | picked_at | datetime2 | NULL
wms.shipment_instruction_boxes | 010 | picked_by | nvarchar(100) | NULL
wms.shipment_instruction_lines | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_instruction_lines | 002 | si_id | bigint | NOT NULL
wms.shipment_instruction_lines | 003 | line_no | int | NOT NULL
wms.shipment_instruction_lines | 004 | model | nvarchar(50) | NOT NULL
wms.shipment_instruction_lines | 005 | customer_material | nvarchar(50) | NULL
wms.shipment_instruction_lines | 006 | po_no | nvarchar(50) | NULL
wms.shipment_instruction_lines | 007 | packing_list_no | nvarchar(30) | NULL
wms.shipment_instruction_lines | 008 | packing_item_no | nvarchar(10) | NULL
wms.shipment_instruction_lines | 009 | invoice_no | nvarchar(30) | NULL
wms.shipment_instruction_lines | 010 | so_no | nvarchar(30) | NULL
wms.shipment_instruction_lines | 011 | so_item_no | nvarchar(10) | NULL
wms.shipment_instruction_lines | 012 | qty_required | int | NOT NULL
wms.shipment_instruction_lines | 013 | uom | nvarchar(10) | NULL
wms.shipment_instruction_lines | 014 | package_plt | int | NULL
wms.shipment_instruction_lines | 015 | package_ctn | int | NULL
wms.shipment_instruction_lines | 016 | volume_m3 | decimal(18,6) | NULL
wms.shipment_instruction_lines | 017 | weight_kg | decimal(18,4) | NULL
wms.shipment_instruction_lines | 018 | unit_price | decimal(18,4) | NULL
wms.shipment_instruction_lines | 019 | amount | decimal(18,4) | NULL
wms.shipment_instruction_lines | 020 | qty_delivered_erp | int | NULL
wms.shipment_instruction_lines | 021 | qty_cut | int | NULL
wms.shipment_instruction_lines | 022 | cut_by | nvarchar(100) | NULL
wms.shipment_instruction_lines | 023 | cut_at | datetime2 | NULL
wms.shipment_instruction_pallets | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_instruction_pallets | 002 | line_id | bigint | NOT NULL
wms.shipment_instruction_pallets | 003 | pallet_id | bigint | NOT NULL
wms.shipment_instruction_pallets | 004 | unit_type | nvarchar(10) | NOT NULL
wms.shipment_instruction_pallets | 005 | box_planned | int | NOT NULL
wms.shipment_instruction_pallets | 006 | qty_planned | int | NOT NULL
wms.shipment_instruction_pallets | 007 | to_locator_id | bigint | NULL
wms.shipment_instruction_pallets | 008 | assigned_to | nvarchar(100) | NULL
wms.shipment_instruction_pallets | 009 | pick_mode | nvarchar(12) | NOT NULL | DEFAULT (N'fifo')
wms.shipment_instruction_pallets | 010 | is_fifo | bit | NOT NULL | DEFAULT ((1))
wms.shipment_instruction_pallets | 011 | approved_by | nvarchar(100) | NULL
wms.shipment_instruction_pallets | 012 | approved_at | datetime2 | NULL
wms.shipment_instruction_pallets | 013 | shipment_status | nvarchar(20) | NOT NULL | DEFAULT (N'pending')
wms.shipment_instruction_pallets | 014 | picked_at | datetime2 | NULL
wms.shipment_instruction_pallets | 015 | picked_by | nvarchar(100) | NULL
wms.shipment_instruction_pallets | 016 | skip_reason | nvarchar(500) | NULL
wms.shipment_instruction_pallets | 017 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.shipment_instruction_pallets | 018 | created_by | nvarchar(100) | NULL
wms.shipment_instruction_shortages | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_instruction_shortages | 002 | line_id | bigint | NOT NULL
wms.shipment_instruction_shortages | 003 | reason_code | nvarchar(20) | NOT NULL
wms.shipment_instruction_shortages | 004 | qty_short | int | NOT NULL
wms.shipment_instruction_shortages | 005 | notified_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.shipment_instruction_shortages | 006 | due_at | datetime2 | NULL
wms.shipment_instruction_shortages | 007 | eta_at | datetime2 | NULL
wms.shipment_instruction_shortages | 008 | confirmed_by | nvarchar(100) | NULL
wms.shipment_instruction_shortages | 009 | confirmed_at | datetime2 | NULL
wms.shipment_instruction_shortages | 010 | reason | nvarchar(500) | NULL
wms.shipment_instructions | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_instructions | 002 | doc_no | nvarchar(60) | NOT NULL
wms.shipment_instructions | 003 | si_no | nvarchar(30) | NOT NULL
wms.shipment_instructions | 004 | revision | nvarchar(20) | NULL
wms.shipment_instructions | 005 | category | nvarchar(20) | NULL
wms.shipment_instructions | 006 | ship_mode | nvarchar(20) | NULL
wms.shipment_instructions | 007 | etd_date | date | NOT NULL
wms.shipment_instructions | 008 | eta_date | date | NULL
wms.shipment_instructions | 009 | vanning_date | date | NULL
wms.shipment_instructions | 010 | cut_off_at | datetime2 | NULL
wms.shipment_instructions | 011 | port_of_loading | nvarchar(50) | NULL
wms.shipment_instructions | 012 | port_of_discharge | nvarchar(50) | NULL
wms.shipment_instructions | 013 | country_code | nvarchar(50) | NULL
wms.shipment_instructions | 014 | forwarder_code | nvarchar(50) | NULL
wms.shipment_instructions | 015 | carrier_code | nvarchar(50) | NULL
wms.shipment_instructions | 016 | consignee_code | nvarchar(50) | NULL
wms.shipment_instructions | 017 | packing_type | nvarchar(50) | NULL
wms.shipment_instructions | 018 | is_white_film | bit | NULL
wms.shipment_instructions | 019 | is_case_mark | bit | NULL
wms.shipment_instructions | 020 | is_serial_required | bit | NULL
wms.shipment_instructions | 021 | pic_name | nvarchar(100) | NULL
wms.shipment_instructions | 022 | to_area_id | bigint | NULL
wms.shipment_instructions | 023 | doc_status | nvarchar(20) | NOT NULL | DEFAULT (N'draft')
wms.shipment_instructions | 024 | description | nvarchar(500) | NULL
wms.shipment_instructions | 025 | header_note | nvarchar(max) | NULL
wms.shipment_instructions | 026 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.shipment_instructions | 027 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.shipment_instructions | 028 | created_by | nvarchar(100) | NULL
wms.shipment_instructions | 029 | updated_at | datetime2 | NULL
wms.shipment_instructions | 030 | updated_by | nvarchar(100) | NULL
wms.shipment_instructions | 031 | row_version | timestamp | NOT NULL
wms.shipment_trip_inspections | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_trip_inspections | 002 | trip_id | bigint | NOT NULL
wms.shipment_trip_inspections | 003 | result | nvarchar(10) | NOT NULL
wms.shipment_trip_inspections | 004 | passed_conditions | nvarchar(200) | NULL
wms.shipment_trip_inspections | 005 | note | nvarchar(1000) | NULL
wms.shipment_trip_inspections | 006 | container_no | nvarchar(20) | NULL
wms.shipment_trip_inspections | 007 | inspected_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.shipment_trip_inspections | 008 | inspected_by | nvarchar(100) | NULL
wms.shipment_trip_photos | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_trip_photos | 002 | trip_id | bigint | NOT NULL
wms.shipment_trip_photos | 003 | item_key | nvarchar(40) | NOT NULL
wms.shipment_trip_photos | 004 | unit_no | int | NULL
wms.shipment_trip_photos | 005 | slot_no | int | NOT NULL | DEFAULT ((1))
wms.shipment_trip_photos | 006 | file_path | nvarchar(400) | NOT NULL
wms.shipment_trip_photos | 007 | file_name | nvarchar(200) | NOT NULL
wms.shipment_trip_photos | 008 | content_type | nvarchar(100) | NULL
wms.shipment_trip_photos | 009 | size_bytes | bigint | NULL
wms.shipment_trip_photos | 010 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.shipment_trip_photos | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.shipment_trip_photos | 012 | created_by | nvarchar(100) | NULL
wms.shipment_trip_photos | 013 | deleted_at | datetime2 | NULL
wms.shipment_trip_photos | 014 | deleted_by | nvarchar(100) | NULL
wms.shipment_trip_photos | 015 | pallet_id | bigint | NULL
wms.shipment_trip_sis | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_trip_sis | 002 | trip_id | bigint | NOT NULL
wms.shipment_trip_sis | 003 | si_id | bigint | NOT NULL
wms.shipment_trip_sis | 004 | plt_planned | int | NULL
wms.shipment_trip_sis | 005 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.shipment_trip_sis | 006 | created_by | nvarchar(100) | NULL
wms.shipment_trips | 001 | id | bigint | NOT NULL | IDENTITY
wms.shipment_trips | 002 | vehicle_type | nvarchar(10) | NOT NULL
wms.shipment_trips | 003 | plate_no | nvarchar(20) | NULL
wms.shipment_trips | 004 | container_no | nvarchar(20) | NULL
wms.shipment_trips | 005 | container_size | nvarchar(10) | NULL
wms.shipment_trips | 006 | seal_no | nvarchar(30) | NULL
wms.shipment_trips | 007 | driver_name | nvarchar(100) | NULL
wms.shipment_trips | 008 | driver_phone | nvarchar(20) | NULL
wms.shipment_trips | 009 | driver_id_type | nvarchar(10) | NULL
wms.shipment_trips | 010 | driver_id_no | nvarchar(20) | NULL
wms.shipment_trips | 011 | forwarder_code | nvarchar(50) | NULL
wms.shipment_trips | 012 | planned_arrival_at | datetime2 | NULL
wms.shipment_trips | 013 | status | nvarchar(20) | NOT NULL | DEFAULT (N'planned')
wms.shipment_trips | 014 | arrived_at | datetime2 | NULL
wms.shipment_trips | 015 | arrived_by | nvarchar(100) | NULL
wms.shipment_trips | 016 | sealed_at | datetime2 | NULL
wms.shipment_trips | 017 | sealed_by | nvarchar(100) | NULL
wms.shipment_trips | 018 | departed_at | datetime2 | NULL
wms.shipment_trips | 019 | departed_by | nvarchar(100) | NULL
wms.shipment_trips | 020 | cancelled_at | datetime2 | NULL
wms.shipment_trips | 021 | cancelled_by | nvarchar(100) | NULL
wms.shipment_trips | 022 | cancel_reason | nvarchar(400) | NULL
wms.shipment_trips | 023 | note | nvarchar(500) | NULL
wms.shipment_trips | 024 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.shipment_trips | 025 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.shipment_trips | 026 | created_by | nvarchar(100) | NULL
wms.shipment_trips | 027 | updated_at | datetime2 | NULL
wms.shipment_trips | 028 | updated_by | nvarchar(100) | NULL
wms.shipment_trips | 029 | row_version | timestamp | NOT NULL
wms.shipment_trips | 030 | driver_license_no | nvarchar(20) | NULL
wms.shipment_trips | 031 | trip_no | nvarchar(20) | NOT NULL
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
wms.stowage_columns | 001 | id | bigint | NOT NULL | IDENTITY
wms.stowage_columns | 002 | plan_id | bigint | NOT NULL
wms.stowage_columns | 003 | code | nvarchar(10) | NOT NULL
wms.stowage_columns | 004 | container_index | int | NULL
wms.stowage_columns | 005 | row_no | int | NULL
wms.stowage_columns | 006 | lane_no | tinyint | NULL
wms.stowage_columns | 007 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stowage_columns | 008 | created_by | nvarchar(100) | NULL
wms.stowage_columns | 009 | rotated | bit | NOT NULL | DEFAULT ((0))
wms.stowage_pallet_boxes | 001 | id | bigint | NOT NULL | IDENTITY
wms.stowage_pallet_boxes | 002 | plan_id | bigint | NOT NULL
wms.stowage_pallet_boxes | 003 | stowage_pallet_id | bigint | NOT NULL
wms.stowage_pallet_boxes | 004 | si_box_id | bigint | NULL
wms.stowage_pallet_boxes | 005 | si_line_id | bigint | NULL
wms.stowage_pallet_boxes | 006 | carton_seq | int | NULL
wms.stowage_pallet_boxes | 007 | pos_x | decimal(7,1) | NULL
wms.stowage_pallet_boxes | 008 | pos_y | decimal(7,1) | NULL
wms.stowage_pallet_boxes | 009 | pos_z | decimal(7,1) | NULL
wms.stowage_pallet_boxes | 010 | dim_l | decimal(7,1) | NULL
wms.stowage_pallet_boxes | 011 | dim_w | decimal(7,1) | NULL
wms.stowage_pallet_boxes | 012 | dim_h | decimal(7,1) | NULL
wms.stowage_pallets | 001 | id | bigint | NOT NULL | IDENTITY
wms.stowage_pallets | 002 | plan_id | bigint | NOT NULL
wms.stowage_pallets | 003 | column_id | bigint | NOT NULL
wms.stowage_pallets | 004 | tier | tinyint | NOT NULL
wms.stowage_pallets | 005 | code | nvarchar(10) | NOT NULL
wms.stowage_pallets | 006 | si_id | bigint | NOT NULL
wms.stowage_pallets | 007 | pallet_size | nvarchar(10) | NOT NULL | DEFAULT (N'S1210')
wms.stowage_pallets | 008 | length_cm | decimal(6,1) | NOT NULL | DEFAULT ((120))
wms.stowage_pallets | 009 | width_cm | decimal(6,1) | NOT NULL | DEFAULT ((100))
wms.stowage_pallets | 010 | wms_pallet_id | bigint | NULL
wms.stowage_pallets | 011 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stowage_pallets | 012 | created_by | nvarchar(100) | NULL
wms.stowage_plan_containers | 001 | id | bigint | NOT NULL | IDENTITY
wms.stowage_plan_containers | 002 | plan_id | bigint | NOT NULL
wms.stowage_plan_containers | 003 | container_index | int | NOT NULL
wms.stowage_plan_containers | 004 | trip_id | bigint | NULL
wms.stowage_plan_containers | 005 | unit_no | nvarchar(20) | NULL
wms.stowage_plan_containers | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stowage_plan_containers | 007 | created_by | nvarchar(100) | NULL
wms.stowage_plan_sis | 001 | id | bigint | NOT NULL | IDENTITY
wms.stowage_plan_sis | 002 | plan_id | bigint | NOT NULL
wms.stowage_plan_sis | 003 | si_id | bigint | NOT NULL
wms.stowage_plan_sis | 004 | color | char(7) | NULL
wms.stowage_plan_sis | 005 | sort_order | int | NOT NULL | DEFAULT ((0))
wms.stowage_plan_sis | 006 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stowage_plan_sis | 007 | created_by | nvarchar(100) | NULL
wms.stowage_plans | 001 | id | bigint | NOT NULL | IDENTITY
wms.stowage_plans | 002 | plan_no | nvarchar(30) | NOT NULL
wms.stowage_plans | 003 | unit_kind | nvarchar(10) | NOT NULL | DEFAULT (N'CONT')
wms.stowage_plans | 004 | ship_mode | nvarchar(10) | NOT NULL
wms.stowage_plans | 005 | container_type | nvarchar(20) | NOT NULL
wms.stowage_plans | 006 | forwarder_code | nvarchar(50) | NULL
wms.stowage_plans | 007 | vanning_date | date | NULL
wms.stowage_plans | 008 | etd_date | date | NULL
wms.stowage_plans | 009 | destination | nvarchar(100) | NULL
wms.stowage_plans | 010 | base_type | nvarchar(10) | NOT NULL | DEFAULT (N'no_base')
wms.stowage_plans | 011 | status | nvarchar(12) | NOT NULL | DEFAULT (N'not_started')
wms.stowage_plans | 012 | total_boxes | int | NOT NULL | DEFAULT ((0))
wms.stowage_plans | 013 | total_pallets | int | NOT NULL | DEFAULT ((0))
wms.stowage_plans | 014 | total_columns | int | NOT NULL | DEFAULT ((0))
wms.stowage_plans | 015 | placed_columns | int | NOT NULL | DEFAULT ((0))
wms.stowage_plans | 016 | total_weight_kg | decimal(12,3) | NULL
wms.stowage_plans | 017 | saved_at | datetime2 | NULL
wms.stowage_plans | 018 | saved_by | nvarchar(100) | NULL
wms.stowage_plans | 019 | note | nvarchar(500) | NULL
wms.stowage_plans | 020 | is_deleted | bit | NOT NULL | DEFAULT ((0))
wms.stowage_plans | 021 | created_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())
wms.stowage_plans | 022 | created_by | nvarchar(100) | NULL
wms.stowage_plans | 023 | updated_at | datetime2 | NULL
wms.stowage_plans | 024 | updated_by | nvarchar(100) | NULL
wms.stowage_plans | 025 | row_version | timestamp | NOT NULL
wms.sync_queue_dev | 001 | queue_id | bigint | NOT NULL | IDENTITY
wms.sync_queue_dev | 002 | table_name | varchar(10) | NOT NULL
wms.sync_queue_dev | 003 | row_id | bigint | NOT NULL
wms.sync_queue_dev | 004 | queued_at | datetime2 | NOT NULL | DEFAULT (sysdatetime())

 
===== 2. CHECK CONSTRAINTS =====
CHECKS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
master.email_config | CK_email_config_dept | ([department] IS NULL OR ([department]=N'FA' OR [department]=N'OQC' OR [department]=N'VP' OR [department]=N'SCS' OR [department]=N'SEC' OR [department]=N'IT'))
master.email_config | CK_email_config_mail | ([email] IS NULL OR [email] like N'%_@_%._%')
master.email_config | CK_email_config_target | ([user_id] IS NOT NULL AND [email] IS NULL OR [user_id] IS NULL AND [email] IS NOT NULL)
master.email_config | CK_email_config_type | ([recipient_type]=N'BCC' OR [recipient_type]=N'CC' OR [recipient_type]=N'TO')
master.email_event_subtypes | CK_email_sub_severity | ([severity]=N'info' OR [severity]=N'warning' OR [severity]=N'danger')
master.email_events | CK_email_events_module | ([module]=N'SHIP' OR [module]=N'RECEIVING' OR [module]=N'OQC' OR [module]=N'INVENTORY' OR [module]=N'SYSTEM')
master.locator_map | ck_map_parent | ([parent_type]=N'rack' OR [parent_type]=N'area')
master.locator_map | ck_map_target | ([target_type]=N'zone' OR [target_type]=N'locator' OR [target_type]=N'rack')
master.locator_map | ck_map_target_xor | ([target_type]=N'rack' AND [rack_id] IS NOT NULL AND [locator_id] IS NULL OR [target_type]=N'locator' AND [locator_id] IS NOT NULL AND [rack_id] IS NULL OR [target_type]=N'zone' AND [rack_id] IS NULL AND [locator_id
master.locators | ck_locators_new_level | ([rack_level] IS NULL OR ([rack_level]=N'B' OR [rack_level]=N'A'))
master.locators | ck_locators_new_rack_pos | ([rack_id] IS NULL OR [rack_row] IS NOT NULL AND [rack_col] IS NOT NULL)
master.models | CK_models_layer_count | ([layer_count] IS NULL OR [layer_count]>(0))
master.models | CK_models_layer_count_le_limit | ([layer_count] IS NULL OR [layer_limit] IS NULL OR [layer_count]<=[layer_limit])
master.models | CK_models_layer_limit | ([layer_limit] IS NULL OR [layer_limit]>(0))
master.models | CK_models_origin | ([origin] IS NULL OR ([origin]) collate Latin1_General_BIN2 like '[A-Z][A-Z]')
master.models | CK_models_stacking_length | ([stacking_length] IS NULL OR [stacking_length]>(0))
master.models | CK_models_stacking_width | ([stacking_width] IS NULL OR [stacking_width]>(0))
master.models | CK_models_suggest_rack_row | ([suggest_rack_row] IS NULL OR len([suggest_rack_row])>(0) AND NOT [suggest_rack_row] like '%[^1-4,]%' AND NOT [suggest_rack_row] like ',%' AND NOT [suggest_rack_row] like '%,' AND NOT [suggest_rack_row] like '%
master.racks | ck_racks_dims | ([rows]>(0) AND [cols]>(0))
master.shortage_reasons | CK_shortage_reasons_dept | ([department]=N'FA' OR [department]=N'OQC')
master.users | CK_users_department | ([department]='SCS' OR [department]='FA' OR [department]='OQC' OR [department]='SEC' OR [department]='IT')
master.warehouse_areas | ck_warehouse_areas_map_type | ([map_type]=N'vanning' OR [map_type]=N'receiving' OR [map_type]=N'storing')
wms.balance_docs | ck_balance_status | ([doc_status]=N'pending' OR [doc_status]=N'processing' OR [doc_status]=N'issued')
wms.box_lines | CK_box_lines_carton_qty | ([carton_qty] IS NULL OR [carton_qty]>(0))
wms.box_lines | CK_box_lines_qty | ([qty]>(0))
wms.box_lines | CK_box_lines_serial_qty | ([serial_no] IS NULL OR [qty]=(1))
wms.inventory_count_lines | ck_icl_resolution | ([resolution] IS NULL OR ([resolution]=N'count' OR [resolution]=N'system'))
wms.ng_inspection_approvals | ck_ngap_step | ([step]=N'finalize' OR [step]=N'oqc' OR [step]=N'fa_fix' OR [step]=N'fa' OR [step]=N'leader')
wms.ng_inspection_items | ck_ngit_scope | ([scope]=N'serial' OR [scope]=N'box' OR [scope]=N'pallet')
wms.ng_inspections | ck_ngi_doc_status | ([doc_status]=N'cancelled' OR [doc_status]=N'finalized' OR [doc_status]=N'ready_to_finalize' OR [doc_status]=N'in_review' OR [doc_status]=N'submitted' OR [doc_status]=N'draft')
wms.ng_inspections | ck_ngi_fa | ([fa_status]=N'approved' OR [fa_status]=N'pending')
wms.ng_inspections | ck_ngi_fa_result | ([fa_result] IS NULL OR ([fa_result]=N'ng' OR [fa_result]=N'ok'))
wms.ng_inspections | ck_ngi_leader | ([leader_status]=N'cancelled' OR [leader_status]=N'submitted' OR [leader_status]=N'pending')
wms.ng_inspections | ck_ngi_oqc | ([oqc_status]=N'ng' OR [oqc_status]=N'ok' OR [oqc_status]=N'skipped' OR [oqc_status]=N'pending')
wms.ng_inspections | ck_ngi_res | ([resolution]=N'scrap' OR [resolution]=N'return' OR [resolution]=N'accept' OR [resolution]=N'replace' OR [resolution]=N'pending')
wms.ng_inspections | ck_ngi_step | ([current_step]=N'done' OR [current_step]=N'scs_finalize' OR [current_step]=N'fa_fix' OR [current_step]=N'fa_confirm' OR [current_step]=N'oqc_confirm' OR [current_step]=N'created')
wms.pallet_list_lines | CK_pallet_list_lines_source | ([source]=N'stack' OR [source]=N'box' OR [source]=N'pallet' OR [source]=N'base')
wms.pallet_list_lines | CK_pallet_list_lines_tier | ([tier]=(2) OR [tier]=(1))
wms.pallet_lists | CK_pallet_lists_done | ([status]<>N'completed' OR [completed_at] IS NOT NULL)
wms.pallet_lists | CK_pallet_lists_placed | ([placed_at] IS NULL OR [stacked_at] IS NOT NULL)
wms.pallet_lists | CK_pallet_lists_status | ([status]=N'completed' OR [status]=N'open')
wms.pallets | CK_lots_box_count | ([detail_level]='box_count' AND [box_count]>=(1) OR [detail_level]<>'box_count')
wms.pallets | CK_lots_detail_level | ([detail_level]='box_count' OR [detail_level]='box_line' OR [detail_level]='serial')
wms.pallets | CK_lots_inspection | ([inspection_status]='inspection_exempt' OR [inspection_status]='ng' OR [inspection_status]='pass' OR [inspection_status]='pending_result' OR [inspection_status]='under_inspection' OR [inspection_status]='not_inspected')
wms.pallets | CK_lots_lot_no_fmt | ([pallet_id] like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
wms.pallets | ck_lots_stocky_code | ([lot_type]='stocky' AND [stocky_code] IS NOT NULL OR [lot_type]<>'stocky' AND [stocky_code] IS NULL)
wms.pallets | CK_lots_type | ([lot_type]='stocky' OR [lot_type]='pallet')
wms.pallets | CK_pallets_sap_status | ([sap_status]>=(0) AND [sap_status]<=(4))
wms.pallets | CK_pallets_sub_code | ([sub_code] IS NULL OR len([sub_code])>=(1) AND NOT [sub_code] like '%[^A-Z]%')
wms.part_card_lineage | CK_part_card_lineage_action | ([action]='merge' OR [action]='split' OR [action]='edit')
wms.production_plans | CK_production_plans_status | ([status]=N'planned' OR [status]=N'released' OR [status]=N'producing' OR [status]=N'done')
wms.return_back_deliveries | ck_rbd_kind | ([kind]=N'pickup' OR [kind]=N'handover')
wms.return_back_lines | ck_rbl_qty | ([req_qty]>(0))
wms.return_back_rounds | ck_rbr_round | ([round]>(0))
wms.return_instruction_lines | ck_ri_lines_qty | ([qty]>(0))
wms.return_instruction_serials | ck_ris_status | ([status]=N'ng' OR [status]=N'shipped' OR [status]=N'returned' OR [status]=N'at_fa' OR [status]=N'received')
wms.return_instructions | ck_return_instructions_goods_type | ([goods_type]=N'refurbish' OR [goods_type]=N'rework')
wms.return_instructions | ck_return_instructions_status | ([doc_status]=N'cancelled' OR [doc_status]=N'completed' OR [doc_status]=N'open')
wms.return_instructions | ck_ri_back_status | ([back_status] IS NULL OR ([back_status]=N'cancelled' OR [back_status]=N'delivered' OR [back_status]=N'scs_approved' OR [back_status]=N'fa_approved' OR [back_status]=N'fa_requested'))
wms.return_serial_mismatches | ck_rsm_reason | ([reason]=N'other_doc' OR [reason]=N'wrong_status' OR [reason]=N'not_in_doc')
wms.shipment_instruction_boxes | CK_si_boxes_match | ([match_status]=N'pending' OR [match_status]=N'matched' OR [match_status]=N'not_found' OR [match_status]=N'ambiguous' OR [match_status]=N'taken')
wms.shipment_instruction_boxes | CK_si_boxes_picked | ([picked_at] IS NULL OR [box_id] IS NOT NULL AND [match_status]=N'matched' AND [picked_by] IS NOT NULL)
wms.shipment_instruction_boxes | CK_si_boxes_src | ([assign_source]=N'designated' OR [assign_source]=N'fifo')
wms.shipment_instruction_lines | CK_si_lines_cut | ([qty_cut] IS NULL AND [cut_at] IS NULL AND [cut_by] IS NULL OR [qty_cut]>(0) AND [qty_cut]<=[qty_required] AND [cut_at] IS NOT NULL AND [cut_by] IS NOT NULL)
wms.shipment_instruction_lines | CK_si_lines_qty | ([qty_required]>=(0))
wms.shipment_instruction_pallets | CK_si_pallets_done | ([shipment_status]=N'pending' AND [picked_at] IS NULL AND [skip_reason] IS NULL OR [shipment_status]=N'picked' AND [picked_at] IS NOT NULL AND [skip_reason] IS NULL OR [shipment_status]=N'skipped' AND
wms.shipment_instruction_pallets | CK_si_pallets_fifo | ([is_fifo]=(1) OR [approved_at] IS NOT NULL OR [shipment_status]<>N'picked')
wms.shipment_instruction_pallets | CK_si_pallets_mode | ([pick_mode]=N'pallet' OR [pick_mode]=N'fifo' OR [pick_mode]=N'designated')
wms.shipment_instruction_pallets | CK_si_pallets_mode_fifo | ([pick_mode]<>N'designated' OR [is_fifo]=(0))
wms.shipment_instruction_pallets | CK_si_pallets_qty | ([box_planned]>(0) AND [qty_planned]>(0))
wms.shipment_instruction_pallets | CK_si_pallets_status | ([shipment_status]=N'pending' OR [shipment_status]=N'picked' OR [shipment_status]=N'skipped')
wms.shipment_instruction_pallets | CK_si_pallets_unit | ([unit_type]=N'pallet' OR [unit_type]=N'box')
wms.shipment_instruction_shortages | CK_si_shortages_qty | ([qty_short]>(0))
wms.shipment_instructions | CK_si_note | ([header_note] IS NULL OR isjson([header_note])=(1))
wms.shipment_instructions | CK_si_status | ([doc_status]=N'cancelled' OR [doc_status]=N'completed' OR [doc_status]=N'picking' OR [doc_status]=N'allocated' OR [doc_status]=N'draft')
wms.shipment_trip_inspections | CK_trip_inspections_result | ([result]=N'fail' OR [result]=N'pass')
wms.shipment_trip_photos | CK_trip_photos_slot | ([slot_no]>=(1))
wms.shipment_trip_photos | CK_trip_photos_unit | ([unit_no] IS NULL OR [unit_no]>=(1))
wms.shipment_trip_sis | CK_trip_sis_plt | ([plt_planned] IS NULL OR [plt_planned]>(0))
wms.shipment_trips | CK_trips_driver_id_type | ([driver_id_type] IS NULL OR ([driver_id_type]=N'gplx' OR [driver_id_type]=N'cccd'))
wms.shipment_trips | CK_trips_sealed_data | ([vehicle_type]<>N'container' OR NOT ([status]=N'departed' OR [status]=N'sealed') OR [container_no] IS NOT NULL AND [seal_no] IS NOT NULL)
wms.shipment_trips | CK_trips_status | ([status]=N'cancelled' OR [status]=N'departed' OR [status]=N'sealed' OR [status]=N'arrived' OR [status]=N'planned')
wms.shipment_trips | CK_trips_truck_no_container | ([vehicle_type]=N'container' OR [container_no] IS NULL AND [seal_no] IS NULL AND [sealed_at] IS NULL AND ([vehicle_type]=N'truck' OR [container_size] IS NULL))
wms.shipment_trips | CK_trips_vehicle_type | ([vehicle_type]=N'motorbike' OR [vehicle_type]=N'truck' OR [vehicle_type]=N'container')
wms.stock_events | CK_stock_events_payload | ([payload] IS NULL OR isjson([payload])=(1))
wms.stock_events | CK_stock_events_subject | (([subject_type]='box' OR [subject_type]='pallet') AND ([subject_type]<>'box' OR [box_id] IS NOT NULL) AND ([subject_type]<>'pallet' OR [pallet_id] IS NOT NULL))
wms.stocky_carts | ck_stc_status | ([status]=N'returned' OR [status]=N'in_warehouse')
wms.stowage_columns | CK_stw_columns_place | ([container_index] IS NULL AND [row_no] IS NULL AND [lane_no] IS NULL OR [container_index]>=(0) AND [row_no]>=(0) AND [lane_no] IS NOT NULL)
wms.stowage_pallet_boxes | CK_stw_boxes_source | ([si_box_id] IS NOT NULL AND [si_line_id] IS NULL AND [carton_seq] IS NULL OR [si_box_id] IS NULL AND [si_line_id] IS NOT NULL AND [carton_seq]>=(1))
wms.stowage_pallets | CK_stw_pallets_dims | ([length_cm]>(0) AND [width_cm]>(0))
wms.stowage_pallets | CK_stw_pallets_tier | ([tier]=(2) OR [tier]=(1))
wms.stowage_plan_containers | CK_stw_containers_index | ([container_index]>=(0))
wms.stowage_plan_sis | CK_stw_plan_sis_color | ([color] IS NULL OR [color] like '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]')
wms.stowage_plans | CK_stw_plans_base | ([base_type]=N'loose' OR [base_type]=N'no_base' OR [base_type]=N'paper' OR [base_type]=N'plastic' OR [base_type]=N'wood')
wms.stowage_plans | CK_stw_plans_counts | ([placed_columns]>=(0) AND [placed_columns]<=[total_columns])
wms.stowage_plans | CK_stw_plans_kind | ([unit_kind]=N'LOT' OR [unit_kind]=N'ULD' OR [unit_kind]=N'CONT')
wms.stowage_plans | CK_stw_plans_mode | ([ship_mode]=N'AIR' OR [ship_mode]=N'LCL' OR [ship_mode]=N'FCL')
wms.stowage_plans | CK_stw_plans_saved | ([status]<>N'saved' OR [saved_at] IS NOT NULL)
wms.stowage_plans | CK_stw_plans_status | ([status]=N'saved' OR [status]=N'draft' OR [status]=N'not_started')

 
===== 3. INDEXES =====
Msg 451, Level 16, State 1, Line 81
Cannot resolve collation conflict between "Latin1_General_CI_AS_KS_WS" and "SQL_Latin1_General_CP1_CI_AS" in add operator occurring in SELECT statement column 1.
 
===== 4. FOREIGN KEYS =====
Msg 451, Level 16, State 1, Line 132
Cannot resolve collation conflict between "Latin1_General_CI_AS_KS_WS" and "SQL_Latin1_General_CP1_CI_AS" in add operator occurring in SELECT statement column 1.
 
===== 5. PROGRAMMABILITY =====
Msg 451, Level 16, State 1, Line 149
Cannot resolve collation conflict between "Latin1_General_CI_AS_KS_WS" and "SQL_Latin1_General_CP1_CI_AS" in add operator occurring in SELECT statement column 1.
 
===== 6. ROW COUNTS =====
ROW_COUNTS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
wms.box_lines | 200736 dong
wms.stock_events | 75386 dong
wms.boxes | 52691 dong
wms.inventory_count_lines | 23636 dong
wms.stowage_pallet_boxes | 8373 dong
wms.part_cards | 7076 dong
wms.pallets | 4480 dong
wms.part_card_rows | 3210 dong
master.locators | 2027 dong
wms.shipment_instruction_lines | 1564 dong
master.models | 1176 dong
master.models_bak_20261012 | 1170 dong
master.locator_map | 1018 dong
wms.return_instruction_serials | 900 dong
wms.sync_queue_dev | 894 dong
master.role_permissions | 656 dong
wms.stowage_pallets | 399 dong
wms.sap_inbound_logs | 267 dong
wms.stowage_columns | 211 dong
wms.shipment_instructions | 184 dong
wms.part_card_lineage | 175 dong
master.permissions | 158 dong
wms.shipment_instruction_pallets | 73 dong
master.user_roles | 66 dong
master.users | 66 dong
wms.shipment_trip_sis | 54 dong
wms.shipment_trips | 54 dong
wms.shipment_trip_photos | 53 dong
wms.return_instruction_lines | 48 dong
master.stock_event_types | 44 dong
master.racks | 43 dong
master.pda_app_versions | 36 dong
wms.ng_inspection_approvals | 36 dong
master.email_event_subtypes | 36 dong
master.permission_screens | 34 dong
wms.ng_inspection_items | 28 dong
wms.return_back_lines | 27 dong
wms.inventory_counts | 24 dong
master.categories | 20 dong
wms.ng_inspection_photos | 19 dong
wms.shipment_instruction_boxes | 17 dong
wms.return_instructions | 16 dong
wms.stowage_plan_containers | 15 dong
wms.stowage_plan_sis | 15 dong
wms.stowage_plans | 15 dong
wms.pallet_list_lines | 13 dong
wms.ng_inspections | 12 dong
master.roles | 12 dong
master.warehouse_areas | 11 dong
wms.return_back_rounds | 10 dong
master.email_events | 10 dong
wms.return_back_deliveries | 9 dong
wms.stocky_carts | 9 dong
wms.shipment_trip_inspections | 8 dong
master.ng_types | 7 dong
master.permission_modules | 7 dong
master.shortage_reasons | 5 dong
master.warehouses | 4 dong
wms.pallet_lists | 4 dong
master.email_config | 3 dong
wms.return_serial_mismatches | 3 dong
master.api_keys | 2 dong
master.configs | 1 dong
wms.balance_docs | 0 dong
wms.inventory_move_lines | 0 dong
wms.inventory_moves | 0 dong
wms.production_plans | 0 dong
wms.sap_import_error_log | 0 dong
wms.shipment_instruction_shortages | 0 dong

 
===== HET =====

Completion time: 2026-12-02T14:32:43.9917276+07:00
