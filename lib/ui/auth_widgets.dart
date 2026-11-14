import 'package:flutter/material.dart';

import '../theme/moni_theme.dart';

/// 登入頁與註冊頁共用的外觀元件。

const kAuthInk = Color(0xFF222224);
const kAuthHint = Color(0xFF8A8F96);
const _kAuthBorder = Color(0xFFE4E5E7);

const kAuthTagline = TextStyle(
  fontSize: 16,
  color: Color(0xFF6B7078),
  letterSpacing: 4.1,
  fontWeight: FontWeight.w500,
);

/// 淡色背景加上兩塊色塊，內容可捲動；鍵盤出現時色塊不會跟著跳。
///
/// [children] 會排成一欄並至少撐滿整個畫面高度，所以可以用 `Spacer` 把東西推到底部。
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.children, this.onBack});

  final List<Widget> children;

  /// 有給就在左上角顯示返回箭頭。
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFFDFAFA),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _BackdropPainter()),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (onBack != null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Transform.translate(
                                offset: const Offset(8, -5),
                                child: IconButton(
                                  key: const Key('auth-back'),
                                  onPressed: onBack,
                                  tooltip: '返回',
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 24,
                                    color: kAuthInk,
                                  ),
                                ),
                              ),
                            ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: children,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 圖示加字標。字標圖本身沒有「i」上面那一點，由黃色閃光代替。
/// [compact] 是註冊頁用的小一號版本。
class AuthBrand extends StatelessWidget {
  const AuthBrand({super.key, this.compact = false});

  final bool compact;

  // 以下比例量自 moni_wordmark_plain.png（1796 × 593）。
  static const _wordmarkAspect = 1796 / 593;

  /// 「i」直筆的中心線，佔字標寬度的比例。
  static const _stemCenter = 0.9594;

  /// 原本那一點的下緣，佔字標高度的比例（直筆頂端在 0.27）。
  static const _dotBottom = 0.20;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 31.0 : 36.0;
    final width = height * _wordmarkAspect;
    final sparkle = height * 0.56;
    return Column(
      children: [
        Image(
          image: const AssetImage('assets/images/moni_mark.png'),
          height: compact ? 63 : 76,
        ),
        SizedBox(height: compact ? 19 : 20),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Image(
              image: const AssetImage('assets/images/moni_wordmark_plain.png'),
              width: width,
              height: height,
            ),
            Positioned(
              left: width * _stemCenter - sparkle / 2,
              top: height * _dotBottom - sparkle,
              child: CustomPaint(
                size: Size.square(sparkle),
                painter: const _SparklePainter(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 膠囊形輸入框。[password] 為 true 時預設遮住內容，右側有眼睛可切換。
class AuthField extends StatefulWidget {
  const AuthField({
    required this.fieldKey,
    required this.controller,
    required this.hint,
    required this.icon,
    this.password = false,
    this.compact = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    super.key,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool password;

  /// 欄位多的頁面用，高度矮一點。
  final bool compact;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final pad = widget.compact ? 14.0 : 15.0;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: const BorderSide(color: _kAuthBorder),
    );
    return TextField(
      key: widget.fieldKey,
      controller: widget.controller,
      obscureText: widget.password && _hidden,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autocorrect: false,
      enableSuggestions: false,
      onSubmitted: widget.onSubmitted,
      style: const TextStyle(fontSize: 15, color: kAuthInk),
      cursorColor: kAuthInk,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(fontSize: 15, color: kAuthHint),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.85),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 20, right: 12),
          child: Icon(widget.icon, size: 21, color: kAuthInk),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: widget.password
            ? Padding(
                padding: const EdgeInsets.only(right: 6),
                child: IconButton(
                  onPressed: () => setState(() => _hidden = !_hidden),
                  tooltip: _hidden ? '顯示密碼' : '隱藏密碼',
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: kAuthInk,
                  ),
                ),
              )
            : null,
        contentPadding: EdgeInsets.fromLTRB(
          0,
          pad,
          widget.password ? 4 : 20,
          pad,
        ),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: kAuthInk, width: 1.2),
        ),
      ),
    );
  }
}

/// 深色膠囊形主按鈕。
class AuthButton extends StatelessWidget {
  const AuthButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kAuthInk,
          disabledBackgroundColor: kAuthInk.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white70,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        child: Text(label),
      ),
    );
  }
}

/// 錯誤訊息（紅字、置中）。
class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) =>
      _AuthMessage(message, color: MoniColors.danger);
}

/// 好消息（綠字、置中），例如「註冊成功，請登入」。
class AuthNotice extends StatelessWidget {
  const AuthNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) =>
      _AuthMessage(message, color: MoniColors.mintText);
}

class _AuthMessage extends StatelessWidget {
  const _AuthMessage(this.message, {required this.color});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 12,
        height: 1.5,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// 「還沒有帳號？ 立即註冊」這類切換連結。
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
    this.underline = false,
  });

  final String question;
  final String action;
  final VoidCallback? onTap;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$question ',
              style: const TextStyle(fontSize: 13, color: MoniColors.muted),
            ),
            Text(
              action,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: kAuthInk,
                decoration: underline ? TextDecoration.underline : null,
                decorationColor: kAuthInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 右上的淡黃色塊與左下的淡紫色塊。
///
/// 輪廓是照設計稿描的點，不是圓弧：黃色塊左緣微微外鼓、往右下帶一段波浪；
/// 紫色塊像一道斜坡，中段有個小起伏。座標以畫面寬度為單位，換螢幕比例也不會變形。
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  /// 從右上角算起：(往左的距離, 往下的距離)。
  static const _yellow = [
    Offset(0.293, -0.030),
    Offset(0.294, 0.000),
    Offset(0.301, 0.061),
    Offset(0.294, 0.122),
    Offset(0.277, 0.174),
    Offset(0.244, 0.227),
    Offset(0.196, 0.279),
    Offset(0.144, 0.314),
    Offset(0.094, 0.349),
    Offset(0.059, 0.383),
    Offset(0.026, 0.418),
    Offset(0.000, 0.444),
    Offset(-0.030, 0.470),
  ];

  /// 從左下角算起：(往右的距離, 往上的距離)。
  static const _lavender = [
    Offset(-0.030, 0.366),
    Offset(0.000, 0.359),
    Offset(0.044, 0.338),
    Offset(0.087, 0.294),
    Offset(0.131, 0.253),
    Offset(0.174, 0.216),
    Offset(0.218, 0.198),
    Offset(0.261, 0.172),
    Offset(0.290, 0.139),
    Offset(0.314, 0.105),
    Offset(0.327, 0.070),
    Offset(0.336, 0.035),
    Offset(0.333, 0.000),
    Offset(0.331, -0.030),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final yellow =
        _smoothThrough([
            for (final p in _yellow) Offset(w - p.dx * w, p.dy * w),
          ])
          ..lineTo(w * 1.03, -w * 0.03)
          ..close();
    canvas.drawPath(yellow, Paint()..color = const Color(0xFFFEF6E1));

    final lavender =
        _smoothThrough([
            for (final p in _lavender) Offset(p.dx * w, h - p.dy * w),
          ])
          ..lineTo(-w * 0.03, h + w * 0.03)
          ..close();
    canvas.drawPath(lavender, Paint()..color = const Color(0xFFF5F0FC));
  }

  /// 通過每個點的平滑曲線（Catmull-Rom 轉成三次貝茲）。
  static Path _smoothThrough(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final before = points[i == 0 ? 0 : i - 1];
      final from = points[i];
      final to = points[i + 1];
      final after = points[i + 2 < points.length ? i + 2 : i + 1];
      final c1 = from + (to - before) / 6;
      final c2 = to - (after - from) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, to.dx, to.dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 四角閃光。
class _SparklePainter extends CustomPainter {
  const _SparklePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final k = r * 0.2; // 越小腰越細
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = MoniColors.yellow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
