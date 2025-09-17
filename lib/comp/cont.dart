import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class cont extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool first;
  final bool last;

  const cont({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.first,
    required this.last,
  });

  @override
  _contState createState() => _contState();
}

class _contState extends State<cont> {
  bool isFocused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode!.addListener(() {
      setState(() {
        isFocused = widget.focusNode!.hasFocus;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 2,
            color: isFocused ? Colors.blue : Colors.grey, // Change color when focused
          ),
        ),
      ),
      child: TextField(
        cursorColor: Colors.black,
        controller: widget.controller,
        focusNode: widget.focusNode,
        onChanged: (value) {
          if (value.isNotEmpty && !widget.last) {
            FocusScope.of(context).nextFocus();
          } else if (value.isEmpty && !widget.first) {
            FocusScope.of(context).previousFocus();
          }
        },
        style: const TextStyle(fontSize: 20),
        inputFormatters: [LengthLimitingTextInputFormatter(1)],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          border: InputBorder.none, // Remove default border
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width / 9,
            maxHeight: MediaQuery.sizeOf(context).width / 8,
          ),
        ),
      ),
    );
  }
}
