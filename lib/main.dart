class PochtaCloudApi {
  static bool get isLive =>
      kSupabaseUrl.startsWith('https://') &&
      !kSupabaseUrl.contains('ТВОЙ_ID') &&
      !kSupabaseUrl.contains('your-project') &&
      kSupabaseAnonKey.isNotEmpty &&
      kSupabaseAnonKey != 'your-anon-key';

  static Map<String, String> get _headers => {
        'apikey': kSupabaseAnonKey,
        'Authorization': 'Bearer $kSupabaseAnonKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  static Future<List>> loadRoomMessages(
    String roomId,
  ) async {
    final List> out = [];
    if (!isLive) return out;
    try {
      final uri = Uri.parse(
        '$kSupabaseUrl/rest/v1/messages?room_id=eq.${Uri.encodeComponent(roomId)}&order=id.asc&limit=150',
      );
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is List) {
          for (final dynamic item in decoded) {
            if (item is Map) {
              final Map<String, dynamic> row = {};
              item.forEach((dynamic k, dynamic v) {
                row[k.toString()] = v;
              });
              out.add(row);
            }
          }
        }
      }
    } catch (_) {}
    return out;
  }

  static Future<bool> pushMessage({
    required String roomId,
    required String senderName,
    required String text,
    String msgType = 'text',
  }) async {
    if (!isLive) return false;
    try {
      final uri = Uri.parse('$kSupabaseUrl/rest/v1/messages');
      final response = await http.post(
        uri,
        headers: _headers,
        body: jsonEncode({
          'room_id': roomId,
          'sender_name': senderName,
          'text': text,
          'msg_type': msgType,
        }),
      );
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
