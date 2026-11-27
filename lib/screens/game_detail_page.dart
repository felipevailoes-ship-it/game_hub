import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/error_view.dart';
import '../components/open_link.dart';
import '../controllers/game_controller.dart';
import '../models/game_detail_model.dart';

class GameDetailPage extends StatefulWidget {
  const GameDetailPage({super.key, required this.gameId});

  final int gameId;

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  final GameController c = Get.find<GameController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => c.fetchGameDetail(widget.gameId));
  }

  Widget _info(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text.rich(TextSpan(children: [
      TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
      TextSpan(text: value.isEmpty ? 'Não informado' : value),
    ])),
  );

  Widget _image(String url) => Image.network(
    url,
    width: double.infinity,
    fit: BoxFit.cover,
    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
    errorBuilder: (context, error, stack) =>
    const Center(child: Icon(Icons.broken_image, size: 40)),
  );

  Widget _content(GameDetailModel d) {
    final req = d.minimumSystemRequirements?.entries ?? {};
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(aspectRatio: 365 / 206, child: _image(d.thumbnail)),
              ),
              const SizedBox(height: 16),
              Text(d.title, style: Get.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [Chip(label: Text(d.genre)), Chip(label: Text(d.platform))]),
              const SizedBox(height: 16),
              Text('Sobre o jogo', style: Get.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(d.description.isEmpty ? 'Descrição não informada.' : d.description),
              const SizedBox(height: 16),
              _info('Lançamento', d.releaseDate),
              _info('Desenvolvedora', d.developer),
              _info('Publicadora', d.publisher),
              const SizedBox(height: 12),
              Text('Requisitos mínimos', style: Get.textTheme.titleMedium),
              const SizedBox(height: 4),
              if (req.isEmpty)
                const Text('Não informado')
              else
                ...req.entries.map((e) => _info(e.key, e.value)),
              if (d.screenshots.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Capturas de tela', style: Get.textTheme.titleMedium),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: d.screenshots.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: AspectRatio(aspectRatio: 16 / 9, child: _image(d.screenshots[index])),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: d.gameUrl.isEmpty ? null : () => openLink(d.gameUrl),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Acessar jogo'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: Obx(() {
                  final fav = c.isFavorite(d.id);
                  return OutlinedButton.icon(
                    onPressed: () => c.toggleFavorite(d.toGameModel()),
                    icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                    label: Text(fav ? 'Remover dos favoritos' : 'Favoritar'),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes')),
      body: Obx(() {
        if (c.detailError.value.isNotEmpty) {
          return ErrorView(
            icon: Icons.sentiment_dissatisfied,
            title: 'Jogo indisponível no momento',
            message: c.detailError.value,
            onRetry: () => c.fetchGameDetail(widget.gameId),
            secondary: TextButton(
              onPressed: () => Get.back(),
              child: const Text('Voltar à lista'),
            ),
          );
        }
        final d = c.gameDetail.value;
        if (c.isLoadingDetail.value || d == null || d.id != widget.gameId) {
          return const Center(child: CircularProgressIndicator());
        }
        return _content(d);
      }),
    );
  }
}