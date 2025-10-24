// ignore_for_file: must_be_immutable, unnecessary_null_comparison

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:timeago/timeago.dart' as timeago;

import '../globalstate.dart';
import 'home.dart'; // Import timeago package for relative time

class Post {
  final String id;
  final String username;
  final String userImage;
  final String firstName;
  final String lastName;
  final String userId;
  String content;
  String type;
  List<String> likes; // Update to List<String> to hold user IDs
  List<String> dislikes; // Update to List<String> to hold user IDs
  final String timestamp;
  List<Comment> comments;

  Post({
    required this.id,
    required this.username,
    required this.userImage,
    required this.firstName,
    required this.lastName,
    required this.userId,
    required this.content,
    required this.type,
    required this.likes,
    required this.dislikes,
    required this.timestamp,
    required this.comments,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['_id'] as String,
      username: json['user']['username'] as String,
      userImage: json['user']['profilepicture'] as String,
      firstName: json['user']['firstName'] as String,
      lastName: json['user']['lastName'] as String,
      userId: json['user']['_id'] as String, // Capture user ID here
      content: json['content'] as String,
      type: json['type'] as String,
      likes: List<String>.from(json['likes'] ?? []),
      dislikes: List<String>.from(json['dislikes'] ?? []),
      timestamp: json['timestamp'] as String,
      comments: (json['comments'] as List)
          .map((x) => Comment.fromJson(x as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Comment {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String userId;
  final String userImage;
  String content; // Removed the 'final' keyword to allow modification
  List<String> likes; // Update to List<String> to hold user IDs
  List<String> dislikes; // Update to List<String> to hold user IDs
  final String timestamp;
  final List<Reply> replies;

  Comment({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.userId,
    required this.userImage,
    required this.content, // This can now be modified
    required this.likes,
    required this.dislikes,
    required this.timestamp,
    required this.replies,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    var user = json['userC'] ?? {};
    return Comment(
      id: json['_id'] as String? ?? '',
      username: user['username'] as String? ?? 'Unknown',
      firstName: user['firstName'] as String? ?? 'Unknown',
      lastName: user['lastName'] as String? ?? 'Unknown',
      userId: user['_id'] as String? ?? 'Unknown', // Capture user ID here
      userImage: user['profilepicture'] as String? ?? 'default.png',
      content: json['content'] as String? ?? '',
      likes: List<String>.from(json['likes'].map((x) => x.toString())),
      dislikes: List<String>.from(json['dislikes'].map((x) => x.toString())),
      timestamp: json['timestamp'] as String? ?? '',
      replies: (json['replies'] as List<dynamic>? ?? [])
          .map((x) => Reply.fromJson(x))
          .toList(),
    );
  }
}

class Reply {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String userImage; // New user image field
  final String content;
  final int like;
  final int dislike;
  final String timestamp;

  Reply({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.userImage,
    required this.content,
    required this.like,
    required this.dislike,
    required this.timestamp,
  });

  factory Reply.fromJson(Map<String, dynamic> json) {
    return Reply(
      id: json['_id'],
      username: json['userR']['username'],
      firstName: json['userR']['firstName'],
      lastName: json['userR']['lastName'],
      userImage: json['userR']['profilepicture'],
      content: json['content'],
      like: json['like'],
      dislike: json['dislike'],
      timestamp: json['timestamp'],
    );
  }
}

class PostCard extends StatefulWidget {
  Post post; // Now non-final
  final String baseUrl;
  final Function deletePost;
  final Function fetchPosts;
  final Function updateComment;
  final Function deleteComment;

  // Remove the const keyword
  PostCard({
    Key? key,
    required this.post,
    required this.baseUrl,
    required this.deletePost,
    required this.fetchPosts,
    required this.updateComment,
    required this.deleteComment,
  }) : super(key: key);

  @override
  _PostCardState createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  List<Post> posts = [];

  late bool isLiked;
  late bool isDisliked;

  @override
  void initState() {
    super.initState();
    isLiked = false;
    isDisliked = false;
    widget.fetchPosts();
    // _showComments();
  }

/*
  void _toggleLike() {
    if (!widget.post.likes
        .contains(Provider.of<GlobalState>(context, listen: false).id)) {
      likePost(widget.post.id);
      setState(() {
        widget.post.likes
            .add(Provider.of<GlobalState>(context, listen: false).id);
        widget.post.dislikes.remove(
            Provider.of<GlobalState>(context, listen: false)
                .id); // Remove dislike if exists
      });
      

    } else {
      unlikePost(widget.post.id);
      setState(() {
        widget.post.likes
            .remove(Provider.of<GlobalState>(context, listen: false).id);
      });
    }
  }
  */
  void _toggleLike() {
    final actionUserId = Provider.of<GlobalState>(context, listen: false).id;
    final userFirstName =
        Provider.of<GlobalState>(context, listen: false).firstName;
    final userLastName =
        Provider.of<GlobalState>(context, listen: false).lastName;
    if (!widget.post.likes.contains(actionUserId)) {
      likePost(widget.post.id);
      setState(() {
        widget.post.likes.add(actionUserId);
        widget.post.dislikes.remove(actionUserId);
      });

      createNotification(
        title: "New Like on Your Post",
        description: "$userFirstName $userLastName liked your post.",
        type: "Post",
        userId: widget.post.userId, // ID of the user who owns the post
        postId: widget.post.id,
        action: "Like",
        actionUserId: actionUserId,
      );
    } else {
      unlikePost(widget.post.id);
      setState(() {
        widget.post.likes.remove(actionUserId);
      });
    }
  }

  void _toggleDislike() {
    final actionUserId = Provider.of<GlobalState>(context, listen: false).id;
    final userFirstName =
        Provider.of<GlobalState>(context, listen: false).firstName;
    final userLastName =
        Provider.of<GlobalState>(context, listen: false).lastName;
    if (!widget.post.dislikes
        .contains(Provider.of<GlobalState>(context, listen: false).id)) {
      dislikePost(widget.post.id);
      setState(() {
        widget.post.dislikes
            .add(Provider.of<GlobalState>(context, listen: false).id);
        widget.post.likes.remove(
            Provider.of<GlobalState>(context, listen: false)
                .id); // Remove like if exists
      });
      createNotification(
        title: "New DisLike on Your Post",
        description: "$userFirstName $userLastName Disliked your post.",
        type: "Post",
        userId: widget.post.userId, // ID of the user who owns the post
        postId: widget.post.id,
        action: "DisLike",
        actionUserId: actionUserId,
      );
    } else {
      undislikePost(widget.post.id);
      setState(() {
        widget.post.dislikes
            .remove(Provider.of<GlobalState>(context, listen: false).id);
      });
    }
  }

  void _showLikes(String postId) async {
    final response =
        await http.get(Uri.parse("${widget.baseUrl}/post/$postId/user-L"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _showUserDetailsDialog('Likes', data['likes']);
    } else {
      print("Failed to fetch likes details");
    }
  }

  void _showDislikes(String postId) async {
    final response =
        await http.get(Uri.parse("${widget.baseUrl}/post/$postId/user-D"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _showUserDetailsDialog('Dislikes', data['dislikes']);
    } else {
      print("Failed to fetch dislikes details");
    }
  }

  // Function to post a comment to a specific post
  Future<void> addComment(String postId, String content) async {
    final actionUserId = Provider.of<GlobalState>(context, listen: false).id;
    final userFirstName =
        Provider.of<GlobalState>(context, listen: false).firstName;
    final userLastName =
        Provider.of<GlobalState>(context, listen: false).lastName;
    final url = Uri.parse("${widget.baseUrl}/post/$postId/comments");
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'userC': Provider.of<GlobalState>(context, listen: false)
              .id, // Assuming user ID is necessary
          'content': content,
        }),
      );

      if (response.statusCode == 201) {
        ;
        print(
            "Response body: ${response.body}"); // Log the body to see what's received
        final newComment = Comment.fromJson(jsonDecode(response.body));
        setState(() {
          widget.post.comments.add(newComment);
          _fetchComments(postId);
          widget.fetchPosts();
        });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Comment added successfully!')));
        createNotification(
          title: "New Comment on Your Post",
          description: "$userFirstName $userLastName comment on your post.",
          type: "Post",
          userId: widget.post.userId, // ID of the user who owns the post
          postId: widget.post.id,
          action: "Comment",
          actionUserId: actionUserId,
        );
      } else {
        print('Failed to add comment: ${response.statusCode}');
        print(
            "Response body: ${response.body}"); // Log the body to understand the error
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to add comment')));
      }
    } catch (e) {
      print('Error adding comment: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'An error occurred while adding the comment. Please try again.')));
    }
  }

  Future<void> _fetchComments(String postId) async {
    final url = Uri.parse("${widget.baseUrl}/post/$postId/comments");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final comments = jsonDecode(response.body) as List;
        setState(() {
          widget.post.comments =
              comments.map((json) => Comment.fromJson(json)).toList();
        });
      } else {
        print('Failed to load comments: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error fetching comments: $e');
    }
  }

  Future<void> updateComment(
      String postId, String commentId, String newContent) async {
    final userId = Provider.of<GlobalState>(context, listen: false).id;
    final url =
        Uri.parse("${widget.baseUrl}/post/$postId/comments/$commentId/$userId");

    // Locate the comment in the local state
    int commentIndex =
        widget.post.comments.indexWhere((c) => c.id == commentId);
    if (commentIndex == -1) {
      print("Comment not found.");
      return;
    }

    // Backup old content in case we need to revert
    String oldContent = widget.post.comments[commentIndex].content;

    // Optimistically update the UI
    setState(() {
      widget.post.comments[commentIndex].content = newContent;
    });

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'content': newContent}),
      );

      if (response.statusCode == 200) {
        print("Comment updated successfully.");
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Comment updated successfully!')));
      } else {
        // If the update fails, revert to the old content
        setState(() {
          widget.post.comments[commentIndex].content = oldContent;
          _fetchComments(postId);
          _showComments();
        });
        print("Failed to update comment: Status code ${response.statusCode}");
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to update comment')));
      }
    } catch (e) {
      // If there is an exception, revert to the old content
      setState(() {
        widget.post.comments[commentIndex].content = oldContent;
      });
      print('Error updating comment: $e');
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
        setState(() {
          // Directly modify the state to reflect deletion without re-fetching all data
          widget.post.comments
              .removeWhere((comment) => comment.id == commentId);
          _fetchComments(postId);
          _showComments();
        });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Comment deleted successfully!')));
      } else {
        print("Failed to delete comment: Status code ${response.statusCode}");
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to delete comment')));
      }
    } catch (e) {
      print('Error deleting comment: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('An unexpected error occurred. Please try again.')));
    }
  }

/////////////////////////////////////////////////////////// Notification ////////////////////
  ///
  Future<Map<String, dynamic>> fetchUserDetails(String userId) async {
    final url = Uri.parse("${widget.baseUrl}/users/info/$userId");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load user details');
      }
    } catch (e) {
      print('Failed to fetch user details: $e');
      return {};
    }
  }

  Future<void> createNotification({
    required String title,
    required String description,
    required String type,
    required String userId,
    required String postId,
    required String action,
    required String actionUserId,
  }) async {
    final url = Uri.parse("${widget.baseUrl}/notification/create/post");
    try {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'title': title,
          'description': description,
          'type': type,
          'userId': userId,
          'postId': postId,
          'action': action,
          'actionUserId': actionUserId,
        }),
      );

      if (response.statusCode == 201) {
        print('Notification created successfully.');
      } else {
        print(
            'Failed to create notification. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error creating notification: $e');
    }
  }

///////////////////////////////////////////////////////////////////////////////////
  ///

  Future<bool> likeComment(String postId, String commentId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/comments/$commentId/like/${Provider.of<GlobalState>(context, listen: false).id}");
    final response = await http.post(url);
    return response.statusCode == 200;
  }

  Future<bool> unlikeComment(String postId, String commentId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/comments/$commentId/unlike/${Provider.of<GlobalState>(context, listen: false).id}");
    final response = await http.post(url);
    return response.statusCode == 200;
  }

  Future<bool> dislikeComment(String postId, String commentId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/comments/$commentId/dislike/${Provider.of<GlobalState>(context, listen: false).id}");
    final response = await http.post(url);
    return response.statusCode == 200;
  }

  Future<bool> undislikeComment(String postId, String commentId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/comments/$commentId/undislike/${Provider.of<GlobalState>(context, listen: false).id}");
    final response = await http.post(url);
    return response.statusCode == 200;
  }

// Toggles the like status of a comment
  void toggleLikeComment(String postId, String commentId) async {
    final actionUserId = Provider.of<GlobalState>(context, listen: false).id;
    final userFirstName =
        Provider.of<GlobalState>(context, listen: false).firstName;
    final userLastName =
        Provider.of<GlobalState>(context, listen: false).lastName;
    final userId = Provider.of<GlobalState>(context, listen: false).id;
    final comment = widget.post.comments.firstWhere((c) => c.id == commentId);

    if (!comment.likes.contains(userId)) {
      // User is liking the comment
      final response = likeComment(widget.post.id, comment.id);
      if (await response) {
        // Check if the server-side operation was successful
        setState(() {
          comment.likes.add(userId);
          comment.dislikes.remove(userId); // Remove dislike if exists
          Navigator.of(context).pop();
          _showComments();

          createNotification(
            title: "New Like to Your Comment",
            description: "$userFirstName $userLastName Like your Comment.",
            type: "Post",
            userId: comment.userId, // ID of the user who owns the post
            postId: widget.post.id,
            action: "Like",
            actionUserId: actionUserId,
          );
        });
      }
    } else {
      // User is unliking the comment
      final response = unlikeComment(widget.post.id, comment.id);
      if (await response) {
        setState(() {
          comment.likes.remove(userId);
          Navigator.of(context).pop();
          _showComments();
        });
      }
    }
  }

// Toggles the dislike status of a comment
  void toggleDislikeComment(String postId, String commentId) async {
    final actionUserId = Provider.of<GlobalState>(context, listen: false).id;
    final userFirstName =
        Provider.of<GlobalState>(context, listen: false).firstName;
    final userLastName =
        Provider.of<GlobalState>(context, listen: false).lastName;
    final userId = Provider.of<GlobalState>(context, listen: false).id;
    final comment = widget.post.comments.firstWhere((c) => c.id == commentId);

    if (!comment.dislikes.contains(userId)) {
      // User is disliking the comment
      final response = dislikeComment(widget.post.id, comment.id);
      if (await response) {
        setState(() {
          comment.dislikes.add(userId);
          comment.likes.remove(userId); // Remove like if exists
          Navigator.of(context).pop();
          _showComments();

          createNotification(
            title: "New DisLike to Your Comment",
            description: "$userFirstName $userLastName DisLike your Comment.",
            type: "Post",
            userId: comment.userId, // ID of the user who owns the post
            postId: widget.post.id,
            action: "DisLike",
            actionUserId: actionUserId,
          );
        });
      }
    } else {
      // User is undisliking the comment
      final response = undislikeComment(widget.post.id, comment.id);
      if (await response) {
        setState(() {
          comment.dislikes.remove(userId);
          Navigator.of(context).pop();
          _showComments();
        });
      }
    }
  }

  void showLikesDislikes(
      String postId, String commentId, bool showLikes) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/comments/$commentId/${showLikes ? 'user-L' : 'user-D'}");
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List users = data[showLikes ? 'likes' : 'dislikes'];
      if (users != null) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(showLikes ? 'Likes' : 'Dislikes'),
              content: SingleChildScrollView(
                child: ListBody(
                  children: users
                      .map((user) => ListTile(
                            leading: CircleAvatar(
                              backgroundImage: AssetImage(
                                  'userimages/${user['profilepicture']}'), // Assuming the path is correct and accessible
                            ),
                            title: Text(user['username']),
                          ))
                      .toList(),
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
      } else {
        // Handle the case when there are no likes or dislikes
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(showLikes ? 'Likes' : 'Dislikes'),
              content: Text(
                  'No one has ${showLikes ? 'liked' : 'disliked'} this comment yet.'),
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
    } else {
      print("Failed to fetch users");
    }
  }

  void _showComments() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text("Comments",
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: ListBody(
              children: widget.post.comments
                  .map((Comment comment) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Card(
                            elevation: 1,
                            margin: EdgeInsets.all(8),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundImage: AssetImage(
                                        'userimages/${comment.userImage}'),
                                    backgroundColor: Colors.grey[300],
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('@${comment.username}',
                                            style: TextStyle(
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold)),
                                        Text(comment.content,
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        Text(
                                            timeago.format(DateTime.parse(
                                                comment.timestamp)),
                                            style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12)),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              icon: Icon(Icons.edit,
                                                  color: Colors.blue),
                                              onPressed: () {
                                                _showEditCommentDialog(
                                                    comment.id);
                                              },
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.delete,
                                                  color: Colors.blue),
                                              onPressed: () {
                                                // widget.deleteComment(widget.post.id, comment.id, Provider.of<GlobalState>(context, listen: false).id);
                                                // Navigator.of(context).pop();
                                                deleteComment(
                                                    widget.post.id,
                                                    comment.id,
                                                    Provider.of<GlobalState>(
                                                            context,
                                                            listen: false)
                                                        .id);
                                                Navigator.of(context).pop();
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              IconButton(
                                icon: Icon(Icons.thumb_up,
                                    color: comment.likes.contains(
                                            Provider.of<GlobalState>(context)
                                                .id)
                                        ? Colors.blue
                                        : Colors.grey),
                                onPressed: () => toggleLikeComment(
                                    widget.post.id, comment.id),
                              ),
                              InkWell(
                                onTap: () => showLikesDislikes(widget.post.id,
                                    comment.id, true), // true for likes
                                child: Text('${comment.likes.length}',
                                    style: TextStyle(color: Colors.blue)),
                              ),
                              IconButton(
                                icon: Icon(Icons.thumb_down,
                                    color: comment.dislikes.contains(
                                            Provider.of<GlobalState>(context)
                                                .id)
                                        ? Colors.blue
                                        : Colors.grey),
                                onPressed: () => toggleDislikeComment(
                                    widget.post.id, comment.id),
                              ),
                              InkWell(
                                onTap: () => showLikesDislikes(widget.post.id,
                                    comment.id, false), // false for dislikes
                                child: Text('${comment.dislikes.length}',
                                    style: TextStyle(color: Colors.blue)),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                        ],
                      ))
                  .toList(),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Close', style: TextStyle(color: Colors.black)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showEditCommentDialog(String commentId) {
    TextEditingController contentController = TextEditingController();

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Update Comment'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: contentController,
                  decoration: InputDecoration(hintText: "Update content"),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Update'),
              onPressed: () {
                // widget.updateComment(widget.post.id, commentId, contentController.text);
                Navigator.of(context).pop();
                updateComment(
                    widget.post.id, commentId, contentController.text);
                Navigator.of(context).pop();
                _showComments();
              },
            ),
          ],
        );
      },
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Question':
        return Icons.question_mark_rounded;
      case 'Announcement':
        return Icons.campaign;
      case 'Discussion':
        return Icons.mark_chat_unread_outlined;
      default:
        return Icons.help_outline; // Default icon if type is not recognized
    }
  }

  Future<Post?> likePost(String postId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/like/${Provider.of<GlobalState>(context, listen: false).id}");
    try {
      final response = await http.post(url);
      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to like the post')));
    } catch (e) {
      print('Failed to like the post: $e');
    }
    return null;
  }

  Future<Post?> dislikePost(String postId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/dislike/${Provider.of<GlobalState>(context, listen: false).id}");
    try {
      final response = await http.post(url);
      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to dislike the post')));
    } catch (e) {
      print('Failed to dislike the post: $e');
    }
    return null;
  }

  Future<Post?> unlikePost(String postId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/unlike/${Provider.of<GlobalState>(context, listen: false).id}");
    try {
      final response = await http.post(url);
      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to remove like')));
    } catch (e) {
      print('Failed to remove like: $e');
    }
    return null;
  }

  Future<Post?> undislikePost(String postId) async {
    final url = Uri.parse(
        "${widget.baseUrl}/post/$postId/undislike/${Provider.of<GlobalState>(context, listen: false).id}");
    try {
      final response = await http.post(url);
      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to remove dislike')));
    } catch (e) {
      print('Failed to remove dislike: $e');
    }
    return null;
  }

  void _showUserDetailsDialog(String title, List<dynamic> users) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('$title'),
          content: SingleChildScrollView(
            child: ListBody(
              children: users
                  .map((user) => ListTile(
                        leading: CircleAvatar(
                          backgroundImage: AssetImage(
                              "userimages/${user['profilepicture']}"), // Assuming the image URL is stored under 'profilePicture'
                        ),
                        title: Text(user['username'],
                            style: TextStyle(color: Colors.blue)),
                      ))
                  .toList(),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Close'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Card(
          margin: EdgeInsets.only(top: 30, left: 10, right: 10, bottom: 10),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        AssetImage('userimages/${widget.post.userImage}'),
                  ),
                  title: Text(
                      '${widget.post.firstName} ${widget.post.lastName}',
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '@${widget.post.username} • ${timeago.format(DateTime.parse(widget.post.timestamp))}',
                      style: TextStyle(color: Colors.grey)),
                  trailing: PopupMenuButton<String>(
                    onSelected: handleMenuSelection,
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'Update',
                        child: Text('Update Post'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'Delete',
                        child: Text('Delete Post'),
                      ),
                    ],
                    icon: Icon(Icons.more_vert, color: Colors.grey),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Text(widget.post.content,
                      style: TextStyle(color: Colors.black, fontSize: 20)),
                ),
                ButtonBar(
                  alignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: Icon(Icons.thumb_up,
                          color: widget.post.likes.contains(
                                  Provider.of<GlobalState>(context).id)
                              ? Colors.blue
                              : Colors.grey),
                      onPressed: _toggleLike,
                    ),
                    InkWell(
                      onTap: () => _showLikes(widget.post.id),
                      child: Text('${widget.post.likes.length}',
                          style: TextStyle(color: Colors.blue)),
                    ),
                    IconButton(
                      icon: Icon(Icons.thumb_down,
                          color: widget.post.dislikes.contains(
                                  Provider.of<GlobalState>(context).id)
                              ? Colors.blue
                              : Colors.grey),
                      onPressed: _toggleDislike,
                    ),
                    InkWell(
                      onTap: () => _showDislikes(widget.post.id),
                      child: Text('${widget.post.dislikes.length}',
                          style: TextStyle(color: Colors.blue)),
                    ),
                    IconButton(
                      icon: Icon(Icons.comment, color: Colors.blue),
                      onPressed: _showComments,
                    ),
                    InkWell(
                      onTap: _showComments,
                      child: Text('${widget.post.comments.length}',
                          style: TextStyle(color: Colors.blue)),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: AssetImage(
                            'userimages/${Provider.of<GlobalState>(context, listen: false).profilepicture}'),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Add a comment...',
                            border: InputBorder.none,
                          ),
                          onSubmitted: (String submittedStr) {
                            if (submittedStr.isNotEmpty) {
                              addComment(widget.post.id, submittedStr);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 10,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(_getTypeIcon(widget.post.type),
                  color: Colors.white, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  void handleMenuSelection(String value) async {
    if (value == 'Delete') {
      bool confirmed = await showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: Colors.white,
                title: Text('Confirm Deletion'),
                content: Text('Are you sure you want to delete this post?'),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: Colors.grey),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  TextButton(
                    child: Text('Delete'),
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ],
              );
            },
          ) ??
          false;

      if (confirmed) {
        widget.deletePost(widget.post.id);
      }
    } else if (value == 'Update') {
      _showUpdatePostDialog(widget.post);
    } else {
      print('Action: $value not implemented yet.');
    }
  }

  void _showUpdatePostDialog(Post post) {
    TextEditingController contentController =
        TextEditingController(text: post.content);
    String currentType = post.type;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Update Post',
                textAlign: TextAlign.center,
              ),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    TextField(
                      controller: contentController,
                      decoration: InputDecoration(hintText: "Update content"),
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
                                  color: currentType == entry.key
                                      ? Colors.blue
                                      : Colors.grey,
                                ),
                                tooltip: entry.key,
                                onPressed: () {
                                  setState(() {
                                    currentType = entry.key;
                                  });
                                },
                              ),
                              Text(
                                entry.key,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: currentType == entry.key
                                      ? Colors.blue
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text('Update'),
                  onPressed: () {
                    updatePost(post.id, contentController.text, currentType);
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

  Future<void> updatePost(
      String postId, String newContent, String newType) async {
    String userId = "${Provider.of<GlobalState>(context, listen: false).id}";
    final url = Uri.parse("${widget.baseUrl}/post/$postId/$userId");
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'content': newContent,
          'type': newType,
        }),
      );

      if (response.statusCode == 200) {
        print("Post updated successfully.");
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Post updated successfully!')));
        setState(() {
          // Navigator.of(context).pop();
          widget.post.content = newContent;
          widget.post.type = newType;
          widget.fetchPosts(); // Refresh the posts list
          home(baseUrl: widget.baseUrl);
        });
      } else {
        print("Failed to update post: Status code ${response.statusCode}");
        throw Exception('Failed to update post');
      }
    } catch (e) {
      print('Error updating post: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'An error occurred while updating the post. Please try again.')));
    }
  }
}
