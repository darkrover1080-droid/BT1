// Bài tập 1 - Thực hành kết nối REST API với Flutter
// Sinh viên: Lê Lương Đại Hợp - MSSV: 2380600761
// API: https://buiphukhuyen.io.vn/api/post (Bearer Token, package:http)

import 'package:material_ui/material_ui.dart';

import 'models/post.dart';
import 'screens/login_screen.dart';
import 'screens/post_list_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const PostManagerApp());
}

class PostManagerApp extends StatelessWidget {
  const PostManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Post Manager - 2380600761',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1565C0),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const StartupScreen(),
    );
  }
}

/// Màn hình khởi động: đọc token đã lưu, còn hạn thì vào thẳng danh sách.
class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final api = ApiService.instance;
    await api.loadToken();

    Widget next = const LoginScreen();
    if (api.isLoggedIn) {
      try {
        final Student? student = await api.getMe();
        next = PostListScreen(student: student);
      } on ApiException catch (e) {
        if (e.isUnauthorized) {
          await api.clearToken();
        } else {
          // Lỗi mạng tạm thời: vẫn vào danh sách, màn hình đó sẽ báo lỗi.
          next = const PostListScreen();
        }
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
