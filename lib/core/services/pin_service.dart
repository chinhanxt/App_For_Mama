import '../config/app_config.dart';

class PinService {
  bool verify(String pin) => pin.trim() == AppConfig.localPin;
}
