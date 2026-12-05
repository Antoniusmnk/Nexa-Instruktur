import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'finance_widgets.dart' show nexaText;
import 'transfer_methods.dart';

/// Kotak logo berwarna (nanti bisa diganti Image.asset logo asli).
class MethodLogo extends StatelessWidget {
  final TransferMethod method;
  final double size;
  const MethodLogo({super.key, required this.method, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: method.color,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Text(
        method.label,
        maxLines: 1,
        style: nexaText(
          method.labelSize * size / 40,
          weight: FontWeight.w700,
          color: method.labelColor,
        ),
      ),
    );
  }
}

/// Tombol penuh warna #800E13.
class MaroonButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const MaroonButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label,
            style: nexaText(14, weight: FontWeight.w600, color: Colors.white)),
      ),
    );
  }
}

/// Tombol garis #800E13, isi putih.
class MaroonOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const MaroonOutlineButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.primary, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label,
            style: nexaText(14,
                weight: FontWeight.w600, color: AppColors.primary)),
      ),
    );
  }
}
