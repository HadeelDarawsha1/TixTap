const express = require('express');
const mongoose = require('mongoose');
const bodyParser = require('body-parser');
const router= express.Router();
const Joi = require('joi');
const asyncHandler =require("express-async-handler");
const { Hall, validateCreateHall } = require('../../models/Cinema/hall'); 
const  {User, verifyAdmin} = require("../../models/User/user.js");
const { Card, validateCreateCard, validateUpdateCard } = require("../../models/User/card.js");

// GET endpoint to fetch all booked halls by a specific user using query parameters
router.get('/booked-halls', async (req, res) => {
    try {
      const { userId } = req.query; // Retrieve userId from query parameters
  
      if (!userId) {
        return res.status(400).send('User ID is required.');
      }
  
      if (!mongoose.Types.ObjectId.isValid(userId)) {
        return res.status(400).send('Invalid User ID.');
      }
  
      const bookedHalls = await Hall.find({
        user_id: userId,
        booked: true
      }).populate('user_id', 'name email'); // Modify the populate method as needed for user details
  
      if (bookedHalls.length === 0) {
        return res.status(404).send('No booked halls found for this user.');
      }
  
      res.send(bookedHalls);
    } catch (error) {
      res.status(500).send('Server error: ' + error.message);
    }
  });


  router.delete('/:ticket_id', asyncHandler(async (req, res) => {
    const { ticket_id } = req.params;

    // Fetch the hall ticket with user details
    const hallTicket = await Hall.findById(ticket_id).populate('user_id');
    if (!hallTicket) {
        return res.status(404).json({ message: "Hall ticket not found" });
    }

    // Check if the ticket is within the allowed time frame for deletion (2 days)
    const createdAt = new Date(hallTicket.createdAt);
    const now = new Date();
    const diffTime = Math.abs(now - createdAt);
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    if (diffDays > 2) {
        return res.status(403).json({ message: "Ticket can only be deleted within 2 days of booking" });
    }

    // Check if pricing details are available and calculate total price
    if (!hallTicket.response || !hallTicket.pricingDetails || hallTicket.pricingDetails.length === 0) {
        return res.status(400).json({ message: "Valid pricing details not available for this hall ticket" });
    }

    const total_price = hallTicket.pricingDetails.reduce((acc, detail) => acc + detail.price, 0);

    // Fetch user's card
    const card = await Card.findOne({ user_id: hallTicket.user_id._id });
    if (!card) {
        return res.status(404).json({ message: "User's card not found" });
    }

    // Return funds to the card
    card.balance += total_price;
    await card.save();

    // Delete the hall ticket
    await Hall.findByIdAndDelete(ticket_id);

    res.json({ message: "Hall ticket deleted successfully, funds have been restored" });
}));

  
  module.exports = router;