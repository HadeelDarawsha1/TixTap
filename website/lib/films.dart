import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'show.dart';

class FilmList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Film Fetch Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: FilmListView(),
    );
  }
}

class ApiService {
  String? FilmId;
  Future<List<Film>> fetchFilms() async {
    final response = await http.get(Uri.parse('http://localhost:3000/film'));
    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);

      return jsonResponse.map((film) => Film.fromJson(film)).toList();
    } else {
      throw Exception('Failed to load films from API');
    }
  }
}

class Film {
  final int rank;
  final String title,
      thumbnail,
      rating,
      id,
      description,
      image,
      bigImage,
      trailer,
      trailerEmbedLink,
      trailerYoutubeId,
      imdbId,
      imdbLink;
  final int year;
  final List<String> genre, director, writers;

  final String fid; // Assuming _id is a string

  Film({
    required this.fid,
    required this.rank,
    required this.title,
    required this.thumbnail,
    required this.rating,
    required this.id,
    required this.year,
    required this.image,
    required this.bigImage,
    required this.description,
    required this.trailer,
    required this.trailerEmbedLink,
    required this.trailerYoutubeId,
    required this.genre,
    required this.director,
    required this.writers,
    required this.imdbId,
    required this.imdbLink,
  });

  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      fid: json['_id'] ??
          'No _ID', // Fetch _id from JSON, default to 'No _ID' if not foun
      rank: json['rank'] ?? 0,
      title: json['title'] ?? 'Unknown title',
      thumbnail:
          json['thumbnail'] ?? 'https://example.com/default_thumbnail.jpg',
      rating: json['rating'] ?? 'NR',
      id: json['id'] ?? 'No ID',
      year: json['year'] ?? 0,
      image: json['image'] ?? 'https://example.com/default_image.jpg',
      bigImage:
          json['big_image'] ?? 'https://example.com/default_big_image.jpg',
      description: json['description'] ?? 'No description provided.',
      trailer: json['trailer'] ?? '',
      trailerEmbedLink: json['trailer_embed_link'] ?? '',
      trailerYoutubeId: json['trailer_youtube_id'] ?? '',
      genre: List<String>.from(json['genre'] ?? []),
      director: List<String>.from(json['director'] ?? []),
      writers: List<String>.from(json['writers'] ?? []),
      imdbId: json['imdbid'] ?? '',
      imdbLink: json['imdb_link'] ?? '',
    );
  }
}

class FilmListView extends StatefulWidget {
  @override
  _FilmListViewState createState() => _FilmListViewState();
}

class _FilmListViewState extends State<FilmListView> {
  late Future<List<Film>> films;
  late List<Film> allFilms;
  late List<Film> filteredFilms;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    films = ApiService().fetchFilms();
    films.then((filmList) {
      setState(() {
        allFilms = filmList;
        filteredFilms = allFilms;
      });
    });
    searchController.addListener(() {
      filterFilms();
    });
  }

  void filterFilms() {
    List<Film> _films = [];
    _films.addAll(allFilms);
    if (searchController.text.isNotEmpty) {
      _films.retainWhere((film) {
        String searchTerm = searchController.text.toLowerCase();
        String filmTitle = film.title.toLowerCase();
        return filmTitle.contains(searchTerm);
      });
    }
    setState(() {
      filteredFilms = _films;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("Film List"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search',
                hintText: 'Enter film title',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25.0)),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Film>>(
              future: films,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (snapshot.hasData) {
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.of(context).size.width > 1200
                          ? 4
                          : MediaQuery.of(context).size.width > 800
                              ? 3
                              : 2,
                      childAspectRatio: 2 / 3,
                    ),
                    itemCount: filteredFilms.length,
                    itemBuilder: (context, index) {
                      return FilmCard(film: filteredFilms[index], index: index);
                    },
                  );
                } else {
                  return Center(child: Text("No films found"));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FilmCard extends StatefulWidget {
  final Film film;
  final int index;

  FilmCard({required this.film, required this.index});

  @override
  _FilmCardState createState() => _FilmCardState();
}

class _FilmCardState extends State<FilmCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200, // Fixed width for each card
      margin: EdgeInsets.all(8), // Margin around each card
      child: Card(
        color: Colors.lightBlue[50],
        elevation: 5,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  print(widget.film.fid);
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        CinemaAdminApp(filimId: widget.film.fid),
                  ));
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                      4), // Adds rounded corners to the image inside the card
                  child: CachedNetworkImage(
                    imageUrl: widget.film.image,
                    height: 510, // Adjust the height as necessary
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(color: Colors.black, fontSize: 16),
                    children: [
                      TextSpan(
                        text: widget.film.title,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: " - ${widget.film.rating}/10",
                        style: TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 14,
                            color: Colors.grey),
                      ),
                    ],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    isExpanded
                        ? widget.film.description
                        : widget.film.description
                                .split(" ")
                                .take(20)
                                .join(" ") +
                            "...",
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMovieDetails(BuildContext context, Film film) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.lightBlue[50]!,
          title: Text(film.title),
          content: SingleChildScrollView(
            child: Text(
              film.description,
              softWrap: true,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
