import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';

const _platforms = {'all': 'Todas', 'windows': 'Windows', 'browser': 'Navegador'};
const _categories = {
  'all': 'Todas',
  'shooter': 'Shooter',
  'mmorpg': 'MMORPG',
  'strategy': 'Strategy',
  'racing': 'Racing',
};
const _sorts = {
  'popularity': 'Popularidade',
  'alphabetical': 'Alfabética',
  'release-date': 'Lançamento',
};

void showFiltersSheet() {
  final c = Get.find<GameController>();
  final platform = c.selectedPlatform.value.obs;
  final category = c.selectedCategory.value.obs;
  final sort = c.selectedSort.value.obs;

  Widget group(String title, Map<String, String> options, RxString selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Obx(() => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.entries
              .map((e) => ChoiceChip(
            label: Text(e.value),
            selected: selected.value == e.key,
            onSelected: (_) => selected.value = e.key,
          ))
              .toList(),
        )),
        const SizedBox(height: 20),
      ],
    );
  }

  Get.bottomSheet(
    SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filtros', style: Get.textTheme.titleLarge),
            const SizedBox(height: 16),
            group('Plataforma', _platforms, platform),
            group('Categoria', _categories, category),
            group('Ordenação', _sorts, sort),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  c.selectedPlatform.value = platform.value;
                  c.selectedCategory.value = category.value;
                  c.selectedSort.value = sort.value;
                  Get.back();
                  c.applyFilters();
                },
                child: const Text('Aplicar filtros'),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () {
                  Get.back();
                  c.clearFilters();
                },
                child: const Text('Limpar filtros'),
              ),
            ),
          ],
        ),
      ),
    ),
    backgroundColor: Get.theme.colorScheme.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
  );
}