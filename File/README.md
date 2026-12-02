SchemaName                                                                                                                       ObjName
-------------------------------------------------------------------------------------------------------------------------------- --------------------------------------------------------------------------------------------------------------------------------
dbo                                                                                                                              GetKittingListDetailsNew5
dbo                                                                                                                              GetKittingListDetailsNew1s

(2 rows affected)

JobName                                                                                                                          step_id     step_name                                                                                                                        command                                                                                                                                                                                                                                                          freq_subday_interval active_start_time
-------------------------------------------------------------------------------------------------------------------------------- ----------- -------------------------------------------------------------------------------------------------------------------------------- ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- -------------------- -----------------
Auto_BackUp_90_Day                                                                                                               1           set_job                                                                                                                          exec Cut_Off_by_DAy_Job
'SWMS_DEV',
'SWMS',
'tblKittingCard',
'tblKittingCard',
'CreatedDate',
'90'

exec Cut_Off_by_DAy_Job
'SWMS_DEV',
'SWMS',
'tblKittingList',
'tblKittingList',
'CreatedDate',
'90'

exec Cut_Off_by_DAy_Job
'SWMS_DEV',
 0                    111000
auto_backup_autoplan                                                                                                             1           step1                                                                                                                            BACKUP DATABASE AutoPlanning TO DISK = '\\10.92.184.233\e\Backup\DBT\AutoPlanning.bak' WITH INIT                                                                                                                                                                 0                    190000
auto_backup_SWMS_DEV                                                                                                             1           step1                                                                                                                            BACKUP DATABASE SWMS_DEV TO DISK = '\\10.92.184.233\e\Backup\DBT\SWMS_DEV.bak' WITH INIT                                                                                                                                                                         0                    40000
auto_insert_con_rohs_IQC                                                                                                         1           step1_insert                                                                                                                     exec [Insert_IQC_TEMP_SAP]                                                                                                                                                                                                                                       0                    224000
auto_job_IQC                                                                                                                     1           step 1                                                                                                                           exec [Update_IQC_MCS_TEMP]                                                                                                                                                                                                                                       15                   0
backuplogautoplanning                                                                                                            1           step1                                                                                                                            USE AutoPlanning;
GO

EXEC dbo.sp_Maint_BackupLog
    @BackupDir = N'C:\backuplogautoplan',
    @RetentionDays = 7,
    @FullIfNoChain = 1;                                                                                                                0                    0
backuplogautoplanningtest                                                                                                        1           step1                                                                                                                            USE AutoPlanningTest;
GO

EXEC dbo.sp_Maint_BackupLog
    @BackupDir = N'C:\backuplogautoplantest',
    @RetentionDays = 7,
    @FullIfNoChain = 1;                                                                                                        0                    20000
backuplogautoplanPMD                                                                                                             1           step1                                                                                                                            USE AutoPlanningPMD;
GO

EXEC dbo.sp_Maint_BackupLog
    @BackupDir = N'C:\backuplogautoplanbackuplogautoplanPMD',
    @RetentionDays = 7,
    @FullIfNoChain = 1;                                                                                         0                    0
Create_allplant311_313_autosap                                                                                                   1           step1 all plant                                                                                                                  exec [Kitting311_313_FA_Insert_allPlant]                                                                                                                                                                                                                         1                    1500
Create_allplant314_autosap                                                                                                       1           auto all plant 314                                                                                                               exec [Kitting314_FA_Insert_allPlant]                                                                                                                                                                                                                             1                    4500
CreateVR01_AutoSAP                                                                                                               1           step1                                                                                                                            exec [Kitting311_313_FA_Insert_VR01]                                                                                                                                                                                                                             1                    0
CreateVR01_AutoSAP_314                                                                                                           1           step2                                                                                                                            exec [Kitting314_FA_Insert_VR01]                                                                                                                                                                                                                                 1                    3000
syspolicy_purge_history                                                                                                          1           Verify that automation is enabled.                                                                                               IF (msdb.dbo.fn_syspolicy_is_automation_enabled() != 1)
        BEGIN
            RAISERROR(34022, 16, 1)
        END                                                                                                                                         0                    20000
syspolicy_purge_history                                                                                                          2           Purge history.                                                                                                                   EXEC msdb.dbo.sp_syspolicy_purge_history                                                                                                                                                                                                                         0                    20000
syspolicy_purge_history                                                                                                          3           Erase Phantom System Health Records.                                                                                             if ('$(ESCAPE_SQUOTE(INST))' -eq 'MSSQLSERVER') {$a = '\DEFAULT'} ELSE {$a = ''};
(Get-Item SQLSERVER:\SQLPolicy\$(ESCAPE_NONE(SRVR))$a).EraseSystemHealthPhantomRecords()                                                                                      0                    20000

(15 rows affected)


Completion time: 2026-12-02T08:59:34.4076082+07:00
