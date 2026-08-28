import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/account.dart';
import '../services/totp_service.dart';

class AccountTile extends StatelessWidget {
  final Account account;
  final VoidCallback onDelete;

  const AccountTile({super.key, required this.account, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final code = TotpService.generateCode(account);
    final remaining = TotpService.remainingSeconds(account.period);
    final progress = remaining / account.period;
    final isSteam = account.platform == PlatformType.steam;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            // 平台图标
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: FaIcon(
                account.platform.iconData,
                color: Colors.grey.shade700,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // 名称 & 验证码
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        code,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: isSteam ? Colors.blueGrey.shade800 : Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isSteam ? 'Steam' : 'TOTP',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 倒计时圆环
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 4,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress < 0.2 ? Colors.red.shade400 : Colors.green.shade400,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // 删除按钮
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.grey.shade400, size: 20),
              onPressed: onDelete,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}