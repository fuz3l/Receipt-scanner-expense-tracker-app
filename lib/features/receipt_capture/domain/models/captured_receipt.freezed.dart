// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'captured_receipt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$CapturedReceipt {
  String get imagePath => throw _privateConstructorUsedError;
  DateTime get capturedAt => throw _privateConstructorUsedError;

  /// Create a copy of CapturedReceipt
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CapturedReceiptCopyWith<CapturedReceipt> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CapturedReceiptCopyWith<$Res> {
  factory $CapturedReceiptCopyWith(
          CapturedReceipt value, $Res Function(CapturedReceipt) then) =
      _$CapturedReceiptCopyWithImpl<$Res, CapturedReceipt>;
  @useResult
  $Res call({String imagePath, DateTime capturedAt});
}

/// @nodoc
class _$CapturedReceiptCopyWithImpl<$Res, $Val extends CapturedReceipt>
    implements $CapturedReceiptCopyWith<$Res> {
  _$CapturedReceiptCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CapturedReceipt
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? imagePath = null,
    Object? capturedAt = null,
  }) {
    return _then(_value.copyWith(
      imagePath: null == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String,
      capturedAt: null == capturedAt
          ? _value.capturedAt
          : capturedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CapturedReceiptImplCopyWith<$Res>
    implements $CapturedReceiptCopyWith<$Res> {
  factory _$$CapturedReceiptImplCopyWith(_$CapturedReceiptImpl value,
          $Res Function(_$CapturedReceiptImpl) then) =
      __$$CapturedReceiptImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String imagePath, DateTime capturedAt});
}

/// @nodoc
class __$$CapturedReceiptImplCopyWithImpl<$Res>
    extends _$CapturedReceiptCopyWithImpl<$Res, _$CapturedReceiptImpl>
    implements _$$CapturedReceiptImplCopyWith<$Res> {
  __$$CapturedReceiptImplCopyWithImpl(
      _$CapturedReceiptImpl _value, $Res Function(_$CapturedReceiptImpl) _then)
      : super(_value, _then);

  /// Create a copy of CapturedReceipt
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? imagePath = null,
    Object? capturedAt = null,
  }) {
    return _then(_$CapturedReceiptImpl(
      imagePath: null == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String,
      capturedAt: null == capturedAt
          ? _value.capturedAt
          : capturedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$CapturedReceiptImpl implements _CapturedReceipt {
  const _$CapturedReceiptImpl(
      {required this.imagePath, required this.capturedAt});

  @override
  final String imagePath;
  @override
  final DateTime capturedAt;

  @override
  String toString() {
    return 'CapturedReceipt(imagePath: $imagePath, capturedAt: $capturedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CapturedReceiptImpl &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.capturedAt, capturedAt) ||
                other.capturedAt == capturedAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, imagePath, capturedAt);

  /// Create a copy of CapturedReceipt
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CapturedReceiptImplCopyWith<_$CapturedReceiptImpl> get copyWith =>
      __$$CapturedReceiptImplCopyWithImpl<_$CapturedReceiptImpl>(
          this, _$identity);
}

abstract class _CapturedReceipt implements CapturedReceipt {
  const factory _CapturedReceipt(
      {required final String imagePath,
      required final DateTime capturedAt}) = _$CapturedReceiptImpl;

  @override
  String get imagePath;
  @override
  DateTime get capturedAt;

  /// Create a copy of CapturedReceipt
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CapturedReceiptImplCopyWith<_$CapturedReceiptImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
