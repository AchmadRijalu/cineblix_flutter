part of '../data.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDataSource remote;
  SearchRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, List<SearchResult>>> search(
    MediaType type,
    String query,
  ) => guard(
    () async =>
        (await remote.search(type, query)).map((e) => e.toEntity()).toList(),
  );
}
