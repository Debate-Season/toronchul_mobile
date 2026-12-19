// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_room_notification_res.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatRoomNotificationRes _$ChatRoomNotificationResFromJson(
        Map<String, dynamic> json) =>
    ChatRoomNotificationRes(
      chatRoomId: (json['chatRoomId'] as num).toInt(),
      notificationEnabled: json['notificationEnabled'] as bool,
    );

Map<String, dynamic> _$ChatRoomNotificationResToJson(
        ChatRoomNotificationRes instance) =>
    <String, dynamic>{
      'chatRoomId': instance.chatRoomId,
      'notificationEnabled': instance.notificationEnabled,
    };
