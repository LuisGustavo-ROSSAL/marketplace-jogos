import 'package:flutter/material.dart';

const blue = Color(0xff1766d0);
const navy = Color(0xff0e1b57);
const deep = Color(0xff0b1238);
const lime = Color(0xffbcef40);
const muted = Color(0xffbdccef);

Widget heading(String value, {double size = 36}) => Text(
  value,
  style: TextStyle(
    fontFamily: 'Jogada Serif',
    fontSize: size,
    fontWeight: FontWeight.bold,
    height: 1.04,
  ),
);

Widget eyebrow(String value) => Text(
  value,
  style: const TextStyle(
    color: Color(0xffb0d0ff),
    fontWeight: FontWeight.w800,
    fontSize: 11,
  ),
);

BoxDecoration panel({Color color = navy, Color? border, double radius = 14}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: border == null ? null : Border.all(color: border),
    );

class PageWidth extends StatelessWidget {
  const PageWidth({
    super.key,
    required this.child,
    this.top = 38,
    this.bottom = 48,
  });
  final Widget child;
  final double top, bottom;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = box.maxWidth < 650 ? 16.0 : 44.0;
      return Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(gap, top, gap, bottom),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1188),
            child: child,
          ),
        ),
      );
    },
  );
}

class LabeledField extends StatelessWidget {
  const LabeledField(
    this.label, {
    super.key,
    this.hint,
    this.controller,
    this.round = false,
    this.secret = false,
    this.lines = 1,
    this.readOnly = false,
    this.keyboard,
    this.onSubmitted,
    this.validator,
  });
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool round, secret, readOnly;
  final int lines;
  final TextInputType? keyboard;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 7),
      Semantics(
        label: label,
        child: TextFormField(
          controller: controller,
          obscureText: secret,
          maxLines: lines,
          readOnly: readOnly,
          keyboardType: keyboard,
          onFieldSubmitted: onSubmitted,
          validator: validator,
          style: const TextStyle(
            color: deep,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          decoration: fieldStyle(hint: hint, round: round),
        ),
      ),
    ],
  );
}

InputDecoration fieldStyle({String? hint, bool round = false}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xff666c75), fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      errorMaxLines: 2,
      contentPadding: EdgeInsets.symmetric(
        horizontal: round ? 19 : 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(round ? 28 : 9),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(round ? 28 : 9),
        borderSide: BorderSide(
          color: round ? const Color(0xff69a7ff) : const Color(0xffd3daee),
          width: round ? 2 : 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(round ? 28 : 9),
        borderSide: const BorderSide(color: Color(0xff69a7ff), width: 2),
      ),
    );

Widget action(String label, VoidCallback? onPressed, {bool auth = false}) =>
    FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: auth ? blue : lime,
        foregroundColor: auth ? Colors.white : deep,
        minimumSize: Size(auth ? 220 : 0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
        side: auth
            ? const BorderSide(color: Colors.white, width: 2)
            : BorderSide.none,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      child: Text(label),
    );

class BlueBackdrop extends StatelessWidget {
  const BlueBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff4286d7), Color(0xff205dae), Color(0xff286bc2)],
      ),
    ),
    child: CustomPaint(painter: _Dots(), child: child),
  );
}

class _Dots extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = const Color(0x16ffffff);
    for (double y = 2; y < size.height; y += 5) {
      for (double x = 2; x < size.width; x += 5) {
        canvas.drawCircle(Offset(x, y), .42, ink);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Dots oldDelegate) => false;
}
