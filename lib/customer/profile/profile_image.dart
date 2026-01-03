import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class profileImage extends StatelessWidget {
  const profileImage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Container(
            color: const Color(0xFFEDE8D0),
            padding: const EdgeInsets.all(15),
            child: SvgPicture.asset(
              "assets/icons/profile_picture.svg",
              height: 80,
            ),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }
}
