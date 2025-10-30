import 'package:flutter/material.dart' show debugPrint, immutable;
import 'package:flutter_application_1/constants.dart';
import 'package:flutter_application_1/models/usermodel.dart';
import 'package:flutter_application_1/screens/signup_screen.dart';
import 'package:flutter_riverpod/legacy.dart';

/// The state for authentication.
@immutable
abstract class AuthState {
  const AuthState();
}

/// Initial state, user is not authenticated.
class AuthStateUnauthenticated extends AuthState {
  const AuthStateUnauthenticated();
}

/// State while an auth operation (login/signup) is in progress.
class AuthStateLoading extends AuthState {
  const AuthStateLoading();
}

/// State when the user is successfully authenticated.
class AuthStateAuthenticated extends AuthState {
  final UserModel user;
  const AuthStateAuthenticated(this.user);
}

/// State when an auth operation fails.
class AuthStateError extends AuthState {
  final String message;
  const AuthStateError(this.message);
}

/// The [AuthNotifier] class manages the authentication state.
///
/// It uses a [StateNotifier] from Riverpod to expose the [AuthState].
/// This notifier would interact with Firebase Auth, an API, etc.
class AuthNotifier extends StateNotifier<AuthState> {
  // We start in the unauthenticated state.
  AuthNotifier() : super(const AuthStateUnauthenticated());

  /// Simulates a user login.
  Future<void> login(String email, String password) async {
    state = const AuthStateLoading();
    try {
      // --- SIMULATED API CALL ---
      await Future.delayed(const Duration(seconds: 1));

      // In a real app:
      // final userCredential = await _firebaseAuth.signInWithEmailAndPassword(...)
      // final userDoc = await _firestore.collection('users').doc(userCredential.user!.uid).get()
      // final userModel = _createUserModelFromDoc(userDoc);

      // --- MOCK USER ---
      // We'll just create a mock "Driver" user for demonstration.
      final mockUser = DriverModel(
        uid: 'mock-driver-uid-123',
        name: 'Mock Driver',
        email: email,
        mobile: '1234567890',
        licenceNumber: 'DL12345XYZ',
        licenceFileUrl: 'https://example.com/licence.pdf',
        profileImageUrl: 'https://placehold.co/400x400/bluegrey/white?text=MD',
      );

      state = AuthStateAuthenticated(mockUser);
    } catch (e) {
      state = AuthStateError(e.toString());
    }
  }

  /// Simulates a user signup.
  /// This is where the complex logic for different roles happens.
  Future<void> signUp({
    required UserRole role,
    required String name,
    required String email,
    required String mobile,
    required String password,
    // Role-specific data
    String? licenceNumber,
    String? licenceFile, // This would be a File or Uint8List
    int? vehicleCount,
    List<VehicleFormState>? vehicleForms, // Data from dynamic forms
  }) async {
    state = const AuthStateLoading();
    try {
      // --- SIMULATED API CALL ---
      await Future.delayed(const Duration(seconds: 2));
      debugPrint('Signing up user with role: $role');

      // In a real app:
      // 1. Create user in Firebase Auth
      // final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(...)
      // final uid = userCredential.user!.uid;
      const uid = 'mock-new-user-uid-456';

      // 2. Upload files (licence, vehicle images) to Cloud Storage
      //    This would be a complex, parallel operation.
      //    We'll just create mock URLs.

      // 3. Create the user model based on role
      UserModel newUser;
      switch (role) {
        case UserRole.customer:
          newUser = CustomerModel(
            uid: uid,
            name: name,
            email: email,
            mobile: mobile,
          );
          break;
        case UserRole.driver:
          // final licenceUrl = await _storageService.uploadFile(licenceFile, 'licences/$uid');
          const licenceUrl = 'https://example.com/licence.pdf';
          newUser = DriverModel(
            uid: uid,
            name: name,
            email: email,
            mobile: mobile,
            licenceNumber: licenceNumber!,
            licenceFileUrl: licenceUrl,
          );
          break;
        case UserRole.owner:
          List<VehicleModel> createdVehicles = [];
          if (vehicleForms != null) {
            for (var i = 0; i < vehicleForms.length; i++) {
              final form = vehicleForms[i];
              // final imgUrls = await _storageService.uploadFiles(form.images, 'vehicles/$uid/vehicle_$i');
              final mockVehicle = VehicleModel(
                vid: 'mock-vehicle-id-$i',
                ownerId: uid,
                registrationNumber: form.regNoController.text.isNotEmpty
                    ? form.regNoController.text
                    : 'MOCK-REG-$i',
                imageUrls: [
                  'https.placehold.co/600x400?text=Vehicle+$i+Img+1',
                  'https.placehold.co/600x400?text=Vehicle+$i+Img+2',
                  'https.placehold.co/600x400?text=Vehicle+$i+Img+3',
                ],
              );
              createdVehicles.add(mockVehicle);
              // In a real app, you'd also save this vehicle to a 'vehicles' collection.
            }
          }
          newUser = OwnerModel(
            uid: uid,
            name: name,
            email: email,
            mobile: mobile,
            vehicleCount: vehicleCount ?? 0,
            vehicles: createdVehicles,
          );
          break;
      }

      // 4. Save the user model to Firestore
      // await _firestore.collection('users').doc(uid).set(newUser.toJson());

      // 5. Set the new user as authenticated
      state = AuthStateAuthenticated(newUser);
    } catch (e) {
      debugPrint('Signup error: $e');
      state = AuthStateError(e.toString());
    }
  }

  /// Simulates user logout.
  Future<void> logout() async {
    // await _firebaseAuth.signOut();
    state = const AuthStateUnauthenticated();
  }
}

/// The global provider for our [AuthNotifier].
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
