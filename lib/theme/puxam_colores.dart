import 'package:flutter/material.dart';

@immutable
class PuxamColores extends ThemeExtension<PuxamColores> {
  const PuxamColores({
    required this.fondo,
    required this.superficie,
    required this.superficieAlterna,
    required this.texto,
    required this.tenue,
    required this.borde,
    required this.acento,
    required this.acentoOscuro,
    required this.acentoSuave,
    required this.ok,
    required this.okFondo,
    required this.malo,
    required this.maloFondo,
    required this.aviso,
    required this.avisoFondo,
  });

  final Color fondo;
  final Color superficie;
  final Color superficieAlterna;
  final Color texto;
  final Color tenue;
  final Color borde;
  final Color acento;
  final Color acentoOscuro;
  final Color acentoSuave;
  final Color ok;
  final Color okFondo;
  final Color malo;
  final Color maloFondo;
  final Color aviso;
  final Color avisoFondo;

  static const PuxamColores claro = PuxamColores(
    fondo: Color(0xFFF6F4EF),
    superficie: Color(0xFFFFFFFF),
    superficieAlterna: Color(0xFFEFEDE7),
    texto: Color(0xFF111827),
    tenue: Color(0xFF6B7280),
    borde: Color(0xFFE2DED2),
    acento: Color(0xFF1D4ED8),
    acentoOscuro: Color(0xFF1E3A5F),
    acentoSuave: Color(0xFFDBEAFE),
    ok: Color(0xFF15803D),
    okFondo: Color(0xFFDCFCE7),
    malo: Color(0xFFB91C1C),
    maloFondo: Color(0xFFFEE2E2),
    aviso: Color(0xFFA94C08),
    avisoFondo: Color(0xFFFEF3C7),
  );

  static const PuxamColores oscuro = PuxamColores(
    fondo: Color(0xFF0F1115),
    superficie: Color(0xFF1A1D23),
    superficieAlterna: Color(0xFF23262E),
    texto: Color(0xFFF3F4F6),
    tenue: Color(0xFF9CA3AF),
    borde: Color(0xFF2E323B),
    acento: Color(0xFF3B82F6),
    acentoOscuro: Color(0xFF93C5FD),
    acentoSuave: Color(0xFF1E3A5F),
    ok: Color(0xFF4ADE80),
    okFondo: Color(0xFF14532D),
    malo: Color(0xFFFCA5A5),
    maloFondo: Color(0xFF7F1D1D),
    aviso: Color(0xFFFBBF24),
    avisoFondo: Color(0xFF713F12),
  );

  static PuxamColores de(BuildContext context) =>
      Theme.of(context).extension<PuxamColores>()!;

  @override
  PuxamColores copyWith({
    Color? fondo,
    Color? superficie,
    Color? superficieAlterna,
    Color? texto,
    Color? tenue,
    Color? borde,
    Color? acento,
    Color? acentoOscuro,
    Color? acentoSuave,
    Color? ok,
    Color? okFondo,
    Color? malo,
    Color? maloFondo,
    Color? aviso,
    Color? avisoFondo,
  }) {
    return PuxamColores(
      fondo: fondo ?? this.fondo,
      superficie: superficie ?? this.superficie,
      superficieAlterna: superficieAlterna ?? this.superficieAlterna,
      texto: texto ?? this.texto,
      tenue: tenue ?? this.tenue,
      borde: borde ?? this.borde,
      acento: acento ?? this.acento,
      acentoOscuro: acentoOscuro ?? this.acentoOscuro,
      acentoSuave: acentoSuave ?? this.acentoSuave,
      ok: ok ?? this.ok,
      okFondo: okFondo ?? this.okFondo,
      malo: malo ?? this.malo,
      maloFondo: maloFondo ?? this.maloFondo,
      aviso: aviso ?? this.aviso,
      avisoFondo: avisoFondo ?? this.avisoFondo,
    );
  }

  @override
  PuxamColores lerp(ThemeExtension<PuxamColores>? other, double t) {
    if (other is! PuxamColores) {
      return this;
    }
    Color mezclar(Color a, Color b) => Color.lerp(a, b, t)!;
    return PuxamColores(
      fondo: mezclar(fondo, other.fondo),
      superficie: mezclar(superficie, other.superficie),
      superficieAlterna: mezclar(superficieAlterna, other.superficieAlterna),
      texto: mezclar(texto, other.texto),
      tenue: mezclar(tenue, other.tenue),
      borde: mezclar(borde, other.borde),
      acento: mezclar(acento, other.acento),
      acentoOscuro: mezclar(acentoOscuro, other.acentoOscuro),
      acentoSuave: mezclar(acentoSuave, other.acentoSuave),
      ok: mezclar(ok, other.ok),
      okFondo: mezclar(okFondo, other.okFondo),
      malo: mezclar(malo, other.malo),
      maloFondo: mezclar(maloFondo, other.maloFondo),
      aviso: mezclar(aviso, other.aviso),
      avisoFondo: mezclar(avisoFondo, other.avisoFondo),
    );
  }
}
