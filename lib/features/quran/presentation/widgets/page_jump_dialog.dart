import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_mushaf/quran_mushaf.dart';

import '../../../../core/utils/arabic_digits.dart';

Future<int?> showPageJumpDialog(
  BuildContext context, {
  required int currentPage,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _PageJumpDialog(currentPage: currentPage),
  );
}

class _PageJumpDialog extends StatefulWidget {
  const _PageJumpDialog({required this.currentPage});

  final int currentPage;

  @override
  State<_PageJumpDialog> createState() => _PageJumpDialogState();
}

class _PageJumpDialogState extends State<_PageJumpDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentPage.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(foldArabicDigits(_controller.text.trim()));
    if (parsed == null || parsed < 1 || parsed > MadinaPageData.totalPages) {
      setState(() {
        _errorText =
            'أدخل رقم صفحة من ١ إلى ${toArabicIndicDigits(MadinaPageData.totalPages)}.';
      });
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('الانتقال إلى صفحة'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.go,
        maxLength: 4,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]')),
        ],
        decoration: InputDecoration(
          labelText: 'رقم الصفحة',
          hintText: '١–${toArabicIndicDigits(MadinaPageData.totalPages)}',
          errorText: _errorText,
          counterText: '',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _submit, child: const Text('انتقال')),
      ],
    );
  }
}
