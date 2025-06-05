import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TransportersView extends StatelessWidget {
  const TransportersView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('transporters'.tr),
      ),
      body: Center(
        child: Text('transporters_coming_soon'.tr),
      ),
    );
  }
}
