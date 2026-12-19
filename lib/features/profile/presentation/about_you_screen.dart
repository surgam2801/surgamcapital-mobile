import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../data/profile_repository.dart';
import '../domain/exchange_profile.dart';

// Letters, digits and the few marks the exchange accepts in an address.
final _addressPattern = RegExp(r"^[A-Za-z0-9 .,/#&()'\-]{1,40}$");

/// The API allows a shorter city than an address line.
final _cityPattern = RegExp(r"^[A-Za-z0-9 .,/#&()'\-]{1,35}$");

/// The details an investment account needs beyond KYC: occupation, income,
/// address and the tax residency declaration. Needs completed KYC.
class AboutYouScreen extends ConsumerWidget {
  const AboutYouScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final options = ref.watch(exchangeProfileOptionsProvider);
    final saved = ref.watch(exchangeProfileProvider);
    void retry() {
      ref.invalidate(exchangeProfileOptionsProvider);
      ref.invalidate(exchangeProfileProvider);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutYou)),
      body: AppAdaptiveBody(
        selectedTab: AppTab.profile,
        child: AppAsyncView(
          value: options,
          onRetry: retry,
          builder: (choices) => AppAsyncView(
            value: saved,
            onRetry: retry,
            builder: (profile) =>
                _AboutYouForm(choices: choices, saved: profile),
          ),
        ),
      ),
    );
  }
}

class _AboutYouForm extends ConsumerStatefulWidget {
  const _AboutYouForm({required this.choices, required this.saved});

  final ExchangeProfileOptions choices;
  final ExchangeProfile? saved;

  @override
  ConsumerState<_AboutYouForm> createState() => _AboutYouFormState();
}

class _AboutYouFormState extends ConsumerState<_AboutYouForm> {
  final _formKey = GlobalKey<FormState>();
  late final _birthPlace = TextEditingController(
    text: widget.saved?.birthPlace,
  );
  late final _line1 = TextEditingController(text: widget.saved?.addressLine1);
  late final _line2 = TextEditingController(text: widget.saved?.addressLine2);
  late final _line3 = TextEditingController(text: widget.saved?.addressLine3);
  late final _city = TextEditingController(text: widget.saved?.city);
  late final _pincode = TextEditingController(text: widget.saved?.pincode);
  late final _ckyc = TextEditingController(text: widget.saved?.ckycNumber);
  late String? _occupation = widget.saved?.occupation;
  late String? _income = widget.saved?.incomeSlab;
  late String? _wealth = widget.saved?.sourceOfWealth;
  late String? _pep = widget.saved?.pepStatus;
  late String? _state = widget.saved?.stateCode;
  // The declarations are asked again every time the details are saved.
  bool _bornInIndia = false;
  bool _taxInIndia = false;
  bool _confirmed = false;
  bool _busy = false;

  /// Set by the first save attempt; from then on errors update as fields change.
  bool _submitted = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _birthPlace,
      _line1,
      _line2,
      _line3,
      _city,
      _pincode,
      _ckyc,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!_submitted) setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? blankToNull(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    try {
      await ref
          .read(profileRepositoryProvider)
          .saveExchangeProfile(
            ExchangeProfile(
              occupation: _occupation!,
              incomeSlab: _income!,
              sourceOfWealth: _wealth!,
              pepStatus: _pep!,
              birthPlace: _birthPlace.text.trim(),
              addressLine1: _line1.text.trim(),
              addressLine2: blankToNull(_line2),
              addressLine3: blankToNull(_line3),
              city: _city.text.trim(),
              stateCode: _state!,
              pincode: _pincode.text.trim(),
              ckycNumber: blankToNull(_ckyc),
            ),
          );
      ref.invalidate(exchangeProfileProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.aboutYouSaved)));
      Navigator.of(context).maybePop();
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _dropdown({
    required Key key,
    required String label,
    required List<Choice> choices,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) => DropdownButtonFormField<String>(
    key: key,
    isExpanded: true,
    style: Theme.of(context).textTheme.bodyLarge,
    borderRadius: BorderRadius.circular(12),
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final c in choices)
        DropdownMenuItem(value: c.code, child: Text(c.label)),
    ],
    onChanged: onChanged,
    validator: (v) => v == null ? context.l10n.chooseAnOption : null,
  );

  Widget _text({
    required Key key,
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    TextCapitalization capitalization = TextCapitalization.words,
  }) => TextFormField(
    key: key,
    controller: controller,
    keyboardType: keyboardType,
    inputFormatters: formatters,
    textCapitalization: capitalization,
    decoration: InputDecoration(labelText: label),
    validator: validator,
  );

  Widget _declaration({
    required Key key,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => FormField<bool>(
    key: key,
    initialValue: value,
    validator: (v) => v == true ? null : context.l10n.declarationNeeded,
    builder: (field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: field.value ?? false,
          title: Text(label),
          onChanged: (v) {
            field.didChange(v ?? false);
            onChanged(v ?? false);
          },
        ),
        if (field.hasError)
          Text(
            field.errorText!,
            style: TextStyle(color: AppColors.error, fontSize: 12),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choices = widget.choices;
    String? address(String? v) =>
        _addressPattern.hasMatch((v ?? '').trim()) ? null : l10n.addressError;
    String? optionalAddress(String? v) =>
        (v ?? '').trim().isEmpty ? null : address(v);
    const gap = SizedBox(height: 12);
    return Form(
      key: _formKey,
      // After the first save attempt, each error clears as soon as it is fixed.
      autovalidateMode: _submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      // A plain scroll view, so every field exists at once and tests can reach them.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.aboutYouIntro),
            gap,
            _dropdown(
              key: const ValueKey('about-occupation'),
              label: l10n.occupationLabel,
              choices: choices.occupations,
              value: _occupation,
              onChanged: (v) => _occupation = v,
            ),
            gap,
            _dropdown(
              key: const ValueKey('about-income'),
              label: l10n.yearlyIncome,
              choices: choices.incomeSlabs,
              value: _income,
              onChanged: (v) => _income = v,
            ),
            gap,
            _dropdown(
              key: const ValueKey('about-wealth'),
              label: l10n.sourceOfWealth,
              choices: choices.sourcesOfWealth,
              value: _wealth,
              onChanged: (v) => _wealth = v,
            ),
            gap,
            _dropdown(
              key: const ValueKey('about-pep'),
              label: l10n.pepQuestion,
              choices: choices.pepStatuses,
              value: _pep,
              onChanged: (v) => _pep = v,
            ),
            gap,
            _text(
              key: const ValueKey('about-birth-place'),
              controller: _birthPlace,
              label: l10n.birthPlace,
              validator: (v) => _addressPattern.hasMatch((v ?? '').trim())
                  ? null
                  : l10n.placeOfBirthError,
            ),
            gap,
            _text(
              key: const ValueKey('about-line1'),
              controller: _line1,
              label: l10n.addressLine1,
              validator: address,
            ),
            gap,
            _text(
              key: const ValueKey('about-line2'),
              controller: _line2,
              label: l10n.addressLine2,
              validator: optionalAddress,
            ),
            gap,
            _text(
              key: const ValueKey('about-line3'),
              controller: _line3,
              label: l10n.addressLine3,
              validator: (v) =>
                  (v ?? '').trim().isNotEmpty && _line2.text.trim().isEmpty
                  ? l10n.addressError
                  : optionalAddress(v),
            ),
            gap,
            _text(
              key: const ValueKey('about-city'),
              controller: _city,
              label: l10n.cityLabel,
              validator: (v) => _cityPattern.hasMatch((v ?? '').trim())
                  ? null
                  : l10n.cityError,
            ),
            gap,
            _dropdown(
              key: const ValueKey('about-state'),
              label: l10n.stateLabel,
              choices: choices.states,
              value: _state,
              onChanged: (v) => _state = v,
            ),
            gap,
            _text(
              key: const ValueKey('about-pincode'),
              controller: _pincode,
              label: l10n.pincodeLabel,
              keyboardType: TextInputType.number,
              formatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              validator: (v) => RegExp(r'^[1-9]\d{5}$').hasMatch(v ?? '')
                  ? null
                  : l10n.pincodeError,
            ),
            gap,
            _text(
              key: const ValueKey('about-ckyc'),
              controller: _ckyc,
              label: l10n.ckycOptional,
              keyboardType: TextInputType.number,
              formatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(14),
              ],
              validator: (v) =>
                  (v ?? '').isEmpty || v!.length == 14 ? null : l10n.ckycError,
            ),
            gap,
            _declaration(
              key: const ValueKey('about-born-india'),
              label: l10n.bornInIndiaDeclaration,
              value: _bornInIndia,
              onChanged: (v) => _bornInIndia = v,
            ),
            _declaration(
              key: const ValueKey('about-tax-india'),
              label: l10n.taxIndiaDeclaration,
              value: _taxInIndia,
              onChanged: (v) => _taxInIndia = v,
            ),
            _declaration(
              key: const ValueKey('about-confirm'),
              label: l10n.fatcaDeclaration,
              value: _confirmed,
              onChanged: (v) => _confirmed = v,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: AppColors.error)),
            ],
            gap,
            PrimaryButton(
              key: const ValueKey('about-save'),
              label: l10n.saveDetails,
              loading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
