import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:base32/base32.dart';
import '../models/account.dart';
import '../utils/steam_totp.dart';

class TotpService {
  static String generateCode(Account account) {
    if (account.platform == PlatformType.steam) {
      return SteamTotp.generateCode(account.secret, account.period);
    } else {
      return _generateStandardCode(
        secret: account.secret,
        period: account.period,
        digits: account.digits,
        algorithm: account.algorithm,
      );
    }
  }

  static String _generateStandardCode({
    required String secret,
    required int period,
    required int digits,
    required String algorithm,
  }) {
    final key = base32.decode(secret.toUpperCase().replaceAll(' ', ''));
    final counter = DateTime.now().millisecondsSinceEpoch ~/ 1000 ~/ period;
    final counterBytes = _int64ToBytes(counter);
    final hmac = _hmac(key, counterBytes, algorithm);
    final offset = hmac[hmac.length - 1] & 0xf;
    final binary = ((hmac[offset] & 0x7f) << 24) |
        ((hmac[offset + 1] & 0xff) << 16) |
        ((hmac[offset + 2] & 0xff) << 8) |
        (hmac[offset + 3] & 0xff);
    final code = binary % pow(10, digits).toInt();
    return code.toString().padLeft(digits, '0');
  }

  static List<int> _int64ToBytes(int value) {
    final bytes = <int>[];
    for (int i = 7; i >= 0; i--) {
      bytes.add((value >> (8 * i)) & 0xff);
    }
    return bytes;
  }

  static List<int> _hmac(List<int> key, List<int> message, String algorithm) {
    Hmac hmac;
    switch (algorithm) {
      case 'SHA256':
        hmac = Hmac(sha256, key);
        break;
      case 'SHA512':
        hmac = Hmac(sha512, key);
        break;
      default:
        hmac = Hmac(sha1, key);
    }
    return hmac.convert(message).bytes;
  }

  // 当前步长剩余秒数
  static int remainingSeconds(int period) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return period - (now % period);
  }
}