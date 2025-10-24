const express = require("express");
const router= express.Router();
const asyncHandler =require("express-async-handler");
const Joi = require('joi');


const {  posts, validateCreatePost, validateUpdatePost , 
                validateCreateComment, validateUpdateComment,
                validateCreateReplie , validateUpdateReplie
} = require("../../models/User/posts.js");


///////////////////////////////////// P O S T ///////////////////////////////////////////
/**
 * creat new post 
 * @route 
 * @method Post
 * @access 
 */
router.post("/", asyncHandler(async (req, res) => {
  const { postId } = req.body; // Assuming postId is sent in the request body

  const { error } = validateCreatePost(req.body);
  if (error) {
    // Handle validation error
    res.status(400).send(error.details[0].message);
    return;
  }
  

    // Create a new post with values from the existing post
    const newPost = new posts({
      user: req.body.user,
      content: req.body.content,
     // visibility: req.body.visibility,
      type: req.body.type,
      
    });

    // Save the new post to the database
    const savedPost = await newPost.save();

    // Populate the "user" field in the savedPost
    const populatedPost = await posts.findById(savedPost._id).populate('user');

    // Return the populated post with user information
    res.status(201).json({
      post: populatedPost,
     // user: populatedPost.user
    });
  
}));

/**
 * Update post
 * @route PUT /:id/:userId
 * @method Put
 * @access Private or whatever access control you have
 */
router.put("/:id/:userId", asyncHandler(async (req, res) => {
  const { id, userId } = req.params;

  // First, find the post by ID to check ownership and existence
  const post = await posts.findById(id);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Check if the user making the request is the owner of the post
  if (post.user.toString() !== userId) {
    return res.status(403).json({ message: "Unauthorized to update this post" });
  }

  // Validate the request body
  const { error } = validateUpdatePost(req.body);
  if (error) {
    return res.status(400).json({ message: error.details[0].message });
  }

  // Update the post with new values
  const updatedPost = await posts.findByIdAndUpdate(id, {
    $set: {
      content: req.body.content,
      // visibility: req.body.visibility, // Uncomment if you reintroduce visibility
      type: req.body.type,
      isTurnedOn: req.body.isTurnedOn
    }
  }, { new: true });  // Option to return the updated document

  if (!updatedPost) {
    return res.status(500).json({ message: "Failed to update the post" });
  }

  // Return the updated post
  res.status(200).json(updatedPost);
}));



/**
 * Delete post
 * @route DELETE /posts/:id/:userId
 * @method DELETE
 * @access Private
 */

router.delete("/:id/:userId", asyncHandler(async (req, res) => {
  const { id, userId } = req.params;

  // First, find the post by ID
  const post = await posts.findById(id);

  if (!post) {
      return res.status(404).json({ message: "Post not found" });
  }

  // Check if the user making the request is the owner of the post
  if (post.user.toString() !== userId) {
      return res.status(403).json({ message: "Unauthorized to delete this post" });
  }

  // If the user is the owner, proceed to delete the post
  await posts.findByIdAndDelete(id);
  res.status(200).json({ message: "Post has been deleted" });
}));



router.post("/:postId/like/:userId", asyncHandler(async (req, res) => {
  const { postId, userId } = req.params;

  // Find the post and update
  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Check if the user already liked the post
  if (!post.likes.includes(userId)) {
    // Add to likes if not already liked
    post.likes.push(userId);
    // Remove from dislikes if previously disliked
    const index = post.dislikes.indexOf(userId);
    if (index > -1) {
      post.dislikes.splice(index, 1);
    }

    // Save the updated post
    const updatedPost = await post.save();
    return res.status(200).json(updatedPost);
  } else {
    return res.status(409).json({ message: "User has already liked this post" });
  }
}));


router.post("/:postId/dislike/:userId", asyncHandler(async (req, res) => {
  const { postId, userId } = req.params;

  // Find the post and update
  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Check if the user already disliked the post
  if (!post.dislikes.includes(userId)) {
    // Add to dislikes if not already disliked
    post.dislikes.push(userId);
    // Remove from likes if previously liked
    const index = post.likes.indexOf(userId);
    if (index > -1) {
      post.likes.splice(index, 1);
    }

    // Save the updated post
    const updatedPost = await post.save();
    return res.status(200).json(updatedPost);
  } else {
    return res.status(409).json({ message: "User has already disliked this post" });
  }
}));


/**
 * Remove a like from a post
 * @route POST /post/:postId/unlike/:userId
 * @method POST
 * @access Public
 */
router.post("/:postId/unlike/:userId", asyncHandler(async (req, res) => {
  const { postId, userId } = req.params;

  // Find the post by postId
  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Check if the user has liked the post and remove their ID from the likes array
  const index = post.likes.indexOf(userId);
  if (index !== -1) {
    post.likes.splice(index, 1);  // Remove user ID from likes
    const savedPost = await post.save();
    return res.status(200).json(savedPost);
  } else {
    return res.status(400).json({ message: "User has not liked this post" });
  }
}));



/**
 * Remove a dislike from a post
 * @route POST /posts/:postId/undislike/:userId
 * @method POST
 * @access Public
 */
router.post("/:postId/undislike/:userId", asyncHandler(async (req, res) => {
  const { postId, userId } = req.params;

  // Find the post by postId
  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Check if the user has disliked the post and remove their ID from the dislikes array
  const index = post.dislikes.indexOf(userId);
  if (index !== -1) {
    post.dislikes.splice(index, 1);  // Remove user ID from dislikes
    const savedPost = await post.save();
    return res.status(200).json(savedPost);
  } else {
    return res.status(400).json({ message: "User has not disliked this post" });
  }
}));


/**
 * Get users who liked a post
 * @route GET /posts/:postId/likes
 * @method GET
 * @access Public
 */
router.get("/:postId/user-L", asyncHandler(async (req, res) => {
  const { postId } = req.params;

  // Find the post by postId and populate the likes array with user details
  const post = await posts.findById(postId).populate({
    path: 'likes',
    select: 'firstName lastName username profilepicture'  // Only populate specific fields
  });

  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Prepare the response data for likes
  const likesDetails = post.likes.map(user => ({
    firstName: user.firstName,
    lastName: user.lastName,
    username: user.username,
    profilepicture: user.profilepicture
  }));

  return res.status(200).json({likes: likesDetails});
}));

/**
 * Get users who disliked a post
 * @route GET /posts/:postId/dislikes
 * @method GET
 * @access Public
 */
router.get("/:postId/user-D", asyncHandler(async (req, res) => {
  const { postId } = req.params;

  // Find the post by postId and populate the dislikes array with user details
  const post = await posts.findById(postId).populate({
    path: 'dislikes',
    select: 'firstName lastName username profilepicture'  // Only populate specific fields
  });

  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Prepare the response data for dislikes
  const dislikesDetails = post.dislikes.map(user => ({
    firstName: user.firstName,
    lastName: user.lastName,
    username: user.username,
    profilepicture: user.profilepicture
  }));

  return res.status(200).json({dislikes: dislikesDetails});
}));





////////////////////////////////////////////// C O M M E N T S //////////////////////////////////////


 /**
 * Add a comment to a post
 * @route 
 * @method POST
 * @access Public
 */
 router.post("/:postId/comments", asyncHandler(async (req, res) => {
  const { postId } = req.params; // Assuming postId is sent in the request params

  const { error } = validateCreateComment(req.body);
  if (error) {
    // Handle validation error
    res.status(400).send(error.details[0].message);
    return;
  }
  
  // Find the post by postId
  const post = await posts.findById(postId);
  if (!post) {
    res.status(404).json({ message: "Post not found" });
    return;
  }

  // Create new comment
  const newComment = {
    userC: req.body.userC, // Accessing the correct property
    content: req.body.content,
   // timestamp: req.body.comment.timestamp || Date.now(),
  };

  // Push the new comment to the post's comments array
  post.comments.push(newComment);

  // Save the updated post with the new comment
  const savedPost = await post.save();
  res.status(201).json(savedPost);
}));


/**
 * Get all comments from a post
 * @route GET /:postId/comments
 * @method GET
 * @access Public
 */
router.get("/:postId/comments", asyncHandler(async (req, res) => {
  const { postId } = req.params; // Extract postId from the request parameters

  // Find the post by postId
  const post = await posts.findById(postId).populate({
    path: 'comments.userC', // Assuming user reference field in comments is 'userC'
    select: 'username firstName lastName profilepicture' // Fields to include
  });

  if (!post) {
    res.status(404).json({ message: "Post not found" });
    return;
  }

  // Respond with the comments array from the found post
  res.status(200).json(post.comments);
}));




/**
 * Update Comment
 * @route PUT /:postId/comments/:commentId/:userId
 * @method PUT
 * @access Public (should ideally be private or protected depending on authentication setup)
 */
router.put("/:postId/comments/:commentId/:userId", asyncHandler(async (req, res) => {
  const { postId, commentId, userId } = req.params; // Include userId in the parameters

  const { error } = validateUpdateComment(req.body);
  if (error) {
    // Handle validation error
    res.status(400).send(error.details[0].message);
    return;
  }

  // Find the post by postId
  const post = await posts.findById(postId);
  if (!post) {
    res.status(404).json({ message: "Post not found" });
    return;
  }

  // Find the comment within the post
  const comment = post.comments.find(comment => comment._id.toString() === commentId);
  if (!comment) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Check if the userId matches the comment's owner
  if (comment.userC.toString() !== userId) {
    res.status(403).json({ message: "Unauthorized: You can only update your own comments" });
    return;
  }

  // Update the content and timestamp of the comment
  comment.content = req.body.content; // Fetch content from body
  comment.timestamp = req.body.timestamp || Date.now();

  // Save the updated post with the modified comment
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));

/**
 * Delete Comment
 * @route DELETE /:postId/comments/:commentId/:userId
 * @method DELETE
 * @access Public (should ideally be private or protected depending on authentication setup)
 */
router.delete("/:postId/comments/:commentId/:userId", asyncHandler(async (req, res) => {
  const { postId, commentId, userId } = req.params; // Include userId in the parameters

  // Find the post by postId
  const post = await posts.findById(postId);
  if (!post) {
    res.status(404).json({ message: "Post not found" });
    return;
  }

  // Find the index and the comment itself within the post
  const commentIndex = post.comments.findIndex(comment => comment._id.toString() === commentId);
  if (commentIndex === -1) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Check if the userId matches the comment's owner before deleting
  if (post.comments[commentIndex].userC.toString() !== userId) {
    res.status(403).json({ message: "Unauthorized: You can only delete your own comments" });
    return;
  }

  // Remove the comment from the post's comments array
  post.comments.splice(commentIndex, 1);

  // Save the updated post without the deleted comment
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));

/**
 * Like a comment
 * @route POST /posts/:postId/comments/:commentId/like
 * @method POST
 * @access Public
 */
router.post("/:postId/comments/:commentId/like/:userId", asyncHandler(async (req, res) => {
  const { postId, commentId, userId } = req.params;

  // Find the post by postId
  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Find the comment within the post
  const comment = post.comments.find(c => c._id.toString() === commentId);
  if (!comment) {
    return res.status(404).json({ message: "Comment not found" });
  }

  // Check if the user has already liked the comment
  if (comment.likes.includes(userId)) {
    return res.status(400).json({ message: "User has already liked this comment" });
  }

  // Remove user from dislikes array if they have disliked the comment
  const dislikeIndex = comment.dislikes.indexOf(userId);
  if (dislikeIndex !== -1) {
    comment.dislikes.splice(dislikeIndex, 1);
    // Optional: Respond or log that the dislike was removed
  }

  // Add user to the likes array
  comment.likes.push(userId);

  // Save the updated post
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));


/**
 * Dislike a comment
 * @route POST /posts/:postId/comments/:commentId/dislike
 * @method POST
 * @access Public
 */
router.post("/:postId/comments/:commentId/dislike/:userId", asyncHandler(async (req, res) => {
  const { postId, commentId, userId } = req.params;

  // Find the post by postId
  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Find the comment within the post
  const comment = post.comments.find(c => c._id.toString() === commentId);
  if (!comment) {
    return res.status(404).json({ message: "Comment not found" });
  }

  // Check if the user has already disliked the comment
  if (comment.dislikes.includes(userId)) {
    return res.status(400).json({ message: "User has already disliked this comment" });
  }

  // Remove user from likes array if they have liked the comment
  const likeIndex = comment.likes.indexOf(userId);
  if (likeIndex !== -1) {
    comment.likes.splice(likeIndex, 1);
    // Optional: Respond or log that the like was removed
  }

  // Add user to the dislikes array
  comment.dislikes.push(userId);

  // Save the updated post with the incremented dislike count
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));

////////////
router.post("/:postId/comments/:commentId/unlike/:userId", asyncHandler(async (req, res) => {
  const { postId, commentId, userId } = req.params;

  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  const comment = post.comments.find(c => c._id.toString() === commentId);
  if (!comment) {
    return res.status(404).json({ message: "Comment not found" });
  }

  // Remove user ID from likes array
  const index = comment.likes.indexOf(userId);
  if (index > -1) {
    comment.likes.splice(index, 1);
  } else {
    return res.status(400).json({ message: "User has not liked this comment" });
  }

  await post.save();
  res.status(200).json(post);
}));


router.post("/:postId/comments/:commentId/undislike/:userId", asyncHandler(async (req, res) => {
  const { postId, commentId, userId } = req.params;

  const post = await posts.findById(postId);
  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  const comment = post.comments.find(c => c._id.toString() === commentId);
  if (!comment) {
    return res.status(404).json({ message: "Comment not found" });
  }

  // Remove user ID from dislikes array
  const index = comment.dislikes.indexOf(userId);
  if (index > -1) {
    comment.dislikes.splice(index, 1);
  } else {
    return res.status(400).json({ message: "User has not disliked this comment" });
  }

  await post.save();
  res.status(200).json(post);
}));


/**
 * Get users who liked a comment
 */
router.get("/:postId/comments/:commentId/user-L", asyncHandler(async (req, res) => {
  const { postId, commentId } = req.params;

  // Populate likes for the specific comment directly
  const post = await posts.findById(postId).populate({
    path: 'comments.likes',  // Correctly point to the nested likes
    select: 'firstName lastName username profilepicture'
  });

  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  // Retrieve the specific comment
  const comment = post.comments.id(commentId);
  if (!comment) {
    return res.status(404).json({ message: "Comment not found" });
  }

  // Response with likes detail
  return res.status(200).json({likes: comment.likes});
}));

/**
 * Get users who disliked a comment
 */
router.get("/:postId/comments/:commentId/user-D", asyncHandler(async (req, res) => {
  const { postId, commentId } = req.params;

  const post = await posts.findById(postId).populate({
    path: 'comments.dislikes',  // Correctly point to the nested dislikes
    select: 'firstName lastName username profilepicture'
  });

  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  const comment = post.comments.id(commentId);
  if (!comment) {
    return res.status(404).json({ message: "Comment not found" });
  }

  // Response with dislikes detail
  return res.status(200).json({dislikes: comment.dislikes});
}));




 ///////////////////////////////////// R E P L I E S /////////////////////////////////// 

/**
 * Add a reply to a comment
 * @route POST /posts/:commentId/replies
 * @method POST
 * @access Public
 */
router.post("/:commentId/replies", asyncHandler(async (req, res) => {
  const { commentId } = req.params; // Assuming commentId is sent in the request params

  const { error } = validateCreateReplie(req.body);
  if (error) {
    // Handle validation error
    res.status(400).send(error.details[0].message);
    return;
  }
  
  // Find the comment by commentId
  const post = await posts.findOne({ "comments._id": commentId });
  if (!post) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the comment within the post
  const comment = post.comments.find(comment => comment._id.toString() === commentId);
  if (!comment) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Create new reply
  const newReply = {
    userR: req.body.userR,
    content: req.body.content,
  };

  // Push the new reply to the comment's replies array
  comment.replies.push(newReply);

  // Save the updated post with the new reply
  const savedPost = await post.save();
  res.status(201).json(savedPost);
}));


/**
 * Update a reply to a comment
 * @route PUT /posts/:commentId/replies/:replyId/:userId
 * @method PUT
 * @access Public
 */
router.put("/:commentId/replies/:replyId/:userId", asyncHandler(async (req, res) => {
  const { commentId, replyId, userId } = req.params; // Extracting commentId, replyId, and userId from request parameters

  const { error } = validateUpdateReplie(req.body); // Assumed typo corrected in function name
  if (error) {
    // Handle validation error
    res.status(400).send(error.details[0].message);
    return;
  }

  // Find the post by commentId
  const post = await posts.findOne({ "comments._id": commentId });
  if (!post) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the comment within the post
  const comment = post.comments.find(c => c._id.toString() === commentId);
  if (!comment) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the reply within the comment
  const reply = comment.replies.find(r => r._id.toString() === replyId);
  if (!reply) {
    res.status(404).json({ message: "Reply not found" });
    return;
  }

  // Check if the current user is the owner of the reply
  if (reply.userR.toString() !== userId) { // Ensure both IDs are compared as strings
    res.status(403).json({ message: "Unauthorized to update this reply" });
    return;
  }

  // Update the content and timestamp of the reply if authorized
  reply.content = req.body.content;
  reply.timestamp = req.body.timestamp || Date.now();

  // Save the updated post with the modified reply
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));


/**
 * Delete a reply to a comment
 * @route DELETE /posts/:commentId/replies/:replyId/:userId
 * @method DELETE
 * @access Public
 */
router.delete("/:commentId/replies/:replyId/:userId", asyncHandler(async (req, res) => {
  const { commentId, replyId, userId } = req.params; // Including userId in the request parameters

  // Find the post by commentId
  const post = await posts.findOne({ "comments._id": commentId });
  if (!post) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the comment within the post
  const comment = post.comments.find(comment => comment._id.toString() === commentId);
  if (!comment) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the reply within the comment
  const reply = comment.replies.find(reply => reply._id.toString() === replyId);
  if (!reply) {
    res.status(404).json({ message: "Reply not found" });
    return;
  }

  // Check if the current user is the owner of the reply
  if (reply.userR.toString() !== userId) {
    res.status(403).json({ message: "Unauthorized to delete this reply" });
    return;
  }

  // Find the index of the reply within the comment and remove it
  const replyIndex = comment.replies.findIndex(reply => reply._id.toString() === replyId);
  comment.replies.splice(replyIndex, 1);

  // Save the updated post without the deleted reply
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));

/**
 * Get all replies to a specific comment, including user's username and profile picture
 * @route GET /posts/:commentId/replies
 * @method GET
 * @access Public
 */
router.get("/:commentId/replies", asyncHandler(async (req, res) => {
  const { commentId } = req.params; // Extracting commentId from the request parameters

  // Find the post by commentId to access its comments, and populate user details for each reply
  const post = await posts.findOne({ "comments._id": commentId })
                           .populate({
                               path: 'comments.replies.userR',
                               select: 'username profilepicture', // Selecting username and profile picture
                               model: 'User' // Assuming 'User' is your user model
                           });

  if (!post) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the specific comment by commentId
  const comment = post.comments.find(comment => comment._id.toString() === commentId);
  if (!comment) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // If the comment does not contain any replies or user data is missing, handle accordingly
  if (!comment.replies || !comment.replies.length) {
    res.status(404).json({ message: "No replies found" });
    return;
  }

  // Prepare data including user details for each reply
  const repliesWithUserDetails = comment.replies.map(reply => {
    return {
      content: reply.content,
      timestamp: reply.timestamp,
      user: {
        username: reply.userR.username,
        profilePicture: reply.userR.profilepicture
      }
    };
  });

  // Send the detailed replies including user info
  res.status(200).json(repliesWithUserDetails);
}));


/**
 * Like a reply
 * @route POST /posts/:commentId/:replyId/like
 * @method POST
 * @access Public
 */
router.post("/:commentId/:replyId/liker", asyncHandler(async (req, res) => {
  const { commentId, replyId } = req.params; // Assuming commentId and replyId are sent in the request params

  // Find the post by postId
  const post = await posts.findOne({ "comments._id": commentId });
  if (!post) {
    res.status(404).json({ message: "Post not found" });
    return;
  }

  // Find the comment within the post
  const comment = post.comments.find(comment => comment._id.toString() === commentId);
  if (!comment) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the reply within the comment
  const reply = comment.replies.find(reply => reply._id.toString() === replyId);
  if (!reply) {
    res.status(404).json({ message: "Reply not found" });
    return;
  }

  // Increment the like count for the reply
  reply.like++;

  // Save the updated post with the incremented like count
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));


/**
 * dislike a reply
 * @route POST /posts/:commentId/:replyId/disliker
 * @method POST
 * @access Public
 */
router.post("/:commentId/:replyId/disliker", asyncHandler(async (req, res) => {
  const { commentId, replyId } = req.params; // Assuming commentId and replyId are sent in the request params

  // Find the post by postId
  const post = await posts.findOne({ "comments._id": commentId });
  if (!post) {
    res.status(404).json({ message: "Post not found" });
    return;
  }

  // Find the comment within the post
  const comment = post.comments.find(comment => comment._id.toString() === commentId);
  if (!comment) {
    res.status(404).json({ message: "Comment not found" });
    return;
  }

  // Find the reply within the comment
  const reply = comment.replies.find(reply => reply._id.toString() === replyId);
  if (!reply) {
    res.status(404).json({ message: "Reply not found" });
    return;
  }

  // Increment the like count for the reply
  reply.dislike++;

  // Save the updated post with the incremented like count
  const savedPost = await post.save();
  res.status(200).json(savedPost);
}));




///////////////////////////////////////////////////////////////////////////
// GET all posts sorted by timestamp and number of likes
router.get('/getall', async (req, res) => {
  try {
    const allPosts = await posts.find({})
  .populate('user', 'username firstName lastName profilepicture')
  .populate({
    path: 'comments',
    populate: {
      path: 'userC',
      select: 'username firstName lastName profilepicture',
      model: 'User'  // Ensure the correct model is specified
    }
  })
  .populate({
    path: 'comments.replies',
    populate: {
      path: 'userR',
      select: 'username firstName lastName profilepicture',
      model: 'User'  // Ensure the correct model is specified
    }
  })
  .sort({ timestamp: -1, likes: -1 });

    // Debug: Check if any userC or userR are null
    allPosts.forEach(post => {
      post.comments.forEach(comment => {
        if (!comment.userC) {
          console.log(`Missing userC in comment ${comment._id}`);
        }
        comment.replies.forEach(reply => {
          if (!reply.userR) {
            console.log(`Missing userR in reply ${reply._id}`);
          }
        });
      });
    });

    res.json(allPosts);
  } catch (err) {
    console.error("Error retrieving posts:", err.message);
    res.status(500).send({ message: "Error retrieving posts.", error: err.message });
  }
});


 
  module.exports =router;

  