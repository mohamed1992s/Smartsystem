import '../../core/network/api_client.dart';
import '../../domain/models/profile_menu_models.dart';

class SupportService {
  SupportService(this._client);
  final ApiClient _client;

  Future<List<SupportTicket>> myTickets() => _client.getJson(
        '/api/support/tickets/my',
        fromJson: (data) => (data as List)
            .cast<Map<String, dynamic>>()
            .map(SupportTicket.fromJson)
            .toList(),
      );

  Future<SupportTicket> createTicket(CreateSupportTicketRequest request) =>
      _client.postJson(
        '/api/support/tickets',
        body: request.toJson(),
        fromJson: (data) =>
            SupportTicket.fromJson(data as Map<String, dynamic>),
      );
}
