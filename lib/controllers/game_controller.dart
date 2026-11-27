import 'package:get/get.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';
import '../services/game_service.dart';

class GameController extends GetxController {
  final GameService _service = GameService();

  final RxList<GameModel> games = <GameModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedPlatform = 'all'.obs;
  final RxString selectedCategory = 'all'.obs;
  final RxString selectedSort = 'popularity'.obs;
  bool _filtersApplied = false;

  final Rx<GameDetailModel?> gameDetail = Rx<GameDetailModel?>(null);
  final RxBool isLoadingDetail = false.obs;
  final RxString detailError = ''.obs;

  final RxList<GameModel> favorites = <GameModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchGames();
  }

  List<GameModel> get filteredGames {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return games;
    return games.where((g) => g.title.toLowerCase().contains(q)).toList();
  }

  Future<void> fetchGames() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _service.fetchGames(
        platform: _filtersApplied ? selectedPlatform.value : null,
        category: _filtersApplied ? selectedCategory.value : null,
        sortBy: _filtersApplied ? selectedSort.value : null,
      );
      games.assignAll(result);
    } catch (e) {
      errorMessage.value = _clean(e);
      Get.snackbar('Erro', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> applyFilters() {
    _filtersApplied = true;
    return fetchGames();
  }

  Future<void> clearFilters() {
    selectedPlatform.value = 'all';
    selectedCategory.value = 'all';
    selectedSort.value = 'popularity';
    _filtersApplied = false;
    return fetchGames();
  }

  void setSearch(String value) => searchQuery.value = value;

  Future<void> fetchGameDetail(int id) async {
    isLoadingDetail.value = true;
    detailError.value = '';
    gameDetail.value = null;
    try {
      gameDetail.value = await _service.fetchGameDetail(id);
    } catch (e) {
      detailError.value = _clean(e);
      Get.snackbar('Ops!', 'Não foi possível carregar este jogo.');
    } finally {
      isLoadingDetail.value = false;
    }
  }

  bool isFavorite(int id) => favorites.any((g) => g.id == id);

  void toggleFavorite(GameModel game) {
    if (isFavorite(game.id)) {
      removeFavorite(game.id);
      Get.snackbar('Favoritos', '${game.title} removido');
    } else {
      favorites.add(game);
      Get.snackbar('Favoritos', '${game.title} adicionado');
    }
  }

  void removeFavorite(int id) => favorites.removeWhere((g) => g.id == id);

  String _clean(Object e) => e.toString().replaceFirst('Exception: ', '');
}