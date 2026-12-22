import 'package:material_ui/material_ui.dart';

import '../models/post.dart';
import '../services/api_service.dart';
import 'error_handler.dart';

/// Màn hình 2 - Thêm mới (POST /api/post) khi [post] == null
/// Màn hình 4 - Cập nhật (PUT /api/post/{id}) khi truyền vào [post]
///
/// Khi lưu thành công màn hình đóng lại và trả về `true`.
class PostFormScreen extends StatefulWidget {
  final Post? post;

  const PostFormScreen({super.key, this.post});

  bool get isEditing => post != null;

  @override
  State<PostFormScreen> createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  final _api = ApiService.instance;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.post?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.post?.body ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    try {
      final post = widget.post;
      if (post == null) {
        await _api.createPost(title, body);
      } else {
        await _api.updatePost(post.id, title, body);
      }
      if (!mounted) return;
      showMessage(
        context,
        widget.isEditing
            ? 'Cập nhật bài viết thành công!'
            : 'Tạo bài viết mới thành công!',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      await handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.isEditing;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Cập nhật bài viết #${widget.post!.id}' : 'Thêm bài viết mới'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleCtrl,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề',
                  hintText: 'Ví dụ: Học Lập trình Flutter tại HUTECH',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Tiêu đề không được để trống'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _bodyCtrl,
                enabled: !_saving,
                minLines: 6,
                maxLines: 12,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: 'Nội dung',
                  hintText: 'Nhập nội dung bài viết...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nội dung không được để trống'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(editing ? Icons.save : Icons.send),
                label: Text(
                  _saving
                      ? 'Đang lưu...'
                      : (editing ? 'Lưu thay đổi' : 'Tạo bài viết'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
