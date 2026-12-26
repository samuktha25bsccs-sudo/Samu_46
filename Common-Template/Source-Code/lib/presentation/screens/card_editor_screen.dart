import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/picture_catalog.dart';
import '../../data/models/activity_card.dart';
import '../../data/models/step_item.dart';
import '../../state/routine_provider.dart';

/// Full-screen caregiver editor for creating/updating a picture card and its micro-steps.
class CardEditorScreen extends StatefulWidget {
  const CardEditorScreen({
    super.key,
    required this.routineId,
    this.existing,
  });

  final String routineId;
  final ActivityCard? existing;

  @override
  State<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends State<CardEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _timeCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _starsCtrl;
  late String _iconId;
  late String _colorKey;
  late List<TextEditingController> _stepCtrls;

  @override
  void initState() {
    super.initState();
    final card = widget.existing;
    _titleCtrl = TextEditingController(text: card?.title ?? '');
    _noteCtrl = TextEditingController(text: card?.note ?? '');
    _timeCtrl = TextEditingController(text: card?.timeLabel ?? '');
    _durationCtrl = TextEditingController(text: '${card?.durationMinutes ?? 5}');
    _starsCtrl = TextEditingController(text: '${card?.stars ?? 1}');
    _iconId = card?.iconId ?? 'wake';
    _colorKey = card?.colorKey ?? 'teal';
    _stepCtrls = (card != null && card.steps.isNotEmpty)
        ? card.steps.map((s) => TextEditingController(text: s.text)).toList()
        : [TextEditingController()];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    _timeCtrl.dispose();
    _durationCtrl.dispose();
    _starsCtrl.dispose();
    for (final c in _stepCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<RoutineProvider>();
    final cardId = widget.existing?.id ?? provider.newId();

    final steps = <StepItem>[];
    for (var i = 0; i < _stepCtrls.length; i++) {
      final text = _stepCtrls[i].text.trim();
      if (text.isNotEmpty) {
        final existingStep = (widget.existing != null && i < widget.existing!.steps.length)
            ? widget.existing!.steps[i]
            : null;
        steps.add(
          StepItem(
            id: existingStep?.id ?? provider.newId(),
            cardId: cardId,
            text: text,
            sortOrder: steps.length,
            isDone: existingStep?.isDone ?? false,
          ),
        );
      }
    }

    final saved = ActivityCard(
      id: cardId,
      routineId: widget.routineId,
      title: _titleCtrl.text.trim(),
      iconId: _iconId,
      colorKey: _colorKey,
      durationMinutes: (int.tryParse(_durationCtrl.text.trim()) ?? 5).clamp(1, 120),
      stars: (int.tryParse(_starsCtrl.text.trim()) ?? 1).clamp(1, 10),
      sortOrder: widget.existing?.sortOrder ?? 0,
      timeLabel: _timeCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      isCompleted: widget.existing?.isCompleted ?? false,
      steps: steps,
    );

    await provider.saveCard(saved);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New Picture Card' : 'Edit Picture Card'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Activity Title *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteCtrl,
              decoration: const InputDecoration(labelText: 'Gentle Cue / Note (optional)'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _timeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Time Label',
                      hintText: '7:15 AM',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Mins'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _starsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stars'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Card Color Theme', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: AppColors.colorKeys.map((key) {
                final pair = AppColors.cardColorPair(key, isDark: isDark);
                final selected = _colorKey == key;
                return GestureDetector(
                  onTap: () => setState(() => _colorKey = key),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: pair.swatch,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? scheme.onSurface : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            const Text('Choose Picture Icon', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.95,
              ),
              itemCount: PictureCatalog.items.length,
              itemBuilder: (_, index) {
                final item = PictureCatalog.items[index];
                final selected = _iconId == item.id;
                return InkWell(
                  onTap: () => setState(() => _iconId = item.id),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    decoration: BoxDecoration(
                      color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? scheme.primary : scheme.outline,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 26, color: selected ? scheme.primary : scheme.onSurface),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Small Steps Checklist', style: TextStyle(fontWeight: FontWeight.w800)),
                TextButton.icon(
                  onPressed: () => setState(() => _stepCtrls.add(TextEditingController())),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Step'),
                ),
              ],
            ),
            for (var i = 0; i < _stepCtrls.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stepCtrls[i],
                        decoration: InputDecoration(hintText: 'Step ${i + 1}...'),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
                      onPressed: () {
                        setState(() {
                          _stepCtrls[i].dispose();
                          _stepCtrls.removeAt(i);
                        });
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Picture Card'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
