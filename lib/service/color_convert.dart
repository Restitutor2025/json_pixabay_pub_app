import 'package:flutter/material.dart';

class ColorConvert {
  Color parseColor(String colorData){
    Color baseColor = Colors.white;
    switch(colorData){
      case 'Colors.amber':
        baseColor = Colors.amber;
        break;
      case 'Colors.green':
        baseColor = Colors.green;
        break;
      case 'Colors.yellow':
        baseColor = Colors.yellow;
        break;
      default:
        baseColor = Colors.black;
    }
    return baseColor;
  }
}