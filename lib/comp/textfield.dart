import 'package:flutter/material.dart';

class Textfield extends StatelessWidget{
  final String hinttext;
  final TextInputType? keyboardType;
  final bool flag;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final TextEditingController controller;
  const Textfield({super.key,required this.hinttext,required this.keyboardType,
  required this.flag,required this.prefixIcon,required this.validator,required this.controller,required this.suffixIcon});
  @override
  Widget build(BuildContext context) {
   return TextFormField(
                  controller: controller,
                  validator:validator ,
                  obscureText: flag,
                  keyboardType: keyboardType,
                  cursorColor: Colors.black,
                  decoration: InputDecoration(
                    prefixIcon: prefixIcon,
                    suffixIcon: suffixIcon,
                    hintText: hinttext,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20),borderSide:BorderSide(color: Colors.black)),
                    fillColor: Colors.grey[300],
                    filled: true
                  ),
                );
  
}
}