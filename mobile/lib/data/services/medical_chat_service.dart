import '../../core/network/api_client.dart';
import '../../domain/models/medical_chat_response_model.dart';
import '../../domain/models/medical_chat_session_model.dart';

class MedicalChatService {
  MedicalChatService(this._client);

  final ApiClient _client;

  Future<int> createMedicalChatSession(String title) => _client.postJson<int>(
        '/api/medical-chat/sessions',
        body: {'title': title},
        fromJson: (data) =>
            (data as Map<String, dynamic>)['sessionId'] as int,
      );

  Future<List<MedicalChatSession>> getMedicalChatSessions() =>
      _client.getJson<List<MedicalChatSession>>(
        '/api/medical-chat/sessions',
        fromJson: (data) => ((data as Map<String, dynamic>)['sessions']
                    as List? ??
                const [])
            .cast<Map<String, dynamic>>()
            .map(MedicalChatSession.fromJson)
            .toList(),
      );

  Future<MedicalChatConversation> getMedicalChatSession(int sessionId) =>
      _client.getJson<MedicalChatConversation>(
        '/api/medical-chat/sessions/$sessionId',
        fromJson: (data) =>
            MedicalChatConversation.fromJson(data as Map<String, dynamic>),
      );

  Future<MedicalChatResponse> sendMedicalChatMessage(
    int sessionId,
    String message,
  ) =>
      _client.postJson<MedicalChatResponse>(
        '/api/medical-chat/sessions/$sessionId/messages',
        body: {'message': message},
        fromJson: (data) =>
            MedicalChatResponse.fromJson(data as Map<String, dynamic>),
      );
}
