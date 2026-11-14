import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/moni_controller.dart';
import 'data/moni_api.dart';
import 'theme/moni_theme.dart';
import 'ui/login_page.dart';
import 'ui/shell.dart';
import 'ui/widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const MoniRoot());
}

class MoniRoot extends StatefulWidget {
  /// 測試時可以傳入假的 [api]。
  const MoniRoot({super.key, this.api});

  final MoniApi? api;

  @override
  State<MoniRoot> createState() => _MoniRootState();
}

class _MoniRootState extends State<MoniRoot> {
  late final MoniController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MoniController(widget.api ?? MoniApi())..start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Moni',
        scrollBehavior: const NoGlowScrollBehavior(),
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSeed(seedColor: MoniColors.ink),
          splashFactory: NoSplash.splashFactory,
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

/// 依登入狀態決定顯示啟動畫面、登入頁或主畫面。
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    switch (app.status) {
      case AuthStatus.checking:
        return const _Splash();
      case AuthStatus.signedOut:
        // 登入過期時，如果還有記帳頁之類的子頁面開著，一併收掉。
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        });
        return const LoginPage();
      case AuthStatus.signedIn:
        return const MoniShell();
    }
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          child: Image(
            image: AssetImage('assets/images/moni_icon.png'),
            width: 64,
            height: 64,
          ),
        ),
      ),
    );
  }
}
