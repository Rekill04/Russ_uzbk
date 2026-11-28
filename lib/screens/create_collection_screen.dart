import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/custom_collection.dart';
import '../presentation/providers/app_providers.dart';

class CreateCollectionScreen extends ConsumerStatefulWidget {
  const CreateCollectionScreen({super.key, this.existing});

  final CustomCollection? existing;

  @override
  ConsumerState<CreateCollectionScreen> createState() =>
      _CreateCollectionScreenState();
}

class _CreateCollectionScreenState
    extends ConsumerState<CreateCollectionScreen> {
  late final TextEditingController _title;
  late final List<_WordEntry> _words;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _words = widget.existing?.words
            .map((w) => _WordEntry(uzbek: w.uzbek, russian: w.russian))
            .toList() ??
        [_WordEntry()];
  }

  @override
  void dispose() {
    _title.dispose();
    for (final e in _words) {
      e.dispose();
    }
    super.dispose();
  }

  void _addWord() => setState(() => _words.add(_WordEntry()));

  void _removeWord(int i) {
    if (_words.length <= 1) return;
    setState(() {
      _words[i].dispose();
      _words.removeAt(i);
    });
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      _snack('Введите название подборки');
      return;
    }
    final words = _words
        .where((e) =>
            e.uzbek.text.trim().isNotEmpty &&
            e.russian.text.trim().isNotEmpty)
        .map((e) => CustomWord(
              uzbek: e.uzbek.text.trim(),
              russian: e.russian.text.trim(),
            ))
        .toList();
    if (words.isEmpty) {
      _snack('Добавьте хотя бы одно слово с обоими переводами');
      return;
    }

    final collection = CustomCollection(
      id: widget.existing?.id ??
          'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      words: words,
    );

    final notifier = ref.read(customCollectionsProvider.notifier);
    if (widget.existing != null) {
      notifier.update(collection);
    } else {
      notifier.add(collection);
    }
    Navigator.of(context).pop();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать' : 'Новая подборка'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _save,
              child: const Text(
                'Сохранить',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          TextField(
            controller: _title,
            autofocus: !isEditing,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Название подборки',
              hintStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textDisabled,
              ),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Text(
                'Слова',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(width: 8),
              Text(
                '${_words.length}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Узбекский',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Русский',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(width: 36),
              ],
            ),
          ),
          ...List.generate(
            _words.length,
            (i) => _WordRow(
              key: ObjectKey(_words[i]),
              entry: _words[i],
              canRemove: _words.length > 1,
              onRemove: () => _removeWord(i),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addWord,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Добавить слово'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordEntry {
  final TextEditingController uzbek;
  final TextEditingController russian;

  _WordEntry({String uzbek = '', String russian = ''})
      : uzbek = TextEditingController(text: uzbek),
        russian = TextEditingController(text: russian);

  void dispose() {
    uzbek.dispose();
    russian.dispose();
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({
    super.key,
    required this.entry,
    required this.canRemove,
    required this.onRemove,
  });

  final _WordEntry entry;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: _Field(controller: entry.uzbek, hint: 'sunflower'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Field(controller: entry.russian, hint: 'подсолнух'),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 32,
            height: 32,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: canRemove
                    ? AppColors.textMuted
                    : AppColors.textDisabled,
              ),
              onPressed: canRemove ? onRemove : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.none,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 14, color: AppColors.textDisabled),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        isDense: true,
      ),
    );
  }
}
