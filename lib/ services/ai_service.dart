class AiService {
  static Future<Map<String, String?>> analizeazaTask(
      String titlu,
      List<dynamic> taskuriExistente,
      ) async {
    return {
      'prioritate': 'mediu',
      'descriere': null,
      'sugestie': '',
    };
  }
}