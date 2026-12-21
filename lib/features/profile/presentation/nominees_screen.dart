import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../data/profile_repository.dart';
import '../domain/investor_profile.dart';

/// Add nominees with their shares, or opt out. Saving replaces the list.
class NomineesScreen extends ConsumerWidget {
  const NomineesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.nominees)),
    body: AppAdaptiveBody(
      selectedTab: AppTab.profile,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.l10n.nomineesIntro),
          const SizedBox(height: 12),
          AppAsyncView(
            value: ref.watch(nomineesProvider),
            onRetry: () => ref.invalidate(nomineesProvider),
            builder: (saved) => _NomineeEditor(saved),
          ),
        ],
      ),
    ),
  );
}

class _NomineeEditor extends ConsumerStatefulWidget {
  const _NomineeEditor(this.saved);

  final NomineeChoice saved;

  @override
  ConsumerState<_NomineeEditor> createState() => _NomineeEditorState();
}

class _NomineeEditorState extends ConsumerState<_NomineeEditor> {
  // The most a mutual fund folio takes, and the most the API and its database accept.
  static const _maxNominees = 3;

  late bool _optOut = widget.saved.optedOut;
  late final List<Nominee> _nominees = [...widget.saved.nominees];
  bool _busy = false;
  String? _error;

  double get _totalShare =>
      _nominees.fold(0, (total, nominee) => total + nominee.sharePct);

  Future<void> _save() async {
    final l10n = context.l10n;
    final problem = _optOut
        ? null
        : _nominees.isEmpty
        ? l10n.nomineeRequired
        : (_totalShare - 100).abs() > .001
        ? l10n.nomineeShareTotal(_formatShare(_totalShare))
        : null;
    if (problem != null) return setState(() => _error = problem);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .saveNominees(_optOut ? const [] : _nominees);
      if (!mounted) return;
      showMessage(context, l10n.nomineesSaved);
      ref.invalidate(nomineesProvider);
      await Navigator.maybePop(context);
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Adds a nominee, or changes the one at [index].
  Future<void> _edit([int? index]) async {
    final nominee = await showModalBottomSheet<Nominee>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NomineeSheet(
        nominee: index == null ? null : _nominees[index],
        suggestedShare: (100 - _totalShare).clamp(0, 100).toDouble(),
      ),
    );
    if (nominee == null || !mounted) return;
    setState(() {
      _error = null;
      index == null ? _nominees.add(nominee) : _nominees[index] = nominee;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_optOut) ...[
          Card(
            child: _nominees.isEmpty
                ? AppMessageState(
                    icon: Icons.group_outlined,
                    message: l10n.noNominees,
                  )
                : Column(
                    children: [
                      for (final (index, nominee) in _nominees.indexed)
                        ListTile(
                          key: ValueKey('nominee-$index'),
                          onTap: _busy ? null : () => _edit(index),
                          title: Text(nominee.fullName),
                          subtitle: Text(
                            [
                              relationshipLabel(l10n, nominee.relationship),
                              '${_formatShare(nominee.sharePct)}%',
                              if (nominee.guardianName != null)
                                l10n.guardianIs(nominee.guardianName!),
                            ].join(' · '),
                          ),
                          trailing: IconButton(
                            tooltip: l10n.remove,
                            onPressed: _busy
                                ? null
                                : () =>
                                      setState(() => _nominees.removeAt(index)),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ),
                    ],
                  ),
          ),
          if (_nominees.length < _maxNominees)
            TextButton.icon(
              key: const ValueKey('nominee-add'),
              onPressed: _busy ? null : _edit,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addNominee),
            ),
        ],
        SwitchListTile(
          key: const ValueKey('nominee-opt-out'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.nomineeOptOut),
          subtitle: Text(l10n.nomineeOptOutNote),
          value: _optOut,
          onChanged: _busy
              ? null
              : (value) => setState(() {
                  _optOut = value;
                  _error = null;
                }),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
        const SizedBox(height: 12),
        PrimaryButton(
          key: const ValueKey('nominee-save'),
          label: l10n.save,
          loading: _busy,
          onPressed: _save,
        ),
      ],
    );
  }
}

String _formatShare(double share) =>
    share.toStringAsFixed(share % 1 == 0 ? 0 : 2);

/// Sent to the API as written here; shown in the app's language.
const _relationships = [
  'Spouse',
  'Father',
  'Mother',
  'Son',
  'Daughter',
  'Brother',
  'Sister',
  'Other',
];

String relationshipLabel(AppLocalizations l10n, String relationship) =>
    switch (relationship.toLowerCase()) {
      'spouse' => l10n.relationSpouse,
      'father' => l10n.relationFather,
      'mother' => l10n.relationMother,
      'son' => l10n.relationSon,
      'daughter' => l10n.relationDaughter,
      'brother' => l10n.relationBrother,
      'sister' => l10n.relationSister,
      'other' => l10n.relationOther,
      _ => relationship,
    };

class _NomineeSheet extends StatefulWidget {
  const _NomineeSheet({this.nominee, required this.suggestedShare});

  final Nominee? nominee;
  final double suggestedShare;

  @override
  State<_NomineeSheet> createState() => _NomineeSheetState();
}

class _NomineeSheetState extends State<_NomineeSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.nominee?.fullName);
  late final _share = TextEditingController(
    text: _formatShare(widget.nominee?.sharePct ?? widget.suggestedShare),
  );
  late final _guardian = TextEditingController(
    text: widget.nominee?.guardianName,
  );
  final _pan = TextEditingController();
  late String? _relationship = widget.nominee?.relationship;
  late DateTime? _dateOfBirth = widget.nominee?.dateOfBirth;

  bool get _minor => _dateOfBirth != null && isMinor(_dateOfBirth!);

  @override
  void dispose() {
    _name.dispose();
    _share.dispose();
    _guardian.dispose();
    _pan.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 30),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    setState(() => _dateOfBirth = date);
    field.didChange(date);
  }

  void _done() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      Nominee(
        fullName: _name.text.trim(),
        relationship: _relationship!,
        dateOfBirth: _dateOfBirth!,
        sharePct: double.parse(_share.text),
        guardianName: _minor ? _guardian.text.trim() : null,
        pan: _pan.text.isEmpty ? null : _pan.text.toUpperCase(),
        panMasked: widget.nominee?.panMasked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? required(String? value, String message) =>
        (value?.trim().length ?? 0) < 2 ? message : null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.nominee,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('nominee-name'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l10n.fullName),
                validator: (value) => required(value, l10n.nomineeNameError),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const ValueKey('nominee-relationship'),
                style: Theme.of(context).textTheme.bodyLarge,
                borderRadius: BorderRadius.circular(12),
                initialValue: _relationship,
                decoration: InputDecoration(labelText: l10n.relationship),
                items: [
                  for (final value in {
                    ..._relationships,
                    // Keeps a relationship saved elsewhere.
                    ?widget.nominee?.relationship,
                  })
                    DropdownMenuItem(
                      value: value,
                      child: Text(relationshipLabel(l10n, value)),
                    ),
                ],
                onChanged: (value) => _relationship = value,
                validator: (value) =>
                    value == null ? l10n.relationshipError : null,
              ),
              const SizedBox(height: 12),
              FormField<DateTime>(
                initialValue: _dateOfBirth,
                validator: (value) =>
                    value == null ? l10n.dateOfBirthError : null,
                builder: (field) => InkWell(
                  key: const ValueKey('nominee-dob'),
                  onTap: () => _pickDate(field),
                  child: InputDecorator(
                    isEmpty: _dateOfBirth == null,
                    decoration: InputDecoration(
                      labelText: l10n.dateOfBirth,
                      errorText: field.errorText,
                      suffixIcon: const Icon(Icons.calendar_today_outlined),
                    ),
                    child: _dateOfBirth == null
                        ? null
                        : Text(formatDate(_dateOfBirth!)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('nominee-pan'),
                controller: _pan,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  labelText: l10n.nomineePan,
                  helperText: widget.nominee?.panMasked == null
                      ? null
                      : l10n.nomineePanOnFile(widget.nominee!.panMasked!),
                ),
                validator: (value) =>
                    (value ?? '').isEmpty ||
                        RegExp(
                          r'^[A-Z]{5}[0-9]{4}[A-Z]$',
                        ).hasMatch(value!.toUpperCase())
                    ? null
                    : l10n.nomineePanError,
              ),
              if (_minor) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('nominee-guardian'),
                  controller: _guardian,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.guardianName),
                  validator: (value) => required(value, l10n.guardianError),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('nominee-share'),
                controller: _share,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'^\d{0,3}(\.\d{0,2})?'),
                  ),
                ],
                decoration: InputDecoration(
                  labelText: l10n.share,
                  suffixText: '%',
                ),
                validator: (value) {
                  final share = double.tryParse(value ?? '') ?? 0;
                  return share > 0 && share <= 100 ? null : l10n.shareError;
                },
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                key: const ValueKey('nominee-done'),
                label: l10n.done,
                onPressed: _done,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
