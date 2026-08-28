import 'dart:async';          // 必须导入，提供 Completer
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/account.dart';
import '../utils/otp_uri_parser.dart';

class AddAccountScreen extends StatefulWidget {
  final String? initialName;
  final String? initialSecret;
  final PlatformType? initialPlatform;
  final int? initialPeriod;
  final int? initialDigits;
  final String? initialAlgorithm;

  const AddAccountScreen({
    super.key,
    this.initialName,
    this.initialSecret,
    this.initialPlatform,
    this.initialPeriod,
    this.initialDigits,
    this.initialAlgorithm,
  });

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _secretController;

  late PlatformType _selectedPlatform;
  late String _selectedAlgorithm;
  late int _period;
  late int _digits;

  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _secretController = TextEditingController(text: widget.initialSecret ?? '');
    _selectedPlatform = widget.initialPlatform ?? PlatformType.other;
    _selectedAlgorithm = widget.initialAlgorithm ?? 'SHA1';
    _period = widget.initialPeriod ?? 30;
    _digits = widget.initialDigits ?? 6;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  // ---------- 二维码扫描（相机） ----------
  Future<void> _scanQRCode() async {
    setState(() => _isScanning = true);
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
    setState(() => _isScanning = false);
  }

  Future<void> _pickImageFromGallery() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      await _decodeImageFile(image.path);
    }
  }

  // ---------- 修正后的图片解码（使用 analyzeImage） ----------
  Future<void> _decodeImageFile(String path) async {
    final controller = MobileScannerController();
    try {
      final completer = Completer<BarcodeCapture>();

      // 监听 barcodes 流
      final subscription = controller.barcodes.listen((capture) {
        if (!completer.isCompleted) {
          completer.complete(capture);
        }
      }, onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      });

      // 开始分析图片
      await controller.analyzeImage(path);

      // 等待结果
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('解析失败喵: $e')),
      );
    } finally {
      controller.dispose();
    }
  }

  void _handleOtpUri(String uriString) {
    try {
      final data = OtpUriParser.parse(uriString);
      setState(() {
        _nameController.text = data.name;
        _secretController.text = data.secret;
        _selectedPlatform = data.platform;
        _selectedAlgorithm = data.algorithm;
        _period = data.period;
        _digits = data.digits;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('二维码解析成功喵！')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法解析二维码喵: $e')),
      );
    }
  }

  // ---------- 表单提交 ----------
  void _submit() {
    if (_formKey.currentState!.validate()) {
      final account = Account(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        secret: _secretController.text.trim(),
        platform: _selectedPlatform,
        period: _period,
        digits: _digits,
        algorithm: _selectedAlgorithm,
      );
      Navigator.pop(context, account);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('添加验证器喵'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _isScanning ? null : _scanQRCode,
          ),
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: _pickImageFromGallery,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '给它取一个名字喵',
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                ),
                validator: (v) => v == null || v.isEmpty ? '名字不能为空喵！' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _secretController,
                decoration: const InputDecoration(
                  labelText: 'Base32格式的密钥喵(Secret)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                ),
                validator: (v) => v == null || v.isEmpty ? '密钥不能为空喵！' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PlatformType>(
                value: _selectedPlatform,
                decoration: const InputDecoration(
                  labelText: '是哪个平台的喵',
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                ),
                items: PlatformType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Row(
                      children: [
                        FaIcon(type.iconData, size: 20, color: Colors.grey.shade700),
                        const SizedBox(width: 8),
                        Text(type.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPlatform = value!;
                    if (_selectedPlatform == PlatformType.steam) {
                      _period = 30;
                      _digits = 5;
                      _selectedAlgorithm = 'SHA1';
                    } else {
                      _digits = 6;
                      _selectedAlgorithm = 'SHA1';
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedPlatform != PlatformType.steam)
                DropdownButtonFormField<String>(
                  value: _selectedAlgorithm,
                  decoration: const InputDecoration(
                    labelText: '算法喵',
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'SHA1', child: Text('SHA1')),
                    DropdownMenuItem(value: 'SHA256', child: Text('SHA256')),
                    DropdownMenuItem(value: 'SHA512', child: Text('SHA512')),
                  ],
                  onChanged: (v) => setState(() => _selectedAlgorithm = v!),
                ),
              if (_selectedPlatform != PlatformType.steam) const SizedBox(height: 16),
              TextFormField(
                initialValue: _period.toString(),
                decoration: const InputDecoration(
                  labelText: '步长喵(单位是秒喵)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) => _period = int.tryParse(v) ?? 30,
              ),
              const SizedBox(height: 16),
              if (_selectedPlatform != PlatformType.steam)
                TextFormField(
                  initialValue: _digits.toString(),
                  decoration: const InputDecoration(
                    labelText: '验证码位数喵',
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => _digits = int.tryParse(v) ?? 6,
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('添加喵！'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}