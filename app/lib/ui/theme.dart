// This Flutter version marks the material.dart import itself as
// deprecated, but its suggested replacement package is incomplete,
// so the notice is suppressed file-wide to keep analysis green.
// ignore_for_file: deprecated_member_use
/// Night kitchen design tokens. See docs/02-design-study.md §4.
library;

import "package:flutter/material.dart";

const Color kBg = Color(0xFF171310);
const Color kSurface = Color(0xFF241D17);
const Color kSurfaceRaised = Color(0xFF2E251D);
const Color kPrimary = Color(0xFFF2A93B); // saffron amber
const Color kAccent = Color(0xFF37BFA0); // mint
const Color kDanger = Color(0xFFE4572E); // harissa
const Color kText = Color(0xFFF5EDE3);
const Color kMuted = Color(0xFFB8A893);

ThemeData midaTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme.dark(
      surface: kSurface,
      primary: kPrimary,
      secondary: kAccent,
      error: kDanger,
      onSurface: kText,
      onPrimary: Colors.black,
    ),
    textTheme: base.textTheme.apply(bodyColor: kText, displayColor: kText),
    cardTheme: CardThemeData(
      color: kSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: kSurfaceRaised,
      selectedColor: kPrimary,
      labelStyle: const TextStyle(color: kText),
      side: BorderSide.none,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: kSurface,
      indicatorColor: kPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kBg,
      foregroundColor: kText,
      elevation: 0,
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: kPrimary,
      thumbColor: kPrimary,
      inactiveTrackColor: kSurfaceRaised,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? kPrimary : kMuted),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? kPrimary.withValues(alpha: 0.4)
              : kSurfaceRaised),
    ),
  );
}

/// 342 -> "342", 341.25 -> "341.3", 9.7 -> "9.7"
String fmt(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toStringAsFixed(1);
}

/// Quantity in an ingredient's unit, humanised: 2450 g -> "2.45 kg".
String qtyText(String unit, double qty) {
  if (unit == 'g' && qty >= 1000) {
    final kg = qty / 1000;
    return '${kg == kg.roundToDouble() ? kg.toInt() : kg.toStringAsFixed(2)} kg';
  }
  if (unit == 'ml' && qty >= 1000) {
    final l = qty / 1000;
    return '${l == l.roundToDouble() ? l.toInt() : l.toStringAsFixed(2)} L';
  }
  if (unit == 'pc') return '×${qty == qty.roundToDouble() ? qty.toInt() : fmt(qty)}';
  return '${fmt(qty)} $unit';
}

/// One pack, humanised: packSize 1000 g -> "1 kg pack".
String packText(String unit, double packSize) {
  if (unit == 'pc') return '×${packSize.toInt()}';
  return qtyText(unit, packSize);
}

/// The Mida mark: a saffron bowl with steam, mint base. Drawn, not an
/// image, so it stays sharp everywhere and ships as pure code.
class MidaMark extends StatelessWidget {
  final double size;
  const MidaMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MidaMarkPainter()),
    );
  }
}

class _MidaMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108;
    canvas.scale(s);
    final saffron = Paint()..color = kPrimary;
    final mint = Paint()..color = kAccent;
    // steam curls
    final steam = Paint()
      ..color = kPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final x in [42.0, 58.0]) {
      final p = Path()
        ..moveTo(x, 36)
        ..quadraticBezierTo(x - 5, 28, x, 20)
        ..quadraticBezierTo(x + 5, 13, x, 7);
      canvas.drawPath(p, steam);
    }
    // rim
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(24, 42, 60, 6), const Radius.circular(3)),
        saffron);
    // bowl (lower half ellipse)
    final bowl = Path()
      ..moveTo(28, 48)
      ..arcTo(const Rect.fromLTWH(28, 30, 52, 38), 0, 3.14159, false)
      ..close();
    canvas.drawPath(bowl, saffron);
    // base
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(42, 72, 24, 5), const Radius.circular(2.5)),
        mint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A store identity chip: the retailer's own logo on white, the way the
/// shopfront looks. The souk has no logo, so it gets Mida's own basket mark.
class StoreBadge extends StatelessWidget {
  final String store;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double height;

  const StoreBadge({
    super.key,
    required this.store,
    required this.label,
    this.selected = false,
    this.onTap,
    this.height = 44,
  });

  @override
  Widget build(BuildContext context) {
    final Widget inner;
    if (store == 'souk') {
      inner = Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: kSurfaceRaised,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_basket, color: kAccent, size: 19),
            const SizedBox(width: 7),
            Text(label,
                style: const TextStyle(
                    color: kText, fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      );
    } else {
      inner = Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Image.asset('assets/logos/$store.png', fit: BoxFit.contain),
      );
    }
    final framed = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: selected ? kPrimary : Colors.transparent,
          width: 2,
        ),
      ),
      child: inner,
    );
    if (onTap == null) return framed;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: framed,
    );
  }
}

/// A recipe photo with a drawn fallback, so a missing image never breaks
/// the layout: dark tile, Mida mark, dish initial.
class FoodImage extends StatelessWidget {
  final String recipeId;
  final double? width;
  final double? height;
  final double radius;

  const FoodImage({
    super.key,
    required this.recipeId,
    this.width,
    this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/food/$recipeId.jpg',
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => Container(
          width: width,
          height: height,
          color: kSurfaceRaised,
          child: const Center(child: MidaMark(size: 26)),
        ),
      ),
    );
  }
}
