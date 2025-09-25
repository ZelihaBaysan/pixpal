import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for API client
/// This provider must be overridden with a proper implementation
final apiClientProvider = Provider<ApiClient>((ref) {
  throw UnimplementedError('ApiClient provider must be overridden');
});

/// API client for PixPal backend communication
/// 
/// This class handles all HTTP communication with the PixPal backend API.
/// 
/// Features:
/// - JWT authentication
/// - Automatic error handling
/// - Timeout management
/// - Request/response logging
class ApiClient {
  final Dio dio;

  /// Creates an ApiClient instance
  /// 
  /// [dio] - Dio HTTP client instance
  ApiClient(this.dio);

  void addAuthInterceptor({required void Function() onUnauthorized}) {
    dio.interceptors.clear();
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Add timeout to all requests
        options.connectTimeout = const Duration(seconds: 30);
        options.receiveTimeout = const Duration(seconds: 30);
        handler.next(options);
      },
      onError: (e, handler) {
        if (e.response?.statusCode == 401) {
          onUnauthorized();
        }
        // Map to a friendlier message without mutating final fields on DioException
        String? friendlyMessage;
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          friendlyMessage = 'Connection timeout. Please check your internet connection.';
        } else if (e.type == DioExceptionType.connectionError) {
          friendlyMessage = 'Unable to connect to server. Please try again later.';
        }

        if (friendlyMessage != null) {
          final wrapped = DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: e.type,
            error: e.error,
            message: friendlyMessage,
            stackTrace: e.stackTrace,
          );
          handler.next(wrapped);
        } else {
          handler.next(e);
        }
      },
    ));
  }

  Future<Response<dynamic>> createAiJob({required String type, Map<String, dynamic>? payload}) {
    return dio.post('/ai/jobs', data: {
      'type': type,
      'payload': payload ?? <String, dynamic>{},
    });
  }

  Future<Response<dynamic>> getAiJob(String jobId) {
    return dio.get('/ai/jobs/$jobId');
  }

  // Auth
  Future<Response<dynamic>> register({required String email, required String password}) {
    return dio.post('/auth/register', data: {'email': email, 'password': password});
  }

  Future<Response<dynamic>> login({required String email, required String password}) {
    return dio.post('/auth/login', data: {'email': email, 'password': password});
  }

  // Characters
  Future<Response<dynamic>> createCharacter({
    required Map<String, dynamic> payload,
  }) {
    return dio.post('/characters', data: payload);
  }

  Future<Response<dynamic>> getCharacter(int id) {
    return dio.get('/characters/$id');
  }

  // Chat
  Future<Response<dynamic>> sendChat({required Map<String, dynamic> payload}) {
    return dio.post('/chat/send', data: payload);
  }
  Future<Response<dynamic>> performActivity({required Map<String, dynamic> payload}) {
    return dio.post('/activities/perform', data: payload);
  }

  // Games
  Future<Response<dynamic>> syncGameState({required int characterId, required int hp, required int energy}) {
    return dio.post('/games/state', data: {'character_id': characterId, 'hp': hp, 'energy': energy});
  }

  Future<Response<dynamic>> doGameAction({required int characterId, required String action}) {
    return dio.post('/games/actions', data: {'character_id': characterId, 'action': action});
  }

  // Store
  Future<Response<dynamic>> listStoreItems() {
    return dio.get('/store/items');
  }

  Future<Response<dynamic>> verifyPurchase({required String platform, required String receipt, required String itemId}) {
    return dio.post('/store/purchase/verify', data: {'platform': platform, 'receipt': receipt, 'item_id': itemId});
  }

  // Storage
  Future<Response<dynamic>> presignPut({required String bucket, required String objectName, int expires = 3600}) {
    return dio.post('/storage/presign/put', data: {
      'bucket': bucket,
      'object_name': objectName,
      'expires': expires,
    });
  }

  Future<Response<dynamic>> presignGet({required String bucket, required String objectName, int expires = 3600}) {
    return dio.post('/storage/presign/get', data: {
      'bucket': bucket,
      'object_name': objectName,
      'expires': expires,
    });
  }
}


