
const express = require('express');
const router = express.Router();
const ChatMessage= require("../../models/User/chat");

router.get('/', async (req, res) => {
  const messages = await ChatMessage.find();
  res.send(messages);
});

router.post('/', async (req, res) => {
  const { message, sender, recipient } = req.body;
  const chatMessage = new ChatMessage({ message, sender, recipient });
  await chatMessage.save();
  res.status(201).send(chatMessage);
});


module.exports = router;