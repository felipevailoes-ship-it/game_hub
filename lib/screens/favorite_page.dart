import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/game_card.dart';
import '../controllers/game_controller.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GameController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: Obx(() {
        if (c.favorites.isEmpty) {
          return const Center(child: Text('Você ainda não favoritou nenhum jogo.'));
        }
        return Column(
          children: [
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  childAspectRatio: 1.05,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: c.favorites.length,
                itemBuilder: (context, index) {
                  final game = c.favorites[index];
                  return GameCard(
                    game: game,
                    action: IconButton(
                      tooltip: 'Remover',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => c.removeFavorite(game.id),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('${c.favorites.length} jogo(s) favorito(s)'),
            ),
          ],
        );
      }),
    );
  }
}