import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:equatable/equatable.dart';

enum PlatformType {
  google,
  microsoft,
  steam,
  github,
  amazon,
  discord,
  facebook,
  twitter,
  apple,
  other,
}

extension PlatformTypeExtension on PlatformType {
  String get name {
    switch (this) {
      case PlatformType.google:
        return 'Google';
      case PlatformType.microsoft:
        return 'Microsoft';
      case PlatformType.steam:
        return 'Steam';
      case PlatformType.github:
        return 'GitHub';
      case PlatformType.amazon:
        return 'Amazon';
      case PlatformType.discord:
        return 'Discord';
      case PlatformType.facebook:
        return 'Facebook';
      case PlatformType.twitter:
        return 'Twitter';
      case PlatformType.apple:
        return 'Apple';
      case PlatformType.other:
        return 'Other';
    }
  }

  FaIconData get iconData {
    switch (this) {
      case PlatformType.google:
        return FontAwesomeIcons.google;
      case PlatformType.microsoft:
        return FontAwesomeIcons.microsoft;
      case PlatformType.steam:
        return FontAwesomeIcons.steam;
      case PlatformType.github:
        return FontAwesomeIcons.github;
      case PlatformType.amazon:
        return FontAwesomeIcons.amazon;
      case PlatformType.discord:
        return FontAwesomeIcons.discord;
      case PlatformType.facebook:
        return FontAwesomeIcons.facebook;
      case PlatformType.twitter:
        return FontAwesomeIcons.twitter;
      case PlatformType.apple:
        return FontAwesomeIcons.apple;
      case PlatformType.other:
        return FontAwesomeIcons.question;
    }
  }
}

class Account extends Equatable {
  final String id;
  final String name;
  final String secret;           // Base32 编码的密钥
  final PlatformType platform;
  final int period;              // 步长（秒），默认 30
  final int digits;             // 验证码位数，Steam 固定为 5
  final String algorithm;       // SHA1 / SHA256 / SHA512

  const Account({
    required this.id,
    required this.name,
    required this.secret,
    required this.platform,
    this.period = 30,
    this.digits = 6,
    this.algorithm = 'SHA1',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'secret': secret,
      'platform': platform.index,
      'period': period,
      'digits': digits,
      'algorithm': algorithm,
    };
  }

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'],
      name: json['name'],
      secret: json['secret'],
      platform: PlatformType.values[json['platform']],
      period: json['period'] ?? 30,
      digits: json['digits'] ?? 6,
      algorithm: json['algorithm'] ?? 'SHA1',
    );
  }

  @override
  List<Object?> get props => [id, name, secret, platform, period, digits, algorithm];
}