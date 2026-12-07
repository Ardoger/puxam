import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puxam/theme/medidas.dart';
import 'package:puxam/theme/puxam_tema.dart';
import 'package:puxam/utils/entrada_numerica.dart';
import 'package:puxam/widgets/campo_captura.dart';
import 'package:puxam/widgets/teclado_numerico.dart';

class _Banco extends StatefulWidget {
  const _Banco({required this.entrada, required this.titulo, this.alListo});

  final EntradaNumerica entrada;
  final String titulo;
  final VoidCallback? alListo;

  @override
  State<_Banco> createState() => _BancoState();
}

class _BancoState extends State<_Banco> {
  String valor = '';
  bool enFoco = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: PuxamTema.claro,
      home: Scaffold(
        body: Column(
          children: [
            CampoCaptura(
              etiqueta: 'Cantidad',
              valor: valor,
              enFoco: enFoco,
              onTap: () => setState(() => enFoco = true),
            ),
            TecladoNumerico(
              titulo: widget.titulo,
              valor: valor,
              entrada: widget.entrada,
              onCambio: (nuevo) => setState(() => valor = nuevo),
              onListo: () {
                setState(() => enFoco = false);
                widget.alListo?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _teclear(WidgetTester tester, String teclas) async {
  for (final t in teclas.split('')) {
    final clave = switch (t) {
      '.' => 'tecla-punto',
      '<' => 'tecla-borrar',
      'X' => 'tecla-limpiar',
      _ => 'tecla-$t',
    };
    await tester.tap(find.byKey(Key(clave)));
    await tester.pump();
  }
}

String _valor(WidgetTester tester) =>
    tester.state<_BancoState>(find.byType(_Banco)).valor;

Future<void> _montar(
  WidgetTester tester,
  EntradaNumerica entrada, {
  String titulo = 'Monedas',
  VoidCallback? alListo,
}) async {
  await tester.pumpWidget(
    _Banco(entrada: entrada, titulo: titulo, alListo: alListo),
  );
}

void main() {
  group('cantidad', () {
    testWidgets('teclea digitos y muestra el valor en el encabezado',
        (tester) async {
      await _montar(tester, EntradaNumerica.cantidad,
          titulo: r'Billetes de $1,000');
      expect(
        find.text(r'Billetes de $1,000: 0', findRichText: true),
        findsOneWidget,
      );
      await _teclear(tester, '305');
      expect(_valor(tester), '305');
      expect(
        find.text(r'Billetes de $1,000: 305', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('el encabezado muestra 0 cuando esta vacio', (tester) async {
      await _montar(tester, EntradaNumerica.cantidad);
      expect(find.text('Monedas: 0', findRichText: true), findsOneWidget);
    });

    testWidgets('X borra todo y no hay punto ni barra', (tester) async {
      await _montar(tester, EntradaNumerica.cantidad);
      await _teclear(tester, '1234X');
      expect(_valor(tester), '');
      expect(find.byKey(const Key('tecla-punto')), findsNothing);
      expect(find.byKey(const Key('teclado-borrar-todo')), findsNothing);
    });

    testWidgets('borrar digito quita el ultimo', (tester) async {
      await _montar(tester, EntradaNumerica.cantidad);
      await _teclear(tester, '12<');
      expect(_valor(tester), '1');
      await _teclear(tester, '<<');
      expect(_valor(tester), '');
    });

    testWidgets('limite de 6 digitos', (tester) async {
      await _montar(tester, EntradaNumerica.cantidad);
      await _teclear(tester, '12345678');
      expect(_valor(tester), '123456');
    });

    testWidgets('un cero inicial se reemplaza por el digito', (tester) async {
      await _montar(tester, EntradaNumerica.cantidad);
      await _teclear(tester, '07');
      expect(_valor(tester), '7');
    });
  });

  group('importe', () {
    testWidgets('punto en vacio da 0. y solo se acepta uno', (tester) async {
      await _montar(tester, EntradaNumerica.importe, titulo: 'Total manual');
      await _teclear(tester, '.');
      expect(_valor(tester), '0.');
      await _teclear(tester, '5.');
      expect(_valor(tester), '0.5');
    });

    testWidgets('maximo dos decimales', (tester) async {
      await _montar(tester, EntradaNumerica.importe);
      await _teclear(tester, '10.256');
      expect(_valor(tester), '10.25');
    });

    testWidgets('limite de 12 caracteres', (tester) async {
      await _montar(tester, EntradaNumerica.importe);
      await _teclear(tester, '1234567890123456');
      expect(_valor(tester), '123456789012');
      expect(_valor(tester).length, 12);
    });

    testWidgets('la barra borra todo el campo', (tester) async {
      await _montar(tester, EntradaNumerica.importe);
      await _teclear(tester, '12.5');
      expect(find.text('Borrar todo el campo (X)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('teclado-borrar-todo')));
      await tester.pump();
      expect(_valor(tester), '');
      expect(find.byKey(const Key('tecla-limpiar')), findsNothing);
    });

    testWidgets('borrar digito funciona con el punto', (tester) async {
      await _montar(tester, EntradaNumerica.importe);
      await _teclear(tester, '1.5<<');
      expect(_valor(tester), '1');
    });
  });

  group('tamano de teclas', () {
    Future<void> montarEn(WidgetTester tester, Size tamano) async {
      tester.view.physicalSize = tamano;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: PuxamTema.claro,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: TecladoNumerico(
                titulo: 'Total manual',
                valor: '',
                entrada: EntradaNumerica.importe,
                onCambio: (_) {},
                onListo: () {},
                alturaMaxima: tamano.height * 0.45 - 16,
              ),
            ),
          ),
        ),
      );
    }

    for (final tamano in const [Size(360, 740), Size(412, 915)]) {
      testWidgets('teclas de al menos 48 dp en ${tamano.width}x${tamano.height}',
          (tester) async {
        await montarEn(tester, tamano);
        expect(tester.takeException(), isNull);
        final tecla = tester.getSize(find.byKey(const Key('tecla-5')));
        expect(tecla.height, greaterThanOrEqualTo(Toques.minimo));
        final teclado = tester.getSize(find.byType(TecladoNumerico));
        expect(teclado.height, lessThanOrEqualTo(tamano.height * 0.45 - 16));
      });
    }

    testWidgets('en pantalla baja usa modo compacto sin exceder el limite',
        (tester) async {
      await montarEn(tester, const Size(360, 600));
      expect(tester.takeException(), isNull);
      final tecla = tester.getSize(find.byKey(const Key('tecla-5')));
      expect(tecla.height, lessThan(Toques.minimo));
      final teclado = tester.getSize(find.byType(TecladoNumerico));
      expect(teclado.height, lessThanOrEqualTo(600 * 0.45 - 16));
    });
  });

  group('listo y campo', () {
    testWidgets('Listo invoca el callback y quita el foco del campo',
        (tester) async {
      var cerrado = 0;
      await _montar(tester, EntradaNumerica.cantidad, alListo: () => cerrado++);
      expect(
        tester.state<_BancoState>(find.byType(_Banco)).enFoco,
        isTrue,
      );
      await tester.tap(find.byKey(const Key('teclado-listo')));
      await tester.pump();
      expect(cerrado, 1);
      expect(
        tester.state<_BancoState>(find.byType(_Banco)).enFoco,
        isFalse,
      );
    });

    testWidgets('el campo enfocado usa el acento y el sin foco no',
        (tester) async {
      await _montar(tester, EntradaNumerica.cantidad);
      Material campo() => tester.widget<Material>(
            find
                .descendant(
                  of: find.byType(CampoCaptura),
                  matching: find.byType(Material),
                )
                .first,
          );
      final enFoco = campo().color;
      await tester.tap(find.byKey(const Key('teclado-listo')));
      await tester.pump();
      expect(campo().color, isNot(enFoco));
    });

    testWidgets('el campo es de solo lectura y no abre teclado del sistema',
        (tester) async {
      await _montar(tester, EntradaNumerica.cantidad);
      expect(find.byType(EditableText), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('etiquetas semanticas en teclas y campo', (tester) async {
      final handle = tester.ensureSemantics();
      await _montar(tester, EntradaNumerica.importe);
      expect(find.bySemanticsLabel('Tecla 7'), findsOneWidget);
      expect(find.bySemanticsLabel('Tecla 0'), findsOneWidget);
      expect(find.bySemanticsLabel('Borrar dígito'), findsOneWidget);
      expect(find.bySemanticsLabel('Punto decimal'), findsOneWidget);
      expect(find.bySemanticsLabel('Listo'), findsOneWidget);
      expect(find.bySemanticsLabel('Cantidad'), findsOneWidget);
      handle.dispose();
    });
  });
}
