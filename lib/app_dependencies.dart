import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/supabase/auth_supabase_repository.dart';
import 'data/supabase/elecciones_supabase_repository.dart';
import 'data/supabase/invitaciones_supabase_repository.dart';
import 'data/supabase/nombres_supabase_repository.dart';
import 'data/supabase/partidas_supabase_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/elecciones_repository.dart';
import 'repositories/invitaciones_repository.dart';
import 'repositories/nombres_repository.dart';
import 'repositories/partidas_repository.dart';

class AppDependencies {
  final PartidasRepository partidas;
  final EleccionesRepository elecciones;
  final NombresRepository nombres;
  final AuthRepository auth;
  final InvitacionesRepository? invitaciones;

  const AppDependencies({
    required this.partidas,
    required this.elecciones,
    required this.nombres,
    required this.auth,
    this.invitaciones,
  });

  /// Configuración de producción: Supabase.
  factory AppDependencies.supabase({AuthRepository? authRepository}) {
    final supabase = Supabase.instance.client;

    final partidasRepository = PartidasSupabaseRepository(supabase: supabase);

    return AppDependencies(
      partidas: partidasRepository,
      elecciones: EleccionesSupabaseRepository(
        supabase: supabase,
        partidasRepository: partidasRepository,
      ),
      nombres: NombresSupabaseRepository(supabase: supabase),
      auth: authRepository ?? AuthSupabaseRepository(supabase),
      invitaciones: InvitacionesSupabaseRepository(supabase: supabase),
    );
  }
}
