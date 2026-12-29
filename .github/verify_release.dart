import 'dart:io';

import 'package:yaml/yaml.dart';

final _releaseTag = RegExp(r'^v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$');

void main(List<String> arguments) {
  final tag = arguments.single;
  final tags = _git([
    'tag',
    '--merged',
    'HEAD',
    '--sort=-version:refname',
  ]).split('\n').where(_releaseTag.hasMatch).toList();
  if (tags.isEmpty || tags.first != tag) {
    throw StateError('Expected the newest stable release tag on this commit.');
  }

  verifyRelease(
    tag: tag,
    pubspec: File('pubspec.yaml').readAsStringSync(),
    changelog: File('CHANGELOG.md').readAsStringSync(),
    previousChangelog: tags.length > 1
        ? _git(['show', '${tags[1]}:CHANGELOG.md'])
        : '',
  );
}

String _git(List<String> arguments) {
  final result = Process.runSync('git', arguments);
  if (result.exitCode != 0) {
    throw StateError('Cannot read release history. ${result.stderr}');
  }
  return result.stdout as String;
}

void verifyRelease({
  required String tag,
  required String pubspec,
  required String changelog,
  required String previousChangelog,
}) {
  final manifest = loadYamlNode(pubspec) as YamlMap;
  if (!_releaseTag.hasMatch(tag) || manifest['version'] != tag.substring(1)) {
    throw StateError('Tag $tag must match the stable version in pubspec.yaml.');
  }

  final heading = '## ${tag.substring(1)}';
  final sections = changelog.split(RegExp('(?=^## )', multiLine: true));
  final entry = sections.firstWhere(
    (s) => s.startsWith('## '),
    orElse: () => '',
  );
  if (entry.split('\n').first.trimRight() != heading ||
      entry.split('\n').skip(1).join('\n').trim().isEmpty) {
    throw StateError('Start CHANGELOG.md with $heading and release notes.');
  }
  if (previousChangelog
      .split('\n')
      .any((line) => line.trimRight() == heading)) {
    throw StateError('$heading already existed at the previous release.');
  }
}
