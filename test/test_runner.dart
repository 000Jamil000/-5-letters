import 'package:flutter_test/flutter_test.dart';

import 'unit/word_evaluator_test.dart' as word_evaluator_test;
import 'unit/word5_bloc_test.dart' as word5_bloc_test;

void main() {
  group('Word5 Game Tests', () {
    word_evaluator_test.main();
    word5_bloc_test.main();
  });
}
