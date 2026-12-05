import 'package:flutter/material.dart';
import '../utils/brand.dart';

/// App logo. Uses assets/images/logo.png and falls back to a simple wallet
/// icon if that image file is missing. [ring] adds a white border, which
/// looks good on top of the gradient About header.
class AppLogo extends StatelessWidget {
  final double size;
  final bool ring;
  const AppLogo({super.key, this.size = 40, this.ring = false});

  @override
  Widget build(BuildContext context) {
    final logo = ClipOval(
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      ),
    );
    if (!ring) return logo;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: logo,
    );
  }

  Widget _fallback() {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: heroColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        Icons.account_balance_wallet_rounded,
        color: Colors.white,
        size: size * 0.52,
      ),
    );
  }
}
