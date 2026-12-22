import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import 'login_screen.dart';

void showMessage(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
}

/// Hiển thị lỗi API. Nếu token hết hạn (401) thì xóa token và quay về đăng nhập.
Future<void> handleApiError(BuildContext context, Object error) async {
  final message = error is ApiException ? error.message : error.toString();
  showMessage(context, message, isError: true);

  if (error is ApiException && error.isUnauthorized) {
    await ApiService.instance.clearToken();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }
}
