import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/domain/models/product.dart';
import 'package:flutter_test_api/ui/catalog/view_models/category_names.dart';
import 'package:flutter_test_api/ui/catalog/view_models/product_detail_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/info_row.dart';
import 'package:flutter_test_api/ui/core/widgets/section_title.dart';
import 'package:provider/provider.dart';

final _trailingZeros = RegExp(r'\.0+$|(?<=\.\d)0+$');

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.orgId,
    required this.productId,
  });

  final String orgId;
  final String productId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        ProductDetailViewModel(context.read(), orgId, productId)..refresh(),
    builder: (context, _) {
      final viewModel = context.read<ProductDetailViewModel>();
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết hàng')),
        body: RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const .only(bottom: 24),
            children: [
              AsyncContent(
                command: viewModel.load,
                onRetry: viewModel.load.execute,
                builder: (context, product) => ListenableBuilder(
                  listenable: viewModel.categories,
                  builder: (context, _) => _ProductDetails(
                    product: product,
                    categoryName: viewModel.categories.nameOf(
                      product.categoryId,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails({required this.product, required this.categoryName});

  final Product product;
  final String? categoryName;

  String get _vatRate =>
      product.vatRate.replaceFirst(_trailingZeros, '').replaceFirst('.', ',');

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: const .fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 4,
            children: [
              if (categoryName case final name?)
                Text(name, style: textTheme.titleMedium),
              Text(product.name, style: textTheme.headlineMedium),
            ],
          ),
        ),
        Padding(
          padding: const .symmetric(horizontal: 20),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: .stretch,
              spacing: 12,
              children: [
                Expanded(
                  child: _Fact(
                    label: 'Bảo hành',
                    value: switch (product.warrantyMonths) {
                      0 => 'Không bảo hành',
                      final months => '$months tháng',
                    },
                  ),
                ),
                Expanded(
                  child: _Fact(label: 'Thuế suất', value: '$_vatRate%'),
                ),
              ],
            ),
          ),
        ),
        if (product.description case final description?
            when description.isNotEmpty) ...[
          const SectionTitle('Mô tả'),
          _Paragraph(description),
        ],
        if (product.specs.isNotEmpty) ...[
          const SectionTitle('Thông số'),
          CardGroup(
            margin: const .symmetric(horizontal: 20),
            children: [
              for (final spec in product.specs)
                InfoRow(label: spec.name, value: spec.value),
            ],
          ),
        ],
        if (product.installationGuide case final guide?
            when guide.isNotEmpty) ...[
          const SectionTitle('Hướng dẫn lắp đặt'),
          _Paragraph(guide),
        ],
        const SectionTitle('Mã hàng'),
        CardGroup(
          margin: const .symmetric(horizontal: 20),
          children: [for (final sku in product.skus) _SkuDetails(sku)],
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        spacing: 4,
        children: [
          Text(label, style: textTheme.bodySmall),
          Text(value, style: textTheme.headlineSmall),
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .symmetric(horizontal: 20, vertical: 8),
    child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
  );
}

class _SkuDetails extends StatelessWidget {
  const _SkuDetails(this.sku);

  final Sku sku;

  Future<void> _copyCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: sku.code));
    if (context.mounted) {
      showMessage(context, 'Đã sao chép mã hàng ${sku.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onLongPress: () => _copyCode(context),
      child: Padding(
        padding: const .symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Padding(
              padding: const .only(left: 20, right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(sku.code, style: theme.textTheme.titleSmall),
                  ),
                  IconButton(
                    tooltip: 'Sao chép mã hàng',
                    icon: const Icon(Icons.copy),
                    onPressed: () => _copyCode(context),
                  ),
                ],
              ),
            ),
            for (final MapEntry(:key, :value) in sku.attributes.entries)
              InfoRow(label: key, value: value),
            if (sku.barcode case final barcode? when barcode.isNotEmpty)
              InfoRow(label: 'Barcode', value: barcode),
            if (sku.caseQuantity case final quantity?)
              InfoRow(label: 'Số lượng mỗi thùng', value: '$quantity'),
            InfoRow(
              label: 'Cách theo dõi',
              value: switch (sku.trackingMode) {
                .serialQr => 'Theo serial/QR',
                .quantity => 'Theo số lượng',
              },
            ),
          ],
        ),
      ),
    );
  }
}
