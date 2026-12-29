class EnvConfig {
  EnvConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'SITESUPERVISOR_API_URL',
    defaultValue: '',
  );

  static const String storageBucket = String.fromEnvironment(
    'SITESUPERVISOR_STORAGE_BUCKET',
    defaultValue: '',
  );

  static bool get isCloudConfigured => apiBaseUrl.isNotEmpty;
}
