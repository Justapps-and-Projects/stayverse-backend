import 'package:stayvers_agent/core/config/constant.dart';
import 'package:stayvers_agent/core/config/evn/env.dart';

String resolveApiHost() {
  final candidates = [
    Constant.host,
    Env.hostprod,
    Env.hostDev,
  ];

  for (final candidate in candidates) {
    final host = candidate.trim();
    if (_isValidHost(host)) {
      return host.replaceAll(RegExp(r'/+$'), '');
    }
  }

  throw StateError('No valid API host configured.');
}

bool _isValidHost(String host) {
  if (host.isEmpty) return false;
  final uri = Uri.tryParse(host);
  return uri != null && uri.hasScheme && uri.host.isNotEmpty;
}

void validateApiHost(String host) {
  if (!_isValidHost(host)) {
    throw StateError('Invalid API host: "$host"');
  }
}
