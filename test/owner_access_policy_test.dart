import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/core/services/owner_access_policy.dart';

void main() {
  const policy = OwnerAccessPolicy();

  test('owner email is recognized correctly', () {
    expect(policy.isOwnerEmail('nguyenchinhan.15102005@gmail.com'), isTrue);
    expect(policy.isOwnerEmail('someone@example.com'), isFalse);
  });

  test('owner path access requires matching owner email and uid', () {
    expect(
      policy.canAccessOwnerPath(
        email: 'nguyenchinhan.15102005@gmail.com',
        authUid: 'abc',
        pathUid: 'abc',
      ),
      isTrue,
    );

    expect(
      policy.canAccessOwnerPath(
        email: 'nguyenchinhan.15102005@gmail.com',
        authUid: 'abc',
        pathUid: 'xyz',
      ),
      isFalse,
    );

    expect(
      policy.canAccessOwnerPath(
        email: 'other@example.com',
        authUid: 'abc',
        pathUid: 'abc',
      ),
      isFalse,
    );
  });
}
