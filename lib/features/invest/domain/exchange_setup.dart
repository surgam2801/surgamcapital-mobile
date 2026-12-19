/// What can be done with a SIP at the connected exchange. Everything is allowed
/// until the API says otherwise.
class SipCapabilities {
  const SipCapabilities({
    this.stepUp = true,
    this.pauseUntilDate = true,
    this.pauseByCount = true,
    this.resume = true,
  });

  factory SipCapabilities.fromJson(Object? json) {
    final map = json is Map<String, dynamic> ? json : const <String, dynamic>{};
    bool flag(String key) => map[key] as bool? ?? true;
    return SipCapabilities(
      stepUp: flag('stepUp'),
      pauseUntilDate: flag('pauseUntilDate'),
      pauseByCount: flag('pauseByCount'),
      resume: flag('resume'),
    );
  }

  final bool stepUp;
  final bool pauseUntilDate;
  final bool pauseByCount;
  final bool resume;
}

/// What the exchange needs and allows, from the invest setup.
class ExchangeSetup {
  const ExchangeSetup({
    this.profileRequired = false,
    this.profileComplete = true,
    this.payAfterOrder = false,
    this.sip = const SipCapabilities(),
    this.mandateTypes = const ['UPI_AUTOPAY', 'ENACH'],
  });

  factory ExchangeSetup.fromJson(Object? json) {
    final map = json is Map<String, dynamic> ? json : const <String, dynamic>{};
    return ExchangeSetup(
      profileRequired: map['profileRequired'] as bool? ?? false,
      profileComplete: map['profileComplete'] as bool? ?? true,
      payAfterOrder: map['payAfterOrder'] as bool? ?? false,
      sip: SipCapabilities.fromJson(map['sip']),
      mandateTypes: [
        for (final type in (map['mandateTypes'] as List?) ?? const [])
          type as String,
      ],
    );
  }

  /// The investor must fill in About you before ordering.
  final bool profileRequired;
  final bool profileComplete;
  final bool payAfterOrder;
  final SipCapabilities sip;
  final List<String> mandateTypes;

  bool get needsProfile => profileRequired && !profileComplete;
}
