import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/account.dart';

class StorageService {
  static const String _key = 'accounts';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveAccounts(List<Account> accounts) async {
    final jsonList = accounts.map((a) => a.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _storage.write(key: _key, value: jsonString);
  }

  Future<List<Account>> loadAccounts() async {
    final jsonString = await _storage.read(key: _key);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => Account.fromJson(json)).toList();
  }

  Future<void> addAccount(Account account) async {
    final accounts = await loadAccounts();
    accounts.add(account);
    await saveAccounts(accounts);
  }

  Future<void> deleteAccount(String id) async {
    final accounts = await loadAccounts();
    accounts.removeWhere((a) => a.id == id);
    await saveAccounts(accounts);
  }

  Future<void> updateAccount(Account account) async {
    final accounts = await loadAccounts();
    final index = accounts.indexWhere((a) => a.id == account.id);
    if (index != -1) {
      accounts[index] = account;
      await saveAccounts(accounts);
    }
  }
}