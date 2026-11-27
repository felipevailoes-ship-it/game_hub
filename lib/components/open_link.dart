import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openLink(String url) async {
  final uri = Uri.tryParse(url);
  final ok = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) Get.snackbar('Erro', 'Não foi possível abrir o link.');
}