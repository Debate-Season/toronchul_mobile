import 'package:debateseason_frontend_v1/features/notification/data/models/request/notification_settings_req.dart';
import 'package:debateseason_frontend_v1/features/notification/data/models/response/chat_room_notification_res.dart';
import 'package:debateseason_frontend_v1/features/notification/data/models/response/notification_settings_res.dart';
import 'package:debateseason_frontend_v1/utils/base/base_res.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'notification_settings_data_source.g.dart';

@RestApi()
abstract class NotificationSettingsDataSource {
  factory NotificationSettingsDataSource(Dio dio) =
      _NotificationSettingsDataSource;

  @GET('/api/v1/notifications/settings')
  Future<BaseRes<NotificationSettingsRes>> getSettings();

  @PUT('/api/v1/notifications/settings')
  Future<BaseRes<NotificationSettingsRes>> putSettings({
    @Body() required NotificationSettingsReq body,
  });

  @GET('/api/v1/notifications/chatrooms/{chatRoomId}/settings')
  Future<BaseRes<ChatRoomNotificationRes>> getChatRoomSettings({
    @Path('chatRoomId') required int chatRoomId,
  });

  @PUT('/api/v1/notifications/chatrooms/{chatRoomId}/settings')
  Future<BaseRes<ChatRoomNotificationRes>> putChatRoomSettings({
    @Path('chatRoomId') required int chatRoomId,
    @Query('enabled') required bool enabled,
  });
}
