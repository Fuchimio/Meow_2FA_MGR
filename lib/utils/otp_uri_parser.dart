import 'package:flutter/material.dart';
import '../models/account.dart';

class OtpUriData {
  final String name;
  final String secret;
  final PlatformType platform;
  final int period;
  final int digits;
  final String algorithm;

  const OtpUriData({
    required this.name,
    required this.secret,
    required this.platform,
    required this.period,
    required this.digits,
    required this.algorithm,
  });
}

class OtpUriParser {
  static OtpUriData parse(String uriString) {
    final uri = Uri.parse(uriString);
    if (uri.scheme != 'otpauth') {
      throw FormatException('Invalid scheme: must be otpauth://');
    }
    final pathSegments = uri.pathSegments;
    if (pathSegments.length < 2) {
      throw FormatException('Invalid path, expected /totp/name or /steam/name');
    }
    final type = pathSegments[0].toLowerCase();
    final name = Uri.decodeComponent(pathSegments[1]);

    // 解析查询参数
    final secret = uri.queryParameters['secret'] ?? '';
    final algorithm = uri.queryParameters['algorithm']?.toUpperCase() ?? 'SHA1';
    final digits = int.tryParse(uri.queryParameters['digits'] ?? '') ?? 6;
    final period = int.tryParse(uri.queryParameters['period'] ?? '') ?? 30;
    final issuer = uri.queryParameters['issuer'] ?? '';

    // 确定平台
    PlatformType platform;
    if (type == 'steam') {
      platform = PlatformType.steam;
    } else {
      platform = _guessPlatform(issuer, name);
    }

    return OtpUriData(
      name: name,
      secret: secret,
      platform: platform,
      period: period,
      digits: (type == 'steam') ? 5 : digits,
      algorithm: (type == 'steam') ? 'SHA1' : algorithm,
    );
  }

  static PlatformType _guessPlatform(String issuer, String name) {
    final lower = (issuer + name).toLowerCase();
    if (lower.contains('google')) return PlatformType.google;
    if (lower.contains('microsoft') || lower.contains('outlook')) return PlatformType.microsoft;
    if (lower.contains('github')) return PlatformType.github;
    if (lower.contains('amazon')) return PlatformType.amazon;
    if (lower.contains('discord')) return PlatformType.discord;
    if (lower.contains('facebook')) return PlatformType.facebook;
    if (lower.contains('twitter')) return PlatformType.twitter;
    if (lower.contains('apple')) return PlatformType.apple;
    if (lower.contains('steam')) return PlatformType.steam;
    return PlatformType.other;
  }
}