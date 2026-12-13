import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../models/models.dart';

enum SessionStatus { loading, offline, signedOut, signedIn }

/// Signed-in student, their API token and a "data changed" signal for screens.
class Session extends ChangeNotifier {
  Session({ApiClient? api}) : api = api ?? ApiClient() {
    this.api.onUnauthorized = _expire;
  }

  static const String _tokenKey = 'cholpon.token';

  final ApiClient api;

  /// Bumped after purchases, finished lessons or a new path so lists reload.
  final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

  SessionStatus _status = SessionStatus.loading;
  AppUser? _user;
  String? _restoreError;

  SessionStatus get status => _status;

  AppUser? get user => _user;

  String? get restoreError => _restoreError;

  static String get deviceName => kIsWeb ? 'web' : defaultTargetPlatform.name;

  void touchData() => dataVersion.value++;

  Future<void> restore() async {
    _restoreError = null;
    _setStatus(SessionStatus.loading);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) {
      _setStatus(SessionStatus.signedOut);
      return;
    }

    api.token = token;
    try {
      _user = await _fetchMe();
      _setStatus(SessionStatus.signedIn);
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await _clear();
        _setStatus(SessionStatus.signedOut);
      } else {
        _restoreError = error.message;
        _setStatus(SessionStatus.offline);
      }
    }
  }

  Future<void> login({required String email, required String password}) async {
    final json = await api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
      'device_name': deviceName,
    });
    await _signIn(json as Json);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final json = await api.post('/auth/register', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
      'device_name': deviceName,
    });
    await _signIn(json as Json);
  }

  Future<void> logout() async {
    try {
      await api.post('/auth/logout');
    } on ApiException {
      // The token is dropped locally either way.
    }
    await _clear();
    _setStatus(SessionStatus.signedOut);
  }

  Future<void> refreshUser() async {
    _user = await _fetchMe();
    notifyListeners();
  }

  Future<void> updatePath({required int languageId, required int countryId, required int professionId}) async {
    final json = await api.put('/me/path', {
      'language_id': languageId,
      'country_id': countryId,
      'profession_id': professionId,
    });
    _user = AppUser.fromJson((json as Json)['data'] as Json);
    touchData();
    notifyListeners();
  }

  Future<AppUser> _fetchMe() async {
    final json = await api.get('/me');
    return AppUser.fromJson((json as Json)['data'] as Json);
  }

  Future<void> _signIn(Json json) async {
    final token = json['token'] as String;
    api.token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    _user = AppUser.fromJson(json['user'] as Json);
    _setStatus(SessionStatus.signedIn);
  }

  void _expire() {
    if (_status != SessionStatus.signedIn) return;
    _clear();
    _setStatus(SessionStatus.signedOut);
  }

  Future<void> _clear() async {
    api.token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  void _setStatus(SessionStatus status) {
    _status = status;
    notifyListeners();
  }

  @override
  void dispose() {
    dataVersion.dispose();
    super.dispose();
  }
}

class SessionScope extends InheritedNotifier<Session> {
  const SessionScope({super.key, required Session session, required super.child}) : super(notifier: session);

  /// With [listen] the caller rebuilds when the session changes.
  static Session of(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<SessionScope>()
        : context.getInheritedWidgetOfExactType<SessionScope>();
    assert(scope != null, 'SessionScope is missing above this widget.');
    return scope!.notifier!;
  }
}
