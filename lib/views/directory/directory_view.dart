import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DirectoryView extends StatelessWidget {
  const DirectoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Directory'),
      ),
      body: Center(
        child: Text('Directory features coming soon'),
      ),
    );
  }
}
