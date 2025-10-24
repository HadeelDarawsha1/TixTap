const express = require('express');
const router = express.Router();
const { User } = require("../../models/User/user.js");
const asyncHandler = require("express-async-handler");
const multer = require('multer');
const path = require('path');

router.post('/', async (req, res) => {
  try {
    const { firstName, lastName, username, email, password } = req.body;

    if (!username || !email || !password) {
      return res.status(400).json({ error: 'username, email, and password are required' });
    }
    if (username.toLowerCase().includes('admin')) {
      return res.status(400).json({ error: 'username cannot contain the word "admin"' });
    }
    if (password.length < 6) {
      return res.status(400).json({ error: 'password must be at least 6 characters' });
    }

    const existingUser = await User.findOne({ $or: [{ username }, { email }] });
    if (existingUser) {
      return res.status(400).json({ error: 'username or email already in use' });
    }

    const newUser = new User({
      firstName,
      lastName,
      email,
      username,
      password,
      isAdmin: false,
      profilepicture: 'default.jpg',
      gender: '',
    });
    await newUser.save();
    console.log('User saved successfully:', newUser); // Add this log statement
    res.status(200).json({ message: 'user registered successfully', user: newUser });
  } catch (error) {
    console.error('Error occurred during user registration:', error); // Add this log statement
    res.status(500).json({ error: 'Server error' });
  }
});


const storage = multer.diskStorage({
  destination: function(req, file, cb) {
      cb(null, path.join(__dirname, "images")); // Set the destination folder for uploaded images
  },
  filename: function(req, file, cb) {
      cb(null, new Date().toISOString() + file.originalname); // Set the filename for the uploaded image
  }
});

// Initialize multer with the configured storage
const upload = multer({ storage });


/**
 * @desc   update user with photo
 * @route /api/auth/:id
 * @method PUT
 * @access private
 */
router.put("/:id", upload.single('profilepicture'), asyncHandler(async(req, res) => {

  //  const { error } = validateUpdateUser(req.body);
    const updatedData = {};

    // Update photo if uploaded, otherwise keep the existing one
    if (req.file) {
        updatedData.profilepicture = req.file.filename;
    }

    const updatedUser = await User.findByIdAndUpdate(req.params.id, { $set: { ...req.body, ...updatedData } }, { new: true }).select("-password");
    res.status(200).json(updatedUser);
}));


module.exports = router;
