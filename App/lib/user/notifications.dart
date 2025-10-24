import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'dart:async'; // Import dart:async library
import 'package:timeago/timeago.dart' as timeago; // Import timeago package
import '../globalstate.dart';

class User {
  final String firstName;
  final String lastName;
  final String profilepicture;

  User({
    required this.firstName,
    required this.lastName,
    required this.profilepicture,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      firstName: json['firstName'],
      lastName: json['lastName'],
      profilepicture: json['profilepicture'],
    );
  }
}

class Comment {
  final User userC;
  final String content;
  final List<User> likes;
  final List<User> dislikes;
  final String timestamp;

  Comment({
    required this.userC,
    required this.content,
    required this.likes,
    required this.dislikes,
    required this.timestamp,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      userC: User.fromJson(json['userC']),
      content: json['content'],
      likes: List<User>.from(json['likes'].map((like) => User.fromJson(like))),
      dislikes: List<User>.from(
          json['dislikes'].map((dislike) => User.fromJson(dislike))),
      timestamp: json['timestamp'],
    );
  }
}

class Post {
  final String id;
  final String content;
  final String type;
  final List<User> likes;
  final List<User> dislikes;
  final bool isTurnedOn;
  final String timestamp;
  final List<Comment> comments;

  Post({
    required this.id,
    required this.content,
    required this.type,
    required this.likes,
    required this.dislikes,
    required this.isTurnedOn,
    required this.timestamp,
    required this.comments,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['_id'],
      content: json['content'],
      type: json['type'],
      likes: List<User>.from(json['likes'].map((like) => User.fromJson(like))),
      dislikes: List<User>.from(
          json['dislikes'].map((dislike) => User.fromJson(dislike))),
      isTurnedOn: json['isTurnedOn'],
      timestamp: json['timestamp'],
      comments: json['comments'] != null
          ? List<Comment>.from(
              json['comments'].map((comment) => Comment.fromJson(comment)))
          : [],
    );
  }
}

class MovieNotification {
  final String title;
  final String description;
  final DateTime timestamp;
  final double price;
  final String discountDescription;
  final List<Seat> seatNumbers;
  final DateTime showTime;
  final List<String> roomNumber;
  final Film film;

  MovieNotification({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.price,
    required this.discountDescription,
    required this.seatNumbers,
    required this.showTime,
    required this.roomNumber,
    required this.film,
  });

  factory MovieNotification.fromJson(Map<String, dynamic> json) {
    return MovieNotification(
      title: json['notification']['title'],
      description: json['notification']['description'],
      timestamp: DateTime.parse(json['notification']['timestamp']),
      price: (json['ticket']['price'] as num).toDouble(),
      discountDescription: json['ticket']['discountDescription'],
      seatNumbers: List<Seat>.from(
          json['ticket']['seatNumbers'].map((seat) => Seat.fromJson(seat))),
      showTime: DateTime.parse(json['ticket']['showTime']),
      roomNumber: List<String>.from(json['ticket']['roomNumber']),
      film: Film.fromJson(json['film']),
    );
  }
}

class Seat {
  final String seatNumber;
  final bool isBooked;

  Seat({required this.seatNumber, required this.isBooked});

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      seatNumber: json['seatNumber'],
      isBooked: json['isBooked'],
    );
  }
}

class Film {
  final String title;
  final String image;

  Film({required this.title, required this.image});

  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      title: json['title'],
      image: json['image'],
    );
  }
}

class NotificationModel {
  final String id;
  final String title;
  final String description;
  final String type;
  final DateTime timestamp;
  final Post? post;
  final User? actionUserId;
  final MovieNotification? movieNotification;

  NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.timestamp,
    this.post,
    this.actionUserId,
    this.movieNotification,
  });

  factory NotificationModel.fromPostJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'],
      title: json['title'],
      description: json['description'],
      type: json['type'],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      post: Post.fromJson(json['postId']),
      actionUserId: User.fromJson(json['actionUserId']),
      movieNotification: null,
    );
  }

  factory NotificationModel.fromMovieJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: "",
      title: json['notification']['title'],
      description: json['notification']['description'],
      type: 'General',
      timestamp: DateTime.parse(json['notification']['timestamp']),
      post: null,
      actionUserId: null,
      movieNotification: MovieNotification.fromJson(json),
    );
  }
}

class Notifications extends StatefulWidget {
  final String baseUrl;
  const Notifications({Key? key, required this.baseUrl}) : super(key: key);

  @override
  _NotificationsState createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  List<NotificationModel> notifications = [];
  Timer? _timer;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      fetchNotifications();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchNotifications() async {
    final userId = Provider.of<GlobalState>(context, listen: false).id;
    try {
      final postResponse = await http
          .get(Uri.parse("${widget.baseUrl}/notification/user/$userId/posts"));
      final movieResponse = await http.get(Uri.parse(
          "${widget.baseUrl}/notification/user-notifications/$userId"));

      print("Post Response: ${postResponse.body}");
      print("Movie Response: ${movieResponse.body}");

      List<NotificationModel> postNotifications = [];
      List<NotificationModel> movieNotifications = [];

      if (postResponse.statusCode == 200) {
        final List<dynamic> postJsonData = jsonDecode(postResponse.body);
        postNotifications = postJsonData
            .map((data) => NotificationModel.fromPostJson(data))
            .toList();
      } else {
        print("Failed to load post notifications: ${postResponse.statusCode}");
      }

      if (movieResponse.statusCode == 200) {
        final List<dynamic> movieJsonData = jsonDecode(movieResponse.body);
        movieNotifications = movieJsonData
            .map((data) => NotificationModel.fromMovieJson(data))
            .toList();
      } else {
        print(
            "Failed to load movie notifications: ${movieResponse.statusCode}");
      }

      setState(() {
        notifications = [...postNotifications, ...movieNotifications];
        notifications
            .sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Sort by time
        isLoading = false;
        errorMessage = null;
      });

      print("Notifications: $notifications");
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'No notifications available';
      });
      print("An error occurred: $e");
    }
  }

  bool isNotificationNew(DateTime timestamp) {
    final now = DateTime.now();
    return now.difference(timestamp).inMinutes < 20;
  }

  Future<void> navigateToPostDetail(Post post) async {
    final userId = Provider.of<GlobalState>(context, listen: false).id;
    final response = await http
        .get(Uri.parse("${widget.baseUrl}/notification/user/$userId/posts"));
    if (response.statusCode == 200) {
      final List<dynamic> jsonData = jsonDecode(response.body);
      final updatedNotifications =
          jsonData.map((data) => NotificationModel.fromPostJson(data)).toList();
      final updatedPost = updatedNotifications
          .firstWhere((notification) => notification.post?.id == post.id)
          .post;
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => PostDetailScreen(post: updatedPost!)));
    } else {
      throw Exception('Failed to load updated post details');
    }
  }

  @override
  Widget build(BuildContext context) {
    final globalState = Provider.of<GlobalState>(context, listen: false);
    final userName = globalState.firstName;

    return Scaffold(
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : notifications.isEmpty
                  ? Center(child: Text("No notifications available"))
                  : Column(
                      children: [
                        Container(
                          alignment: Alignment.center,
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          child: Text(
                            "Notifications",
                            style: TextStyle(
                                fontSize: 20.0, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: notifications.length,
                            itemBuilder: (context, index) {
                              final notification = notifications[index];
                              if (notification.type == 'Post') {
                                return _buildPostNotification(notification);
                              } else if (notification.type == 'General') {
                                return _buildMovieNotification(notification);
                              }
                              return Container();
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildPostNotification(NotificationModel notification) {
    return Card(
      elevation: 2.0,
      margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      color: isNotificationNew(notification.timestamp)
          ? Colors.grey[200]
          : Colors.white,
      child: ListTile(
        leading: Stack(
          children: [
            CircleAvatar(
              backgroundImage: AssetImage(
                  'userimages/${notification.actionUserId?.profilepicture}'),
            ),
          ],
        ),
        title: Text(
          notification.title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.description),
            SizedBox(height: 5),
            Text(
              timeago.format(notification.timestamp),
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () => navigateToPostDetail(notification.post!),
      ),
    );
  }

  Widget _buildMovieNotification(NotificationModel notification) {
    return Card(
      elevation: 2.0,
      margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      color: isNotificationNew(notification.timestamp)
          ? Colors.grey[200]
          : Colors.white,
      child: ListTile(
        leading: Stack(
          children: [
            Image.network(notification.movieNotification?.film.image ?? ''),
          ],
        ),
        title: Text(
          notification.movieNotification?.title ?? '',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.movieNotification?.description ?? ''),
            SizedBox(height: 5),
            Text(
              timeago.format(notification.timestamp),
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => MovieDetailScreen(
                    movieNotification: notification.movieNotification!)),
          );
        },
      ),
    );
  }
}

class PostDetailScreen extends StatelessWidget {
  final Post post;

  const PostDetailScreen({Key? key, required this.post}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Post Details"),
      ),
      body: SingleChildScrollView(
        child: Card(
          margin: EdgeInsets.all(16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.content, style: TextStyle(fontSize: 18)),
                SizedBox(height: 10),
                Divider(),
                Text("Type: ${post.type}", style: TextStyle(fontSize: 16)),
                SizedBox(height: 10),
                Text("Likes:",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ...post.likes.map((user) => ListTile(
                      leading: CircleAvatar(
                        backgroundImage:
                            AssetImage('userimages/${user.profilepicture}'),
                      ),
                      title: Text("${user.firstName} ${user.lastName}"),
                    )),
                SizedBox(height: 10),
                Text("Dislikes:",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ...post.dislikes.map((user) => ListTile(
                      leading: CircleAvatar(
                        backgroundImage:
                            AssetImage('userimages/${user.profilepicture}'),
                      ),
                      title: Text("${user.firstName} ${user.lastName}"),
                    )),
                Divider(),
                SizedBox(height: 10),
                Text("Comments:",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ...post.comments.map((comment) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundImage: AssetImage(
                                  'userimages/${comment.userC.profilepicture}'),
                            ),
                            title: Text(
                                "${comment.userC.firstName} ${comment.userC.lastName}"),
                            subtitle: Text(comment.content),
                          ),
                          Row(
                            children: [
                              Text("Likes: "),
                              ...comment.likes.map((user) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4.0),
                                    child: CircleAvatar(
                                      radius: 10,
                                      backgroundImage: AssetImage(
                                          'userimages/${user.profilepicture}'),
                                    ),
                                  )),
                            ],
                          ),
                          Row(
                            children: [
                              Text("Dislikes: "),
                              ...comment.dislikes.map((user) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4.0),
                                    child: CircleAvatar(
                                      radius: 10,
                                      backgroundImage: AssetImage(
                                          'userimages/${user.profilepicture}'),
                                    ),
                                  )),
                            ],
                          ),
                          Divider(),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MovieDetailScreen extends StatelessWidget {
  final MovieNotification movieNotification;

  const MovieDetailScreen({Key? key, required this.movieNotification})
      : super(key: key);

  String formatDateTime(DateTime dateTime) {
    return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Movie Details"),
      ),
      body: SingleChildScrollView(
        child: Card(
          margin: EdgeInsets.all(16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(movieNotification.film.image),
                SizedBox(height: 10),
                Text(movieNotification.film.title,
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text("Show Time: ${formatDateTime(movieNotification.showTime)}",
                    style: TextStyle(fontSize: 16)),
                SizedBox(height: 10),
                Text("Seats:",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ...movieNotification.seatNumbers.map((seat) => Text(
                    "Seat Number: ${seat.seatNumber}",
                    style: TextStyle(fontSize: 16))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
