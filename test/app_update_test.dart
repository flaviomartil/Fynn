import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/features/app_update.dart';

void main() {
  test('version compare', () {
    expect(compareVersions('1.5.0', '1.4.0'), greaterThan(0));
    expect(compareVersions('1.5.0', '1.5.0'), 0);
    expect(compareVersions('1.4.9', '1.5.0'), lessThan(0));
  });
  test('update available when latest newer', () async {
    final info = await checkAppUpdate(httpGet: (_) async => '{"version":"1.8.0","apk":"https://fynn.r1shabh.me/fynn.apk"}');
    expect(info!.updateAvailable, isTrue);
    final same = await checkAppUpdate(httpGet: (_) async => '{"version":"1.7.0"}');
    expect(same!.updateAvailable, isFalse);
  });
}
