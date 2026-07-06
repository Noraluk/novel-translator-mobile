import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_provider.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_source.dart';

/// Shared field styling so the source dropdown and the URL field read as one
/// set and match the cream/sage look used across the app (see the browse
/// filter sheet).
const Color _fieldBorder = Color(0xFFE8E0CF);
const Color _fieldText = Color(0xFF36433C);

/// Source pre-selected when the dialog opens. Kept only if the sources
/// endpoint actually returns it (see [_SourceDropdown]).
const String _defaultSource = 'kakuyomu';

/// Dialog that lets the user add (crawl) a novel by picking a [source] and
/// pasting its [url]. Returns `true` when a novel was successfully added.
class AddNovelDialog extends ConsumerStatefulWidget {
  const AddNovelDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => const AddNovelDialog(),
    );
    return added ?? false;
  }

  @override
  ConsumerState<AddNovelDialog> createState() => _AddNovelDialogState();
}

class _AddNovelDialogState extends ConsumerState<AddNovelDialog> {
  final _urlController = TextEditingController();
  String? _source = _defaultSource;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final url = _urlController.text.trim();
    final source = _source;

    if (source == null || source.isEmpty) {
      setState(() => _errorMessage = 'Please select a source.');
      return;
    }
    if (url.isEmpty) {
      setState(() => _errorMessage = 'Please paste the novel URL.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(addNovelProvider)(source: source, url: url);
      if (mounted) Navigator.of(context).pop(true);
    } on NetworkException catch (e) {
      if (mounted) setState(() => _errorMessage = _messageFor(e));
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage = 'Something went wrong. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _messageFor(NetworkException e) {
    switch (e.code) {
      case 'duplicate_novel_url':
        return 'This novel has already been added.';
      case 'unsupported_novel_source':
        return 'This source is not supported. Please pick another one.';
      default:
        return e.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sourcesAsync = ref.watch(novelSourcesProvider);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.sage.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    color: AppColors.deepgreen,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Add a novel',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _fieldText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Pick a source and paste the novel link to add it.',
              style: TextStyle(
                fontSize: AppFontSizes.caption,
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            const _FieldLabel('Source'),
            const SizedBox(height: 8),
            sourcesAsync.when(
              loading: () => const _FieldShell(
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.sage,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Loading sources…',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              error: (_, _) => const _FieldShell(
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: Colors.redAccent,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Could not load sources.',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ],
                ),
              ),
              data: (sources) => _SourceDropdown(
                sources: sources,
                value: _source,
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _source = value),
              ),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Novel URL'),
            const SizedBox(height: 8),
            TextField(
              controller: _urlController,
              enabled: !_submitting,
              keyboardType: TextInputType.url,
              autocorrect: false,
              style: const TextStyle(
                color: _fieldText,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: _fieldDecoration(
                hint: 'https://kakuyomu.jp/works/...',
                prefixIcon: const Icon(
                  Icons.link_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECEC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Color(0xFFB3261E),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.muted,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSizes.body,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.deepgreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: AppFontSizes.body,
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Add'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Small uppercase caption used above each field, matching the filter sheet.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: AppFontSizes.subText,
        fontWeight: FontWeight.w800,
        letterSpacing: 2.5,
      ),
    );
  }
}

/// A non-interactive field-shaped container (used for the source loading /
/// error states) so those states line up with the real dropdown.
class _FieldShell extends StatelessWidget {
  const _FieldShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _fieldBorder),
      ),
      child: child,
    );
  }
}

class _SourceDropdown extends StatelessWidget {
  const _SourceDropdown({
    required this.sources,
    required this.value,
    required this.onChanged,
  });

  final List<NovelSource> sources;
  final String? value;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    // Guard against a pre-selected value the endpoint didn't return —
    // DropdownButtonFormField asserts the value matches exactly one item.
    final effectiveValue = sources.any((s) => s.value == value) ? value : null;

    return DropdownButtonFormField<String>(
      initialValue: effectiveValue,
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.muted,
      ),
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 3,
      style: const TextStyle(
        color: _fieldText,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      hint: Row(
        children: const [
          Icon(Icons.public_rounded, size: 19, color: AppColors.muted),
          SizedBox(width: 10),
          Text(
            'Select a source',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      decoration: _fieldDecoration(),
      items: [
        for (final source in sources)
          DropdownMenuItem(
            value: source.value,
            child: Row(
              children: [
                const Icon(
                  Icons.public_rounded,
                  size: 19,
                  color: AppColors.deepgreen,
                ),
                const SizedBox(width: 10),
                Text(source.label),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Shared themed decoration for the dropdown and URL field.
InputDecoration _fieldDecoration({String? hint, Widget? prefixIcon}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    hintText: hint,
    hintStyle: const TextStyle(
      color: AppColors.muted,
      fontSize: 15,
      fontWeight: FontWeight.w500,
    ),
    prefixIcon: prefixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    enabledBorder: border(_fieldBorder),
    disabledBorder: border(_fieldBorder.withValues(alpha: 0.6)),
    focusedBorder: border(AppColors.sage, 1.6),
    border: border(_fieldBorder),
  );
}
