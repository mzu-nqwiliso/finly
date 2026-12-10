import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/profile_repository.dart';
import '../../domain/entities/profile.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required this.supabase});

  final SupabaseClient supabase;

  @override
  Future<Profile> getCurrentProfile() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw StateError('No authenticated user.');
    }

    final data = await supabase
        .from('profiles')
        .select('id, username, preferred_currency, onboarding_completed')
        .eq('id', user.id)
        .single();

    return Profile(
      id: data['id'] as String,
      username: data['username'] as String?,
      preferredCurrency: data['preferred_currency'] as String?,
      onboardingCompleted: data['onboarding_completed'] as bool,
    );
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    final available = await supabase.rpc(
      'check_username_availability',
      params: {'p_username': username},
    );

    return available as bool;
  }

  @override
  Future<void> saveUsername(String username) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw StateError('No authenticated user.');
    }

    try {
      await supabase
          .from('profiles')
          .update({'username': username})
          .eq('id', user.id)
          .select('id')
          .single();
    } on PostgrestException catch (error) {
      if (error.code == '23505') {
        throw const UsernameTakenException();
      }

      rethrow;
    }
  }

  @override
  Future<void> saveCurrency(String currencyCode) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw StateError('No authenticated user.');
    }

    await supabase
        .from('profiles')
        .update({'preferred_currency': currencyCode})
        .eq('id', user.id)
        .select('id')
        .single();
  }

  @override
  Future<void> completeOnboarding() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw StateError('No authenticated user.');
    }

    await supabase
        .from('profiles')
        .update({'onboarding_completed': true})
        .eq('id', user.id)
        .not('username', 'is', null)
        .not('preferred_currency', 'is', null)
        .select('id')
        .single();
  }
}
