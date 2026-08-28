import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import '../models/account.dart';
import '../services/storage_service.dart';
import '../utils/crypto_utils.dart';

class BackupService {
  final StorageService _storage = StorageService();

  // 导出加密备份（需要密码）
  Future<void> exportAccounts(String password) async {
    try {
      final accounts = await _storage.loadAccounts();
      if (accounts.isEmpty) {
        throw Exception('No accounts to export.');
      }
      final jsonList = accounts.map((a) => a.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      // 加密
      final encrypted = CryptoUtils.encrypt(jsonString, password);
      // 保存文件
      String? outputPath = await FilePicker.saveFile(
        dialogTitle: 'Save Encrypted Backup',
        fileName: 'totp_backup_${DateTime.now().toIso8601String().substring(0,10)}.totpbackup',
        bytes: utf8.encode(encrypted),
      );
      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsString(encrypted);
      }
    } catch (e) {
      rethrow;
    }
  }

  // 导入加密备份（需要密码）
  Future<List<Account>> importAccounts(String password, {bool merge = true}) async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['totpbackup', 'json'], // 兼容旧版
      );
      if (result == null) return []; // 用户取消

      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      String decryptedJson;
      // 尝试解密
      try {
        decryptedJson = CryptoUtils.decrypt(content, password);
      } catch (_) {
        // 可能是未加密的旧版JSON，尝试直接解析
        // 如果失败，则抛出异常
        decryptedJson = content; // 尝试作为纯JSON
      }
      final jsonList = jsonDecode(decryptedJson) as List<dynamic>;
      final importedAccounts = jsonList.map((json) => Account.fromJson(json)).toList();
      if (importedAccounts.isEmpty) {
        throw Exception('Invalid backup file.');
      }
      return importedAccounts;
    } catch (e) {
      rethrow;
    }
  }
}