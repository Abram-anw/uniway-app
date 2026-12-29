import '../core/api_contracts.dart';
import '../data/mock_seed_data.dart';
import '../models/chat_models.dart';
import '../models/floor_rooms.dart';
import '../models/notification_item.dart';
import '../models/procedure.dart';
import '../services/assistant_service.dart';

/// عقد Repository الإجراءات، خريطة المبنى، الإشعارات، التذكيرات، والمحادثات.
abstract class ServicesRepository {
  Future<ApiResult<List<Procedure>>> getProcedures();
  Future<ApiResult<List<FloorRoom>>> getFloorRooms(String floor);
  Future<ApiResult<List<AppNotification>>> getNotifications();
  Future<ApiResult<List<ReminderItem>>> getReminders();
  Future<ApiResult<List<DoctorContact>>> getDoctors();
  Future<ApiResult<String>> sendAssistantMessage(String question);
}

class MockServicesRepository implements ServicesRepository {
  final AssistantService _assistant;

  const MockServicesRepository({
    AssistantService assistant = const AssistantService(),
  }) : _assistant = assistant;

  @override
  Future<ApiResult<List<Procedure>>> getProcedures() async =>
      ApiResult.success(List.of(allProcedures));

  @override
  Future<ApiResult<List<FloorRoom>>> getFloorRooms(String floor) async =>
      ApiResult.success(List.of(floorRooms[floor] ?? const []));

  @override
  Future<ApiResult<List<AppNotification>>> getNotifications() async =>
      ApiResult.success(List.of(MockSeedData.notifications));

  @override
  Future<ApiResult<List<ReminderItem>>> getReminders() async =>
      ApiResult.success(List.of(MockSeedData.reminders));

  @override
  Future<ApiResult<List<DoctorContact>>> getDoctors() async =>
      ApiResult.success(List.of(MockSeedData.doctors));

  @override
  Future<ApiResult<String>> sendAssistantMessage(String question) async =>
      ApiResult.success(_assistant.replyTo(question));
}
