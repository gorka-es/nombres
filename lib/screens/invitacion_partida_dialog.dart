import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/invitacion_partida.dart';
import '../models/partida.dart';
import '../repositories/invitaciones_repository.dart';
import '../theme/app_theme.dart';

class InvitacionPartidaDialog extends StatefulWidget {
  final Partida partida;
  final InvitacionesRepository invitacionesRepository;

  const InvitacionPartidaDialog({
    super.key,
    required this.partida,
    required this.invitacionesRepository,
  });

  @override
  State<InvitacionPartidaDialog> createState() =>
      _InvitacionPartidaDialogState();
}

class _InvitacionPartidaDialogState extends State<InvitacionPartidaDialog> {
  InvitacionPartida? _invitacion;
  bool _cargando = true;
  bool _procesando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarInvitacion();
  }

  Future<void> _cargarInvitacion() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final invitacion = await widget.invitacionesRepository.obtenerInvitacion(
        widget.partida.uuid,
      );

      if (!mounted) return;

      setState(() {
        _invitacion = invitacion;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se ha podido cargar la invitación.';
        _cargando = false;
      });
    }
  }

  Future<void> _copiarCodigo() async {
    final invitacion = _invitacion;

    if (invitacion == null || !invitacion.estaActiva) return;

    await Clipboard.setData(ClipboardData(text: invitacion.codigo));

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Código copiado.')));
  }

  Future<void> _regenerarCodigo() async {
    setState(() {
      _procesando = true;
    });

    try {
      final invitacion = await widget.invitacionesRepository
          .regenerarInvitacion(widget.partida.uuid);

      if (!mounted) return;

      setState(() {
        _invitacion = invitacion;
        _procesando = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _procesando = false;
        _error = 'No se ha podido regenerar el código.';
      });
    }
  }

  Future<void> _revocarCodigo() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.marfil,
        title: const Text('Revocar invitación'),
        content: const Text(
          'El código dejará de funcionar y nadie podrá utilizarlo '
          'para unirse a esta partida. Los participantes actuales '
          'seguirán teniendo acceso.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Revocar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      _procesando = true;
    });

    try {
      await widget.invitacionesRepository.revocarInvitacion(
        widget.partida.uuid,
      );

      if (!mounted) return;

      await _cargarInvitacion();

      if (!mounted) return;

      setState(() {
        _procesando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _procesando = false;
        _error = 'No se ha podido revocar la invitación.';
      });
    }
  }

  String _fechaLegible(DateTime fecha) {
    final local = fecha.toLocal();

    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');

    return '$dia/$mes/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final invitacion = _invitacion;
    final activa = invitacion?.estaActiva ?? false;

    return AlertDialog(
      backgroundColor: AppTheme.marfil,
      title: Text(
        'Compartir ${widget.partida.nombre}',
        style: const TextStyle(
          fontFamily: 'serif',
          color: AppTheme.textoPrincipal,
        ),
      ),
      content: SizedBox(
        width: 360,
        child: _cargando
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 12),
                  ],
                  if (invitacion == null)
                    const Text(
                      'No se ha encontrado una invitación para esta partida.',
                    )
                  else ...[
                    Text(
                      activa
                          ? 'Comparte este código para que otras personas '
                                'puedan unirse.'
                          : 'Esta invitación ya no está activa.',
                      style: const TextStyle(
                        color: AppTheme.textoPrincipal,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (activa) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.verdeClaro,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SelectableText(
                          key: const ValueKey('invitacion_codigo'),
                          invitacion.codigo,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                            color: AppTheme.textoPrincipal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Válido hasta el '
                        '${_fechaLegible(invitacion.fechaCaducidad)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.verdeOliva,
                          fontSize: 13,
                        ),
                      ),
                    ] else
                      const Text(
                        'Puedes generar un nuevo código de invitación.',
                        textAlign: TextAlign.center,
                      ),
                  ],
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _procesando ? null : () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        if (!_cargando && invitacion != null && activa) ...[
          TextButton.icon(
            key: const ValueKey('invitacion_revocar'),
            onPressed: _procesando ? null : _revocarCodigo,
            icon: const Icon(Icons.block_outlined),
            label: const Text('Revocar'),
          ),
          FilledButton.icon(
            key: const ValueKey('invitacion_copiar'),
            onPressed: _procesando ? null : _copiarCodigo,
            icon: const Icon(Icons.copy),
            label: const Text('Copiar'),
          ),
        ],
        if (!_cargando && (invitacion == null || !activa))
          FilledButton.icon(
            key: const ValueKey('invitacion_regenerar'),
            onPressed: _procesando ? null : _regenerarCodigo,
            icon: const Icon(Icons.refresh),
            label: const Text('Nuevo código'),
          ),
      ],
    );
  }
}
