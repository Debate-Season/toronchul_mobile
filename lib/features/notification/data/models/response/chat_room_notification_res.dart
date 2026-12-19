import 'package:debateseason_frontend_v1/features/notification/domain/entities/chat_room_notification_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chat_room_notification_res.g.dart';

@JsonSerializable()
class ChatRoomNotificationRes {
  final int chatRoomId;
  final bool notificationEnabled;

  ChatRoomNotificationRes({
    required this.chatRoomId,
    required this.notificationEnabled,
  });

  factory ChatRoomNotificationRes.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomNotificationResFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomNotificationResToJson(this);

  ChatRoomNotificationEntity toEntity() => ChatRoomNotificationEntity(
        chatRoomId: chatRoomId,
        notificationEnabled: notificationEnabled,
      );
}
