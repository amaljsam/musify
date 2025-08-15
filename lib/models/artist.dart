class Artist {
  final int id;
  final String name;
  final String? genre;
  final String? imageUrl;

  Artist({
    required this.id,
    required this.name,
    this.genre,
    this.imageUrl,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['artistId'] ?? 0,
      name: json['artistName'] ?? 'Unknown Artist',
      genre: json['primaryGenreName'],
      imageUrl: json['strArtistThumb'],
    );
  }

  Artist copyWith({String? imageUrl}) {
    return Artist(
      id: id,
      name: name,
      genre: genre,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
