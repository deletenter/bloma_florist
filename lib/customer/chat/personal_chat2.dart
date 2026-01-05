import 'package:bloma_florist/constants.dart';
import 'package:flutter/material.dart';

class PersonalChat2 extends StatelessWidget {
  const PersonalChat2({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width - 45,
        ),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          margin: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          color: kPrimaryColor,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  bottom: 30,
                  left: 10,
                  right: 10,
                ),
                child: Text(
                  "May I know, if you make a custom order?",
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
