import 'package:flutter_test/flutter_test.dart';
import 'package:myiq/models/question.dart';
import 'package:myiq/quiz_logic.dart';

void main() {
  const questions = [
    Question(
      id: 'q1',
      category: 'Patterns',
      prompt: 'Choose A',
      options: ['A', 'B'],
      answerIndex: 0,
      explanation: 'A is correct.',
    ),
    Question(
      id: 'q2',
      category: 'Numbers',
      prompt: 'Choose B',
      options: ['A', 'B'],
      answerIndex: 1,
      explanation: 'B is correct.',
    ),
  ];

  test('scores correct answers', () {
    expect(calculateScore(questions, [0, 1]), 2);
  });

  test('does not score incorrect or skipped answers', () {
    expect(calculateScore(questions, [1, null]), 0);
  });

  test('handles a shorter answer list safely', () {
    expect(calculateScore(questions, [0]), 1);
  });

  test('handles an empty quiz', () {
    expect(calculateScore([], []), 0);
  });
}
