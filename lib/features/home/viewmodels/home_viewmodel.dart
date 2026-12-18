import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/auth/repositories/auth_repository.dart';
import 'package:flutter_test_api/features/home/constants/home_strings.dart';

class HomeViewModel extends BaseViewModel {
  final AuthRepository authRepository;

  String? _phone;
  String? _accessToken;

  HomeViewModel({required this.authRepository});

  bool get hasToken => _accessToken != null && _accessToken!.isNotEmpty;

  String get displayPhone {
    if (_phone != null && _phone!.isNotEmpty) {
      return _phone!;
    }
    return HomeStrings.defaultAccountLabel;
  }

  String get sessionStatusText {
    return hasToken
        ? HomeStrings.tokenSavedValue
        : HomeStrings.unauthenticatedValue;
  }

  String get maskedAccessToken {
    final token = _accessToken;
    if (token == null || token.isEmpty) {
      return HomeStrings.emptyTokenValue;
    }
    if (token.length <= 16) {
      return token;
    }
    return '${token.substring(0, 10)}...${token.substring(token.length - 6)}';
  }

  void setSession({required String phone, required String accessToken}) {
    _phone = phone;
    _accessToken = accessToken;
    notifyListeners();
  }

  Future<void> loadSession() async {
    _accessToken = await authRepository.getAccessToken();
    _phone = await authRepository.getSavedPhone();
    notifyListeners();
  }

  Future<void> logout() async {
    await authRepository.logout();
    _accessToken = null;
    _phone = null;
    resetMessages();
    notifyListeners();
  }
}
