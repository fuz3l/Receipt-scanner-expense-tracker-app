// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionImpl _$$TransactionImplFromJson(Map<String, dynamic> json) =>
    _$TransactionImpl(
      id: json['id'] as String,
      merchant: json['merchant'] as String,
      date:
          json['date'] == null ? null : DateTime.parse(json['date'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => ReceiptItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toDouble(),
      category: json['category'] as String,
      imagePath: json['imagePath'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$TransactionImplToJson(_$TransactionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'merchant': instance.merchant,
      'date': instance.date?.toIso8601String(),
      'items': instance.items,
      'total': instance.total,
      'category': instance.category,
      'imagePath': instance.imagePath,
      'createdAt': instance.createdAt.toIso8601String(),
    };
