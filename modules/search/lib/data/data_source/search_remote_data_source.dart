part of '../data.dart';

class SearchRemoteDataSource {
  final Dio dio;
  SearchRemoteDataSource(this.dio);

  Future<List<SearchResultModel>> search(MediaType type, String query) async =>
      SearchResultModel.listFromJson(
        (await dio.get(
          '/search/${type.name}',
          queryParameters: {'query': query},
        )).data,
      );
}
