const express = require('express');
const mongoose = require('mongoose');
const bodyParser = require('body-parser');
const router= express.Router();
const Joi = require('joi');
const asyncHandler =require("express-async-handler");
const { Hall, validateCreateHall } = require('../../models/Cinema/hall'); 
const  {User, verifyAdmin} = require("../../models/User/user.js");
const { Card, validateCreateCard, validateUpdateCard } = require("../../models/User/card.js");


////// Hall Booking///////
router.post('/', async (req, res) => {
    // Validate the request body first
    const { error } = validateCreateHall(req.body);
    if (error) return res.status(400).send(error.details[0].message);
  
    // Create a new hall booking request
    let hall = new Hall({
      user_id: req.body.user_id,
      type: req.body.type,
      title: req.body.title,
      description: req.body.description,
      response: false, // default to false, awaiting admin approval
      pricingDetails: [] // empty initially
    });
  
    try {
      hall = await hall.save();
      res.send(hall);
    } catch (ex) {
      res.status(500).send('Error saving the hall booking: ' + ex.message);
    }
  });



  // Endpoint to accept booking request and update pricing details
router.put('/:hallId', async (req, res) => {
    const { error } = Joi.object({
      price: Joi.number().required(),
      discountDescription: Joi.string().required()
    }).validate(req.body);
  
    if (error) return res.status(400).send(error.details[0].message);
  
    try {
      const hall = await Hall.findById(req.params.hallId);
      if (!hall) return res.status(404).send('Booking not found.');
  
      // Update the booking with the price and discount description
      hall.response = true; // Mark the response as true indicating admin approval
      hall.pricingDetails.push({
        price: req.body.price,
        discountDescription: req.body.discountDescription
      });
  
      await hall.save();
      res.send(hall);
    } catch (ex) {
      res.status(500).send('Error updating the booking: ' + ex.message);
    }
  });


  // Get all halls with response = false and include user details
router.get('/all-false', async (req, res) => {
  try {
      // Filter halls where response is false and populate user details
      const halls = await Hall.find({ response: false })
                               .populate('user_id', 'email firstName lastName');
      res.json(halls.map(hall => {
          return {
              ...hall._doc,
              user: {
                  email: hall.user_id.email,
                  firstName: hall.user_id.firstName,
                  lastName: hall.user_id.lastName
              }
          };
      }));
  } catch (error) {
      res.status(500).send("Error retrieving halls: " + error);
  }
});

// Get all halls with response = true and include user details
router.get('/all-true', async (req, res) => {
  try {
      // Filter halls where response is true and populate user details
      const halls = await Hall.find({ response: true })
                               .populate('user_id', 'email firstName lastName');
      res.json(halls.map(hall => {
          return {
              ...hall._doc,
              user: {
                  email: hall.user_id.email,
                  firstName: hall.user_id.firstName,
                  lastName: hall.user_id.lastName
              }
          };
      }));
  } catch (error) {
      res.status(500).send("Error retrieving halls: " + error);
  }
});

// Get specific halls where response is true for a specific user and type
router.get('/:userId/:type', async (req, res) => {
  const { userId, type } = req.params;

  try {
      // Find halls with specific criteria
      const halls = await Hall.find({
          user_id:userId, // Assuming user_id is stored as an ObjectId in MongoDB
          type: type,
          response: true,
          booked:false
      });

      if (halls.length === 0) {
          return res.status(404).send('No halls found matching the criteria.');
      }

      res.json(halls);
  } catch (error) {
      res.status(500).send("Error retrieving halls: " + error);
  }
});

////////////// Hall Ticket/////////////

router.get('/:type', async (req, res) => {
  const { type } = req.params;

  try {
      // Find all booked halls of a specific type and populate user details
      const halls = await Hall.find({
          type: type,
          booked: true
      }).populate('user_id', 'firstName lastName email');  // Populating user details

      if (halls.length === 0) {
          return res.status(404).send('No booked halls found matching the type.');
      }

      res.json(halls);
  } catch (error) {
      res.status(500).send("Error retrieving halls: " + error);
  }
});


/////////////////////////////////////////////////////////
// Endpoint to confirm a hall booking
router.post("/:user_id/:type", asyncHandler(async (req, res) => {
  const { user_id, type } = req.params;

  // Find the user
  const user = await User.findById(user_id);
  if (!user) {
      return res.status(404).json({ message: "User not found" });
  }

  // Find the user's card
  const card = await Card.findOne({ user_id });
  if (!card) {
      return res.status(404).json({ message: "Card not found" });
  }

  // Find the hall based on user_id and type
  const hall = await Hall.findOne({ user_id, type, booked: false });
  if (!hall) {
      return res.status(404).json({ message: "Hall not found or already booked" });
  }

  // Assuming the pricing details is structured with { price, discountDescription } per your schema
  const totalPrice = hall.pricingDetails.reduce((acc, detail) => acc + detail.price, 0);
  const discount = totalPrice * 0.1; // 10% discount
  const discountedPrice = totalPrice - discount;
  const discountDescription = `10% discount applied: Originally $${totalPrice.toFixed(2)}, now $${discountedPrice.toFixed(2)}`;

  // Check card balance
  if (card.balance < discountedPrice) {
      return res.status(400).json({ message: "Insufficient card balance." });
  }

  // Deduct price from card
  card.balance -= discountedPrice;
  await card.save();

  // Update the hall as booked
  hall.booked = true;
  await hall.save();

  // Respond with booking confirmation
  res.status(201).json({
      message: "Hall booked successfully",
      hall,
      totalPrice: discountedPrice,
      discountDescription
  });
}));
  



  module.exports =router;