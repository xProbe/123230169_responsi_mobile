import 'package:hive/hive.dart';

class FavoriteAnime {
  final String id;
  final String title;
  final String rating;
  final String posterImage;
  final String username;
  final String ageRating;
  final int episodeCount;

  FavoriteAnime({
    required this.id,
    required this.title,
    required this.rating,
    required this.posterImage,
    required this.username,
    required this.ageRating,
    required this.episodeCount,
  });
}

class FavoriteAnimeAdapter extends TypeAdapter<FavoriteAnime> {
  @override
  final int typeId = 0;

  @override
  FavoriteAnime read(BinaryReader reader) {
    return FavoriteAnime(
      id: reader.readString(),
      title: reader.readString(),
      rating: reader.readString(),
      posterImage: reader.readString(),
      username: reader.readString(),
      ageRating: reader.readString(),
      episodeCount: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteAnime obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.rating);
    writer.writeString(obj.posterImage);
    writer.writeString(obj.username);
    writer.writeString(obj.ageRating);
    writer.writeInt(obj.episodeCount);
  }
}



