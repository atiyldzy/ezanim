class AiConstants {
  /// Opsiyonel build-time Groq API Key (--dart-define=GROQ_API_KEY=...)
  static const String groqApiKey = String.fromEnvironment(
    'GROQ_API_KEY',
    defaultValue: '',
  );
  static const String groqEndpoint =
      'https://api.groq.com/openai/v1/chat/completions';
  static const List<String> groqModels = [
    'llama-3.3-70b-versatile',
    'llama-3.1-8b-instant',
  ];

  /// Opsiyonel build-time Google Gemini API Key (--dart-define=GEMINI_API_KEY=...)
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );
  static const List<String> geminiModels = [
    'gemini-2.5-flash',
    'gemini-2.0-flash',
  ];
}
