const express = require('express');
const router = express.Router();
const axios = require('axios');
const filmd = require('../../models/Cinema/films.js');
const multer = require('multer');
const path = require('path'); // Don't forget to import path module
const  {User, verifyAdmin} = require("../../models/User/user.js");
const Film= require("../../models/Cinema/films.js");
const asyncHandler = require("express-async-handler");



// Configure multer storage for photo uploads
const storage = multer.diskStorage({
  destination: function(req, file, cb) {
      cb(null, path.join(__dirname, "../images")); // Set the destination folder for uploaded images
  },
  filename: function(req, file, cb) {
      cb(null, new Date().toISOString() + file.originalname); // Set the filename for the uploaded image
  }
});

// Initialize multer with the configured storage
const upload = multer({ storage });

router.get('/:id', async (req, res) => {
  try {
    // Search for the user by ID
    const user = await User.findById(req.params.id);
    
    // If user not found, return 404
    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    // Check if the user is an admin
    if (!user.isAdmin) {
      return res.status(403).json({ message: "User is not an admin" });
    }

    // If the user is an admin, send the request to fetch films
    const options = {
      method: 'GET',
      url: 'https://imdb-top-100-movies.p.rapidapi.com/',
      headers: {
        'X-RapidAPI-Key': '626a8d932fmsha3053d21ec1f47bp128d8djsn053a421c811f',
        'X-RapidAPI-Host': 'imdb-top-100-movies.p.rapidapi.com'
      }
    };

    const response = await axios.request(options);
    console.log(response.data);

    const films = [];

    for (const film of response.data) {
      const { rank, title, thumbnail, rating, id, year, image, big_image, description, trailer, trailer_embed_link, trailer_youtube_id, genre, director, writers, imdbid, imdb_link } = film;

      const newFilm = new Film({
        rank,
        title,
        thumbnail,
        rating,
        id,
        year,
        image,
        big_image,
        description,
        trailer,
        trailer_embed_link,
        trailer_youtube_id,
        genre,
        director,
        writers,
        imdbid,
        imdb_link
      });

      const savedFilm = await newFilm.save();
      films.push(savedFilm);
    }

    res.status(200).json(films);
  } catch (error) {
    console.error(error);
    res.status(500).send('Error occurred while fetching or saving data');
  }
});



/**
 * @desc   Get all films
 * @route  GET /films
 * @method GET
 * @access private
 */
router.get("/", asyncHandler(async (req, res) => {
 const films = await Film.find(); // Select both _id and title fields
  res.status(200).json(films);
}));



module.exports = router;
