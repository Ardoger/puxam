import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/conteo.dart';
import '../theme/medidas.dart';
import '../theme/puxam_colores.dart';
import '../theme/tipografia.dart';

class CampoNota extends StatefulWidget {
  const CampoNota({
    super.key,
    required this.valor,
    required this.onCambio,
    required this.onFoco,
  });

  final String valor;
  final ValueChanged<String> onCambio;
  final VoidCallback onFoco;

  static const String placeholder = 'Ej. Cierre de hoy, Caja 39, turno noche...';

  @override
  State<CampoNota> createState() => _CampoNotaState();
}

class _CampoNotaState extends State<CampoNota> {
  late final TextEditingController _controlador =
      TextEditingController(text: widget.valor);
  late final FocusNode _foco = FocusNode()..addListener(_alCambiarFoco);

  void _alCambiarFoco() {
    if (_foco.hasFocus) widget.onFoco();
  }

  @override
  void didUpdateWidget(CampoNota anterior) {
    super.didUpdateWidget(anterior);
    if (_controlador.text != widget.valor) {
      _controlador.text = widget.valor;
    }
  }

  @override
  void dispose() {
    _foco.dispose();
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = PuxamColores.de(context);
    return TextField(
      controller: _controlador,
      focusNode: _foco,
      keyboardType: TextInputType.text,
      maxLength: Conteo.maxNota,
      inputFormatters: [LengthLimitingTextInputFormatter(Conteo.maxNota)],
      style: Tipografia.estilo(EscalaTexto.base, color: colores.texto),
      onChanged: widget.onCambio,
      decoration: InputDecoration(
        hintText: CampoNota.placeholder,
        labelText: 'Nota (opcional)',
        filled: true,
        fillColor: colores.superficie,
        border: OutlineInputBorder(
          borderRadius: Radios.circularMd,
          borderSide: BorderSide(color: colores.borde),
        ),
      ),
    );
  }
}
