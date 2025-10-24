const express = require('express');
const router = express.Router();
const { User } = require("../../models/User/user.js");
router.post('/', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!password && !email) {
      return res.status(400).json({ error: 'email and password ??' });
    }
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(400).json({ error: 'this account dosent exist' });
    }
    if (user.password != password) {
      return res.status(400).json({ error: 'pass is wrong' });
    }

    res.status(200).json({ message: 'Login successful', user });
  } catch (error) {
    console.error(error); // Adding console error here
    res.status(500).json({ error: 'Server error' });
  }
});

router.post('/admin', async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!password && !email) {
      return res.status(400).json({ error: 'email and password ??' });
    }
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(400).json({ error: 'this account dosent exist' });
    }
    if (user.password != password) {
      return res.status(400).json({ error: 'pass is wrong' });
    }
    if (user.isAdmin != true) {
      return res.status(400).json({ error: 'you are not admin' });
    }

    res.status(200).json({ message: 'Login successful', user });
  } catch (error) {
    console.error(error); // Adding console error here
    res.status(500).json({ error: 'Server error' });
  }
});

module.exports = router;
