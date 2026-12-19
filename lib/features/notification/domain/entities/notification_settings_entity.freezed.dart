// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_settings_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$NotificationSettingsEntity {
  bool get chatNotificationEnabled => throw _privateConstructorUsedError;
  bool get soundEnabled => throw _privateConstructorUsedError;

  /// 1 = '새 채팅 메시지가 있습니다.', 2 = '닉네임: 메시지'
  int get previewLevel => throw _privateConstructorUsedError;

  /// Create a copy of NotificationSettingsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationSettingsEntityCopyWith<NotificationSettingsEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationSettingsEntityCopyWith<$Res> {
  factory $NotificationSettingsEntityCopyWith(NotificationSettingsEntity value,
          $Res Function(NotificationSettingsEntity) then) =
      _$NotificationSettingsEntityCopyWithImpl<$Res,
          NotificationSettingsEntity>;
  @useResult
  $Res call(
      {bool chatNotificationEnabled, bool soundEnabled, int previewLevel});
}

/// @nodoc
class _$NotificationSettingsEntityCopyWithImpl<$Res,
        $Val extends NotificationSettingsEntity>
    implements $NotificationSettingsEntityCopyWith<$Res> {
  _$NotificationSettingsEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NotificationSettingsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatNotificationEnabled = null,
    Object? soundEnabled = null,
    Object? previewLevel = null,
  }) {
    return _then(_value.copyWith(
      chatNotificationEnabled: null == chatNotificationEnabled
          ? _value.chatNotificationEnabled
          : chatNotificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      soundEnabled: null == soundEnabled
          ? _value.soundEnabled
          : soundEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      previewLevel: null == previewLevel
          ? _value.previewLevel
          : previewLevel // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotificationSettingsEntityImplCopyWith<$Res>
    implements $NotificationSettingsEntityCopyWith<$Res> {
  factory _$$NotificationSettingsEntityImplCopyWith(
          _$NotificationSettingsEntityImpl value,
          $Res Function(_$NotificationSettingsEntityImpl) then) =
      __$$NotificationSettingsEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool chatNotificationEnabled, bool soundEnabled, int previewLevel});
}

/// @nodoc
class __$$NotificationSettingsEntityImplCopyWithImpl<$Res>
    extends _$NotificationSettingsEntityCopyWithImpl<$Res,
        _$NotificationSettingsEntityImpl>
    implements _$$NotificationSettingsEntityImplCopyWith<$Res> {
  __$$NotificationSettingsEntityImplCopyWithImpl(
      _$NotificationSettingsEntityImpl _value,
      $Res Function(_$NotificationSettingsEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of NotificationSettingsEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatNotificationEnabled = null,
    Object? soundEnabled = null,
    Object? previewLevel = null,
  }) {
    return _then(_$NotificationSettingsEntityImpl(
      chatNotificationEnabled: null == chatNotificationEnabled
          ? _value.chatNotificationEnabled
          : chatNotificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      soundEnabled: null == soundEnabled
          ? _value.soundEnabled
          : soundEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      previewLevel: null == previewLevel
          ? _value.previewLevel
          : previewLevel // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$NotificationSettingsEntityImpl implements _NotificationSettingsEntity {
  _$NotificationSettingsEntityImpl(
      {required this.chatNotificationEnabled,
      required this.soundEnabled,
      required this.previewLevel});

  @override
  final bool chatNotificationEnabled;
  @override
  final bool soundEnabled;

  /// 1 = '새 채팅 메시지가 있습니다.', 2 = '닉네임: 메시지'
  @override
  final int previewLevel;

  @override
  String toString() {
    return 'NotificationSettingsEntity(chatNotificationEnabled: $chatNotificationEnabled, soundEnabled: $soundEnabled, previewLevel: $previewLevel)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationSettingsEntityImpl &&
            (identical(
                    other.chatNotificationEnabled, chatNotificationEnabled) ||
                other.chatNotificationEnabled == chatNotificationEnabled) &&
            (identical(other.soundEnabled, soundEnabled) ||
                other.soundEnabled == soundEnabled) &&
            (identical(other.previewLevel, previewLevel) ||
                other.previewLevel == previewLevel));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, chatNotificationEnabled, soundEnabled, previewLevel);

  /// Create a copy of NotificationSettingsEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationSettingsEntityImplCopyWith<_$NotificationSettingsEntityImpl>
      get copyWith => __$$NotificationSettingsEntityImplCopyWithImpl<
          _$NotificationSettingsEntityImpl>(this, _$identity);
}

abstract class _NotificationSettingsEntity
    implements NotificationSettingsEntity {
  factory _NotificationSettingsEntity(
      {required final bool chatNotificationEnabled,
      required final bool soundEnabled,
      required final int previewLevel}) = _$NotificationSettingsEntityImpl;

  @override
  bool get chatNotificationEnabled;
  @override
  bool get soundEnabled;

  /// 1 = '새 채팅 메시지가 있습니다.', 2 = '닉네임: 메시지'
  @override
  int get previewLevel;

  /// Create a copy of NotificationSettingsEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationSettingsEntityImplCopyWith<_$NotificationSettingsEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
