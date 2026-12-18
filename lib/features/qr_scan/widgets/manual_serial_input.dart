import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/features/qr_scan/constants/qr_scan_strings.dart';

/// Ô nhập serial thủ công. Tự quản lý controller, chỉ xoá nội dung khi
/// [onSubmit] trả về `true`.
class ManualSerialInput extends StatefulWidget {
  final Future<bool> Function(String serial) onSubmit;
  final bool isSubmitting;

  const ManualSerialInput({
    super.key,
    required this.onSubmit,
    this.isSubmitting = false,
  });

  @override
  State<ManualSerialInput> createState() => _ManualSerialInputState();
}

class _ManualSerialInputState extends State<ManualSerialInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    final success = await widget.onSubmit(_controller.text);
    if (success && mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            QrScanStrings.manualTitle,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('qr_manual_serial_field'),
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleSubmit(),
                  decoration: InputDecoration(
                    hintText: QrScanStrings.manualHint,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: widget.isSubmitting ? null : _handleSubmit,
                child: widget.isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(QrScanStrings.addButton),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
