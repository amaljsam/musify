// --- lib/models/track.dart ---
class Track {
  final int id;
  final int artistId;
  final String title;
  final String artistName;
  final int duration;
  final String? previewUrl;
  final String? albumCoverUrl;
  final int albumId;
  final String albumTitle;

  Track({
    required this.id,
    required this.artistId,
    required this.title,
    required this.artistName,
    required this.duration,
    this.previewUrl,
    this.albumCoverUrl,
    required this.albumId,
    required this.albumTitle,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['trackId'] ?? 0,
      artistId: json['artistId'] ?? 0,
      title: json['trackName'] ?? 'Unknown Track',
      artistName: json['artistName'] ?? 'Unknown Artist',
      duration: json['trackTimeMillis'] ?? 0,
      previewUrl: json['previewUrl'],
      albumCoverUrl: json['artworkUrl100'],
      albumId: json['collectionId'] ?? 0,
      albumTitle: json['collectionName'] ?? 'Unknown Album',
    );
  }
}