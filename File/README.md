I/flutter (14309): ┌───────────────────────────────────────────────────────────────────────────────
I/flutter (14309): │ DioException [bad response]: This exception was thrown because the response has a status code of 404 and RequestOptions.validateStatus was configured to throw for this status code.
I/flutter (14309): │ The status code of 404 has the following meaning: "Client error - the request contains bad syntax or cannot be fulfilled"
I/flutter (14309): │ Read more about status codes at https://developer.mozilla.org/en-US/docs/Web/HTTP/Status
I/flutter (14309): │ In order to resolve this exception you typically have either to verify and fix your request code or you have to fix the server code.
I/flutter (14309): │ 
I/flutter (14309): ├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄
I/flutter (14309): │ #0   AppLogger.e (package:swms_finish_goods/core/logger/app_logger.dart:21:15)
I/flutter (14309): │ #1   CompactLogInterceptor.onError (package:swms_finish_goods/core/network/compact_log_interceptor.dart:36:12)
I/flutter (14309): │ #2   DioMixin.fetch.errorInterceptorWrapper.<anonymous closure>.handleError (package:dio/src/dio_mixin.dart:443:13)
I/flutter (14309): │ #3   new Future.<anonymous closure> (dart:async/future.dart:260:40)
I/flutter (14309): │ #4   Timer._createTimer.<anonymous closure> (dart:async-patch/timer_patch.dart:18:15)
I/flutter (14309): ├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄
I/flutter (14309): │ ⛔ X 404 GET http://10.92.184.242:7130/api/fa-back/waiting?page=1&size=200
I/flutter (14309): │ ⛔   type: DioExceptionType.badResponse
I/flutter (14309): │ ⛔   headers: {X-Client: PDA, content-type: application/json, Accept-Language: vi, Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIzIiwiaHR0cDovL3NjaGVtYXMueG1sc29hcC5vcmcvd3MvMjAwNS8wNS9pZGVudGl0eS9jbGFpbXMvbmFtZWlkZW50aWZpZXIiOiIzIiwiZW1wbG95ZWVfY29kZSI6IjIwMTU1OTUiLCJodHRwOi8vc2NoZW1hcy54bWxzb2FwLm9yZy93cy8yMDA1LzA1L2lkZW50aXR5L2NsYWltcy9uYW1lIjoiTMOqIFF1YW5nIFRydW5nIiwianRpIjoiNGViZTAxMjAtNmM5OC00NjM0LTg2NWUtMmI3NjgyMmVjZjE2IiwiZXhwIjoxNzk4MTk2MzMxLCJpc3MiOiJTV01TIiwiYXVkIjoiU1dNUyJ9.zsU1NprPDfbonRlT6TI6GfjTEVn-kaHKTD5tK5yKrtQ}
I/flutter (14309): │ ⛔   response: 
I/flutter (14309): └───────────────────────────────────────────────────────────────────────────────
I/flutter (14309): ┌───────────────────────────────────────────────────────────────────────────────
I/flutter (14309): │ #0   AppLogger.i (package:swms_finish_goods/core/logger/app_logger.dart:18:37)
I/flutter (14309): │ #1   CompactLogInterceptor.onRequest (package:swms_finish_goods/core/network/compact_log_interceptor.dart:12:12)
I/flutter (14309): ├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄
I/flutter (14309): │ 💡 → GET http://10.92.184.242:7130/api/fa-back/waiting?page=1&size=200
I/flutter (14309): │ 💡   headers: {X-Client: PDA, content-type: application/json}
I/flutter (14309): │ 💡   body: 
I/flutter (14309): └───────────────────────────────────────────────────────────────────────────────
I/flutter (14309): ┌───────────────────────────────────────────────────────────────────────────────
I/flutter (14309): │ DioException [bad response]: This exception was thrown because the response has a status code of 404 and RequestOptions.validateStatus was configured to throw for this status code.
I/flutter (14309): │ The status code of 404 has the following meaning: "Client error - the request contains bad syntax or cannot be fulfilled"
I/flutter (14309): │ Read more about status codes at https://developer.mozilla.org/en-US/docs/Web/HTTP/Status
I/flutter (14309): │ In order to resolve this exception you typically have either to verify and fix your request code or you have to fix the server code.
I/flutter (14309): │ 
I/flutter (14309): ├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄
I/flutter (14309): │ #0   AppLogger.e (package:swms_finish_goods/core/logger/app_logger.dart:21:15)
I/flutter (14309): │ #1   CompactLogInterceptor.onError (package:swms_finish_goods/core/network/compact_log_interceptor.dart:36:12)
I/flutter (14309): │ #2   DioMixin.fetch.errorInterceptorWrapper.<anonymous closure>.handleError (package:dio/src/dio_mixin.dart:443:13)
I/flutter (14309): │ #3   new Future.<anonymous closure> (dart:async/future.dart:260:40)
I/flutter (14309): │ #4   Timer._createTimer.<anonymous closure> (dart:async-patch/timer_patch.dart:18:15)
I/flutter (14309): ├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄
I/flutter (14309): │ ⛔ X 404 GET http://10.92.184.242:7130/api/fa-back/waiting?page=1&size=200
I/flutter (14309): │ ⛔   type: DioExceptionType.badResponse
I/flutter (14309): │ ⛔   headers: {X-Client: PDA, content-type: application/json, Accept-Language: vi, Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIzIiwiaHR0cDovL3NjaGVtYXMueG1sc29hcC5vcmcvd3MvMjAwNS8wNS9pZGVudGl0eS9jbGFpbXMvbmFtZWlkZW50aWZpZXIiOiIzIiwiZW1wbG95ZWVfY29kZSI6IjIwMTU1OTUiLCJodHRwOi8vc2NoZW1hcy54bWxzb2FwLm9yZy93cy8yMDA1LzA1L2lkZW50aXR5L2NsYWltcy9uYW1lIjoiTMOqIFF1YW5nIFRydW5nIiwianRpIjoiNGViZTAxMjAtNmM5OC00NjM0LTg2NWUtMmI3NjgyMmVjZjE2IiwiZXhwIjoxNzk4MTk2MzMxLCJpc3MiOiJTV01TIiwiYXVkIjoiU1dNUyJ9.zsU1NprPDfbonRlT6TI6GfjTEVn-kaHKTD5tK5yKrtQ}
I/flutter (14309): │ ⛔   response: 
I/flutter (14309): └───────────────────────────────────────────────────────────────────────────────
