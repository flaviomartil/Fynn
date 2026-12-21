import 'dart:convert';
import 'dart:io';

/// Keep in sync with pubspec version.
const currentAppVersion = '1.7.0';
const versionJsonUrl = 'https://fynn.r1shabh.me/version.json';
const apkUrl = 'https://fynn.r1shabh.me/fynn.apk';

class AppUpdateInfo {
  const AppUpdateInfo({required this.latestVersion, required this.updateAvailable, this.downloadUrl = apkUrl});
  final String latestVersion;
  final bool updateAvailable;
  final String downloadUrl;
}

int compareVersions(String a, String b) {
  final pa = a.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  final pb = b.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  for (var i = 0; i < 3; i++) {
    final d = (i < pa.length ? pa[i] : 0) - (i < pb.length ? pb[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

Future<AppUpdateInfo?> checkAppUpdate({Future<String> Function(String url)? httpGet}) async {
  try {
    final body = await (httpGet ?? _get)(versionJsonUrl);
    final json = jsonDecode(body) as Map<String, dynamic>;
    final latest = (json['version'] ?? '').toString();
    if (latest.isEmpty) return null;
    return AppUpdateInfo(
      latestVersion: latest,
      updateAvailable: compareVersions(latest, currentAppVersion) > 0,
      downloadUrl: (json['apk'] ?? apkUrl).toString(),
    );
  } catch (_) {
    return null;
  }
}

Future<String> _get(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final req = await client.getUrl(Uri.parse(url));
    final res = await req.close();
    return await res.transform(utf8.decoder).join();
  } finally {
    client.close();
  }
}
