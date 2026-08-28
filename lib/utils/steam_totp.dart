import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:base32/base32.dart';

class SteamTotp {
  static const String _alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

  static String generateCode(String secret, int period) {
    final key = base32.decode(secret.toUpperCase().replaceAll(' ', ''));
    final counter = DateTime.now().millisecondsSinceEpoch ~/ 1000 ~/ period;
    final counterBytes = _int64ToBytes(counter);
    final hmac = Hmac(sha1, key).convert(counterBytes).bytes;
    final offset = hmac[19] & 0xf;
    final binary = ((hmac[offset] & 0x7f) << 24) |
        ((hmac[offset + 1] & 0xff) << 16) |
        ((hmac[offset + 2] & 0xff) << 8) |
        (hmac[offset + 3] & 0xff);

    var codeValue = binary;
    final codeChars = <String>[];
    for (int i = 0; i < 5; i++) {
      codeChars.add(_alphabet[codeValue % _alphabet.length]);
      codeValue ~/= _alphabet.length;
    }
    return codeChars.join();
  }

  static List<int> _int64ToBytes(int value) {
    final bytes = <int>[];
    for (int i = 7; i >= 0; i--) {
      bytes.add((value >> (8 * i)) & 0xff);
    }
    return bytes;
  }
}