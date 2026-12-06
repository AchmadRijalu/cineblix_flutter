part of '../data.dart';

class WatchlistLocalDataSource {
  final DatabaseHelper db;
  WatchlistLocalDataSource(this.db);

  Future<String> insertWatchlist(WatchlistTable item) =>
      db.insert(item).then((_) => 'Added to Watchlist');

  Future<String> removeWatchlist(int id, MediaType type) =>
      db.remove(id, type).then((_) => 'Removed from Watchlist');

  Future<bool> isAddedToWatchlist(int id, MediaType type) =>
      db.contains(id, type);

  Future<List<WatchlistTable>> getWatchlist() => db.all();
}
