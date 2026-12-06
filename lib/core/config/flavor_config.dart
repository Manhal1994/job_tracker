enum Flavor { dev, staging, prod }

class FlavorConfig {
  const FlavorConfig({
    required this.flavor,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
  });

  /// Reads backend settings from `--dart-define` so each flavor can point to
  /// its own Supabase project without keys in the repository.
  factory FlavorConfig.fromEnvironment(Flavor flavor) => FlavorConfig(
        flavor: flavor,
        supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
        supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
      );

  final Flavor flavor;
  final String supabaseUrl;
  final String supabaseAnonKey;

  bool get hasSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
