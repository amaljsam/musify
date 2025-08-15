import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/album.dart';
import '../models/artist.dart';
import '../models/track.dart';

class ApiService {
  static const String _itunesBaseUrl = 'https://itunes.apple.com';
  static const String _audioDbBaseUrl = 'https://www.theaudiodb.com/api/v1/json/2';

  Future<dynamic> _get(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('API Request Failed: Status code ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No Internet Connection. Please check your network.');
    } catch (e) {
      throw Exception('Failed to load data: $e');
    }
  }

  // Method to fetch top albums.
  Future<List<Album>> fetchTopAlbums() async {
    final data = await _get('$_itunesBaseUrl/search?term=top&entity=album&limit=20');
    if (data != null && data['results'] is List) {
      List<dynamic> body = data['results'];
      List<Album> albums = body.map((dynamic item) => Album.fromJson(item)).toList();
      return albums;
    } else {
      throw Exception('Unexpected JSON format from iTunes API');
    }
  }

  // New method to fetch new releases.
  Future<List<Album>> fetchNewReleases() async {
    final data = await _get('$_itunesBaseUrl/search?term=new+music&entity=album&limit=20');
    if (data != null && data['results'] is List) {
      List<dynamic> body = data['results'];
      List<Album> albums = body.map((dynamic item) => Album.fromJson(item)).toList();
      return albums;
    } else {
      throw Exception('Unexpected JSON format from iTunes API for new releases');
    }
  }

  // Method to fetch the tracklist for a specific album.
  Future<List<Track>> fetchAlbumTracks(int albumId) async {
    final data = await _get('$_itunesBaseUrl/lookup?id=$albumId&entity=song');
    if (data != null && data['results'] is List) {
      List<dynamic> body = data['results'];
      if (body.length > 1) {
        return body.sublist(1).map((dynamic item) => Track.fromJson(item)).toList();
      }
      return [];
    } else {
      return [];
    }
  }

  // Method to search for artists by name, now enriched with images from TheAudioDB.
  Future<List<Artist>> searchArtists(String query) async {
    if (query.isEmpty) {
      return [];
    }
    final data = await _get('$_itunesBaseUrl/search?term=$query&entity=musicArtist&limit=25');
    if (data != null && data['results'] is List) {
      List<dynamic> body = data['results'];
      List<Artist> artists = body.map((dynamic item) => Artist.fromJson(item)).toList();

      List<Future<Artist>> enrichedArtistsFutures = artists.map((artist) => _fetchArtistImage(artist)).toList();
      return await Future.wait(enrichedArtistsFutures);

    } else {
      return [];
    }
  }

  Future<Artist> _fetchArtistImage(Artist artist) async {
    try {
      final data = await _get('$_audioDbBaseUrl/search.php?s=${artist.name}');
      if (data != null && data['artists'] != null && (data['artists'] as List).isNotEmpty) {
        return artist.copyWith(imageUrl: data['artists'][0]['strArtistThumb']);
      }
    } catch (e) {
      print("Could not fetch image for ${artist.name}: $e");
    }
    return artist;
  }

  Future<List<Artist>> fetchArtistsByGenre(String genre) async {
    final data = await _get('$_itunesBaseUrl/search?term=$genre&entity=musicArtist&attribute=genreTerm&limit=50');
    if (data != null && data['results'] is List) {
      List<dynamic> body = data['results'];
      List<Artist> artists = body.map((dynamic item) => Artist.fromJson(item)).toList();
      return artists;
    } else {
      return [];
    }
  }

  Future<List<Album>> fetchArtistAlbums(int artistId) async {
    final data = await _get('$_itunesBaseUrl/lookup?id=$artistId&entity=album');
    if (data != null && data['results'] is List) {
      List<dynamic> body = data['results'];
      if (body.length > 1) {
        return body.sublist(1).map((dynamic item) => Album.fromJson(item)).toList();
      }
      return [];
    } else {
      return [];
    }
  }

  Future<List<Track>> fetchArtistTopTracks(int artistId) async {
    final data = await _get('$_itunesBaseUrl/lookup?id=$artistId&entity=song&limit=10');
    if (data != null && data['results'] is List) {
      List<dynamic> body = data['results'];
      if (body.length > 1) {
        return body.sublist(1).map((dynamic item) => Track.fromJson(item)).toList();
      }
      return [];
    } else {
      return [];
    }
  }
}
