// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings_req.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSettingsReq _$NotificationSettingsReqFromJson(
        Map<String, dynamic> json) =>
    NotificationSettingsReq(
      chatNotificationEnabled: json['chatNotificationEnabled'] as bool,
      soundEnabled: json['soundEnabled'] as bool,
      previewLevel: (json['previewLevel'] as num).toInt(),
    );

Map<String, dynamic> _$NotificationSettingsReqToJson(
        NotificationSettingsReq instance) =>
    <String, dynamic>{
      'chatNotificationEnabled': instance.chatNotificationEnabled,
      'soundEnabled': instance.soundEnabled,
      'previewLevel': instance.previewLevel,
    };
