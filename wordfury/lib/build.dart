import 'dart:io';
import 'package:process_runner/process_runner.dart';

final _process = ProcessRunner(printOutputDefault: true);
void main() async {
  await _process.runProcess([
    "npm",
    "run",
    "build"
  ], workingDirectory: Directory("extension/"));
  await _process.runProcess([
    'flutter',
    'build',
    'web',
    '--web-renderer',
    'html',
    '--csp',
    '--no-tree-shake-icons',
  ]);
}