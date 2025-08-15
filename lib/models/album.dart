// --- lib/models/album.dart ---
class Album {
  final int id;
  final int artistId;
  final String title;
  final String artistName;
  final String imageUrl;

  Album({
    required this.id,
    required this.artistId,
    required this.title,
    required this.artistName,
    required this.imageUrl,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    String artworkUrl = (json['artworkUrl100'] as String?)?.replaceAll('100x100', '600x600')
        ?? 'https://placehold.co/200x200/000000/FFFFFF?text=No+Art';
    return Album(
      id: json['collectionId'] ?? 0,
      artistId: json['artistId'] ?? 0,
      title: json['collectionName'] ?? 'Unknown Album',
      artistName: json['artistName'] ?? 'Unknown Artist',
      imageUrl: artworkUrl,
    );
  }
}
