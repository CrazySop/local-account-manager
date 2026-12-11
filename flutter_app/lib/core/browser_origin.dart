final _httpsUrl = RegExp(r'^https://([a-z0-9.-]+)(?::([0-9]{1,5}))?(?:[/?#].*)?$', caseSensitive: false);
final _dnsLabel = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');

/// Match the complete HTTPS origin, not suffixes, display names or URL paths.
String? browserOrigin(Object? value) {
  if (value is! String || value.length > 8192 || value.contains(RegExp(r'[\s\\\x00-\x1f\x7f]'))) return null;
  final match = _httpsUrl.firstMatch(value);
  if (match == null) return null;
  final host = match[1]!.toLowerCase();
  if (host.length > 253 || !host.split('.').every(_dnsLabel.hasMatch)) return null;
  final port = match[2] == null ? 443 : int.parse(match[2]!);
  if (port < 1 || port > 65535) return null;
  return 'https://$host${port == 443 ? '' : ':$port'}';
}
