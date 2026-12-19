// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_room_notification_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ChatRoomNotificationEntity {
  int get chatRoomId => throw _privateConstructorUsedError;
  bool get notificationEnabled => throw _privateConstructorUsedError;

  /// Create a copy of ChatRoomNotificationEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChatRoomNotificationEntityCopyWith<ChatRoomNotificationEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatRoomNotificationEntityCopyWith<$Res> {
  factory $ChatRoomNotificationEntityCopyWith(ChatRoomNotificationEntity value,
          $Res Function(ChatRoomNotificationEntity) then) =
      _$ChatRoomNotificationEntityCopyWithImpl<$Res,
          ChatRoomNotificationEntity>;
  @useResult
  $Res call({int chatRoomId, bool notificationEnabled});
}

/// @nodoc
class _$ChatRoomNotificationEntityCopyWithImpl<$Res,
        $Val extends ChatRoomNotificationEntity>
    implements $ChatRoomNotificationEntityCopyWith<$Res> {
  _$ChatRoomNotificationEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChatRoomNotificationEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatRoomId = null,
    Object? notificationEnabled = null,
  }) {
    return _then(_value.copyWith(
      chatRoomId: null == chatRoomId
          ? _value.chatRoomId
          : chatRoomId // ignore: cast_nullable_to_non_nullable
              as int,
      notificationEnabled: null == notificationEnabled
          ? _value.notificationEnabled
          : notificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChatRoomNotificationEntityImplCopyWith<$Res>
    implements $ChatRoomNotificationEntityCopyWith<$Res> {
  factory _$$ChatRoomNotificationEntityImplCopyWith(
          _$ChatRoomNotificationEntityImpl value,
          $Res Function(_$ChatRoomNotificationEntityImpl) then) =
      __$$ChatRoomNotificationEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int chatRoomId, bool notificationEnabled});
}

/// @nodoc
class __$$ChatRoomNotificationEntityImplCopyWithImpl<$Res>
    extends _$ChatRoomNotificationEntityCopyWithImpl<$Res,
        _$ChatRoomNotificationEntityImpl>
    implements _$$ChatRoomNotificationEntityImplCopyWith<$Res> {
  __$$ChatRoomNotificationEntityImplCopyWithImpl(
      _$ChatRoomNotificationEntityImpl _value,
      $Res Function(_$ChatRoomNotificationEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of ChatRoomNotificationEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatRoomId = null,
    Object? notificationEnabled = null,
  }) {
    return _then(_$ChatRoomNotificationEntityImpl(
      chatRoomId: null == chatRoomId
          ? _value.chatRoomId
          : chatRoomId // ignore: cast_nullable_to_non_nullable
              as int,
      notificationEnabled: null == notificationEnabled
          ? _value.notificationEnabled
          : notificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$ChatRoomNotificationEntityImpl implements _ChatRoomNotificationEntity {
  _$ChatRoomNotificationEntityImpl(
      {required this.chatRoomId, required this.notificationEnabled});

  @override
  final int chatRoomId;
  @override
  final bool notificationEnabled;

  @override
  String toString() {
    return 'ChatRoomNotificationEntity(chatRoomId: $chatRoomId, notificationEnabled: $notificationEnabled)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatRoomNotificationEntityImpl &&
            (identical(other.chatRoomId, chatRoomId) ||
                other.chatRoomId == chatRoomId) &&
            (identical(other.notificationEnabled, notificationEnabled) ||
                other.notificationEnabled == notificationEnabled));
  }

  @override
  int get hashCode => Object.hash(runtimeType, chatRoomId, notificationEnabled);

  /// Create a copy of ChatRoomNotificationEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatRoomNotificationEntityImplCopyWith<_$ChatRoomNotificationEntityImpl>
      get copyWith => __$$ChatRoomNotificationEntityImplCopyWithImpl<
          _$ChatRoomNotificationEntityImpl>(this, _$identity);
}

abstract class _ChatRoomNotificationEntity
    implements ChatRoomNotificationEntity {
  factory _ChatRoomNotificationEntity(
          {required final int chatRoomId,
          required final bool notificationEnabled}) =
      _$ChatRoomNotificationEntityImpl;

  @override
  int get chatRoomId;
  @override
  bool get notificationEnabled;

  /// Create a copy of ChatRoomNotificationEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChatRoomNotificationEntityImplCopyWith<_$ChatRoomNotificationEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
