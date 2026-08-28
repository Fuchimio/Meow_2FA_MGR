import 'dart:convert';
import 'package:encrypt/encrypt.dart';
import 'package:crypto/crypto.dart';

class CryptoUtils {
  // 加密：使用密码的SHA256哈希作为密钥，随机生成IV
  static String encrypt(String plaintext, String password) {
    final keyBytes = sha256.convert(utf8.encode(password)).bytes;
    final key = Key.fromBase64(base64Encode(keyBytes));
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(plaintext, iv: iv);
    return jsonEncode({
      'iv': base64Encode(iv.bytes),
      'cipher': encrypted.base64,
    });
  }

  // 解密：从加密JSON中提取IV和密文，使用同一密码解密
  static String decrypt(String encryptedJson, String password) {
    final map = jsonDecode(encryptedJson) as Map<String, dynamic>;
    final ivBytes = base64Decode(map['iv'] as String);
    final cipherBase64 = map['cipher'] as String;
    final keyBytes = sha256.convert(utf8.encode(password)).bytes;
    final key = Key.fromBase64(base64Encode(keyBytes));
    final iv = IV.fromBase64(base64Encode(ivBytes));
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final decrypted = encrypter.decrypt64(cipherBase64, iv: iv);
    return decrypted;
  }
}