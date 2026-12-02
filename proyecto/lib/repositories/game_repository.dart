import 'package:sembast/sembast.dart';
import 'package:proyecto/models/game.dart';

class GameRepository {
  final Database db;
  final store = intMapStoreFactory.store('juegos');

  GameRepository({required this.db});

  Future<void> removeGame(Game g) async {
    await store.record(g.id).delete(db);
  }

  Future<void> saveGame(Game g) async {
    await store.record(g.id).put(db, g.toJson());
  }

  Future<bool> gameExist(Game g) async{
    bool existe = false;
    final registro = await store.record(g.id).get(db);
    if (registro != null) {
      existe = true;
    }
    return existe;
  }

  Stream<List<Game>> listenList() {
    return store
        .query()
        .onSnapshots(db)
        .map(
          (registros) => registros.map((juego) => Game.fromJson(juego.value)).toList(),
        );
  }
}
