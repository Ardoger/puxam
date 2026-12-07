import 'package:flutter/material.dart';

import 'medidas.dart';
import 'puxam_colores.dart';
import 'tipografia.dart';

abstract final class PuxamTema {
  static final ThemeData claro = construir(PuxamColores.claro, Brightness.light);
  static final ThemeData oscuro =
      construir(PuxamColores.oscuro, Brightness.dark);

  static ThemeData construir(PuxamColores c, Brightness brillo) {
    final esClaro = brillo == Brightness.light;
    final esquema = ColorScheme(
      brightness: brillo,
      primary: c.acento,
      onPrimary: esClaro ? Colors.white : c.fondo,
      primaryContainer: c.acentoSuave,
      onPrimaryContainer: c.acentoOscuro,
      secondary: c.acentoOscuro,
      onSecondary: esClaro ? Colors.white : c.fondo,
      tertiary: c.aviso,
      onTertiary: Colors.white,
      error: c.malo,
      onError: Colors.white,
      errorContainer: c.maloFondo,
      onErrorContainer: c.texto,
      surface: c.superficie,
      onSurface: c.texto,
      onSurfaceVariant: c.tenue,
      surfaceContainerLowest: c.fondo,
      surfaceContainerLow: c.fondo,
      surfaceContainer: c.superficie,
      surfaceContainerHigh: c.superficieAlterna,
      surfaceContainerHighest: c.superficieAlterna,
      outline: c.borde,
      outlineVariant: c.borde,
    );
    const formaBase = RoundedRectangleBorder(borderRadius: Radios.circularBase);
    const formaBoton = RoundedRectangleBorder(borderRadius: Radios.circularMd);
    final textos = Tipografia.textTheme(c.texto);

    return ThemeData(
      useMaterial3: true,
      brightness: brillo,
      colorScheme: esquema,
      scaffoldBackgroundColor: c.fondo,
      canvasColor: c.fondo,
      dividerColor: c.borde,
      textTheme: textos,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textos.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: c.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: formaBase.copyWith(side: BorderSide(color: c.borde)),
      ),
      dividerTheme: DividerThemeData(color: c.borde, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Toques.tamanoMinimo,
          shape: formaBoton,
          textStyle: textos.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Toques.tamanoMinimo,
          shape: formaBoton,
          foregroundColor: c.texto,
          side: BorderSide(color: c.borde),
          textStyle: textos.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: Toques.tamanoMinimo,
          shape: formaBoton,
          foregroundColor: c.acento,
          textStyle: textos.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: Toques.tamanoMinimo),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.superficie,
        hintStyle: textos.bodyLarge?.copyWith(color: c.tenue),
        constraints: const BoxConstraints(minHeight: Toques.minimo),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Espacios.md,
          vertical: Espacios.md,
        ),
        border: _borde(c.borde),
        enabledBorder: _borde(c.borde),
        focusedBorder: _borde(c.acento, ancho: 2),
      ),
      checkboxTheme: CheckboxThemeData(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        side: BorderSide(color: c.tenue, width: 1.5),
      ),
    );
  }

  static OutlineInputBorder _borde(Color color, {double ancho = 1}) {
    return OutlineInputBorder(
      borderRadius: Radios.circularMd,
      borderSide: BorderSide(color: color, width: ancho),
    );
  }
}
