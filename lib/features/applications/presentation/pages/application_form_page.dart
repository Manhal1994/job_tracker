import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

class ApplicationFormPage extends StatefulWidget {
  const ApplicationFormPage({this.initial, super.key});
  final JobApplication? initial;

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _company =
      TextEditingController(text: widget.initial?.company ?? '');
  late final _position =
      TextEditingController(text: widget.initial?.position ?? '');
  late final _notes = TextEditingController(text: widget.initial?.notes ?? '');
  late DateTime? _followUp = widget.initial?.followUpAt;

  @override
  void dispose() {
    _company.dispose();
    _position.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickFollowUp() async {
    final now = DateTime.now();
    final current = _followUp;
    final picked = await showDatePicker(
      context: context,
      initialDate: (current != null && current.isAfter(now))
          ? current
          : now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) {
      // Reminder fires at 09:00 on the chosen day.
      setState(
        () => _followUp = DateTime(picked.year, picked.month, picked.day, 9),
      );
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final initial = widget.initial;
    context.pop(
      JobApplication(
        id: initial?.id ?? const Uuid().v4(),
        company: _company.text.trim(),
        position: _position.text.trim(),
        status: initial?.status ?? ApplicationStatus.applied,
        appliedAt: initial?.appliedAt ?? DateTime.now(),
        notes: _notes.text.trim(),
        followUpAt: _followUp,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.requiredField : null;
    final followUp = _followUp;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? l10n.addApplication : l10n.editApplication,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('companyField'),
              controller: _company,
              decoration: InputDecoration(labelText: l10n.company),
              validator: required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('positionField'),
              controller: _position,
              decoration: InputDecoration(labelText: l10n.position),
              validator: required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('notesField'),
              controller: _notes,
              decoration: InputDecoration(labelText: l10n.notes),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('followUpButton'),
              icon: const Icon(Icons.notifications_outlined),
              label: Text(
                followUp == null
                    ? l10n.followUpDate
                    : MaterialLocalizations.of(context)
                        .formatMediumDate(followUp),
              ),
              onPressed: _pickFollowUp,
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('saveButton'),
              onPressed: _submit,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
