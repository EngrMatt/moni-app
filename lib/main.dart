import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/moni_controller.dart';
import 'theme/moni_theme.dart';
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
  const MoniRoot({super.key});

  @override
  State<MoniRoot> createState() => _MoniRootState();
}

class _MoniRootState extends State<MoniRoot> {
  final _controller = MoniController();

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
        home: const MoniShell(),
      ),
    );
  }
}
