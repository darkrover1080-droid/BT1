import 'package:material_ui/material_ui.dart';

import '../models/post.dart';
import '../services/api_service.dart';
import 'error_handler.dart';
import 'post_form_screen.dart';

/// Màn hình 3 - Chi tiết bài viết: GET /api/post/{id}
/// Có nút Sửa (-> màn hình Cập nhật) và Xóa (DELETE /api/post/{id}).
///
/// Khi đóng màn hình trả về `true` nếu bài viết đã bị sửa hoặc xóa,
/// để màn hình danh sách tải lại.
class PostDetailScreen extends StatefulWidget {
  final int postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _api = ApiService.instance;
  Post? _post;
  bool _loading = true;
  bool _deleting = false;
  bool _changed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPost();
  }

  Future<void> _loadPost() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final post = await _api.getPost(widget.postId);
      if (!mounted) return;
      setState(() => _post = post);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
      await handleApiError(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit() async {
    final post = _post;
    if (post == null) return;
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PostFormScreen(post: post)),
    );
    if (updated == true) {
      _changed = true;
      _loadPost();
    }
  }

  Future<void> _delete() async {
    final post = _post;
    if (post == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: const Text('Xóa bài viết'),
        content: Text(
          'Bạn có chắc chắn muốn xóa bài viết #${post.id} "${post.title}" không?\n\n'
          'Thao tác này sẽ xóa vĩnh viễn bài viết khỏi hệ thống!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa bài viết'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      final message = await _api.deletePost(post.id);
      if (!mounted) return;
      showMessage(context, message);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      await handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    final busy = _loading || _deleting;

    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Chi tiết bài viết #${widget.postId}'),
          actions: [
            IconButton(
              tooltip: 'Sửa',
              icon: const Icon(Icons.edit),
              onPressed: post == null || busy ? null : _edit,
            ),
            IconButton(
              tooltip: 'Xóa',
              icon: const Icon(Icons.delete_outline),
              onPressed: post == null || busy ? null : _delete,
            ),
          ],
        ),
        body: _buildBody(post, busy),
      ),
    );
  }

  Widget _buildBody(Post? post, bool busy) {
    if (_loading && post == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (post == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_error ?? 'Không tải được bài viết', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadPost,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: _loadPost,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (busy) const LinearProgressIndicator(),
          Chip(
            avatar: const Icon(Icons.tag, size: 18),
            label: Text('ID: ${post.id}'),
          ),
          const SizedBox(height: 12),
          Text(post.title, style: textTheme.headlineSmall),
          const Divider(height: 32),
          Text(
            post.body.isEmpty ? '(Chưa có nội dung chi tiết)' : post.body,
            style: textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy ? null : _edit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Sửa'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: busy ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(_deleting ? 'Đang xóa...' : 'Xóa'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
