import 'dart:async';
import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../globalstate.dart';
import 'package:http/http.dart' as http;
import 'postcard.dart';

class home extends StatefulWidget {
  final String baseUrl;
  const home({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<home> {
  final TextEditingController _postController = TextEditingController();
  String _selectedType = 'Question';
  List<String> _postTypes = ['Question', 'Announcement', 'Discussion'];

  List<Post> posts = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    fetchPosts().then((data) {
      setState(() {
        posts = data;
      });
    });
    startPolling();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void startPolling() {
    _timer = Timer.periodic(Duration(seconds: 10), (timer) {
      fetchPosts().then((data) {
        setState(() {
          posts = data;
        });
      });
    });
  }

  void addNewPost(Post newPost) {
    setState(() {
      posts.insert(0, newPost);
    });
  }

  Future<List<Post>> fetchPosts() async {
    try {
      final response =
          await http.get(Uri.parse("${widget.baseUrl}/post/getall"));
      if (response.statusCode == 200) {
        List<dynamic> postJson = jsonDecode(response.body);
        return postJson
            .map((json) => Post.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Failed to load posts with status code: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  void _showCreatePostDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text('Create New Post',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundImage: AssetImage(
                              'userimages/${Provider.of<GlobalState>(context, listen: false).profilepicture}'),
                          radius: 20,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _postController,
                            style: TextStyle(color: Colors.black),
                            decoration: InputDecoration(
                              hintText: "What's happening?",
                              hintStyle: TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                            ),
                            maxLines: null,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      width: 800,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <String, IconData>{
                          'Question': Icons.question_mark_rounded,
                          'Announcement': Icons.campaign,
                          'Discussion': Icons.mark_chat_unread_outlined,
                        }.entries.map((entry) {
                          return Column(
                            children: [
                              IconButton(
                                icon: Icon(
                                  entry.value,
                                  color: _selectedType == entry.key
                                      ? Colors.blue
                                      : Colors.grey,
                                ),
                                tooltip: entry.key,
                                onPressed: () {
                                  setState(() {
                                    _selectedType = entry.key;
                                  });
                                },
                              ),
                              Text(
                                entry.key,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: _selectedType == entry.key
                                      ? Colors.blue
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    )
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: Text('Cancel', style: TextStyle(color: Colors.grey)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text('Post', style: TextStyle(color: Colors.blue)),
                  onPressed: () {
                    _createPost();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _createPost() async {
    if (_postController.text.isNotEmpty) {
      var response = await http.post(
        Uri.parse("${widget.baseUrl}/post"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'user': Provider.of<GlobalState>(context, listen: false).id,
          'content': _postController.text,
          'type': _selectedType,
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Post created successfully!')));
        _postController.clear();
        fetchPosts().then((data) {
          setState(() {
            posts = data;
          });
        });
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to create post!')));
      }
    } else {
      print('No content to post');
    }
  }

  Future<void> _deletePost(String postId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/${Provider.of<GlobalState>(context, listen: false).id}");

    try {
      final response = await http.delete(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Post deleted successfully!')));
        fetchPosts().then((data) {
          setState(() {
            posts = data;
          });
        });
      } else {
        throw Exception('Failed to delete post');
      }
    } catch (e) {
      print('Error deleting post: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('An unexpected error occurred. Please try again.')));
    }
  }

  Future<void> updateComment(
      String postId, String commentId, String newContent) async {
    final userId = Provider.of<GlobalState>(context, listen: false).id;
    final url =
        Uri.parse("${widget.baseUrl}/post/$postId/comments/$commentId/$userId");

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'content': newContent,
        }),
      );

      if (response.statusCode == 200) {
        fetchPosts().then((data) {
          setState(() {
            posts = data;
          });
        });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Comment updated successfully!')));
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to update comment')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'An error occurred while updating the comment. Please try again.')));
    }
  }

  Future<void> deleteComment(
      String postId, String commentId, String userId) async {
    final url =
        Uri.parse("${widget.baseUrl}/post/$postId/comments/$commentId/$userId");

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Comment deleted successfully!')));
        fetchPosts().then((data) {
          setState(() {
            posts = data;
          });
        });
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to delete comment')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('An unexpected error occurred. Please try again.')));
    }
  }

  Future<List<String>> fetchMovieImages() async {
    try {
      final response =
          await http.get(Uri.parse("${widget.baseUrl}/show/all-shows-sorted"));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        List<String> images =
            data.map((movie) => movie['photo'] as String).toList();
        return images;
      } else {
        throw Exception(
            'Failed to load images with status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch images');
    }
  }

  @override
  Widget build(BuildContext context) {
    final globalState = Provider.of<GlobalState>(context, listen: false);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.transparent,
                border: Border.all(
                  color: Colors.white,
                  width: 2.0,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Consumer<GlobalState>(
                builder: (context, globalState, child) {
                  String userName = globalState.firstName;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Hello, $userName 👋",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                      SizedBox(height: 10),
                      Text(
                          "Book tickets, connect with cinephiles, and enjoy movies nearby 🎬",
                          style: TextStyle(fontSize: 18, color: Colors.black)),
                    ],
                  );
                },
              ),
            ),
            Container(
              height: 300.0,
              width: double.infinity,
              child: FutureBuilder<List<String>>(
                future: fetchMovieImages(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else if (snapshot.hasData) {
                    return CarouselSlider(
                      options: CarouselOptions(
                        autoPlay: true,
                        aspectRatio: 16 / 9,
                        viewportFraction: 0.8,
                        enlargeCenterPage: true,
                        autoPlayInterval: Duration(seconds: 3),
                        autoPlayAnimationDuration: Duration(milliseconds: 800),
                        autoPlayCurve: Curves.fastOutSlowIn,
                        scrollDirection: Axis.horizontal,
                      ),
                      items: snapshot.data!.map((imageUrl) {
                        return Builder(
                          builder: (BuildContext context) {
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 5.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.0),
                                image: DecorationImage(
                                  image: NetworkImage(imageUrl),
                                  fit: BoxFit.fill,
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    );
                  } else {
                    return Text('No images available');
                  }
                },
              ),
            ),
            ...posts
                .map((post) => PostCard(
                      post: post,
                      baseUrl: widget.baseUrl,
                      deletePost: _deletePost,
                      fetchPosts: fetchPosts,
                      updateComment: updateComment,
                      deleteComment: deleteComment,
                    ))
                .toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostDialog,
        foregroundColor: Colors.grey[700],
        backgroundColor: Colors.blue[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        tooltip: 'Create Post',
        child: const Icon(Icons.add),
      ),
    );
  }
}
