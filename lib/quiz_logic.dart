import 'models/question.dart';

int calculateScore(List<Question> questions, List<int?> answers) {
  var score = 0;
  for (var i = 0; i < questions.length && i < answers.length; i++) {
    if (answers[i] == questions[i].answerIndex) {
      score++;
    }
  }
  return score;
}
