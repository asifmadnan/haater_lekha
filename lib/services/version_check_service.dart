import 'dart:convert';
import 'dart:io';
import '../app_version.dart';

enum VersionStatus { ok, warn, blocked }

class VersionCheckResult {
  final VersionStatus status;
  final String? message;
  final String? storeIos;
  final String? storeAndroid;
  final DateTime? blockDate;

  const VersionCheckResult({
    required this.status,
    this.message,
    this.storeIos,
    this.storeAndroid,
    this.blockDate,
  });

  static const ok = VersionCheckResult(status: VersionStatus.ok);
}

/// Compares semver strings. Returns negative if a < b, 0 if equal, positive if a > b.
int _compareSemver(String a, String b) {
  final ap = a.split('.').map(int.parse).toList();
  final bp = b.split('.').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    final diff = (ap.length > i ? ap[i] : 0) - (bp.length > i ? bp[i] : 0);
    if (diff != 0) return diff;
  }
  return 0;
}

Future<VersionCheckResult> checkVersion() async {
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    final request = await client.getUrl(Uri.parse(kConfigUrl));
    final response = await request.close().timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return VersionCheckResult.ok;

    final body = await response.transform(utf8.decoder).join();
    client.close();

    final json = jsonDecode(body) as Map<String, dynamic>;
    final minVersion = json['min_version'] as String? ?? '1.0.0';
    final message = json['message'] as String?;
    final storeIos = json['store_ios'] as String?;
    final storeAndroid = json['store_android'] as String?;

    // Current version is fine — no action needed
    if (_compareSemver(kAppVersion, minVersion) >= 0) return VersionCheckResult.ok;

    // Current version is below min_version
    final nowUtc = DateTime.now().toUtc();

    final warnDateStr = json['warn_date'] as String?;
    final blockDateStr = json['block_date'] as String?;

    final warnDate = warnDateStr != null ? DateTime.parse(warnDateStr).toUtc() : null;
    final blockDate = blockDateStr != null ? DateTime.parse(blockDateStr).toUtc() : null;

    // Hard block if past block_date (or no dates set = immediate block not applicable)
    if (blockDate != null && nowUtc.isAfter(blockDate)) {
      return VersionCheckResult(
        status: VersionStatus.blocked,
        message: message,
        storeIos: storeIos,
        storeAndroid: storeAndroid,
        blockDate: blockDate,
      );
    }

    // Soft warn if past warn_date (or warn_date not set = warn immediately once min_version raised)
    if (warnDate == null || nowUtc.isAfter(warnDate)) {
      return VersionCheckResult(
        status: VersionStatus.warn,
        message: message,
        storeIos: storeIos,
        storeAndroid: storeAndroid,
        blockDate: blockDate,
      );
    }

    // warn_date is in the future — not announced yet, let through silently
    return VersionCheckResult.ok;
  } catch (_) {
    // Network error / timeout — fail open, let the user in
    return VersionCheckResult.ok;
  }
}
