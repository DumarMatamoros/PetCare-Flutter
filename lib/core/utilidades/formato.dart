const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sept',
  'oct',
  'nov',
  'dic',
];

/// `1 dic 2026`: la fecha que se muestra en toda la app, siempre con año.
String fechaLegible(DateTime fecha) =>
    '${fecha.day} ${_meses[fecha.month - 1]} ${fecha.year}';

/// `25,5 kg` o `27 kg`: con coma decimal y sin `.0` sobrante.
String pesoLegible(double kg) {
  final texto = kg == kg.roundToDouble()
      ? kg.toStringAsFixed(0)
      : kg.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
  return '${texto.replaceAll('.', ',')} kg';
}
