class Profile {
  const Profile({
    required this.id,
    required this.username,
    required this.preferredCurrency,
    required this.onboardingCompleted,
  });

  final String id;
  final String? username;
  final String? preferredCurrency;
  final bool onboardingCompleted;

  bool get hasUsername => username != null && username!.isNotEmpty;

  bool get hasCurrency =>
      preferredCurrency != null && preferredCurrency!.isNotEmpty;
}
