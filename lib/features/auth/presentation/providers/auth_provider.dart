import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Key SharedPreferences: dialog "Waspada Penipuan" sudah di-"Saya Mengerti".
const fraudAckKey = 'hamztech_demo_ack';

/// Aplikasi mobile khusus member; role staf (super_admin/admin/admin_ops/finance) ditolak.
bool isMemberRole(Object? role) => role == null || role == 'user';

class AuthState {
  final AuthStatus status;
  final String? phoneNumber;
  final String? email;
  final String? token;
  final String? name;
  final bool kycCompleted;
  final bool emailVerified;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.phoneNumber,
    this.email,
    this.token,
    this.name,
    this.kycCompleted = false,
    this.emailVerified = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? phoneNumber,
    String? email,
    String? token,
    String? name,
    bool? kycCompleted,
    bool? emailVerified,
  }) {
    return AuthState(
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      token: token ?? this.token,
      name: name ?? this.name,
      kycCompleted: kycCompleted ?? this.kycCompleted,
      emailVerified: emailVerified ?? this.emailVerified,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token != null && token.isNotEmpty) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        token: token,
        phoneNumber: prefs.getString('phone_number'),
        email: prefs.getString('email'),
        name: prefs.getString('user_name'),
        kycCompleted: prefs.getBool('kyc_completed') ?? false,
        emailVerified: prefs.getBool('email_verified') ?? false,
      );
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> setPhone(String phone) async {
    state = state.copyWith(phoneNumber: phone);
  }

  /// Login (dipakai flow phone+PIN lama maupun flow email+password baru).
  /// Isi salah satu dari [phone] atau [email] sesuai identitas yang dipakai user.
  Future<void> login(String token, {String? phone, String? email, String? name}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
    if (phone != null) await prefs.setString('phone_number', phone);
    if (email != null) await prefs.setString('email', email);
    if (name != null) await prefs.setString('user_name', name);
    state = state.copyWith(
      status: AuthStatus.authenticated,
      token: token,
      phoneNumber: phone ?? state.phoneNumber,
      email: email ?? state.email,
      name: name ?? state.name,
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Flag dialog waspada penipuan tetap disimpan: cukup sekali per instalasi.
    final fraudAck = prefs.getBool(fraudAckKey) ?? false;
    await prefs.clear();
    if (fraudAck) await prefs.setBool(fraudAckKey, true);
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Sinkronkan status KYC dari server (GET /me) — mis. setelah eKYC disetujui.
  Future<void> syncKyc(bool approved) async {
    if (approved == state.kycCompleted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kyc_completed', approved);
    state = state.copyWith(kycCompleted: approved);
  }

  Future<void> setKycCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kyc_completed', true);
    state = state.copyWith(kycCompleted: true);
  }

  Future<void> setEmailVerified() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('email_verified', true);
    state = state.copyWith(emailVerified: true);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
