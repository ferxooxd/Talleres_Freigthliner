import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';

class ApiClient {
  // Para pruebas locales: flutter run --dart-define=API_URL=http://<IP-PC>:8000/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api.tfcentroautomotriz.com/api/v1',
  );

  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          // Manejo global de errores (opcional)
          return handler.next(e);
        },
      ),
    );
  }
}

// Instancia global
final apiClient = ApiClient().dio;

/// Extrae el mensaje 'detail' de una respuesta de error de forma segura.
/// Devuelve [fallback] si no hay respuesta, no es JSON o no tiene 'detail'.
String extractErrorDetail(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map<String, dynamic> && data['detail'] != null) {
    return data['detail'].toString();
  }
  return fallback;
}
