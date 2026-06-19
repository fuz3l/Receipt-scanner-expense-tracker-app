// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'extracted_receipt_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ExtractedReceiptData {
  String? get merchant => throw _privateConstructorUsedError;
  DateTime? get date => throw _privateConstructorUsedError;
  List<ReceiptItem> get items => throw _privateConstructorUsedError;
  double? get total => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;

  /// Create a copy of ExtractedReceiptData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExtractedReceiptDataCopyWith<ExtractedReceiptData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExtractedReceiptDataCopyWith<$Res> {
  factory $ExtractedReceiptDataCopyWith(ExtractedReceiptData value,
          $Res Function(ExtractedReceiptData) then) =
      _$ExtractedReceiptDataCopyWithImpl<$Res, ExtractedReceiptData>;
  @useResult
  $Res call(
      {String? merchant,
      DateTime? date,
      List<ReceiptItem> items,
      double? total,
      String? category});
}

/// @nodoc
class _$ExtractedReceiptDataCopyWithImpl<$Res,
        $Val extends ExtractedReceiptData>
    implements $ExtractedReceiptDataCopyWith<$Res> {
  _$ExtractedReceiptDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExtractedReceiptData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? merchant = freezed,
    Object? date = freezed,
    Object? items = null,
    Object? total = freezed,
    Object? category = freezed,
  }) {
    return _then(_value.copyWith(
      merchant: freezed == merchant
          ? _value.merchant
          : merchant // ignore: cast_nullable_to_non_nullable
              as String?,
      date: freezed == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<ReceiptItem>,
      total: freezed == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as double?,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ExtractedReceiptDataImplCopyWith<$Res>
    implements $ExtractedReceiptDataCopyWith<$Res> {
  factory _$$ExtractedReceiptDataImplCopyWith(_$ExtractedReceiptDataImpl value,
          $Res Function(_$ExtractedReceiptDataImpl) then) =
      __$$ExtractedReceiptDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? merchant,
      DateTime? date,
      List<ReceiptItem> items,
      double? total,
      String? category});
}

/// @nodoc
class __$$ExtractedReceiptDataImplCopyWithImpl<$Res>
    extends _$ExtractedReceiptDataCopyWithImpl<$Res, _$ExtractedReceiptDataImpl>
    implements _$$ExtractedReceiptDataImplCopyWith<$Res> {
  __$$ExtractedReceiptDataImplCopyWithImpl(_$ExtractedReceiptDataImpl _value,
      $Res Function(_$ExtractedReceiptDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of ExtractedReceiptData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? merchant = freezed,
    Object? date = freezed,
    Object? items = null,
    Object? total = freezed,
    Object? category = freezed,
  }) {
    return _then(_$ExtractedReceiptDataImpl(
      merchant: freezed == merchant
          ? _value.merchant
          : merchant // ignore: cast_nullable_to_non_nullable
              as String?,
      date: freezed == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<ReceiptItem>,
      total: freezed == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as double?,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ExtractedReceiptDataImpl implements _ExtractedReceiptData {
  const _$ExtractedReceiptDataImpl(
      {required this.merchant,
      required this.date,
      required final List<ReceiptItem> items,
      required this.total,
      required this.category})
      : _items = items;

  @override
  final String? merchant;
  @override
  final DateTime? date;
  final List<ReceiptItem> _items;
  @override
  List<ReceiptItem> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final double? total;
  @override
  final String? category;

  @override
  String toString() {
    return 'ExtractedReceiptData(merchant: $merchant, date: $date, items: $items, total: $total, category: $category)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExtractedReceiptDataImpl &&
            (identical(other.merchant, merchant) ||
                other.merchant == merchant) &&
            (identical(other.date, date) || other.date == date) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.category, category) ||
                other.category == category));
  }

  @override
  int get hashCode => Object.hash(runtimeType, merchant, date,
      const DeepCollectionEquality().hash(_items), total, category);

  /// Create a copy of ExtractedReceiptData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExtractedReceiptDataImplCopyWith<_$ExtractedReceiptDataImpl>
      get copyWith =>
          __$$ExtractedReceiptDataImplCopyWithImpl<_$ExtractedReceiptDataImpl>(
              this, _$identity);
}

abstract class _ExtractedReceiptData implements ExtractedReceiptData {
  const factory _ExtractedReceiptData(
      {required final String? merchant,
      required final DateTime? date,
      required final List<ReceiptItem> items,
      required final double? total,
      required final String? category}) = _$ExtractedReceiptDataImpl;

  @override
  String? get merchant;
  @override
  DateTime? get date;
  @override
  List<ReceiptItem> get items;
  @override
  double? get total;
  @override
  String? get category;

  /// Create a copy of ExtractedReceiptData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExtractedReceiptDataImplCopyWith<_$ExtractedReceiptDataImpl>
      get copyWith => throw _privateConstructorUsedError;
}
