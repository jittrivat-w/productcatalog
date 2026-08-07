import 'package:dio/dio.dart';

/// App-level exception with a user-friendly [message], raised by the data
/// layer so upper layers never need to know about [DioException] directly.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  factory AppException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException('เชื่อมต่อกับเซิร์ฟเวอร์หมดเวลา กรุณาลองใหม่อีกครั้ง');
      case DioExceptionType.connectionError:
        return const AppException('ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้ กรุณาตรวจสอบการเชื่อมต่อ');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final serverMessage = data is Map ? data['message'] as String? : null;
        if (serverMessage != null && serverMessage.isNotEmpty) {
          return AppException(serverMessage);
        }
        if (status == 404) {
          return const AppException('ไม่พบข้อมูลที่ต้องการ');
        }
        return AppException('เกิดข้อผิดพลาดจากเซิร์ฟเวอร์ (รหัส $status)');
      case DioExceptionType.cancel:
        return const AppException('คำขอถูกยกเลิก');
      default:
        return const AppException('เกิดข้อผิดพลาดที่ไม่คาดคิด กรุณาลองใหม่อีกครั้ง');
    }
  }

  @override
  String toString() => message;
}
