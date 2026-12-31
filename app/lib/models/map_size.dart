/// The three map sizes the engine can make. [cliName] is what the command
/// line expects after `--size`.
enum MapSize {
  small('Small 96\u00d748', 'small'),
  medium('Medium 128\u00d764', 'medium'),
  large('Large 256\u00d7128', 'large');

  const MapSize(this.label, this.cliName);

  final String label;
  final String cliName;
}
