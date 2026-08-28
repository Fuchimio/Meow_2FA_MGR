# 喵喵2FA

⚠ 警告：项目尚在开发测试，未正式发布，可能会存在一些问题与安全漏洞

一个跨平台的两步验证管理器，支持 **标准 TOTP (RFC 6238)** 和 **Steam Guard** 的 5 位字母数字验证码。

---

## 功能特性

- 支持标准 TOTP (6位/8位，SHA1/SHA256/SHA512)
- 支持 **Steam Guard** (5位字母数字码)
- 内置多个平台图标 (Google, Microsoft, Steam, GitHub, Discord, ...)
- 自定义账户名称、步长 (period)、位数
- 实时动态验证码显示 + 倒计时圆环
- 数据加密存储 (`flutter_secure_storage`)
- 跨平台支持：Android、iOS、Windows、macOS、Linux、Web
- 支持导入导出
---

## 手动打包

### 1. 克隆项目
```bash
git clone https://github.com/Fuchimio/totp_mgr.git
cd totp_mgr
```

### 2. 获取依赖
```bash
flutter pub get
```

### 打包

### Android (APK / App Bundle)
```bash
flutter build apk --release
# 输出: build/app/outputs/apk/release/app-release.apk
```

### Windows (EXE)
```bash
flutter build windows --release
# 输出: build/windows/x64/runner/Release/
```

### macOS (APP)
```bash
flutter build macos --release
```

### iOS (IPA)
```bash
flutter build ipa --release
```

### Linux
```bash
flutter build linux --release
```

### Web (静态文件)
```bash
flutter build web --release
# 输出: build/web/
```

---

## 使用指南

1. **添加账户**：点击右上角 `+` 按钮。
2. **填写信息**：
   - **账户名**：自定义名称（如“GitHub”）
   - **密钥 (Secret)**：Base32 编码的种子（通常从服务商获取）
   - **平台**：选择对应图标（自动切换 Steam 算法）
   - **步长/位数/算法**：非 Steam 账户可自定义
3. **保存**：账户即被加密存储，并显示动态验证码。
4. **删除**：左滑或点击卡片右侧删除按钮。

---

## 已知Bug
1. 在密钥行填写不符合base64标准的密钥，会导致软件出现错误

## 安全说明

- 所有账户密钥通过 `flutter_secure_storage` 加密存储（Android Keystore / iOS Keychain / Windows Credential Manager）。
- 本地存储，不联网，不收集任何数据。

---

## 许可证

本项目采用 **MIT 许可证**，详情见 [LICENSE](LICENSE) 文件。

---

**Enjoy!**
如果有任何问题，欢迎通过 Issues 反馈。

## 鸣谢（不要认真喵~

1. [大肥鱼DS老师](https://www.deepseek.com/)提供了部分技术支持喵
2. [KFC老爷爷](https://www.kfc.com.cn/)提供了蛋白质补给喵
3. [内蒙古电力集团](https://www.impc.com.cn/)提供了电力支持喵
4. [滚木](#)提供了
