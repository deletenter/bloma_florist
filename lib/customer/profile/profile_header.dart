import 'package:bloma_florist/constants.dart';
import 'package:flutter/material.dart';

class profileHeader extends StatelessWidget implements PreferredSizeWidget {
  const profileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        'Profile',
        style: headingStyle.copyWith(
          color: kPrimaryColor,
          fontSize: 30,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}