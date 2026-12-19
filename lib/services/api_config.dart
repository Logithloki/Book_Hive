class ApiConfig {
  static const _configuredUrl = String.fromEnvironment('API_BASE_URL');
  static const _legacyHost = '16.171.11.8';
  static const requestTimeout = Duration(seconds: 20);

  static final Uri? _apiUri = apiUriFor(_configuredUrl);

  static bool get isConfigured => _apiUri != null;

  static String get baseUrl {
    final uri = _apiUri;
    if (uri == null) {
      throw StateError('Set API_BASE_URL to the BookHive HTTPS API endpoint.');
    }
    return uri.toString();
  }

  static Uri? apiUriFor(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !_isHttps(uri) ||
        uri.hasQuery ||
        uri.hasFragment ||
        !RegExp(r'/api/*$').hasMatch(uri.path)) {
      return null;
    }
    return uri.replace(path: uri.path.replaceFirst(RegExp(r'/+$'), ''));
  }

  static String coverUrl(String? value) {
    final path = value?.trim();
    if (path == null || path.isEmpty || path == 'null') return '';
    final uri = Uri.tryParse(path);
    if (uri == null) return '';

    if (uri.hasAuthority || uri.hasScheme) {
      if (_isHttps(uri)) return uri.toString();
      if (uri.host != _legacyHost || !uri.path.startsWith('/storage/')) {
        return '';
      }
      return _apiUri?.resolve(uri.path).toString() ?? '';
    }

    // Older listings store a filename, a path relative to the public disk,
    // or the complete public storage path.
    final segments = uri.pathSegments.where((segment) => segment.isNotEmpty);
    if (segments.isEmpty ||
        segments.any((segment) =>
            segment == '.' ||
            segment == '..' ||
            segment.contains('/') ||
            segment.contains('\\'))) {
      return '';
    }
    if (path.startsWith('assets/images/')) return path;

    final storageSegments = switch (segments.first) {
      'storage' => segments,
      'covers' => ['storage', ...segments],
      _ when segments.length == 1 => ['storage', 'covers', ...segments],
      _ => const <String>[],
    };
    if (storageSegments.isEmpty) return '';
    return _apiUri
            ?.replace(pathSegments: ['', ...storageSegments]).toString() ??
        '';
  }

  static bool _isHttps(Uri uri) =>
      uri.scheme == 'https' &&
      uri.host.isNotEmpty &&
      uri.host != _legacyHost &&
      uri.userInfo.isEmpty;
}
