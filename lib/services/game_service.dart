import 'package:get/get.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';

class GameService extends GetConnect {
  static const String _baseUrl = 'https://www.freetogame.com/api';

  GameService() : super(timeout: const Duration(seconds: 15));

  // GET /games, /games?platform=..., ?category=..., ?sort-by=...
  Future<List<GameModel>> fetchGames({String? platform, String? category, String? sortBy}) async {
    final query = <String, String>{};
    if (platform != null && platform != 'all') query['platform'] = platform;
    if (category != null && category != 'all') query['category'] = category;
    if (sortBy != null) query['sort-by'] = sortBy;

    final response = await get('$_baseUrl/games', query: query.isEmpty ? null : query, contentType: 'text/plain');
    final body = _check(response);
    if (body is! List) throw Exception('Resposta inválida da API.');
    return body.map((e) => GameModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  // GET /game?id=ID
  Future<GameDetailModel> fetchGameDetail(int id) async {
    final response = await get('$_baseUrl/game', query: {'id': id.toString()}, contentType: 'text/plain');
    final body = _check(
      response,
      serverErrorMessage:
      'Este jogo não está disponível para consulta no nosso catálogo no momento, '
          'por instabilidade do nosso fornecedor de dados (FreeToGame). '
          'Pedimos desculpas! Tente novamente mais tarde ou explore outros jogos.',
    );
    if (body is! Map || body['id'] == null) throw Exception('Jogo não encontrado.');
    return GameDetailModel.fromJson(Map<String, dynamic>.from(body));
  }

  dynamic _check(Response response, {String? serverErrorMessage}) {
    if (response.status.connectionError) {
      throw Exception('Não foi possível conectar. Verifique sua internet e tente novamente.');
    }
    if (response.hasError) {
      final code = response.statusCode ?? 0;
      if (code >= 500 || code == 404) {
        throw Exception(serverErrorMessage ??
            'O serviço FreeToGame está indisponível no momento. Tente novamente mais tarde.');
      }
      throw Exception('Não foi possível carregar os dados (erro $code).');
    }
    return response.body;
  }
}