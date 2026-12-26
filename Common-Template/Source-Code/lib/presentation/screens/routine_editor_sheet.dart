import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/picture_catalog.dart';
import '../../data/models/routine.dart';
import '../../state/routine_provider.dart';

Future<void> showRoutineEditorSheet(BuildContext context, {Routine? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _RoutineEditorSheet(existing: existing),
  );
}

class _RoutineEditorSheet extends StatefulWidget {
  const _RoutineEditorSheet({this.existing});

  final Routine? existing;

  @override
  State<_RoutineEditorSheet> createState() => _RoutineEditorSheetState();
}

class _RoutineEditorSheetState extends State<_RoutineEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late String _iconKey;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    _iconKey = widget.existing?.iconKey ?? 'star';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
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
              widget.existing == null ? 'New Routine' : 'Rename Routine',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Routine Name *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Short Description'),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: ['sun', 'afternoon', 'moon', 'star'].map((key) {
                return ChoiceChip(
                  avatar: Icon(PictureCatalog.routineIcon(key), size: 17),
                  label: Text(key),
                  selected: _iconKey == key,
                  onSelected: (_) => setState(() => _iconKey = key),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                await context.read<RoutineProvider>().saveRoutine(
                      id: widget.existing?.id,
                      name: _nameCtrl.text,
                      description: _descCtrl.text,
                      iconKey: _iconKey,
                      colorKey: widget.existing?.colorKey ?? 'teal',
                    );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Save Routine'),
            ),
          ],
        ),
      ),
    );
  }
}
