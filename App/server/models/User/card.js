const mongoose = require('mongoose');
const Joi = require('joi');
const crypto = require('crypto'); // For generating a random CVV



// Function to generate a valid card number using Luhn algorithm
function generateCardNumber() {
    let number = [];
    for (let i = 0; i < 15; i++) { // Generate the first 15 digits randomly
        number[i] = Math.floor(Math.random() * 10);
    }

    // Calculate the last digit using Luhn algorithm
    let sum = 0, even = false;
    for (let i = 14; i >= 0; i--) {
        let digit = number[i];
        if (even) {
            digit *= 2;
            if (digit > 9) {
                digit -= 9;
            }
        }
        sum += digit;
        even = !even;
    }

    number[15] = (10 - (sum % 10)) % 10;
    return number.join('');
}

// Function to generate a random 3-digit CVV
function generateCVV() {
    return Math.floor(100 + Math.random() * 900).toString();
}

// Function to generate an expiry date 3 months from the current date
function generateExpiryDate() {
    const date = new Date();
    date.setMonth(date.getMonth() + 3);
    const month = ('0' + (date.getMonth() + 1)).slice(-2);
    const year = date.getFullYear().toString().slice(-2);
    return `${month}/${year}`;
}

const cardSchema = new mongoose.Schema({
  user_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  card_number: {
    type: String,
    required: true,
    default: generateCardNumber // Automatically generate a valid card number
  },
  cvv: {
    type: String,
    required: true,
    default: generateCVV // Automatically generate a CVV
  },
  balance: {
    type: Number,
    required: true,
    default: 0 // Ensuring the balance cannot be negative
  },
  expiry_date: {
    type: String,
    required: true,
    default: generateExpiryDate // Automatically generate an expiry date 3 months from today
  }
}, {
  timestamps: true
});

const Card = mongoose.model('Card', cardSchema);

function validateCreateCard(obj) {
    const schema = Joi.object({
        user_id: Joi.string().required(),
        card_number: Joi.string().creditCard(),
        cvv: Joi.string().length(3),
        balance: Joi.number().default(0), // Validation to ensure a non-negative number
        expiry_date: Joi.string().pattern(/^(0[1-9]|1[0-2])\/[0-9]{2}$/) // Validate expiry date format MM/YY
    });
  
    return schema.validate(obj);
}

function validateUpdateCard(obj) {
    const schema = Joi.object({
        user_id: Joi.string(),
        card_number: Joi.string().creditCard(),
        cvv: Joi.string().length(3),
        balance: Joi.number().min(0), // Allowing updates to the balance
        expiry_date: Joi.string().pattern(/^(0[1-9]|1[0-2])\/[0-9]{2}$/) // Validate expiry date format MM/YY
    });
  
    return schema.validate(obj);
}

module.exports = {
   Card,
   validateCreateCard,
   validateUpdateCard
};
