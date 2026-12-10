
import 'package:material_ui/material_ui.dart';
import 'inicio_screen.dart';
import '../repositories/almacenamiento_repository.dart';
import '../repositories/partidas_repository.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';

class BienvenidaScreen extends StatefulWidget {
  final AlmacenamientoRepository almacenamiento;
  final PartidasRepository partidasRepository;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;

  const BienvenidaScreen({
    super.key,
    required this.almacenamiento,
    required this.partidasRepository,
    required this.nombresRepository,
    required this.eleccionesRepository,
  });

  @override
  State<BienvenidaScreen> createState() => _BienvenidaScreenState();
}

class _BienvenidaScreenState extends State<BienvenidaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    if (!_formKey.currentState!.validate()) return;

    final nombre = _nombreController.text.trim();

    await widget.almacenamiento.guardarNombre(nombre);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => InicioScreen(
          nombre: nombre,
          partidasRepository: widget.partidasRepository,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite,
                    size: 64,
                    color: Color(0xFF7868A6),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    '¡Bienvenido!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Vamos a descubrir juntos nombres especiales.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 36),
                  TextFormField(
                    controller: _nombreController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: '¿Cómo te llamas?',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Escribe tu nombre para continuar';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _continuar(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _continuar,
                      child: const Text('Continuar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
