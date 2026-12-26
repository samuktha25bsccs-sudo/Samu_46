import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/database/seed_data.dart';
import '../../data/models/reward_item.dart';
import '../../state/routine_provider.dart';

Future<void> showRewardEditorSheet(BuildContext context, {RewardItem? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _RewardEditorSheet(existing: existing),
  );
}

class _RewardEditorSheet extends StatefulWidget {
  const _RewardEditorSheet({this.existing});

  final RewardItem? existing;

  @override
  State<_RewardEditorSheet> createState() => _RewardEditorSheetState();
}

class _RewardEditorSheetState extends State<_RewardEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _costCtrl;
  late String _emoji;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    _costCtrl = TextEditingController(text: '${widget.existing?.cost ?? 10}');
    _emoji = widget.existing?.emoji ?? '⭐';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'New Reward' : 'Edit Reward',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Reward Title *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Short Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stars Needed'),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SeedData.rewardEmojis.map((em) {
                return ChoiceChip(
                  label: Text(em, style: const TextStyle(fontSize: 18)),
                  selected: _emoji == em,
                  onSelected: (_) => setState(() => _emoji = em),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final provider = context.read<RoutineProvider>();
                final reward = RewardItem(
                  id: widget.existing?.id ?? provider.newId(),
                  title: _titleCtrl.text.trim(),
                  description: _descCtrl.text.trim(),
                  emoji: _emoji,
                  cost: (int.tryParse(_costCtrl.text.trim()) ?? 10).clamp(1, 200),
                  redeemedCount: widget.existing?.redeemedCount ?? 0,
                );
                await provider.saveReward(reward);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Save Reward'),
            ),
          ],
        ),
      ),
    );
  }
}
