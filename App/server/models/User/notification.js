const mongoose = require('mongoose');
const Joi = require('joi');

// Notification Schema
const NotificationSchema = new mongoose.Schema({
  title: {
    type: String,
    required: true,
    trim: true,
  },
  description: {
    type: String,
    required: true,
    trim: true,
  },
  type: {
    type: String,
    required: true,
    enum: ['Post', 'General'],
  },
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  timestamp: {
    type: Date,
    default: Date.now,
  },
  // Fields for Post Notifications
  postId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Posts', // Ensure this matches the correct model name
    required: function() { return this.type === 'Post'; },
  },
  action: {
    type: String,
    required: function() { return this.type === 'Post'; },
  },
  actionUserId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: function() { return this.type === 'Post'; },
  },
  // Fields for General Notifications
  ticketId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Ticket',
    required: function() { return this.type === 'General'; },
  },
}, {
  timestamps: true,
});

const Notification = mongoose.model('Notification', NotificationSchema);

function validateCreateNotification(notification) {
  const schema = Joi.object({
    title: Joi.string().trim().required(),
    description: Joi.string().trim().required(),
    type: Joi.string().trim().valid('Post', 'General').required(),
    userId: Joi.string().trim().required(),
    timestamp: Joi.date().default(Date.now),
    postId: Joi.string().trim().when('type', { is: 'Post', then: Joi.required() }),
    action: Joi.string().trim().when('type', { is: 'Post', then: Joi.required() }),
    actionUserId: Joi.string().trim().when('type', { is: 'Post', then: Joi.required() }),
    ticketId: Joi.string().trim().when('type', { is: 'General', then: Joi.required() }),
  });

  return schema.validate(notification);
}

module.exports = {
  Notification,
  validateCreateNotification,
};
