import 'package:flutter/material.dart';
import '../theme/ps_colors.dart';

class PSLogoMark extends StatelessWidget {
  final double size;
  const PSLogoMark({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Parlor Slide',
          style: TextStyle(
            fontFamily: 'Playfair Display',
            fontSize: size * 0.5,
            fontWeight: FontWeight.w700,
            color: PSColors.cream,
            letterSpacing: 1.0,
          ),
        ),
        SizedBox(height: size * 0.35),
        SizedBox(
          width: size * 3,
          height: size * 0.3,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size * 0.15),
                    gradient: const LinearGradient(
                      colors: [PSColors.copper, PSColors.walnut],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: size * 1.1,
                child: Container(
                  width: size * 0.3,
                  height: size * 0.3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PSColors.background,
                    border: Border.all(color: PSColors.copper, width: 3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}