part of '../data.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final WatchlistLocalDataSource local;
  WatchlistRepositoryImpl(this.local);

  @override
  Future<Either<Failure, String>> saveWatchlist(MediaItem item) =>
      guard(() => local.insertWatchlist(WatchlistTable.fromEntity(item)));

  @override
  Future<Either<Failure, String>> removeWatchlist(int id, MediaType type) =>
      guard(() => local.removeWatchlist(id, type));

  @override
  Future<Either<Failure, bool>> isAddedToWatchlist(int id, MediaType type) =>
      guard(() => local.isAddedToWatchlist(id, type));

  @override
  Future<Either<Failure, List<MediaItem>>> getWatchlist() => guard(
    () async => (await local.getWatchlist()).map((e) => e.toEntity()).toList(),
  );
}
