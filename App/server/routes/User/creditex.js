const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
const Joi = require('joi');

const { Card, validateCreateCard, validateUpdateCard } = require("../../models/User/card.js");
const { User, verifyAdmin } = require("../../models/User/user.js");
const { Creditex,validateCreateCreditex,validateUpdateCreditex } = require("../../models/User/creditex.js");


router.post('/:user_id', async (req, res) => {
    try {
        const user = await User.findById(req.params.user_id);
        if (!user) {
            return res.status(404).send('User not found.');
        }
        const { error }= validateCreateCreditex(req.params);


    if(error){
      return res.status(400).json({ message:error.details[0].message});
    }
        const creditexData = { ...req.body, user_id: req.params.user_id };
        let creditex = new Creditex(creditexData);
        creditex = await creditex.save();
        res.send(creditex);
    } catch (ex) {
        console.error(ex);
        res.status(500).send(`Something went wrong. Could not create the card:${ex.message}`);
    }
});


router.put('/amount/:user_id', async (req, res) => {
    const { user_id } = req.params;
    const { add_amount, password } = req.body;

    if (!password) {
        return res.status(400).send('Password is required.');
    }

    try {
        // Verify if the user exists and retrieve the password
        const user = await User.findById(user_id);
        if (!user) {
            return res.status(404).send('User not found.');
        }

        // Check if the provided password matches the stored password
        if (password !== user.password) {
            return res.status(401).send('Invalid password.');
        }

        // Validate the amount to add
        const { error } = validateUpdateCreditex({ amount: add_amount });
        if (error) {
            return res.status(400).json({ message: error.details[0].message });
        }

        // Find the credit entry by user_id
        const credit = await Creditex.findOne({ user_id });
        if (!credit) {
            return res.status(404).send('No credit found for this user.');
        }

        // Update the credit amount
        credit.amount += add_amount;
        await credit.save();
        res.send(credit);
    } catch (ex) {
        console.error(ex);
        res.status(500).send(`Error updating the credit: ${ex.message}`);
    }
});



module.exports = router;



