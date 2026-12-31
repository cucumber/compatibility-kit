import 'dart:io';

import 'package:cucumber_compatibility_kit/cucumber_compatibility_kit.dart';

Future<void> main() async {
  final kit = CompatibilityKit();
  final sample = kit.sample('minimal');

  stdout.write(await sample.features.single.readAsString());
  await for (final message in sample.messages) {
    if (message.testStepFinished case final step?) {
      stdout.writeln(step.testStepResult.status.name);
    }
  }
}
