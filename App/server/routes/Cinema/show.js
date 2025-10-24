const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
const path = require('path');
const { User } = require("../../models/User/user.js");
const { Show, validateCreateShow, validateUpdateShow} = require("../../models/Cinema/show.js");
const multer = require('multer');
const moment = require('moment');

// Configure multer storage for photo uploads
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, path.join(__dirname, "../../../showimages")); // Set the destination folder for uploaded images
  },
  filename: function (req, file, cb) {
    cb(null, new Date().toISOString().replace(/:/g, '-') + '-' + file.originalname); // Set the filename for the uploaded image
  }
});

// Initialize multer with the configured storage
const upload = multer({ storage });

/**
 * Create a new show
 * @route POST /api/shows
 * @method POST
 * @access Admin Only
 */
router.post("/", asyncHandler(async (req, res) => {
  console.log(req.body);
  // Validate the request body
  const { error } = validateCreateShow(req.body);
  if (error) {
    // Handle validation error
    return res.status(400).send(error.details[0].message);
  }

  // Create a new Show using the revised schema structure
  const newShow = new Show({
    film_id: req.body.film_id,
    branches: req.body.branches,  // Adjusted for the new branches structure
    show_time: req.body.show_time,
    price: req.body.price,
  });

  try {
    // Save the new show to the database
    const savedShow = await newShow.save();
    res.status(201).json(savedShow);
  } catch (err) {
    // Handle database save error
    res.status(500).json({ message: "Failed to create show", error: err.message });
  }
}));


/**
 * @desc   Add photo to the film (show)
 * @route  PUT /api/shows/:id/:showid/photo
 * @method PUT
 * @access private
 */
/*
router.put("/:id/:showid/photo", upload.single('photo'), async (req, res) => {
  // Assuming you have authentication middleware to verify the user
  try {
    // Retrieve user by ID
    const user = await User.findById(req.params.id);

    // If user not found, return 404
    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    // Check if the user is an admin
    if (!user.isAdmin) {
      return res.status(403).json({ message: "User is not an admin" });
    }

    const showId = req.params.showid;

    // Ensure file was uploaded
    if (!req.file) {
      return res.status(400).json({ message: "No file uploaded" });
    }

    // Update show with photo filename
    const updatedShow = await Show.findByIdAndUpdate(showId, { photo: req.file.filename }, { new: true });

    if (!updatedShow) {
      return res.status(404).json({ message: "Show not found" });
    }

    // Send success message
    res.status(200).json({ message: "Photo uploaded successfully", show: updatedShow });

  } catch (error) {
    console.error(error);
    res.status(500).send('Error occurred while updating show photo');
  }
});

*/


  /**
 * update Show
 * @route 
 * @method Put
 * @access 
 */

  router.put("/:showid",asyncHandler(async(req,res)=>{
    
    const { error }= validateUpdateShow(req.body);


    if(error){
      return res.status(400).json({ message:error.details[0].message});
    }
    
    const shosh = await Show.findByIdAndUpdate(req.params.showid,{
        $set: {
          
          branches: req.body.branches,  
          show_time: req.body.show_time,
          price: req.body.price,

        }
    
       },{new:true});
       res.status(200).json(shosh);
      // res.status(200).json({message:"Update Done"});
      
 
}));




/**
 * Delete Show
 * @route 
 * @method 
 * @access 
 */

router.delete("/:showid",asyncHandler(async(req,res)=>{
  
    const shosh =await Show.findById(req.params.showid);
     if (shosh) {
         await Show.findByIdAndDelete(req.params.showid);
         res.status(200).json({ message: "Show has been deleted"});
     }
     else{
         res.status(404).json({ message: "Show not found"});
     }
   
 }));
 

 /**
 * @desc   Delete all shows
 * @route  DELETE /api/shows
 * @access Private
 */
router.delete('/', asyncHandler(async (req, res) => {
  // Here, we assume you have a Shows model similar to the Branch model
  const result = await Show.deleteMany({}); // This will delete all documents in the shows collection

  if(result.deletedCount > 0) {
    res.status(200).json({ message: 'All shows have been deleted successfully.' });
  } else {
    res.status(404).json({ message: 'No shows to delete.' });
  }
}));








//////////////////////////////// get ticket info ///////////////////
 // Function to get all shows for the current week from Saturday to Friday
 const getShowsForWeek = async () => {
  // Start from the current day
  let startOfWeek = moment().startOf('day');
  
  // End of the week after the current week
  let endOfWeek = startOfWeek.clone().add(6, 'days').endOf('day').toDate(); // End on the Friday of the week after
  startOfWeek = startOfWeek.toDate();

  console.log(`Fetching shows from ${startOfWeek} to ${endOfWeek}`); // Debugging: Log the date range

  try {
    return await Show.find({
      show_time: {
        $gte: startOfWeek,
        $lte: endOfWeek
      }
    })
    .populate({
      path: 'film_id',
      select: 'title image description rating'  // Space-separated field names
    })
    .populate({
      path: 'branches.branch_id',  // Correct path according to the schema
      select: 'name'  // Assuming you just want the branch name, adjust as necessary
    })
    .sort({ show_time: 1 });
  } catch (error) {
    console.error('Error fetching shows for the week:', error);
    throw error;
  }
};


// Route to get shows categorized by day of the week
// Route to get shows categorized by day of the week
router.get('/shows-week', async (req, res) => {
  try {
    const shows = await getShowsForWeek();
    console.log("Shows fetched with populated data:", shows);

    // Dynamic generation of days for the next 13 days starting from today
    const categorizedShows = {};
    for (let i = 0; i < 14; i++) {
      const dayKey = moment().add(i, 'days').format('dddd'); // Get the day name for each of the next 13 days
      categorizedShows[dayKey] = categorizedShows[dayKey] || []; // Initialize if not already initialized
    }

    const currentDate = moment().startOf('day'); // Current date at the start of the day for comparison

    shows.forEach(show => {
      const showDay = moment(show.show_time).format('dddd'); // Determine the day of the week
      categorizedShows[showDay].push({
        _id: show._id,
        film_name: show.film_id.title, // Include film name
        branches: show.branches.map(branch => ({ // Map each branch for detailed view
          name: branch.branch_id.name, // Include branch name
          room_number: branch.room_number, // Include room number
          branch_id: branch.branch_id,
        })),
        show_time: show.show_time,
        description: show.film_id.description,
        price: show.price,
        photo: show.film_id.image,
        rating: show.film_id.rating,
        createdAt: show.createdAt,
        updatedAt: show.updatedAt
      });
    });

    // Mark days that have passed with no shows as 'passed'
    Object.keys(categorizedShows).forEach(day => {
      const dayDate = moment().day(day).startOf('day');
      if (dayDate.isBefore(currentDate, 'day') && categorizedShows[day].length === 0) {
        categorizedShows[day] = 'passed';
      }
    });

    res.json(categorizedShows);
  } catch (error) {
    console.error('Error fetching shows for the week', error);
    res.status(500).send('Server Error');
  }
});

////ratting //////
// Route to get shows categorized by day of the week
// Function to get all shows for the current week from Saturday to Friday
const getShowsForWeekR = async () => {
  let startOfWeek = moment().startOf('day'); // Start from the current day
  let endOfWeek = startOfWeek.clone().add(6, 'days').endOf('day').toDate(); // End on the Friday of the week after
  startOfWeek = startOfWeek.toDate();

  console.log(`Fetching shows from ${startOfWeek} to ${endOfWeek}`); // Debugging: Log the date range

  try {
    const shows = await Show.find({
      show_time: {
        $gte: startOfWeek,
        $lte: endOfWeek
      }
    })
    .populate({
      path: 'film_id',
      select: 'title image description rating'  // Space-separated field names
    })
    .populate({
      path: 'branches.branch_id',
      select: 'name'
    });

    // Convert rating to float and sort all fetched shows by rating of their films in descending order
    return shows.sort((a, b) => parseFloat(b.film_id.rating) - parseFloat(a.film_id.rating));
  } catch (error) {
    console.error('Error fetching shows for the week:', error);
    throw error;
  }
};

// Route to get all shows sorted by rating without categorization by days
router.get('/all-shows-sorted', async (req, res) => {
  try {
    const shows = await getShowsForWeekR();
    console.log("Shows fetched and sorted by rating:", shows);

    // Convert sorted shows into a structured response
    const structuredShows = shows.map(show => ({
      _id: show._id,
      film_name: show.film_id.title,
      branches: show.branches.map(branch => ({
        name: branch.branch_id.name,
        room_number: branch.room_number,
        branch_id: branch.branch_id._id,
      })),
      show_time: show.show_time,
      description: show.film_id.description,
      price: show.price,
      photo: show.film_id.image,
      rating: show.film_id.rating,
      createdAt: show.createdAt,
      updatedAt: show.updatedAt
    }));

    res.json(structuredShows);
  } catch (error) {
    console.error('Error fetching and sorting shows by rating', error);
    res.status(500).send('Server Error');
  }
});




module.exports = router;
