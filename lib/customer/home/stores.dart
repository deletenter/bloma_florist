/*import 'package:bloma_app/home/product/section_title.dart';
import 'package:flutter/material.dart';
import 'package:bloma_app/stores/store_screen.dart';
import 'package:bloma_app/stores/storesList.dart';

class StoresScreen extends StatelessWidget {
  static String routeName = "/store";

  const StoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(
            title: "Partnered stores",
            press: () {
              // Navigator.pushNamed(context, StoreDetails.routeName);
            },
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...List.generate(
                demoStores.length,
                    (index) {
                  if (demoStores[index].isPartner) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: StoreCard(
                        store: demoStores[index],
                        onPress: () => Navigator.pushNamed(
                          context,
                          StoreDetails.routeName,
                          arguments: StoreDetailsArguments(
                            store: demoStores[index],
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(width: 20),
            ],
          ),
        ),
      ],
    );
  }
}*/
