
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/financial_providers.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/services/secure_storage_service.dart';

enum ChatRole { user, assistant }

class ChatMessage {
  final ChatRole role;
  final String text;
  final bool isThinking;

  const ChatMessage({
    required this.role,
    required this.text,
    this.isThinking = false,
  });
}

/// Chat controller: uses the on-device engine always, and enriches with the
/// backend when the user is signed in and online.
class ChatController extends StateNotifier<List<ChatMessage>> {
  ChatController(this._ref) : super(const []);

  final Ref _ref;

  Future<void> send(String text) async {
    state = [
      ...state,
      ChatMessage(role: ChatRole.user, text: text),
      const ChatMessage(role: ChatRole.assistant, text: '', isThinking: true),
    ];

    final answer = await _answer(text);

    state = [
      ...state.where((m) => !m.isThinking),
      ChatMessage(role: ChatRole.assistant, text: answer),
    ];
  }

  Future<String> _answer(String question) async {
    // 1. Try the backend when signed in and online.
    final token = await SecureStorageService().getAccessToken();
    if (token != null && token.isNotEmpty && ConnectivityService().isConnected) {
      try {
        final result = await ApiClient().post(
          ApiConfig.aiChatPath,
          body: {'question': question},
        );
        if (result is Map && result['answer'] is String) {
          return result['answer'] as String;
        }
      } catch (_) {
        // Fall through to local engine.
      }
    }

    // 2. Local engine - always available, grounded in local records.
    final contextAsync = _ref.read(financialContextProvider);
    final analysisAsync = _ref.read(financialAnalysisProvider);
    final context = contextAsync.value;
    final analysis = analysisAsync.value;
    if (context != null && analysis != null) {
      return _ref.read(localEngineProvider).answerQuestion(
            question,
            context,
            analysis,
          );
    }
    return 'I need a moment to load your financial data. Please try again.';
  }

  void clear() => state = const [];
}

final chatControllerProvider =
    StateNotifierProvider<ChatController, List<ChatMessage>>((ref) {
  return ChatController(ref);
});
