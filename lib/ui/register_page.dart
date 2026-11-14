import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/moni_api.dart';
import '../theme/moni_theme.dart';
import 'auth_widgets.dart';

const _minPasswordLength = 8;

/// 註冊頁，從登入頁的「立即註冊」進來。
///
/// 註冊成功會關掉這一頁並回傳剛註冊的信箱，讓登入頁預填；不會自動登入。
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_email.text.trim().isEmpty) return '請輸入電子郵件';
    if (_password.text.length < _minPasswordLength) {
      return '密碼至少要 $_minPasswordLength 碼';
    }
    if (_password.text != _confirm.text) return '兩次輸入的密碼不一樣';
    return null;
  }

  Future<void> _submit() async {
    if (busy) return;
    final problem = _validate();
    if (problem != null) {
      setState(() => error = problem);
      return;
    }
    final app = AppScope.read(context);
    final navigator = Navigator.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final email = _email.text.trim();
      await app.register(email, _password.text, _name.text);
      if (mounted) navigator.pop(email);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = e.message;
      });
    }
  }

  void _back() {
    if (!busy) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final message = error;
    return PopScope(
      canPop: !busy,
      child: AuthScaffold(
        onBack: _back,
        children: [
          const SizedBox(height: 26),
          const AuthBrand(compact: true),
          const SizedBox(height: 30),
          const Text(
            '建立你的 Moni 帳號',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 27.5,
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '開始記帳・規劃・達成目標',
            textAlign: TextAlign.center,
            style: kAuthTagline.copyWith(fontSize: 15, letterSpacing: 3.1),
          ),
          const SizedBox(height: 36),
          AuthField(
            fieldKey: const Key('register-email'),
            controller: _email,
            hint: '電子郵件',
            compact: true,
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),
          AuthField(
            fieldKey: const Key('register-name'),
            controller: _name,
            hint: '暱稱',
            compact: true,
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 10),
          AuthField(
            fieldKey: const Key('register-password'),
            controller: _password,
            hint: '密碼（至少 $_minPasswordLength 碼）',
            compact: true,
            icon: Icons.lock_outline_rounded,
            password: true,
          ),
          const SizedBox(height: 10),
          AuthField(
            fieldKey: const Key('register-confirm'),
            controller: _confirm,
            hint: '確認密碼',
            compact: true,
            icon: Icons.lock_outline_rounded,
            password: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          if (message == null)
            const SizedBox(height: 48)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: AuthError(message, key: const Key('register-error')),
            ),
          AuthButton(
            key: const Key('register-submit'),
            label: busy ? '處理中…' : '註冊',
            onPressed: busy ? null : _submit,
          ),
          const SizedBox(height: 22),
          AuthSwitchLink(
            key: const Key('register-toggle'),
            question: '已經有帳號？',
            action: '立即登入',
            underline: true,
            onTap: _back,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
