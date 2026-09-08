import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/user.dart';

class UserService {

  Future<User> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'expiresInMins': 60,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final raw = jsonDecode(response.body) as Map<String, dynamic>;
        final user = User.fromJson(raw);
        await saveSession(user, raw);
        return user;
      }
    } catch (_) {

    }

    final localUser = await _findLocalAccount(username, password);
    if (localUser != null) {
      await saveSession(localUser, localUser.toJson());
      return localUser;
    }

    throw Exception('Login failed. Check your username and password.');
  }

  Future<User> registerLocal({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = _readLocalAccounts(prefs);

    final exists = accounts.any(
      (account) =>
          account['username']?.toString().toLowerCase() == username.toLowerCase(),
    );
    if (exists) {
      throw Exception('Username is already registered.');
    }

    final emailExists = accounts.any(
      (account) =>
          account['email']?.toString().toLowerCase() == email.toLowerCase(),
    );
    if (emailExists) {
      throw Exception('Email is already registered.');
    }

    // Use a negative local ID so it can never be confused with a DummyJSON ID.
    final id = -DateTime.now().millisecondsSinceEpoch;
    final user = User(
      id: id,
      username: username,
      email: email,
      firstName: firstName,
      lastName: lastName,
      image: '',
      gender: '',
    );

    accounts.add({
      ...user.toJson(),
      'password': password,
    });
    await prefs.setString(localAccountsKey, jsonEncode(accounts));
    return user;
  }

  Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(loggedInKey) ?? false;
    final raw = prefs.getString(userDataKey);
    if (!loggedIn || raw == null) return null;

    try {
      return User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<void> saveSession(User user, Map<String, dynamic> rawData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(loggedInKey, true);
    await prefs.setInt(userIdKey, user.id);
    await prefs.setString(userDataKey, jsonEncode(rawData));
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(loggedInKey, false);
    await prefs.remove(userIdKey);
    await prefs.remove(userDataKey);
  }

  Future<User> getUser(int id) async {
    if (id < 0) {
      final saved = await getSavedUser();
      if (saved != null && saved.id == id) return saved;
      throw Exception('Local user was not found.');
    }

    final response = await http.get(Uri.parse('$baseUrl/users/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load user.');
    }
    return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  List<Map<String, dynamic>> _readLocalAccounts(SharedPreferences prefs) {
    final raw = prefs.getString(localAccountsKey);
    if (raw == null) return [];

    try {
      final decoded = jsonDecode(raw) as List;
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<User?> _findLocalAccount(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = _readLocalAccounts(prefs);

    for (final account in accounts) {
      if (account['username']?.toString().toLowerCase() ==
              username.toLowerCase() &&
          account['password']?.toString() == password) {
        return User.fromJson(account);
      }
    }
    return null;
  }
}