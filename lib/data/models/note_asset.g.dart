// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_asset.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NoteAsset _$NoteAssetFromJson(Map<String, dynamic> json) => NoteAsset(
      id: json['id'] as String,
      noteId: json['note_id'] as String,
      assetUrl: json['asset_url'] as String,
      assetType: $enumDecode(_$AssetTypeEnumMap, json['asset_type']),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$NoteAssetToJson(NoteAsset instance) => <String, dynamic>{
      'id': instance.id,
      'note_id': instance.noteId,
      'asset_url': instance.assetUrl,
      'asset_type': _$AssetTypeEnumMap[instance.assetType]!,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$AssetTypeEnumMap = {
  AssetType.image: 'image',
  AssetType.sticker: 'sticker',
};
