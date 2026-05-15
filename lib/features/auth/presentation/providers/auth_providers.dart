import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../main.dart' show firebaseInitialized;
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../../data/repositories/auth_repository_impl.dart';

// ── Repository ────────────────────────────────────────────────────────────────
// Guard: only instantiate FirebaseAuth.instance when Firebase is ready.
// If Firebase failed to init (e.g. placeholder credentials) we throw a
// descriptive error that surfaces nicely in the UI instead of a cryptic
// [core/no-app] crash.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!firebaseInitialized) {
    throw Exception(
      'Firebase is not configured.\n\n'
      'Please follow the README → "Firebase Setup" section to add your '
      'Firebase project credentials, then restart the app.',
    );
  }
  return AuthRepositoryImpl(
    firebaseAuth: FirebaseAuth.instance,
  );
});

// ── Auth state stream ─────────────────────────────────────────────────────────
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  // Propagates the exception from authRepositoryProvider as an AsyncError,
  // which the UI can display gracefully.
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value;
});

// ── Controller ────────────────────────────────────────────────────────────────
class AuthController extends StateNotifier<AsyncValue<void>> {
  final AuthRepository _authRepository;

  AuthController(this._authRepository) : super(const AsyncValue.data(null));

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authRepository.signInWithEmailAndPassword(email, password),
    );
  }

  Future<void> registerWithEmailAndPassword(
      String email, String password, String name) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authRepository.registerWithEmailAndPassword(email, password, name),
    );
  }

  Future<void> signInAsGuest() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authRepository.signInAsGuest(),
    );
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _authRepository.signOut());
  }

  Future<void> sendPasswordResetEmail(String email) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authRepository.sendPasswordResetEmail(email),
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  // This will throw if Firebase is not configured — the StateNotifier
  // creation itself will fail and Riverpod will propagate an AsyncError.
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthController(authRepository);
});
