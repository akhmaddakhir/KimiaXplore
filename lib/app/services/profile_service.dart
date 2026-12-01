import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<void> ensureProfile({
    required String userId,
    required String email,
    String? name,
    Map<String, String>? onboardingAnswers,
  }) async {
    final existingProfile = await _client
        .from('user')
        .select('id, name')
        .eq('id', userId)
        .maybeSingle();

    final user = _client.auth.currentUser;
    final metadata = user?.userMetadata ?? {};
    final fullName = metadata['full_name']?.toString().trim();
    final metaName = metadata['name']?.toString().trim();

    final resolvedName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : (fullName != null && fullName.isNotEmpty
            ? fullName
            : (metaName != null && metaName.isNotEmpty
                ? metaName
                : (email.contains('@') ? email.split('@').first : 'Xplorer')));

    final profileData = <String, dynamic>{
      'email': email,
      'name': resolvedName,
    };

    final chemistryLevel = onboardingAnswers?['chemistry_level'];

    if (chemistryLevel != null && chemistryLevel.isNotEmpty) {
      profileData['chemistry_level'] = chemistryLevel;
    }

    if (existingProfile == null) {
      await _client.from('user').insert({'id': userId, ...profileData});

      return;
    }

    if (existingProfile['name'] == null ||
        (onboardingAnswers != null && onboardingAnswers.isNotEmpty)) {
      await _client.from('user').update(profileData).eq('id', userId);
    }
  }
}
