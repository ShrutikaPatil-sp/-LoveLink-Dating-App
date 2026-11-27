import 'package:flutter/material.dart';

class Customsnackbar {
  showCustomSnackBar(BuildContext context ,String message,{Color bgColor= Colors.green,} ){
      ScaffoldMessenger.of(context).showSnackBar
      (SnackBar(
        content: 
        Text(message),backgroundColor: bgColor,)
        );
    }
}