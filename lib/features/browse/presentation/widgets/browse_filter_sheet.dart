import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_controller.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_provider.dart';

class BrowseFilterSheet extends ConsumerStatefulWidget {
  const BrowseFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => const BrowseFilterSheet(),
    );
  }

  @override
  ConsumerState<BrowseFilterSheet> createState() => _BrowseFilterSheetState();
}

class _BrowseFilterSheetState extends ConsumerState<BrowseFilterSheet> {
  String? _selectedGenre;
  final Set<String> _selectedSources = {};
  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  String? _selectedStatus;
  String? _selectedLength;
  int? _minCount;
  int? _maxCount;

  @override
  void initState() {
    super.initState();
    final query = ref.read(browseControllerProvider.notifier).query;
    _selectedGenre = query.genre;
    _selectedStatus = query.novelStatus;
    if (query.source != null) _selectedSources.add(query.source!);
    _minCount = query.characterCountStart;
    _maxCount = query.characterCountEnd;
    _selectedLength = _lengthForRange(_minCount, _maxCount);
    _fromController = TextEditingController(
      text: _minCount == null ? '' : _formatCount(_minCount!),
    );
    _toController = TextEditingController(
      text: _maxCount == null ? '' : _formatCount(_maxCount!),
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  void _toggleValue(Set<String> values, String value) {
    setState(() {
      if (!values.remove(value)) values.add(value);
    });
  }

  void _reset() {
    setState(() {
      _selectedSources.clear();
      _selectedGenre = null;
      _selectedStatus = null;
      _selectedLength = null;
      _minCount = null;
      _maxCount = null;
    });
    _syncCountFields();
  }

  void _selectStatus(String status) {
    setState(() {
      _selectedStatus = _selectedStatus == status ? null : status;
    });
  }

  static const Map<String, ({int? min, int? max})> _lengthRanges = {
    '0 - 20,000': (min: 0, max: 20000),
    '20,000 - 100,000': (min: 20000, max: 100000),
    '100,000 - 1,000,000': (min: 100000, max: 1000000),
    '>1,000,000': (min: 1000000, max: null),
  };

  String? _lengthForRange(int? min, int? max) {
    for (final entry in _lengthRanges.entries) {
      if (entry.value.min == min && entry.value.max == max) return entry.key;
    }
    return null;
  }

  void _selectLength(String length) {
    setState(() {
      final isDeselect = _selectedLength == length;
      _selectedLength = isDeselect ? null : length;
      final range = isDeselect ? null : _lengthRanges[length];
      _minCount = range?.min;
      _maxCount = range?.max;
      _syncCountFields();
    });
  }

  void _syncCountFields() {
    _fromController.text = _minCount == null ? '' : _formatCount(_minCount!);
    _toController.text = _maxCount == null ? '' : _formatCount(_maxCount!);
  }

  void _updateCharacterStart(String value) {
    setState(() {
      _minCount = _parseCount(value);
      if (_minCount != null && _maxCount != null && _minCount! > _maxCount!) {
        _maxCount = _minCount;
      }
      _selectedLength = null;
    });
  }

  void _updateCharacterEnd(String value) {
    setState(() {
      _maxCount = _parseCount(value);
      if (_minCount != null && _maxCount != null && _maxCount! < _minCount!) {
        _minCount = _maxCount;
      }
      _selectedLength = null;
    });
  }

  void _apply() {
    final notifier = ref.read(browseControllerProvider.notifier);
    notifier.applyQuery(
      notifier.query.copyWith(
        genre: _selectedGenre,
        source: _selectedSources.isEmpty ? null : _selectedSources.first,
        novelStatus: _selectedStatus,
        characterCountStart: _minCount,
        characterCountEnd: _maxCount,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final genresAsync = ref.watch(genresProvider);
    final statusesAsync = ref.watch(novelStatusesProvider);
    final sourcesAsync = ref.watch(novelSourcesProvider);
    final masterData = [genresAsync, statusesAsync, sourcesAsync];
    final isLoading = masterData.any((value) => value.isLoading);
    final hasError = masterData.any((value) => value.hasError);

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: _reset,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.muted,
                      textStyle: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.sage,
                        ),
                      ),
                    )
                  : hasError
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Failed to load filters',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Section(
                            title: 'Genre',
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 10,
                              children: [
                                for (final genre in genresAsync.requireValue)
                                  _FilterChip(
                                    label: genre.label,
                                    selected: _selectedGenre == genre.value,
                                    onTap: () => setState(() {
                                      _selectedGenre =
                                          _selectedGenre == genre.value
                                          ? null
                                          : genre.value;
                                    }),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _Section(
                            title: 'Status',
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 10,
                              children: [
                                for (final novelStatus
                                    in statusesAsync.requireValue)
                                  _StatusChip(
                                    label: novelStatus.label,
                                    color: Color(int.parse(novelStatus.color)),
                                    selected:
                                        _selectedStatus == novelStatus.value,
                                    onTap: () =>
                                        _selectStatus(novelStatus.value),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _Section(
                            title: 'Character Count',
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _CountField(
                                        label: 'From',
                                        hint: 'No min',
                                        controller: _fromController,
                                        onChanged: _updateCharacterStart,
                                        onEditingComplete: _syncCountFields,
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        '–',
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: _CountField(
                                        label: 'To',
                                        hint: 'No max',
                                        controller: _toController,
                                        onChanged: _updateCharacterEnd,
                                        onEditingComplete: _syncCountFields,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _StoryLengthChip(
                                            label: '0 - 20,000',
                                            selected:
                                                _selectedLength == '0 - 20,000',
                                            onTap: () =>
                                                _selectLength('0 - 20,000'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _StoryLengthChip(
                                            label: '20,000 - 100,000',
                                            selected:
                                                _selectedLength ==
                                                '20,000 - 100,000',
                                            onTap: () => _selectLength(
                                              '20,000 - 100,000',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _StoryLengthChip(
                                            label: '100,000 - 1,000,000',
                                            selected:
                                                _selectedLength ==
                                                '100,000 - 1,000,000',
                                            onTap: () => _selectLength(
                                              '100,000 - 1,000,000',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _StoryLengthChip(
                                            label: '>1,000,000',
                                            selected:
                                                _selectedLength == '>1,000,000',
                                            onTap: () =>
                                                _selectLength('>1,000,000'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _Section(
                            title: 'Source',
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 10,
                              children: [
                                for (final source in sourcesAsync.requireValue)
                                  _FilterChip(
                                    label: source.label,
                                    selected: _selectedSources.contains(
                                      source.value,
                                    ),
                                    onTap: () => _toggleValue(
                                      _selectedSources,
                                      source.value,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _apply,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.sage,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: AppFontSizes.body,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i != 0 && (text.length - i) % 3 == 0) buffer.write(',');
      buffer.write(text[i]);
    }
    return buffer.toString();
  }

  int? _parseCount(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: AppFontSizes.subText,
            fontWeight: FontWeight.w800,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Pill(
      selected: selected,
      onTap: onTap,
      child: Text(label, style: _chipTextStyle(selected)),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Pill(
      selected: selected,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(label, style: _chipTextStyle(selected)),
        ],
      ),
    );
  }
}

class _StoryLengthChip extends StatelessWidget {
  const _StoryLengthChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Pill(
      selected: selected,
      onTap: onTap,
      minWidth: double.infinity,
      child: Center(child: Text(label, style: _chipTextStyle(selected))),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.child,
    required this.selected,
    required this.onTap,
    this.minWidth,
  });

  final Widget child;
  final bool selected;
  final VoidCallback onTap;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppColors.sage : const Color(0xFFE8E0CF);

    return Material(
      color: selected ? AppColors.sage.withValues(alpha: 0.14) : Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          constraints: BoxConstraints(minWidth: minWidth ?? 0, minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _CountField extends StatelessWidget {
  const _CountField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.onEditingComplete,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onEditingComplete;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E0CF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: AppFontSizes.badge,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 3),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: false,
              signed: false,
            ),
            textInputAction: TextInputAction.done,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: onChanged,
            onTap: () {
              controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: controller.text.length,
              );
            },
            onSubmitted: (_) => onEditingComplete(),
            onEditingComplete: onEditingComplete,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: hint,
              hintStyle: const TextStyle(
                color: AppColors.muted,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            style: const TextStyle(
              color: Color(0xFF36433C),
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

TextStyle _chipTextStyle(bool selected) {
  return TextStyle(
    color: selected ? AppColors.deepgreen : const Color(0xFF5E6D62),
    fontSize: 13,
    fontWeight: FontWeight.w800,
  );
}
