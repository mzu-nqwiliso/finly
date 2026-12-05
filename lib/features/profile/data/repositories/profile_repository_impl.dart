import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required this.supabase});

  final SupabaseClient supabase;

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
}
