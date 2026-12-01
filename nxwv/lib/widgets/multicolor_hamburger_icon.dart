import 'package:flutter/material.dart';
import 'package:nxwv/utils/constants.dart';

class MultiColorHamburgerIcon extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (color, w) in [
          (kNwMint, 22.0),
          (kNwLBlue, 16.0),
          (kNwPeri, 10.0),
        ])
          Container(
            width: w,
            height: 3,
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}
