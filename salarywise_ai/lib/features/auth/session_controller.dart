import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salarywise_ai/core/security/pin_service.dart';
import 'package:salarywise_ai/core/services/secure_storage_service.dart';

/// Persisted session state for routing decisions.
class SessionState {
  /// Whether the persisted state has been loaded.
  final bool initialized;

  /// Whether onboarding has been completed.
  final bool onboardingComplete;

  /// Whether the user is authenticated for this app launch.
  final bool authenticated;

  const SessionState({
    this.initialized = false,
    this.onboardingComplete = false,
    this.authenticated = false,
  });

  /// Alias: onboarding has been completed.
  bool get onboarded => onboardingComplete;

  /// Alias: the user is authenticated for this launch.
  bool get unlocked => authenticated;

  SessionState copyWith({
    bool? initialized,
    bool? onboardingComplete,
    bool? authenticated,
  }) {
    return SessionState(
      initialized: initialized ?? this.initialized,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      authenticated: authenticated ?? this.authenticated,
    );
  }
}

/// Loads and updates session state from secure storage.
class SessionController extends StateNotifier<SessionState> {
  SessionController() : super(const SessionState());

  final SecureStorageService _storage = SecureStorageService();
  final PinService _pinService = PinService();

  /// Read persisted state once at startup.
  Future<void> initialize() async {
    final onboardingComplete = await _storage.isOnboardingComplete();
    final hasPin = await _pinService.hasPin();
    state = SessionState(
      initialized: true,
      onboardingComplete: onboardingComplete,
      authenticated: !hasPin,
    );
  }

  /// Mark the user as authenticated (after PIN / biometric success).
  void authenticate() {
    state = state.copyWith(authenticated: true);
  }

  /// Alias used by the PIN screen.
  void unlock() => authenticate();

  /// Mark onboarding as complete.
  void completeOnboarding() {
    state = state.copyWith(onboardingComplete: true);
  }

  /// Alias used by the financial setup screen.
  void markOnboarded() => completeOnboarding();

  /// Sign out: clear authentication for this launch.
  void lock() {
    state = state.copyWith(authenticated: false);
  }

  /// Reset the session entirely (data deletion).
  void reset() {
    state = const SessionState(initialized: true);
  }
}

/// Global session provider.
final sessionProvider =
    StateNotifierProvider<SessionController, SessionState>((ref) {
  return SessionController();
});
