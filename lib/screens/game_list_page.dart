import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/error_view.dart';
import '../components/filters_sheet.dart';
import '../components/game_card.dart';
import '../components/open_link.dart';
import '../controllers/game_controller.dart';
import 'favorite_page.dart';

class GameListPage extends StatefulWidget {
  const GameListPage({super.key});

  @override
  State<GameListPage> createState() => _GameListPageState();
}

class _GameListPageState extends State<GameListPage> {
  final GameController c = Get.put(GameController());
  late final TextEditingController _search = TextEditingController(text: c.searchQuery.value);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department),
            SizedBox(width: 8),
            Text(
              'GAME SOULS',
              style: TextStyle(fontFamily: 'serif', letterSpacing: 3, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(tooltip: 'Atualizar', icon: const Icon(Icons.refresh), onPressed: c.fetchGames),
          IconButton(tooltip: 'Filtros', icon: const Icon(Icons.tune), onPressed: showFiltersSheet),
          IconButton(
            tooltip: 'Favoritos',
            icon: const Icon(Icons.favorite),
            onPressed: () => Get.to(() => const FavoritePage()),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _search,
              onChanged: c.setSearch,
              decoration: InputDecoration(
                hintText: 'Buscar jogo...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(() => c.searchQuery.value.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _search.clear();
                    c.setSearch('');
                  },
                )),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (c.errorMessage.value.isNotEmpty) {
                return ErrorView(message: c.errorMessage.value, onRetry: c.fetchGames);
              }
              final list = c.filteredGames;
              if (list.isEmpty) {
                return Center(
                  child: Text(c.searchQuery.value.isEmpty
                      ? 'Nenhum jogo disponível.'
                      : 'Nenhum jogo encontrado para "${c.searchQuery.value}".'),
                );
              }
              return RefreshIndicator(
                onRefresh: c.fetchGames,
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 280,
                    childAspectRatio: 1.05,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, index) => GameCard(game: list[index]),
                ),
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: TextButton(
          onPressed: () => openLink('https://www.freetogame.com'),
          child: const Text('Dados fornecidos por FreeToGame.com'),
        ),
      ),
    );
  }
}