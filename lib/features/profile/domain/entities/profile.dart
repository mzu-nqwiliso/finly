class Profile {
  const Profile({
    required this.id,
    required this.username,
    required this.onboardingCompleted,
  });

  final String id;
  final String? username;
  final bool onboardingCompleted;

  bool get hasUsername => username != null && username!.isNotEmpty;
}
