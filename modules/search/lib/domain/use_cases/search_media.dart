part of '../domain.dart';

class SearchMedia {
  final SearchRepository repository;
  SearchMedia(this.repository);

  Future<Either<Failure, List<SearchResult>>> call(
    MediaType type,
    String query,
  ) => repository.search(type, query);
}
