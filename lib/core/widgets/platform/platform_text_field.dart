import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../utils/extensions.dart';

class PlatformTextField extends StatelessWidget {
  const PlatformTextField({
    super.key,
    this.controller,
    this.placeholder,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      return CupertinoTextField(
        controller: controller,
        placeholder: placeholder,
        onChanged: onChanged,
      );
    }

    return TextField(
      controller: controller,
      decoration: InputDecoration(hintText: placeholder),
      onChanged: onChanged,
    );
  }
}
