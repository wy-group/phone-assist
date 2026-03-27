class AdbResult {
  final bool success;
  final String output;
  final String? errorMessage;

  const AdbResult({
    required this.success,
    required this.output,
    this.errorMessage,
  });

  factory AdbResult.ok(String output) =>
      AdbResult(success: true, output: output);

  factory AdbResult.fail(String error) =>
      AdbResult(success: false, output: '', errorMessage: error);
}
