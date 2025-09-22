import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';

class AiJobState {
  final String? jobId;
  final String status; // pending | processing | done | failed
  final Map<String, dynamic>? result;
  const AiJobState({this.jobId, required this.status, this.result});

  AiJobState copyWith({String? jobId, String? status, Map<String, dynamic>? result}) {
    return AiJobState(
      jobId: jobId ?? this.jobId,
      status: status ?? this.status,
      result: result ?? this.result,
    );
  }
}

class AiJobNotifier extends StateNotifier<AiJobState> {
  final ApiClient api;
  Timer? _timer;
  AiJobNotifier(this.api) : super(const AiJobState(status: 'idle'));

  Future<void> createAvatarJob(Map<String, dynamic> payload) async {
    final res = await api.createAiJob(type: 'avatar', payload: payload);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AiJobState(jobId: data['id'] as String?, status: data['status'] as String, result: data['result'] as Map<String, dynamic>?);
    if (state.status != 'done' && state.jobId != null) {
      _startPolling(state.jobId!);
    }
  }

  void _startPolling(String jobId) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final res = await api.getAiJob(jobId);
      final data = Map<String, dynamic>.from(res.data as Map);
      state = state.copyWith(status: data['status'] as String?, result: data['result'] as Map<String, dynamic>?);
      if (state.status == 'done' || state.status == 'failed') {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final aiJobProvider = StateNotifierProvider<AiJobNotifier, AiJobState>((ref) {
  // Expect an ApiClient provider elsewhere; for now, throw if missing to keep it minimal
  final api = ref.read(apiClientProvider);
  return AiJobNotifier(api);
});

final apiClientProvider = Provider<ApiClient>((ref) => throw UnimplementedError('Provide ApiClient via override in your App scope'));


