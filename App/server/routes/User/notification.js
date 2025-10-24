const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
const Joi = require('joi');
const mongoose = require('mongoose');
const cron = require('node-cron');

const { Notification, validateCreateNotification } = require("../../models/User/notification");
const { Post } = require("../../models/User/posts");
const { User } = require("../../models/User/user");
const { Ticket } = require("../../models/Cinema/ticket"); // Assuming there is a Ticket model
const { Show, validateCreateShow, validateUpdateShow} = require("../../models/Cinema/show.js");
const Film= require("../../models/Cinema/films.js");



/////// P O S T ///////////
// Create Notification for Post
router.post('/create/post', asyncHandler(async (req, res) => {
    const { error } = validateCreateNotification(req.body);
    if (error) return res.status(400).json({ message: error.details[0].message });

    const notificationData = { ...req.body, type: 'Post' }; // Ensure the type is 'Post'
    let notification = new Notification(notificationData);
    notification = await notification.save();
    res.status(201).json(notification);
}));

// Ensure you have the right paths and models, especially the references to User model
router.get('/user/:userId/posts', asyncHandler(async (req, res) => {
  const { userId } = req.params;

  const notifications = await Notification.find({ userId, type: 'Post' })
      .populate({
          path: 'postId',
          populate: [
              { path: 'user', select: 'firstName lastName profilepicture' },
              { path: 'likes', select: 'firstName lastName profilepicture' },
              { path: 'dislikes', select: 'firstName lastName profilepicture' },
              {
                  path: 'comments.userC',
                  select: 'firstName lastName profilepicture'
              },
              {
                  path: 'comments.likes',
                  select: 'firstName lastName profilepicture'
              },
              {
                  path: 'comments.dislikes',
                  select: 'firstName lastName profilepicture'
              },
              {
                  path: 'comments.replies.userR',
                  select: 'firstName lastName profilepicture'
              },
              {
                  path: 'comments.replies.likes',
                  select: 'firstName lastName profilepicture'
              },
              {
                  path: 'comments.replies.dislikes',
                  select: 'firstName lastName profilepicture'
              }
          ]
      })
      .populate('actionUserId', 'firstName lastName profilepicture');

  if (!notifications.length) return res.status(404).json({ message: 'No post notifications found for the provided user ID.' });

  res.status(200).json(notifications);
}));

////////////////////////////////////// //////////////////////////////////////////////


////////////////// Ticket Notification //////////////////////////////////


async function sendNotification(user, title, description, ticketId) {
    // First, check if a notification has already been sent for the same movie (ticketId) and user
    const existingNotification = await Notification.findOne({
        userId: user._id,
        ticketId: ticketId,
        title: title,  // Optional: check title to make sure it's the same notification type
    });
  
    // If a notification already exists, do not send a new one
    if (existingNotification) {
        console.log("Notification already sent for user:", user._id, "and ticket:", ticketId);
        return; // Stop the function if notification already exists
    }
  
    // Create a new notification if none exists
    const newNotification = new Notification({
        userId: user._id,
        title,
        description,
        type: 'General',
        ticketId: ticketId,
        timestamp: new Date()
    });
  
    try {
        await newNotification.save();
        console.log("Notification sent to user:", user._id);
    } catch (error) {
        console.error("Error saving notification:", error.message);
        throw new Error("Failed to save notification");
    }
  }
  
  
   // Function to send notifications based on scheduled show times
  async function sendScheduledNotifications() {
    const now = new Date();
    console.log("Checking for shows from:", now);
    const oneHourLater = new Date(now.getTime() + 60 * 60 * 1000);
    const twentyFourHoursLater = new Date(now.getTime() + 24 * 60 * 60 * 1000);
  
    const upcomingShows = await Show.find({
      show_time: {
        $gte: now,
        $lte: twentyFourHoursLater
      }
    });
  
    console.log("Found upcoming shows:", upcomingShows.length);
  
    for (const show of upcomingShows) {
      const showTime = new Date(show.show_time);
      const timeDiff = showTime.getTime() - now.getTime();
      const tickets = await Ticket.find({ show_id: show._id }).populate('user_id');
  
      console.log(`Processing show at ${showTime} with ${tickets.length} tickets`);
      
      for (const ticket of tickets) {
        /*
        if (timeDiff <= 60 * 60 * 1000 && timeDiff > 0) {
          console.log("Sending 1-hour notification to user", ticket.user_id._id);
          await sendNotification(ticket.user_id, 'Your movie starts in less than an hour!', `Reminder: Your movie starts soon!`, ticket._id);
        }
          */
          
        if (timeDiff <= 24 * 60 * 60 * 1000 && timeDiff > 0) {
          console.log("Sending 24-hour notification to user", ticket.user_id._id);
          await sendNotification(ticket.user_id, 'Your movie is tomorrow!', `Reminder: Your movie starts in less than 24 hours!`, ticket._id);
        }
      }
    }
  }
  
  // Schedule notifications to be sent every minute
  cron.schedule('*/1 * * * *', async () => {
    console.log('Running a task every minute');
    await sendScheduledNotifications();
  });
  
  // API Route to manually trigger notification sending
  router.get('/schedule-notifications', asyncHandler(async (req, res) => {
    await sendScheduledNotifications();
    res.status(200).json({ message: 'Notifications scheduled successfully.' });
  }));
  


// Route to fetch all notifications and details for a given user ID
// Route to fetch all General notifications and details for a given user ID
router.get('/user-notifications/:userId', asyncHandler(async (req, res) => {
  const { userId } = req.params;

  // Fetch all General notifications for the user
  const notifications = await Notification.find({ userId, type: 'General' }).populate({
      path: 'ticketId',
      populate: {
          path: 'show_id',
          populate: {
              path: 'film_id',
              model: 'film' // Ensure the Film model is referenced correctly
          }
      }
  });

  if (!notifications.length) {
      return res.status(404).json({ message: "No General notifications found for this user" });
  }

  // Construct detailed information for each notification
  const results = notifications.map(notification => {
      const ticket = notification.ticketId;
      const show = ticket ? ticket.show_id : null;
      const film = show ? show.film_id : null;

      return {
          notification: {
              title: notification.title,
              description: notification.description,
              timestamp: notification.timestamp,
          },
          ticket: ticket ? {
              price: ticket.price,
              discountDescription: ticket.discountDescription,
              seatNumbers: ticket.seat_numbers.map(seat => ({
                  seatNumber: seat.seatNumber,
                  isBooked: seat.isBooked
              })),
              showTime: show.show_time,
              roomNumber: show.branches.map(branch => branch.room_number)
          } : {},
          film: film ? {
              title: film.title,             
              image: film.image,
              
              
          } : {}
      };
  });

  res.status(200).json(results);
}));


module.exports = router;
