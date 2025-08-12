import 'package:flutter/material.dart';
import 'label_text.dart';

class InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText(text: label),
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0, top: 4),
          child: Text(value, style: const TextStyle(fontSize: 18, height: 1.5)),
        ),
      ],
    );
  }
}
