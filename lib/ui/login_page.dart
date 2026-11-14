import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/moni_api.dart';
import '../theme/moni_theme.dart';
import 'auth_widgets.dart';
import 'register_page.dart';
import 'widgets.dart';

/// 登入頁。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool busy = false;
  String? error;

  /// 好消息（例如剛註冊成功），和錯誤分開顯示。
  String? notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (busy) return;
    final email = _email.text.trim();
    if (email.isEmpty || _password.text.isEmpty) {
      setState(() {
        error = '請輸入電子郵件和密碼';
        notice = null;
      });
      return;
    }
    final app = AppScope.read(context);
    setState(() {
      busy = true;
      error = null;
      notice = null;
    });
    try {
      await app.login(email, _password.text);
      // 成功後 _AuthGate 會自動換成主畫面。
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = e.message;
      });
    }
  }

  Future<void> _openRegister() async {
    setState(() {
      error = null;
      notice = null;
    });
    AppScope.read(context).authMessage = null;
    final registered = await Navigator.of(context).push(
      MaterialPageRoute<String>(builder: (context) => const RegisterPage()),
    );
    if (registered == null || !mounted) return;
    // 註冊成功：信箱先填好，密碼請使用者自己輸入。
    setState(() {
      _email.text = registered;
      _password.clear();
      notice = '註冊成功，請登入';
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final message = error ?? app.authMessage;
    return AuthScaffold(
      children: [
        const SizedBox(height: 112),
        const AuthBrand(),
        const SizedBox(height: 18),
        const Text(
          '記帳・規劃・達成目標',
          textAlign: TextAlign.center,
          style: kAuthTagline,
        ),
        const SizedBox(height: 64),
        AuthField(
          fieldKey: const Key('login-email'),
          controller: _email,
          hint: '電子郵件',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),
        AuthField(
          fieldKey: const Key('login-password'),
          controller: _password,
          hint: '密碼',
          icon: Icons.lock_outline_rounded,
          password: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            key: const Key('login-forgot'),
            behavior: HitTestBehavior.opaque,
            onTap: () => showMoniInfo(context, '尚未開放', '重設密碼還在準備中。'),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(12, 12, 4, 35),
              child: Text(
                '忘記密碼？',
                style: TextStyle(fontSize: 12.5, color: MoniColors.muted),
              ),
            ),
          ),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AuthError(message, key: const Key('login-error')),
          )
        else if (notice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AuthNotice(notice!, key: const Key('login-notice')),
          ),
        AuthButton(
          key: const Key('login-submit'),
          label: busy ? '處理中…' : '登入',
          onPressed: busy ? null : _submit,
        ),
        const SizedBox(height: 24),
        const Spacer(),
        AuthSwitchLink(
          key: const Key('login-toggle'),
          question: '還沒有帳號？',
          action: '立即註冊',
          onTap: busy ? null : _openRegister,
        ),
        const SizedBox(height: 44),
      ],
    );
  }
}
