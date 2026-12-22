import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:leluongdaihop_baitap1/main.dart';
import 'package:leluongdaihop_baitap1/models/post.dart';

void main() {
  group('Post.fromJson', () {
    test('đọc đúng id, title, body', () {
      final post = Post.fromJson({'id': 7, 'title': 'Tiêu đề', 'body': 'Nội dung'});
      expect(post.id, 7);
      expect(post.title, 'Tiêu đề');
      expect(post.body, 'Nội dung');
    });

    test('chấp nhận id dạng chuỗi và body null', () {
      final post = Post.fromJson({'id': '12', 'title': 'A', 'body': null});
      expect(post.id, 12);
      expect(post.body, '');
    });
  });

  testWidgets('Chưa có token thì hiển thị màn hình đăng nhập', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const PostManagerApp());
    await tester.pumpAndSettle();

    expect(find.text('REST API Post Management'), findsOneWidget);
    expect(find.text('Kích hoạt tài khoản'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'MSSV'), findsOneWidget);
  });
}
