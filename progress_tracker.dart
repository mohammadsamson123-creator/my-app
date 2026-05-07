class ProgressTracker {
  // Singleton pattern to ensure only one instance exists
  static final ProgressTracker _instance = ProgressTracker._internal();
  factory ProgressTracker() => _instance;
  ProgressTracker._internal();

  int totalCorrect = 0;
  int totalCardsAttempted = 0;

  void addResult(int correct, int total) {
    totalCorrect += correct;
    totalCardsAttempted += total;
  }

  double get accuracy {
    if (totalCardsAttempted == 0) return 0.0;
    return (totalCorrect / totalCardsAttempted);
  }
}
