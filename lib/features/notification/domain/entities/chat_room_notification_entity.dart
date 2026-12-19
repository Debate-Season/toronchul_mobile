import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_room_notification_entity.freezed.dart';

@freezed
class ChatRoomNotificationEntity with _$ChatRoomNotificationEntity {
  factory ChatRoomNotificationEntity({
    required int chatRoomId,
    required bool notificationEnabled,
  }) = _ChatRoomNotificationEntity;
}
