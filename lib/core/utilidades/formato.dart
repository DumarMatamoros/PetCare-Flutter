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

/// `3 años`, `5 meses` o `Menos de un mes`, según la fecha de nacimiento.
String edadLegible(DateTime nacimiento, {DateTime? hoy}) {
  final ahora = hoy ?? DateTime.now();
  var meses =
      (ahora.year - nacimiento.year) * 12 + ahora.month - nacimiento.month;
  if (ahora.day < nacimiento.day) meses--;
  if (meses < 1) return 'Menos de un mes';
  if (meses < 12) return meses == 1 ? '1 mes' : '$meses meses';
  final anios = meses ~/ 12;
  return anios == 1 ? '1 año' : '$anios años';
}

/// `25,5 kg` o `27 kg`: con coma decimal y sin `.0` sobrante.
String pesoLegible(double kg) {
  final texto = kg == kg.roundToDouble()
      ? kg.toStringAsFixed(0)
      : kg.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
  return '${texto.replaceAll('.', ',')} kg';
}
