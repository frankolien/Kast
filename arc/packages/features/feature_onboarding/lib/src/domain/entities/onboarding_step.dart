enum OnboardingStep {
  biometrics('biometrics', 'biometrics', skippable: true),
  kastTag('kast_tag', 'kast-tag', skippable: true),
  contacts('contacts', 'contacts', skippable: true),
  terms('terms', 'terms'),
  kyc('kyc', 'kyc'),
  kycReview('kyc_review', 'kyc-review'),
  done('done', 'done');

  const OnboardingStep(this.wire, this.path, {this.skippable = false});

  final String wire;
  final String path;
  final bool skippable;

  static OnboardingStep fromWire(String value) => values.firstWhere((s) => s.wire == value);

  static OnboardingStep? fromPath(String? value) {
    for (final s in values) {
      if (s.path == value) return s;
    }
    return null;
  }
}
