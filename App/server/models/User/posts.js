const mongoose = require('mongoose');
const Joi = require('joi');



const PostSchema = new mongoose.Schema({
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  content: {
    type: String,
    required: true,
    trim: true,
    maxlength: 500,
  },
  type: {
    type: String,
    required: true,
    enum: ['Question', 'Announcement', 'Discussion'], // Add more types as needed
  },
  likes: [{ // Now an array of user IDs
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
  }],
  dislikes: [{ // Now an array of user IDs
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
  }],
  isTurnedOn: {
    type: Boolean,
    default: true,
  },
  timestamp: {
    type: Date,
    default: Date.now,
  },
  comments: [{
    userC: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    content: {
      type: String,
      required: true,
    },
    likes: [{ // Changed to an array of user IDs
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    }],
    dislikes: [{ // Changed to an array of user IDs
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    }],
    timestamp: {
      type: Date,
      default: Date.now,
    },
    replies: [{
      userR: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      },
      content: {
        type: String,
        required: true,
      },
      likes: [{ // Changed to an array of user IDs
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      }],
      dislikes: [{ // Changed to an array of user IDs
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
      }],
      timestamp: {
        type: Date,
        default: Date.now,
      },
    }],
  }],
}, {
  timestamps: true,
});

const posts = mongoose.model("Posts", PostSchema);
/*
const validateUserExistence = async (userId) => {
  const user = await User.findById(userId);
  return !!user; // Returns true if user exists, false otherwise
};
*/
function validateCreatePost(obj) {
  const schema = Joi.object({
    user: Joi.string().trim().required(),
    content: Joi.string().trim().max(500).required(),
    type: Joi.string().trim().valid('Question', 'Announcement', 'Discussion').required(),
    likes: Joi.array().items(Joi.string().trim()), // Validation changed to array of strings (user IDs)
    dislikes: Joi.array().items(Joi.string().trim()), // Same as above
    isTurnedOn: Joi.boolean().default(true),
    timestamp: Joi.date().default(Date.now),
    comments: Joi.array().items(Joi.object({
      userC: Joi.string().trim().required(),
      content: Joi.string().trim().required(),
      likes: Joi.array().items(Joi.string().trim()), // Validation changed to array of strings (user IDs)
      dislikes: Joi.array().items(Joi.string().trim()), // Same as above
      timestamp: Joi.date().default(Date.now),
      replies: Joi.array().items(Joi.object({
        userR: Joi.string().trim().required(),
        content: Joi.string().trim().required(),
        likes: Joi.array().items(Joi.string().trim()), // Validation changed to array of strings (user IDs)
        dislikes: Joi.array().items(Joi.string().trim()), // Same as above
        timestamp: Joi.date().default(Date.now),
      })),
    })),
  });
  
  return schema.validate(obj);
}


function validateUpdatePost(obj) {
  const schema = Joi.object({
    content: Joi.string().trim().max(500),
   // visibility: Joi.string().trim().valid('public', 'onlyMe', 'onlyAdmins'),
    type: Joi.string().trim().valid('Question', 'Announcement', 'Discussion'),
    isTurnedOn: Joi.boolean().default(true),
    timestamp: Joi.date().default(Date.now),

  });
  
  return schema.validate(obj);
}

function validateCreateComment(comment) {
  const schema = Joi.object({
    userC: Joi.string().trim().required(),
    content: Joi.string().trim().required(),
    likes: Joi.array().items(Joi.string().trim()), // Validate user IDs for likes
    dislikes: Joi.array().items(Joi.string().trim()), // Validate user IDs for dislikes
    timestamp: Joi.date().default(Date.now).optional(),
  });

  return schema.validate(comment);
}


function validateUpdateComment(comment) {
  const schema = Joi.object({
    content: Joi.string().trim().required(),
    timestamp: Joi.date().default(Date.now).optional(),
  });

  return schema.validate(comment);
}


function validateCreateReplie(replie) {
  const schema = Joi.object({
    userR: Joi.string().trim().required(),
    content: Joi.string().trim().required(),
    timestamp: Joi.date().default(Date.now).optional(),
  });

  return schema.validate(replie);
}

function validateUpdateReplie(replie) {
  const schema = Joi.object({
    content: Joi.string().trim().required(),
    timestamp: Joi.date().default(Date.now).optional(),
  });

  return schema.validate(replie);
}






module.exports = {
  posts,
  validateCreatePost,
  validateUpdatePost,
  validateCreateComment,
  validateUpdateComment,
  validateCreateReplie,
  validateUpdateReplie
};