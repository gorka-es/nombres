import 'package:material_ui/material_ui.dart';

import '../repositories/invitaciones_repository.dart';
import '../theme/app_theme.dart';

class UnirsePartidaDialog extends StatefulWidget {
  final InvitacionesRepository invitacionesRepository;

  const UnirsePartidaDialog({super.key, required this.invitacionesRepository});

  @override
  State<UnirsePartidaDialog> createState() => _UnirsePartidaDialogState();
}

class _UnirsePartidaDialogState extends State<UnirsePartidaDialog> {
  final TextEditingController _controlador = TextEditingController();

  bool _procesando = false;
  String? _error;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _aceptarInvitacion() async {
    final codigo = _controlador.text.trim().toUpperCase();

    if (codigo.length != 20) {
      setState(() {
        _error = 'El código debe tener exactamente 20 caracteres.';
      });
      return;
    }

    setState(() {
      _procesando = true;
      _error = null;
    });

    try {
      final partidaUuid = await widget.invitacionesRepository.aceptarInvitacion(
        codigo,
      );

      if (!mounted) return;
      Navigator.of(context).pop(partidaUuid);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error =
            'No se ha podido aceptar la invitación. '
            'Comprueba que el código sea correcto y que siga vigente.';
        _procesando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.marfil,
      title: const Text(
        'Unirme a una partida',
        style: TextStyle(fontFamily: 'serif', color: AppTheme.textoPrincipal),
      ),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Introduce el código de invitación que te han compartido.',
              style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
            ),
            const SizedBox(height: 20),
            TextField(
              key: const ValueKey('unirse_codigo'),
              controller: _controlador,
              autofocus: true,
              enabled: !_procesando,
              maxLength: 20,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'Código de invitación',
                hintText: '20 caracteres',
                border: OutlineInputBorder(),
                counterText: '',
              ),
              onChanged: (_) {
                if (_error != null) {
                  setState(() {
                    _error = null;
                  });
                }
              },
              onSubmitted: (_) => _aceptarInvitacion(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Color(0xFFAD625A), fontSize: 13),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _procesando ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('unirse_confirmar'),
          onPressed: _procesando ? null : _aceptarInvitacion,
          child: _procesando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Unirme'),
        ),
      ],
    );
  }
}
