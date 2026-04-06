import '../config/app_config.dart';

class OwnerAccessPolicy {
  const OwnerAccessPolicy();

  bool isOwnerEmail(String? email) => email == AppConfig.ownerEmail;

  bool canAccessOwnerPath({
    required String? email,
    required String? authUid,
    required String pathUid,
  }) {
    return isOwnerEmail(email) && authUid == pathUid;
  }
}
