import 'package:flutter/material.dart';

Color getLanguageColor(String? language) {
  switch (language?.toLowerCase()) {
    case 'dart':
      return const Color(0xFF88C0D0); // Nord8 Frost Cyan
    case 'java':
      return const Color(0xFFD08770); // Nord12 Orange
    case 'python':
      return const Color(0xFF5E81AC); // Nord10 Frost Blue
    case 'javascript':
      return const Color(0xFFEBCB8B); // Nord13 Yellow
    case 'typescript':
      return const Color(0xFF81A1C1); // Nord9 Blue
    case 'html':
      return const Color(0xFFBF616A); // Nord11 Red
    case 'css':
      return const Color(0xFFB48EAD); // Nord15 Purple
    case 'c++':
      return const Color(0xFFB48EAD); // Nord15 Purple
    case 'rust':
      return const Color(0xFFD08770); // Nord12 Orange
    case 'go':
      return const Color(0xFF8FBCBB); // Nord7 Teal
    default:
      return const Color(0xFF81A1C1);
  }
}
