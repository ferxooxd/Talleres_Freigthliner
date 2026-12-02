import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/app_notification_model.dart';

class NotificationRepository {
  Future<List<AppNotificationModel>> getNotifications({
    int skip = 0,
    int limit = 50,
  }) async {
    try {
      final response = await apiClient.get(
        '/notifications/',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final List<dynamic> data = response.data ?? [];
      return data.map((e) => AppNotificationModel.fromJson(e)).toList();
    } catch (e) {
      throw _handleError(e, 'Error al obtener notificaciones');
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await apiClient.get('/notifications/unread-count');
      return (response.data?['count'] as num?)?.toInt() ?? 0;
    } catch (e) {
      throw _handleError(e, 'Error al obtener contador de notificaciones');
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await apiClient.patch('/notifications/$id/read');
    } catch (e) {
      throw _handleError(e, 'Error al marcar notificación como leída');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await apiClient.patch('/notifications/read-all');
    } catch (e) {
      throw _handleError(e, 'Error al marcar notificaciones como leídas');
    }
  }

  Exception _handleError(dynamic e, String defaultMessage) {
    if (e is DioException) {
      if (e.response?.data is Map<String, dynamic>) {
        return Exception(e.response?.data['detail'] ?? defaultMessage);
      }
      return Exception(defaultMessage);
    }
    return Exception(defaultMessage);
  }
}
