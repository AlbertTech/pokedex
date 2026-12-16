extension StringCasing on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// 'mr-mime' -> 'Mr Mime'
  String get titleCase => split('-').map((word) => word.capitalized).join(' ');
}
