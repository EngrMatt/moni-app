import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/moni_api.dart';
import '../theme/moni_theme.dart';
import 'widgets.dart';

/// 最簡單的登入頁，樣式之後再調。同一頁可切換成註冊。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool registering = false;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !busy && _email.text.trim().isNotEmpty && _password.text.isNotEmpty;

  Future<void> _submit() async {
    final app = AppScope.read(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final email = _email.text.trim();
      if (registering) {
        await app.register(email, _password.text, _name.text);
      } else {
        await app.login(email, _password.text);
      }
      // 成功後 _AuthGate 會自動換成主畫面。
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final message = error ?? app.authMessage;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 56, 28, 30),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                child: Image(
                  image: AssetImage('assets/images/moni_icon.png'),
                  width: 56,
                  height: 56,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(registering ? '建立帳號' : '歡迎回來', style: kPageTitle),
            const SizedBox(height: 6),
            Text(
              registering ? '用信箱和密碼註冊 Moni' : '登入後開始記帳',
              style: kEyebrow,
            ),
            const SizedBox(height: 30),
            _Field(
              fieldKey: const Key('login-email'),
              controller: _email,
              label: '信箱',
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            _Field(
              fieldKey: const Key('login-password'),
              controller: _password,
              label: '密碼',
              obscure: true,
              onChanged: (_) => setState(() {}),
            ),
            if (registering) ...[
              const SizedBox(height: 14),
              _Field(
                fieldKey: const Key('login-name'),
                controller: _name,
                label: '顯示名稱（選填）',
                onChanged: (_) => setState(() {}),
              ),
            ],
            if (message != null) ...[
              const SizedBox(height: 14),
              Text(
                message,
                key: const Key('login-error'),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: MoniColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 22),
            MoniPrimaryButton(
              key: const Key('login-submit'),
              label: busy ? '處理中…' : (registering ? '註冊並登入' : '登入'),
              onPressed: _canSubmit ? _submit : null,
            ),
            GestureDetector(
              key: const Key('login-toggle'),
              onTap: busy
                  ? null
                  : () => setState(() {
                      registering = !registering;
                      error = null;
                      app.authMessage = null;
                    }),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: 52,
                child: Center(
                  child: Text(
                    registering ? '已經有帳號？登入' : '還沒有帳號？註冊',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: MoniColors.blue,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                '連線：${app.api.baseUrl}',
                style: const TextStyle(fontSize: 10, color: MoniColors.faint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.obscure = false,
    this.keyboardType,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final bool obscure;
  final TextInputType? keyboardType;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14, color: MoniColors.ink),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: MoniColors.muted),
        floatingLabelStyle: const TextStyle(
          fontSize: 12,
          color: MoniColors.ink,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MoniColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MoniColors.ink),
        ),
      ),
    );
  }
}
