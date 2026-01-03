import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'constants.dart';

class SplashContent extends StatefulWidget {
  const SplashContent({super.key, this.text, this.image});
  final String? text, image;

  @override
  State<SplashContent> createState() => _SplashContentState();
}

class _SplashContentState extends State<SplashContent> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Spacer(),
        Text(
          "Blóma",
          style: GoogleFonts.greatVibes(fontSize: 50, color: kPrimaryColor),
        ),
        Text(widget.text!, textAlign: TextAlign.center),
        const Spacer(flex: 2),
        if (widget.image != null)
          Image.asset(widget.image!, height: 300, width: 330),
      ],
    );
  }
}
