import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

const _products = 'orgs/org-1/catalog/products';
const _categories = 'orgs/org-1/catalog/categories';
const _searchDelay = Duration(milliseconds: 350);

FakeBackend _catalogBackend() => backendWithMe()
  ..on(
    'GET',
    _categories,
    (_) => jsonResponse({
      'items': [
        categoryJson(),
        categoryJson(id: 'category-2', name: 'Ổ cắm'),
        categoryJson(
          id: 'category-3',
          parentId: 'category-1',
          name: 'Công tắc cảm ứng',
        ),
      ],
    }),
  )
  ..on('GET', _products, (_) => jsonResponse(pageJson([productJson()])));

Map<String, Object?> _named(String id, String name) =>
    productJson(id: id, name: name);

extension on WidgetTester {
  Future<void> openCatalog(FakeBackend backend, {double textScale = 1}) async {
    await pumpApp(backend, textScale: textScale);
    await tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Hàng hóa'),
      ),
    );
    await settle();
  }

  Future<void> settle() async {
    for (var frame = 0; frame < 4; frame++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> search(String text) async {
    await enterText(find.byType(TextField), text);
    await pump(_searchDelay);
    await settle();
  }

  Future<void> chooseCategory(String name) async {
    await tap(find.byIcon(Icons.expand_more));
    await settle();
    await tap(
      find.descendant(of: find.byType(BottomSheet), matching: find.text(name)),
    );
    await settle();
  }
}

void main() {
  testWidgets('lists products with their codes and category', (tester) async {
    final backend = _catalogBackend()
      ..on(
        'GET',
        _products,
        (_) => jsonResponse(
          pageJson([
            productJson(
              skus: [
                skuJson(),
                skuJson(id: 'sku-2', code: 'CT-01-DE'),
                skuJson(id: 'sku-3', code: 'CT-01-XA'),
              ],
            ),
          ]),
        ),
      );
    await tester.openCatalog(backend);
    expect(find.text('Công tắc cảm ứng 1 nút'), findsOneWidget);
    expect(find.text('CT-01-TR và 2 mã khác\nCông tắc'), findsOneWidget);
    expect(backend.sent('GET', _products).single.query, isEmpty);
  });

  testWidgets('searching waits for a pause and can be cleared', (tester) async {
    final backend = _catalogBackend();
    await tester.openCatalog(backend);
    backend.on('GET', _products, (_) => jsonResponse(pageJson([])));
    await tester.enterText(find.byType(TextField), 'x');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), ' xyz ');
    await tester.pump(const Duration(milliseconds: 349));
    expect(backend.sent('GET', _products), hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.settle();
    expect(backend.sent('GET', _products), hasLength(2));
    expect(backend.sent('GET', _products).last.query, {'q': 'xyz'});
    expect(find.text('Không có hàng nào khớp với "xyz".'), findsOneWidget);
    await tester.tap(find.byTooltip('Xóa từ khóa'));
    await tester.settle();
    expect(backend.sent('GET', _products).last.query, isEmpty);
    expect(find.text('Chưa có hàng nào được đăng bán.'), findsOneWidget);
    expect(find.byTooltip('Xóa từ khóa'), findsNothing);
  });

  testWidgets('the keyword is limited to 100 characters', (tester) async {
    final backend = _catalogBackend();
    await tester.openCatalog(backend);
    await tester.search('a' * 120);
    expect(backend.sent('GET', _products).last.query['q'], 'a' * 100);
  });

  testWidgets('results of an older keyword are dropped', (tester) async {
    final backend = _catalogBackend();
    await tester.openCatalog(backend);
    final older = Completer<ResponseBody>();
    backend.on(
      'GET',
      _products,
      (request) => request.query['q'] == 'a'
          ? older.future
          : jsonResponse(pageJson([_named('product-2', 'Hàng mới')])),
    );
    await tester.search('a');
    expect(find.text('Công tắc cảm ứng 1 nút'), findsNothing);
    await tester.search('ab');
    older.complete(jsonResponse(pageJson([_named('product-3', 'Hàng cũ')])));
    await tester.settle();
    expect(find.text('Hàng mới'), findsOneWidget);
    expect(find.text('Hàng cũ'), findsNothing);
  });

  testWidgets('filters by a category chosen from the tree', (tester) async {
    final backend = _catalogBackend();
    await tester.openCatalog(backend);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.settle();
    final sheet = find.byType(BottomSheet);
    Offset position(String name) => tester.getTopLeft(
      find.descendant(of: sheet, matching: find.text(name)),
    );
    expect(position('Công tắc cảm ứng').dy, lessThan(position('Ổ cắm').dy));
    expect(
      position('Công tắc cảm ứng').dx,
      greaterThan(position('Công tắc').dx),
    );
    backend.on('GET', _products, (_) => jsonResponse(pageJson([])));
    await tester.tap(find.descendant(of: sheet, matching: find.text('Ổ cắm')));
    await tester.settle();
    expect(sheet, findsNothing);
    expect(backend.sent('GET', _products).last.query, {
      'categoryId': 'category-2',
    });
    expect(find.text('Chưa có hàng nào trong danh mục Ổ cắm.'), findsOneWidget);
    await tester.search('abc');
    expect(backend.sent('GET', _products).last.query, {
      'q': 'abc',
      'categoryId': 'category-2',
    });
    expect(
      find.text('Không có hàng nào khớp với "abc" trong danh mục Ổ cắm.'),
      findsOneWidget,
    );
    await tester.chooseCategory('Tất cả');
    expect(backend.sent('GET', _products).last.query, {'q': 'abc'});
  });

  testWidgets('closing the categories does not bring the keyboard back', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.openCatalog(_catalogBackend());
    await tester.showKeyboard(find.byType(TextField));
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tapText('Tất cả danh mục');
    for (final (title, selected) in [('Tất cả', true), ('Ổ cắm', false)]) {
      expect(
        tester.getSemantics(find.text(title)),
        isSemantics(label: title, isButton: true, isSelected: selected),
      );
    }
    await tester.tapText('Ổ cắm');
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
    semantics.dispose();
  });

  testWidgets('loads the next page', (tester) async {
    final backend = _catalogBackend()
      ..on(
        'GET',
        _products,
        (request) => jsonResponse(
          request.query['cursor'] == 'next'
              ? pageJson([_named('product-2', 'Hàng trang hai')])
              : pageJson([productJson()], nextCursor: 'next'),
        ),
      );
    await tester.openCatalog(backend);
    expect(find.text('Công tắc cảm ứng 1 nút'), findsOneWidget);
    expect(find.text('Hàng trang hai'), findsOneWidget);
    expect(backend.sent('GET', _products).last.query, {'cursor': 'next'});
  });

  for (final (change, apply) in <(String, Future<void> Function(WidgetTester))>[
    ('keyword', (tester) => tester.search('moi')),
    ('category', (tester) => tester.chooseCategory('Ổ cắm')),
  ]) {
    testWidgets('a new $change drops the page still loading', (tester) async {
      final nextPage = Completer<ResponseBody>();
      final backend = _catalogBackend()
        ..on(
          'GET',
          _products,
          (request) => switch (request.query) {
            {'cursor': _} => nextPage.future,
            final query when query.isEmpty => jsonResponse(
              pageJson([productJson()], nextCursor: 'next'),
            ),
            _ => jsonResponse(pageJson([_named('product-2', 'Hàng mới')])),
          },
        );
      await tester.openCatalog(backend);
      await apply(tester);
      nextPage.complete(
        jsonResponse(
          pageJson([_named('product-3', 'Hàng cũ')], nextCursor: 'older'),
        ),
      );
      await tester.settle();
      expect(find.text('Hàng mới'), findsOneWidget);
      expect(find.text('Công tắc cảm ứng 1 nút'), findsNothing);
      expect(find.text('Hàng cũ'), findsNothing);
      expect(backend.sent('GET', _products), hasLength(3));
    });
  }

  testWidgets('a failed list can be retried and pulled to refresh', (
    tester,
  ) async {
    final backend = _catalogBackend()
      ..on('GET', _products, (_) => throw connectionFailure());
    await tester.openCatalog(backend);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on(
      'GET',
      _products,
      (_) => jsonResponse(pageJson([productJson()])),
    );
    await tester.tap(find.text('Thử lại'));
    await tester.settle();
    expect(find.text('Công tắc cảm ứng 1 nút'), findsOneWidget);
    await tester.fling(
      find.text('Công tắc cảm ứng 1 nút'),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(backend.sent('GET', _products), hasLength(3));
    expect(backend.sent('GET', _categories), hasLength(2));
  });

  testWidgets('a category failure keeps the product list', (tester) async {
    final backend = _catalogBackend()
      ..on('GET', _categories, (_) => throw connectionFailure());
    await tester.openCatalog(backend);
    expect(find.text('Công tắc cảm ứng 1 nút'), findsOneWidget);
    expect(find.text('CT-01-TR'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.settle();
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on(
      'GET',
      _categories,
      (_) => jsonResponse({
        'items': [categoryJson(name: 'Đèn')],
      }),
    );
    await tester.tap(find.text('Thử lại'));
    await tester.settle();
    expect(
      find.descendant(of: find.byType(BottomSheet), matching: find.text('Đèn')),
      findsOneWidget,
    );
    expect(find.text('CT-01-TR\nĐèn'), findsOneWidget);
  });

  testWidgets('shows every detail and copies a code', (tester) async {
    final copied = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final backend = _catalogBackend()
      ..on('GET', '$_products/product-1', (_) => jsonResponse(productJson()));
    await tester.openCatalog(backend);
    await tester.tap(find.text('Công tắc cảm ứng 1 nút'));
    await tester.pumpAndSettle();
    for (final text in [
      'Công tắc',
      '24 tháng',
      '8%',
      'Mô tả',
      'Công tắc cảm ứng mặt kính',
      'Thông số',
      'Điện áp',
      '220 V',
      'Hướng dẫn lắp đặt',
      'Ngắt điện trước khi lắp.',
      'Mã hàng',
      'CT-01-TR',
      'Màu',
      'Trắng',
      '8930000000011',
      '20',
      'Theo serial/QR',
    ]) {
      await tester.scrollUntilVisible(
        find.text(text),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(text), findsOneWidget);
    }
    await tester.tapOn(find.byTooltip('Sao chép mã hàng'));
    expect(copied, [
      {'text': 'CT-01-TR'},
    ]);
    expect(find.text('Đã sao chép mã hàng CT-01-TR'), findsOneWidget);
    await tester.longPress(find.text('CT-01-TR'));
    await tester.pumpAndSettle();
    expect(copied, hasLength(2));
  });

  testWidgets('hides what a product does not have', (tester) async {
    final backend = _catalogBackend()
      ..on(
        'GET',
        '$_products/product-1',
        (_) => jsonResponse(
          productJson(
            categoryId: 'category-hidden',
            description: null,
            specs: [],
            installationGuide: null,
            warrantyMonths: 0,
            skus: [
              skuJson(
                attributes: {},
                barcode: null,
                caseQuantity: null,
                trackingMode: 'QUANTITY',
              ),
            ],
          ),
        ),
      );
    await tester.openCatalog(backend);
    await tester.tap(find.text('Công tắc cảm ứng 1 nút'));
    await tester.pumpAndSettle();
    expect(find.text('Không bảo hành'), findsOneWidget);
    expect(find.text('Theo số lượng'), findsOneWidget);
    for (final label in [
      'Danh mục',
      'Mô tả',
      'Thông số',
      'Hướng dẫn lắp đặt',
      'Barcode',
      'Số lượng mỗi thùng',
    ]) {
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('a discontinued product is reported clearly', (tester) async {
    const gone = 'Hàng này đã ngừng bán hoặc không còn trong danh mục.';
    ResponseBody notFound(FakeRequest _) =>
        problemResponse(404, 'product-not-found', 'Không tìm thấy sản phẩm');
    final backend = _catalogBackend()
      ..on('GET', '$_products/product-1', notFound);
    await tester.openCatalog(backend);
    await tester.tap(find.text('Công tắc cảm ứng 1 nút'));
    await tester.pumpAndSettle();
    expect(find.text(gone), findsOneWidget);
    expect(find.text('Mã hàng'), findsNothing);
    backend.on(
      'GET',
      '$_products/product-1',
      (_) => jsonResponse(productJson()),
    );
    await tester.tapText('Thử lại');
    expect(find.text(gone), findsNothing);
    expect(find.text('24 tháng'), findsOneWidget);
    backend.on('GET', '$_products/product-1', notFound);
    await tester.fling(find.text('24 tháng'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text(gone), findsOneWidget);
  });

  testWidgets('larger text does not overflow', (tester) async {
    const long = 'Công tắc cảm ứng mặt kính cường lực viền nhôm bốn nút bấm';
    final product = productJson(
      name: long,
      specs: [
        {'name': long, 'value': long},
      ],
      skus: [
        skuJson(code: 'CT-CAM-UNG-4-NUT-VIEN-NHOM-MAU-TRANG-NGOC-TRAI-01'),
        skuJson(id: 'sku-2', code: 'CT-02'),
      ],
    );
    final backend = _catalogBackend()
      ..on('GET', _products, (_) => jsonResponse(pageJson([product])))
      ..on('GET', '$_products/product-1', (_) => jsonResponse(product));
    await tester.openCatalog(backend, textScale: 1.3);
    await tester.chooseCategory('Công tắc cảm ứng');
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(long));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
