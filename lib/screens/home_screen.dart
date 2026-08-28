import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/account.dart';
import '../screens/add_account_screen.dart';
import '../services/backup_service.dart';
import '../services/storage_service.dart';
import '../widgets/account_tile.dart';
import '../utils/otp_uri_parser.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  final BackupService _backupService = BackupService();
  List<Account> _accounts = [];
  Timer? _timer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadAccounts() async {
    try {
      final accounts = await _storage.loadAccounts();
      print('加载了 ${accounts.length} 个账户喵');
      if (mounted) {
        setState(() {
          _accounts = accounts;
          _isLoading = false;
        });
      }
    } catch (e, stack) {
      print('加载失败: $e\n$stack');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载数据失败喵: $e')),
        );
      }
    }
  }

  Future<void> _addAccount(Account account) async {
    await _storage.addAccount(account);
    await _loadAccounts();
  }

  Future<void> _deleteAccount(String id) async {
    await _storage.deleteAccount(id);
    await _loadAccounts();
  }

  Future<void> _openGithub() async {
    final Uri url = Uri.parse('https://github.com/Fuchimio/Meow_2FA_MGR');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  // ======================== 导出 / 导入 ========================
  Future<void> _showExportDialog() async {
    final passwordController = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('设置恢复密码喵'),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: '密码喵',
            hintText: '输入强密码喵',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('取消喵'),
          ),
          ElevatedButton(
            onPressed: () {
              final password = passwordController.text.trim();
              if (password.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('密码不能留空喵')),
                );
                return;
              }
              Navigator.pop(context, password);
            },
            child: const Text('导出喵'),
          ),
        ],
      ),
    ).then((password) async {
      if (password != null && password is String) {
        try {
          await _backupService.exportAccounts(password);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('导出成功喵')),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('导出失败喵: $e')),
          );
        }
      }
    });
  }

  Future<void> _showImportDialog() async {
    final passwordController = TextEditingController();
    final mergeMode = ValueNotifier<bool>(true);

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('导入备份喵'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: '密码喵',
                hintText: '没有加密就留空喵',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('选择导入模式喵'),
                const SizedBox(width: 16),
                Flexible(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: mergeMode,
                    builder: (context, value, _) {
                      return DropdownButton<bool>(
                        value: value,
                        items: const [
                          DropdownMenuItem(value: true, child: Text('追加模式喵(默认)')),
                          DropdownMenuItem(value: false, child: Text('覆写模式喵')),
                        ],
                        onChanged: (v) => mergeMode.value = v!,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('取消喵'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'password': passwordController.text.trim(),
                'merge': mergeMode.value,
              });
            },
            child: const Text('导入喵'),
          ),
        ],
      ),
    ).then((result) async {
      if (result == null) return;
      final password = result['password'] as String;
      final merge = result['merge'] as bool;

      try {
        final imported = await _backupService.importAccounts(password);
        if (imported.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('备份里没有验证器喵 (补豪，是空城计！)')),
          );
          return;
        }

        List<Account> finalList;
        if (merge) {
          final existingIds = _accounts.map((a) => a.id).toSet();
          final newAccounts = imported.where((a) => !existingIds.contains(a.id)).toList();
          finalList = [..._accounts, ...newAccounts];
        } else {
          finalList = imported;
        }

        await _storage.saveAccounts(finalList);
        await _loadAccounts();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导入了 ${imported.length} 个验证器喵')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导入失败喵: $e')),
        );
      }
    });
  }

  // ======================== 二维码扫描 ========================
  Future<void> _scanQRCodeFromHome() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            const Text('扫描二维码喵', style: TextStyle(color: Colors.white, fontSize: 20)),
            Expanded(
              child: MobileScanner(
                onDetect: (capture) {
                  final barcodes = capture.barcodes;
                  if (barcodes.isNotEmpty) {
                    final code = barcodes.first.rawValue;
                    if (code != null && code.startsWith('otpauth://')) {
                      Navigator.pop(context);
                      _handleOtpUri(code);
                    }
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('取消喵', style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        Navigator.pop(context);
                        _decodeImageFile(image.path);
                      }
                    },
                    child: const Text('从相册选择喵'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromHome() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      await _decodeImageFile(image.path);
    }
  }

  Future<void> _decodeImageFile(String path) async {
    final controller = MobileScannerController();
    try {
      final completer = Completer<BarcodeCapture>();
      final subscription = controller.barcodes.listen((capture) {
        if (!completer.isCompleted) completer.complete(capture);
      }, onError: (error) {
        if (!completer.isCompleted) completer.completeError(error);
      });
      await controller.analyzeImage(path);
      final capture = await completer.future;
      final barcodes = capture.barcodes;
      if (barcodes.isNotEmpty) {
        final code = barcodes.first.rawValue;
        if (code != null && code.startsWith('otpauth://')) {
          _handleOtpUri(code);
        } else {
          throw FormatException('无效的 OTP URI喵');
        }
      } else {
        throw FormatException('唔..没找到二维码喵');
      }
      await subscription.cancel();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('解析失败喵: $e')),
        );
      }
    } finally {
      controller.dispose();
    }
  }

  void _handleOtpUri(String uriString) {
    try {
      final data = OtpUriParser.parse(uriString);
      Navigator.push<Account>(
        context,
        MaterialPageRoute(
          builder: (_) => AddAccountScreen(
            initialName: data.name,
            initialSecret: data.secret,
            initialPlatform: data.platform,
            initialPeriod: data.period,
            initialDigits: data.digits,
            initialAlgorithm: data.algorithm,
          ),
        ),
      ).then((account) {
        if (account != null) _addAccount(account);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('无效的二维码喵: $e')),
        );
      }
    }
  }

  // ======================== build 方法 ========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('喵喵2FA'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'scan_qr':
                  _scanQRCodeFromHome();
                  break;
                case 'pick_image':
                  _pickImageFromHome();
                  break;
                case 'export':
                  _showExportDialog();
                  break;
                case 'import':
                  _showImportDialog();
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'scan_qr', child: Text('扫描二维码喵')),
              PopupMenuItem(value: 'pick_image', child: Text('选择图片喵')),
              PopupMenuItem(value: 'export', child: Text('导出备份喵')),
              PopupMenuItem(value: 'import', child: Text('恢复备份喵')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final account = await Navigator.push<Account>(
                context,
                MaterialPageRoute(builder: (_) => const AddAccountScreen()),
              );
              if (account != null) await _addAccount(account);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _accounts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.vpn_key_off, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              '还没有验证器喵 快去添加一个吧！',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _accounts.length,
                        itemBuilder: (context, index) {
                          try {
                            return AccountTile(
                              account: _accounts[index],
                              onDelete: () => _deleteAccount(_accounts[index].id),
                            );
                          } catch (e, stack) {
                            print('❌ AccountTile 渲染失败: $e\n$stack');
                            return ListTile(
                              title: Text('⚠️ ${_accounts[index].name} (渲染错误)'),
                              subtitle: Text(e.toString()),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _deleteAccount(_accounts[index].id),
                              ),
                            );
                          }
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Center(
              child: RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                  children: [
                    const TextSpan(text: 'Made by Fuchimio | '),
                    TextSpan(
                      text: 'Github Repo',
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = _openGithub,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}