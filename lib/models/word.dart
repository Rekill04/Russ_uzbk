class Word {
  final String uzbek;
  final String russian;
  final String? transcription;
  final String? example;
  final String? exampleUzbek;

  const Word({
    required this.uzbek,
    required this.russian,
    this.transcription,
    this.example,
    this.exampleUzbek,
  });
}
