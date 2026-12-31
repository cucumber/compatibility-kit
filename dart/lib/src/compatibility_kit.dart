import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:cucumber_messages/cucumber_messages.dart';

/// The samples bundled with the Cucumber Compatibility Kit.
final class CompatibilityKit {
  /// Loads the bundled samples.
  CompatibilityKit() : samples = _loadSamples();

  /// All samples in alphabetical order.
  final List<Sample> samples;

  static List<Sample> _loadSamples() {
    final lib = Isolate.resolvePackageUriSync(
      Uri.parse('package:cucumber_compatibility_kit/'),
    )!;
    final directory = Directory.fromUri(lib.resolve('../features/'));
    final samples =
        directory
            .listSync()
            .whereType<Directory>()
            .map(Sample._)
            .where((sample) => !sample.name.startsWith('.'))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    return List.unmodifiable(samples);
  }

  /// Samples with `.feature` files.
  Iterable<Sample> get gherkin => _withExtension('.feature');

  /// Samples with Markdown features.
  Iterable<Sample> get markdown => _withExtension('.md');

  Iterable<Sample> _withExtension(String extension) => samples.where(
    (sample) => sample.features.any((file) => file.path.endsWith(extension)),
  );

  /// Returns the sample named [name].
  ///
  /// Throws an [ArgumentError] if the sample does not exist.
  Sample sample(String name) => samples.firstWhere(
    (sample) => sample.name == name,
    orElse: () => throw ArgumentError.value(name, 'name', 'Unknown sample'),
  );
}

/// A set of features and the expected output of a Cucumber run.
final class Sample {
  Sample._(this.directory);

  /// The directory containing the sample and its assets.
  final Directory directory;

  /// The sample directory name.
  late final String name = directory.uri.pathSegments.lastWhere(
    (segment) => segment.isNotEmpty,
  );

  /// The feature files in filename order.
  late final List<File> features = List.unmodifiable(
    directory
        .listSync()
        .whereType<File>()
        .where(
          (file) => file.path.endsWith('.feature') || file.path.endsWith('.md'),
        )
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path)),
  );

  /// Extra command-line arguments for the run or an empty list.
  List<String> get arguments {
    final file = File.fromUri(directory.uri.resolve('$name.arguments.txt'));
    return file.existsSync()
        ? file.readAsStringSync().trim().split(' ')
        : const [];
  }

  /// The reference messages in emission order.
  Stream<Envelope> get messages {
    final file = File.fromUri(directory.uri.resolve('$name.ndjson'));
    return decodeNdjsonEnvelopes(
      file.openRead().transform(utf8.decoder).transform(const LineSplitter()),
    );
  }
}
