import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import 'error_handler.dart';
import 'post_list_screen.dart';

/// Màn hình xác thực: Đăng nhập hoặc Kích hoạt tài khoản (lần đầu) bằng MSSV.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('REST API Post Management'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.login), text: 'Đăng nhập'),
              Tab(icon: Icon(Icons.how_to_reg), text: 'Kích hoạt tài khoản'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_LoginForm(), _RegisterForm()],
        ),
      ),
    );
  }
}

void _goToPostList(BuildContext context, AuthResult result) {
  final name = result.student?.fullName ?? '';
  showMessage(
    context,
    name.isEmpty ? 'Đăng nhập thành công!' : 'Chào $name! Đăng nhập thành công.',
  );
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => PostListScreen(student: result.student)),
    (_) => false,
  );
}

String? _required(String? value, String field) =>
    (value == null || value.trim().isEmpty) ? 'Vui lòng nhập $field' : null;

// ----------------------------------------------------------------------------
// Đăng nhập: POST /api/auth/login
// ----------------------------------------------------------------------------
class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _mssvCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _mssvCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await ApiService.instance.login(
        _mssvCtrl.text.trim(),
        _passwordCtrl.text,
      );
      if (!mounted) return;
      _goToPostList(context, result);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.school, size: 72, color: Color(0xFF1565C0)),
            const SizedBox(height: 8),
            Text(
              'Đăng nhập bằng MSSV để nhận Bearer Token',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _mssvCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'MSSV',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) => _required(v, 'MSSV'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _loading ? null : _submit(),
              decoration: InputDecoration(
                labelText: 'Mật khẩu',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Vui lòng nhập mật khẩu' : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login),
              label: Text(_loading ? 'Đang đăng nhập...' : 'Đăng nhập'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Lần đầu sử dụng? Chọn tab "Kích hoạt tài khoản" để tạo mật khẩu.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// Kích hoạt tài khoản: POST /api/auth/register
// ----------------------------------------------------------------------------
class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _mssvCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _mssvCtrl.dispose();
    _nameCtrl.dispose();
    _classCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await ApiService.instance.register(
        mssv: _mssvCtrl.text.trim(),
        fullName: _nameCtrl.text.trim(),
        className: _classCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      _goToPostList(context, result);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Chỉ MSSV đã được giảng viên thêm vào danh sách lớp mới kích hoạt được.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mssvCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'MSSV',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) => _required(v, 'MSSV'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Họ và tên',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => _required(v, 'họ và tên'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _classCtrl,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Lớp',
                prefixIcon: Icon(Icons.groups_outlined),
              ),
              validator: (v) => _required(v, 'lớp'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: true,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Mật khẩu mới (ít nhất 6 ký tự)',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              validator: (v) => (v == null || v.length < 6)
                  ? 'Mật khẩu phải có ít nhất 6 ký tự'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Xác nhận mật khẩu',
                prefixIcon: Icon(Icons.lock_reset),
              ),
              validator: (v) => v != _passwordCtrl.text
                  ? 'Mật khẩu xác nhận không trùng khớp'
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.how_to_reg),
              label: Text(_loading ? 'Đang kích hoạt...' : 'Kích hoạt & Đăng nhập'),
            ),
          ],
        ),
      ),
    );
  }
}
