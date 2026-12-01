String validateApiBaseUrl(String value) {
  final uri = Uri.parse(value);
  final local = {'localhost', '127.0.0.1', '::1', '10.0.2.2'}.contains(uri.host);
  if (!uri.hasAuthority ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.scheme != 'https' && !(uri.scheme == 'http' && local))) {
    throw ArgumentError('API_BASE_URL must use HTTPS or a local HTTP address.');
  }
  return value;
}
