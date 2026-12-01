Microsoft.Data.SqlClient.SqlException
  HResult=0x80131904
  Message=Incorrect syntax near the keyword 'LineNo'.
Incorrect syntax near ','.
  Source=Core Microsoft SqlClient Data Provider
  StackTrace:
   at Microsoft.Data.SqlClient.SqlCommand.<>c.<ExecuteDbDataReaderAsync>b__195_0(Task`1 result)
   at System.Threading.Tasks.ContinuationResultTaskFromResultTask`2.InnerInvoke()
   at System.Threading.ExecutionContext.RunInternal(ExecutionContext executionContext, ContextCallback callback, Object state)
--- End of stack trace from previous location ---
   at System.Threading.ExecutionContext.RunInternal(ExecutionContext executionContext, ContextCallback callback, Object state)
   at System.Threading.Tasks.Task.ExecuteWithThreadLocal(Task& currentTaskSlot, Thread threadPoolThread)
--- End of stack trace from previous location ---
   at Dapper.SqlMapper.<QueryMultipleAsync>d__57.MoveNext()
   at Swms.FinishGoods.API.Features.Reports.DataAccess.StockCountReportRepository.<GetRowsAsync>d__3.MoveNext() in D:\SWMS_FinishGood\WEB_API\src\Swms.FinishGoods.API\Features\Reports\DataAccess\StockCountReportRepository.cs:line 108
   at Swms.FinishGoods.API.Features.Reports.Business.StockCountReportService.<BuildAsync>d__10.MoveNext() in D:\SWMS_FinishGood\WEB_API\src\Swms.FinishGoods.API\Features\Reports\Business\StockCountReportService.cs:line 89
   at Swms.FinishGoods.API.Features.Reports.Business.StockCountReportService.<MorningAsync>d__8.MoveNext() in D:\SWMS_FinishGood\WEB_API\src\Swms.FinishGoods.API\Features\Reports\Business\StockCountReportService.cs:line 63
   at Swms.FinishGoods.API.Features.Reports.Business.StockCountReportService.<BuildMorningMatrixAsync>d__4.MoveNext() in D:\SWMS_FinishGood\WEB_API\src\Swms.FinishGoods.API\Features\Reports\Business\StockCountReportService.cs:line 43
   at Swms.FinishGoods.API.Features.Reports.Api.StockCountReportController.<MorningPreview>d__2.MoveNext() in D:\SWMS_FinishGood\WEB_API\src\Swms.FinishGoods.API\Features\Reports\Api\StockCountReportController.cs:line 27
   at Microsoft.AspNetCore.Mvc.Infrastructure.ActionMethodExecutor.AwaitableObjectResultExecutor.<Execute>d__0.MoveNext()
   at System.Runtime.CompilerServices.ValueTaskAwaiter`1.GetResult()
   at Microsoft.AspNetCore.Mvc.Infrastructure.ControllerActionInvoker.<<InvokeActionMethodAsync>g__Awaited|12_0>d.MoveNext()
   at Microsoft.AspNetCore.Mvc.Infrastructure.ControllerActionInvoker.<<InvokeNextActionFilterAsync>g__Awaited|10_0>d.MoveNext()
