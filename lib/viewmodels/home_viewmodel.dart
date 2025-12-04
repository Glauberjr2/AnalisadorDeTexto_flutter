import 'package:flutter/material.dart';

class HomeViewModel extends ChangeNotifier {
  Map<String, dynamic>? analysisResults;

  void analyzeText(String text) {
    if (text.trim().isEmpty) {
      analysisResults = null;
      notifyListeners();
      return;
    }

    final words = text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    final numWords = words.length;
    final numCharsWithSpaces = text.length;
    final numCharsWithoutSpaces = text.replaceAll(RegExp(r'\s'), '').length;
    final sentences = text.split(RegExp(r'[.!?]+')).where((s) => s.trim().isNotEmpty).toList();
    final numSentences = sentences.length;
    const wordsPerMinute = 250;
    final readingTime = (numWords / wordsPerMinute).ceil();

    int letterCount = 0;
    int numberCount = 0;
    int whitespaceCount = 0;

    final letters = RegExp(r'[a-zA-Z\u00C0-\u00FF]');
    final numbers = RegExp(r'[0-9]');
    final whitespace = RegExp(r'\s');

    for (int i = 0; i < text.length; i++) {
      String char = text[i];
      if (letters.hasMatch(char)) {
        letterCount++;
      } else if (numbers.hasMatch(char)) {
        numberCount++;
      } else if (whitespace.hasMatch(char)) {
        whitespaceCount++;
      }
    }

    final symbolCount = text.length - letterCount - numberCount - whitespaceCount;

    analysisResults = {
      'numWords': numWords,
      'numSentences': numSentences,
      'numCharsWithSpaces': numCharsWithSpaces,
      'numCharsWithoutSpaces': numCharsWithoutSpaces,
      'readingTime': readingTime,
      'letterCount': letterCount,
      'numberCount': numberCount,
      'whitespaceCount': whitespaceCount,
      'symbolCount': symbolCount,
    };
    notifyListeners();
  }

  void clear() {
    analysisResults = null;
    notifyListeners();
  }
}