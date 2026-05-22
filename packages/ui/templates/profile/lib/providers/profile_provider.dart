import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';

final getIt = GetIt.instance;

final currentUserProvider = FutureProvider<UserProfile?>((ref) async {
  final useCase = getIt<GetCurrentUserMiddleware>();
  final result = await useCase.execute(const NoParams());
  return result.fold((_) => null, (user) => user);
});

final updateProfileProvider =
    FutureProvider.family<UserProfile?, Map<String, String>>(
        (ref, data) async {
  final useCase = getIt<UpdateProfileMiddleware>();
  final result = await useCase.execute(
    UpdateProfileParams(
      nombre: data['nombre'] ?? '',
      fotoUrl: data['fotoUrl'],
    ),
  );
  return result.fold((_) => null, (user) => user);
});
