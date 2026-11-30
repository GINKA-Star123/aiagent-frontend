class CloudConfig {
  const CloudConfig._();

  /// Default backend used by the shipped build. Users can still override this
  /// from the login page when the tunnel address changes.
  static const String defaultApiBaseUrl =
      'https://perfect-dallas-venue-directed.trycloudflare.com';

  static const String apiBaseUrl = String.fromEnvironment(
    'AIAGENT_API_BASE_URL',
    defaultValue: defaultApiBaseUrl,
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 90);

  static Uri apiUri(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$apiBaseUrl$normalizedPath');
  }
}
