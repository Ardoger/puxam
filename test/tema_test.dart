import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/main.dart';
import 'package:puxam/models/denominacion.dart';
import 'package:puxam/theme/colores_fijos.dart';
import 'package:puxam/theme/medidas.dart';
import 'package:puxam/theme/puxam_colores.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:puxam/theme/tipografia.dart';

import 'repositorio_falso.dart';

Future<BuildContext> _contextoCon(
  WidgetTester tester,
  Brightness brillo,
) async {
  tester.platformDispatcher.platformBrightnessTestValue = brillo;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(PuxamApp(repositorio: RepositorioFalso()));
  await tester.pump();
  return tester.element(find.byType(Scaffold));
}

void main() {
  testWidgets('tema claro con la paleta clara', (tester) async {
    final contexto = await _contextoCon(tester, Brightness.light);
    final tema = Theme.of(contexto);
    final colores = PuxamColores.de(contexto);

    expect(tema.useMaterial3, isTrue);
    expect(tema.brightness, Brightness.light);
    expect(tema.scaffoldBackgroundColor, const Color(0xFFF6F4EF));
    expect(tema.colorScheme.primary, const Color(0xFF1D4ED8));
    expect(colores.fondo, const Color(0xFFF6F4EF));
    expect(colores.superficie, const Color(0xFFFFFFFF));
    expect(colores.superficieAlterna, const Color(0xFFEFEDE7));
    expect(colores.texto, const Color(0xFF111827));
    expect(colores.tenue, const Color(0xFF6B7280));
    expect(colores.borde, const Color(0xFFE2DED2));
    expect(colores.acento, const Color(0xFF1D4ED8));
    expect(colores.acentoOscuro, const Color(0xFF1E3A5F));
    expect(colores.acentoSuave, const Color(0xFFDBEAFE));
    expect(colores.ok, const Color(0xFF15803D));
    expect(colores.okFondo, const Color(0xFFDCFCE7));
    expect(colores.malo, const Color(0xFFB91C1C));
    expect(colores.maloFondo, const Color(0xFFFEE2E2));
    expect(colores.aviso, const Color(0xFFA94C08));
    expect(colores.avisoFondo, const Color(0xFFFEF3C7));
  });

  testWidgets('tema oscuro con la paleta oscura', (tester) async {
    final contexto = await _contextoCon(tester, Brightness.dark);
    final tema = Theme.of(contexto);
    final colores = PuxamColores.de(contexto);

    expect(tema.brightness, Brightness.dark);
    expect(tema.scaffoldBackgroundColor, const Color(0xFF0F1115));
    expect(tema.colorScheme.primary, const Color(0xFF3B82F6));
    expect(colores.fondo, const Color(0xFF0F1115));
    expect(colores.superficie, const Color(0xFF1A1D23));
    expect(colores.superficieAlterna, const Color(0xFF23262E));
    expect(colores.texto, const Color(0xFFF3F4F6));
    expect(colores.tenue, const Color(0xFF9CA3AF));
    expect(colores.borde, const Color(0xFF2E323B));
    expect(colores.acento, const Color(0xFF3B82F6));
    expect(colores.acentoOscuro, const Color(0xFF93C5FD));
    expect(colores.acentoSuave, const Color(0xFF1E3A5F));
    expect(colores.okFondo, const Color(0xFF14532D));
    expect(colores.maloFondo, const Color(0xFF7F1D1D));
    expect(colores.avisoFondo, const Color(0xFF713F12));
  });

  test('la extension esta registrada en ambos temas', () {
    expect(PuxamTema.claro.extension<PuxamColores>(), PuxamColores.claro);
    expect(PuxamTema.oscuro.extension<PuxamColores>(), PuxamColores.oscuro);
  });

  test('lerp y copyWith de la extension', () {
    final mitad = PuxamColores.claro.lerp(PuxamColores.oscuro, 1);
    expect(mitad.fondo, PuxamColores.oscuro.fondo);
    expect(PuxamColores.claro.lerp(null, 0.5), same(PuxamColores.claro));
    final cambiado = PuxamColores.claro.copyWith(acento: const Color(0xFF000000));
    expect(cambiado.acento, const Color(0xFF000000));
    expect(cambiado.fondo, PuxamColores.claro.fondo);
  });

  test('colores de teclado', () {
    expect(ColoresTeclado.fondo, const Color(0xFF1D4ED8));
    expect(ColoresTeclado.tecla, const Color(0xFF2563EB));
    expect(ColoresTeclado.barra, const Color(0xFF1E40AF));
  });

  test('colores por denominacion', () {
    const esperados = {
      100000: Color(0xFF6D28D9),
      50000: Color(0xFF2563EB),
      20000: Color(0xFF15803D),
      10000: Color(0xFFE11D48),
      5000: Color(0xFFB8520A),
      2000: Color(0xFF0273B0),
      1000: Color(0xFF92400E),
      500: Color(0xFF57534E),
      200: Color(0xFFA16207),
      100: Color(0xFF78716C),
      50: Color(0xFFB45309),
    };
    for (final d in [...Denominacion.billetes, ...Denominacion.monedas]) {
      expect(ColoresDenominacion.de(d), esperados[d.centavos]);
    }
    expect(() => ColoresDenominacion.porCentavos(7), throwsArgumentError);
  });

  test('escala de texto y tipografia de cifras', () {
    expect(EscalaTexto.values.map((e) => e.tamano).toList(), [
      12, 14, 16, 18, 20, 24, 30, 36, 48,
    ]);
    final cifras = Tipografia.cifras(EscalaTexto.x3l);
    expect(cifras.fontFamily, 'monospace');
    expect(cifras.fontSize, 30);
    expect(cifras.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  test('toques minimos de 48 dp en botones', () {
    for (final tema in [PuxamTema.claro, PuxamTema.oscuro]) {
      final minimo = tema.filledButtonTheme.style!.minimumSize!.resolve({});
      expect(minimo, Toques.tamanoMinimo);
      expect(
        tema.iconButtonTheme.style!.minimumSize!.resolve({}),
        const Size(48, 48),
      );
      expect(tema.materialTapTargetSize, MaterialTapTargetSize.padded);
    }
  });
}
