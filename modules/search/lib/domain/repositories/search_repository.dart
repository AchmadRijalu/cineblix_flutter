part of '../domain.dart';

abstract class SearchRepository {
  Future<Either<Failure, List<SearchResult>>> search(
    MediaType type,
    String query,
  );
}
