class ParsedCommand {
  final String action;
  final String target;
  final String value;
  ParsedCommand(this.action, {this.target = '', this.value = ''});
  factory ParsedCommand.fromJson(Map<String, dynamic> j) => ParsedCommand(
        (j['action'] ?? 'say').toString().trim(),
        target: (j['target'] ?? '').toString().trim(),
        value: (j['value'] ?? '').toString().trim(),
      );
}
