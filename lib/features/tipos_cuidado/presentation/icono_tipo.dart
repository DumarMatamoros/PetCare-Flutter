import 'package:flutter/material.dart';

/// Ícono de cada tipo del catálogo; uno genérico si se agrega uno nuevo.
/// Lo usan el catálogo, Inicio y el historial.
IconData iconoDeTipo(String nombre) => switch (nombre.toLowerCase()) {
  'vacunación' => Icons.vaccines_outlined,
  'baño' => Icons.shower_outlined,
  'desparasitación' => Icons.medication_outlined,
  'visita veterinaria' => Icons.local_hospital_outlined,
  _ => Icons.health_and_safety_outlined,
};
