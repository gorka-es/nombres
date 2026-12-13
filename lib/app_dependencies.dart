import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/local/almacenamiento_local_repository.dart';
import 'data/local/nombres_local_repository.dart';
import 'data/supabase/auth_supabase_repository.dart';
import 'data/supabase/elecciones_supabase_repository.dart';
import 'data/supabase/partidas_supabase_repository.dart';
import 'repositories/almacenamiento_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/elecciones_repository.dart';
import 'repositories/nombres_repository.dart';
import 'repositories/partidas_repository.dart';

class AppDependencies {
  final PartidasRepository partidas;
  final EleccionesRepository elecciones;
  final NombresRepository nombres;
  final AlmacenamientoRepository almacenamiento;
  final AuthRepository auth;

  const AppDependencies({
    required this.partidas,
    required this.elecciones,
    required this.nombres,
    required this.almacenamiento,
    required this.auth,
  });

  factory AppDependencies.local({AuthRepository? authRepository}) {
    final supabase = Supabase.instance.client;

    final partidasRepository = PartidasSupabaseRepository(supabase: supabase);

    return AppDependencies(
      partidas: partidasRepository,
      elecciones: EleccionesSupabaseRepository(
        supabase: supabase,
        partidasRepository: partidasRepository,
      ),
      nombres: NombresLocalRepository(),
      almacenamiento: AlmacenamientoLocalRepository(),
      auth: authRepository ?? AuthSupabaseRepository(supabase),
    );
  }
}
