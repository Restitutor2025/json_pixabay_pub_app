import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:photo_view/photo_view.dart';

class Detail extends StatefulWidget {
  const Detail({super.key});

  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  //  Property
  final box = GetStorage();
  late var value;

  @override
  void initState() {
    super.initState();
    value = box.read('imageUrl');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: PhotoView(imageProvider: NetworkImage(value))),
    );
  }
}
