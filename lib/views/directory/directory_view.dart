import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DirectoryView extends StatelessWidget {
  const DirectoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('directory'.tr),
      ),
      body: Center(
        child: Text('directory_coming_soon'.tr),
      ),
    );
  }
}
