import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/senior.dart';

// Firebase service provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// Auth state provider
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user,
    loading: () => null,
    error: (_, __) => null,
  );
});

// Senior profile provider
final seniorProfileProvider = StreamProvider<Senior?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.seniorStream(user.uid);
});

// Authentication controller
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(firebaseServiceProvider));
});

// Auth state enum
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final String? error;
  final String? verificationId;

  AuthState({
    required this.status,
    this.error,
    this.verificationId,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? error,
    String? verificationId,
  }) {
    return AuthState(
      status: status ?? this.status,
      error: error ?? this.error,
      verificationId: verificationId ?? this.verificationId,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final FirebaseService _firebaseService;

  AuthController(this._firebaseService) : super(AuthState(status: AuthStatus.initial));

  // Start phone verification
  Future<void> signInWithPhone(String phoneNumber) async {
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            state = state.copyWith(status: AuthStatus.authenticated);
          } catch (e) {
            state = state.copyWith(
              status: AuthStatus.error,
              error: 'Auto-verification failed: $e'
            );
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          state = state.copyWith(
            status: AuthStatus.error,
            error: 'Phone verification failed: ${e.message}'
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          state = state.copyWith(
            status: AuthStatus.unauthenticated,
            verificationId: verificationId,
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (state.verificationId == null) {
            state = state.copyWith(verificationId: verificationId);
          }
        },
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        error: 'Phone verification error: $e'
      );
    }
  }

  // Verify OTP
  Future<void> verifyOTP(String smsCode) async {
    if (state.verificationId == null) {
      state = state.copyWith(
        status: AuthStatus.error,
        error: 'Verification ID not found'
      );
      return;
    }

    state = state.copyWith(status: AuthStatus.loading);

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: state.verificationId!,
        smsCode: smsCode,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      state = state.copyWith(status: AuthStatus.authenticated);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        error: 'OTP verification failed: $e'
      );
    }
  }

  // Resend OTP
  Future<void> resendOTP(String phoneNumber) async {
    await signInWithPhone(phoneNumber);
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _firebaseService.signOut();
      state = state.copyWith(status: AuthStatus.unauthenticated);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        error: 'Sign out failed: $e'
      );
    }
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  // Reset state
  void reset() {
    state = AuthState(status: AuthStatus.initial);
  }
}