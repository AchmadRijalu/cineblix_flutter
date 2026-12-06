import 'package:core/core.dart';
import 'package:get_it/get_it.dart';

import 'data/data.dart';
import 'domain/domain.dart';
import 'presentation/presentation.dart';

void initSearch(GetIt locator) {
  locator
    ..registerLazySingleton(() => SearchRemoteDataSource(locator()))
    ..registerLazySingleton<SearchRepository>(
      () => SearchRepositoryImpl(locator()),
    )
    ..registerLazySingleton(() => SearchMedia(locator()))
    ..registerFactoryParam<SearchBloc, MediaType, void>(
      (type, _) => SearchBloc(locator(), type),
    );
}
