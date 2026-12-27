/// Mimo — Not varlık (asset) modeli.
import 'package:json_annotation/json_annotation.dart';

part 'note_asset.g.dart';

enum AssetType { image, sticker }

extension AssetTypeX on AssetType {
  String get value {
    switch (this) {
      case AssetType.image:
        return 'image';
      case AssetType.sticker:
        return 'sticker';
    }
  }
}

AssetType assetTypeFromString(String s) {
  switch (s) {
    case 'image':
      return AssetType.image;
    case 'sticker':
      return AssetType.sticker;
    default:
      return AssetType.image;
  }
}

@JsonSerializable()
class NoteAsset {
  final String id;
  @JsonKey(name: 'note_id')
  final String noteId;
  @JsonKey(name: 'asset_url')
  final String assetUrl;
  @JsonKey(name: 'asset_type')
  final AssetType assetType;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  NoteAsset({
    required this.id,
    required this.noteId,
    required this.assetUrl,
    required this.assetType,
    required this.createdAt,
  });

  factory NoteAsset.fromJson(Map<String, dynamic> json) =>
      _$NoteAssetFromJson(json);
  Map<String, dynamic> toJson() => _$NoteAssetToJson(this);
}
