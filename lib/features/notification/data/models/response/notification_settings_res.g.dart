// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings_res.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSettingsRes _$NotificationSettingsResFromJson(
        Map<String, dynamic> json) =>
    NotificationSettingsRes(
      chatNotificationEnabled: json['chatNotificationEnabled'] as bool,
      soundEnabled: json['soundEnabled'] as bool,
      previewLevel: (json['previewLevel'] as num).toInt(),
    );

Map<String, dynamic> _$NotificationSettingsResToJson(
        NotificationSettingsRes instance) =>
    <String, dynamic>{
      'chatNotificationEnabled': instance.chatNotificationEnabled,
      'soundEnabled': instance.soundEnabled,
      'previewLevel': instance.previewLevel,
    };
