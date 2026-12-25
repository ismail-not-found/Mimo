// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_asset.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NoteAsset _$NoteAssetFromJson(Map<String, dynamic> json) => NoteAsset(
  id: json['id'] as String,
  noteId: json['noteId'] as String,
  assetUrl: json['assetUrl'] as String,
  assetType: $enumDecode(_$AssetTypeEnumMap, json['assetType']),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$NoteAssetToJson(NoteAsset instance) => <String, dynamic>{
  'id': instance.id,
  'noteId': instance.noteId,
  'assetUrl': instance.assetUrl,
  'assetType': _$AssetTypeEnumMap[instance.assetType]!,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$AssetTypeEnumMap = {
  AssetType.image: 'image',
  AssetType.sticker: 'sticker',
};
