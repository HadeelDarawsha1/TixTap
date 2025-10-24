const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
const Joi = require('joi');
const mongoose = require('mongoose');

const { Card, validateCreateCard, validateUpdateCard } = require("../../models/User/card.js");
const { User, verifyAdmin } = require("../../models/User/user.js");
const { Creditex,validateCreateCreditex,validateUpdateCreditex } = require("../../models/User/creditex.js");




//Confirm Card
router.post('/confirm', async (req, res) => {
    const { card_number, cvv } = req.body;
    try {
        const card = await Card.findOne({ card_number, cvv });
        if (!card) {
            return res.status(404).send('Card details are incorrect.');
        }
        res.send('Card successfully confirmed and added to the database.');
    } catch (ex) {
        console.error(ex);
        res.status(500).send(`Something went wrong while confirming the card: ${ex.message}`);
    }
});


// Cancel Card(Delete)
router.delete('/cancel', async (req, res) => {
    const { card_number, cvv } = req.body;

    try {
        // Find the card with the given card number and CVV
        const card = await Card.findOne({ card_number, cvv });
        if (!card) {
            return res.status(404).send('No card found matching the provided details.');
        }

        // If the card exists, delete it
        await Card.deleteOne({ _id: card._id });
        res.send('Card successfully canceled and deleted from the database.');
    } catch (ex) {
        console.error(ex);
        res.status(500).send(`Something went wrong while trying to cancel the card: ${ex.message}`);
    }
});


// Create Card 
router.post('/:user_id', async (req, res) => {
    try {
        const user = await User.findById(req.params.user_id);
        if (!user) {
            return res.status(404).send('User not found.');
        }

        const { error }= validateCreateCard(req.params);


    if(error){
      return res.status(400).json({ message:error.details[0].message});
    }
        const cardData = { ...req.body, user_id: req.params.user_id };
        let card = new Card(cardData);
        card = await card.save();
        res.send(card);
    } catch (ex) {
        console.error(ex);
        res.status(500).send(`Something went wrong. Could not create the card:${ex.message}`);
    }
});



router.post('/transfer/:user_id', async (req, res) => {
    const { user_id } = req.params;
    const { transfer_amount } = req.body;

    if (!transfer_amount || transfer_amount <= 0) {
        return res.status(400).send('Invalid transfer amount provided.');
    }

    const session = await mongoose.startSession();
    session.startTransaction();
    try {
        // Verify user's creditex
        const creditex = await Creditex.findOne({ user_id }).session(session);
        if (!creditex || creditex.amount < transfer_amount) {
            await session.abortTransaction();
            session.endSession();
            return res.status(400).send('Insufficient creditex balance.');
        }

        // Deduct from Creditex
        creditex.amount -= transfer_amount;
        await creditex.save({ session });

        // Add to Card
        const card = await Card.findOne({ user_id }).session(session);
        if (!card) {
            await session.abortTransaction();
            session.endSession();
            return res.status(404).send('Card not found.');
        }
        card.balance += transfer_amount;
        await card.save({ session });

        // Commit the transaction
        await session.commitTransaction();
        session.endSession();
        res.send({ creditex, card });
    } catch (ex) {
        await session.abortTransaction();
        session.endSession();
        console.error(ex);
        res.status(500).send(`Error during transfer: ${ex.message}`);
    }
});



// GET request to fetch card information for a specific user
router.get('/:userId', async (req, res) => {
    try {
        const userId = req.params.userId;

        // Find card information based on user_id
        const card = await Card.findOne({ user_id: userId });
        if (!card) {
            return res.status(404).send('Card not found for the provided user ID.');
        }

        res.status(200).json(card);
    } catch (error) {
        res.status(500).send('Server error: ' + error.message);
    }
});


module.exports = router;
