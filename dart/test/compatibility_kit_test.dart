import 'dart:io';

import 'package:cucumber_compatibility_kit/cucumber_compatibility_kit.dart';
import 'package:test/test.dart';

void main() {
  final kit = CompatibilityKit();

  test('bundles every devkit sample without TypeScript step definitions', () {
    final source = Directory('../devkit/samples');
    final files = source.listSync(recursive: true).whereType<File>();
    final expected = files.where(
      (file) =>
          !file.path.endsWith('.ts') && !file.path.endsWith('.gitattributes'),
    );
    final bundled = Directory('features');
    for (final file in expected) {
      final relative = file.uri.path.substring(source.uri.path.length);
      final copy = File.fromUri(bundled.uri.resolve(relative));
      expect(copy.readAsBytesSync(), file.readAsBytesSync(), reason: relative);
    }
    expect(
      bundled.listSync(recursive: true).where((f) => f.path.endsWith('.ts')),
      isEmpty,
    );
  });

  test('lists Gherkin and Markdown samples separately', () {
    expect(kit.gherkin.map((s) => s.name), contains('minimal'));
    expect(kit.markdown.map((s) => s.name), ['markdown']);
    expect([...kit.gherkin, ...kit.markdown], unorderedEquals(kit.samples));
    expect(
      kit.samples.map((s) => s.name),
      orderedEquals(
        kit.samples.map((s) => s.name).toList()..sort(),
      ),
    );
  });

  test('rejects unknown sample names', () {
    expect(() => kit.sample('missing'), throwsArgumentError);
  });

  test('finds assets relative to the sample directory', () {
    final sample = kit.sample('attachments');
    expect(
      File.fromUri(sample.directory.uri.resolve('cucumber.png')).lengthSync(),
      isPositive,
    );
  });

  test('returns feature files in filename order', () {
    final sample = kit.sample('multiple-features');
    expect(sample.features.map((file) => file.uri.pathSegments.last), [
      'multiple-features-1.feature',
      'multiple-features-2.feature',
      'multiple-features-3.feature',
    ]);
  });

  test('reads optional arguments', () {
    expect(kit.sample('minimal').arguments, isEmpty);
    expect(kit.sample('retry').arguments, ['--retry', '2']);
    expect(kit.sample('multiple-features-reversed').arguments, [
      '--order',
      'reverse',
    ]);
  });

  test('reads the minimal run in emission order', () async {
    final messages = await kit.sample('minimal').messages.toList();
    expect(messages.first.meta, isNotNull);
    expect(messages[1].source?.uri, 'samples/minimal/minimal.feature');
    expect(messages.last.testRunFinished, isNotNull);
  });

  for (final sample in kit.samples) {
    test('${sample.name} has features and valid messages', () async {
      expect(sample.features, isNotEmpty);
      expect(await sample.messages.length, isPositive);
    });
  }
}
