import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('firestore rules lock data to owner email and uid path', () async {
    final rules = await File('firestore.rules').readAsString();

    expect(
      rules,
      contains(
        'request.auth.token.email == "nguyenchinhan.15102005@gmail.com"',
      ),
    );
    expect(rules, contains('request.auth.uid == userId'));
    expect(rules, contains('match /users/{userId}'));
  });
}
