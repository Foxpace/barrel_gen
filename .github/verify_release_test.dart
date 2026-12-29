import 'package:test/test.dart';

import 'verify_release.dart';

void main() {
  const previous = '## 1.0.0\n\n- Initial release.\n';
  const current =
      '# Changelog\n\n## 1.0.1\n\n- Update the README.\n\n$previous';

  void verify({
    String tag = 'v1.0.1',
    String changelog = current,
    String previousChangelog = previous,
  }) {
    verifyRelease(
      tag: tag,
      pubspec: 'version: 1.0.1\n',
      changelog: changelog,
      previousChangelog: previousChangelog,
    );
  }

  test('accepts a matching tag with new release notes', () => verify());

  test('rejects a tag that differs from the package version', () {
    expect(() => verify(tag: 'v1.0.2'), throwsStateError);
  });

  test('rejects an unchanged changelog', () {
    expect(() => verify(changelog: previous), throwsStateError);
  });

  test('rejects a matching version buried below another entry', () {
    expect(() => verify(changelog: '$previous$current'), throwsStateError);
  });

  test('rejects an empty release entry', () {
    expect(() => verify(changelog: '## 1.0.1\n\n$previous'), throwsStateError);
  });

  test('rejects a version already listed in the previous release', () {
    expect(() => verify(previousChangelog: current), throwsStateError);
  });
}
