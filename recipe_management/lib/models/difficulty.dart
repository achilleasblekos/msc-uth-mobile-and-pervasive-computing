enum Difficulty { easy, medium, difficult }

extension DifficultyExtension on Difficulty {
  static Difficulty fromInt(int value) {
    switch (value) {
      case 0:
        return Difficulty.easy;
      case 1:
        return Difficulty.medium;
      case 2:
        return Difficulty.difficult;
      default:
        throw Exception('Invalid difficulty value: $value');
    }
  }

  int toInt() {
    switch (this) {
      case Difficulty.easy:
        return 0;
      case Difficulty.medium:
        return 1;
      case Difficulty.difficult:
        return 2;
    }
  }

  String toReadableString() {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.difficult:
        return 'Difficult';
    }
  }
}
