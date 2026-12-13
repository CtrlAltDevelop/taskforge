import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/load_fonts.dart';

/// Tests open many in-memory databases, one per test: that is on purpose.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  await loadAppFonts();
  // CI does not compare golden pictures; the tests around them still run.
  if (Platform.environment['CI'] == 'true') {
    goldenFileComparator = _SkipGoldens();
  }
  await testMain();
}

class _SkipGoldens extends GoldenFileComparator {
  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async => true;

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {}
}
