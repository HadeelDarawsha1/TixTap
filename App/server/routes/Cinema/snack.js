const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
const path = require('path');
const { Snack, validateCreateSnack, validateUpdateSnack } = require("../../models/Cinema/snack.js");
const multer = require('multer');

// Configure multer storage for photo uploads
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, path.join(__dirname, "../../snackimages")); // Set the destination folder for uploaded images
  },
  filename: function (req, file, cb) {
    cb(null, new Date().toISOString().replace(/:/g, '-') + '-' + file.originalname); // Set the filename for the uploaded image
  }
});

// Initialize multer with the configured storage
const upload = multer({ storage });

/**
 * Create a new snack
 * @route POST /api/snack
 * @method POST
 * @access Public/Private based on your configuration
 */
router.post("/", upload.single('photo'), asyncHandler(async (req, res) => {
  // Validate the request body
  const { error } = validateCreateSnack(req.body);
  if (error) {
    return res.status(400).send(error.details[0].message);
  }

  // Create a new Snack
  const newSnack = new Snack({
    snack_name: req.body.snack_name,
    branch_id: req.body.branch_id,
    sizes: req.body.sizes, // Adjusted to handle multiple sizes
    description: req.body.description,
    photo: req.file ? req.file.filename : "logosnack.jpg"
  });

  try {
    const savedSnack = await newSnack.save();
    res.status(201).json(savedSnack);
  } catch (err) {
    res.status(500).json({ message: "Failed to add Snack", error: err.message });
  }
}));

/**
 * Update Snack photo
 * @route PUT /api/snack/:snackid/photo
 * @method PUT
 * @access Private
 */
router.put("/:snackid/photo", upload.single('photo'), async (req, res) => {
  try {
    const snackId = req.params.snackid;
    if (!req.file) {
      return res.status(400).json({ message: "No file uploaded" });
    }
    const updatedSnack = await Snack.findByIdAndUpdate(snackId, { photo: req.file.filename }, { new: true });
    if (!updatedSnack) {
      return res.status(404).json({ message: "Snack not found" });
    }
    res.status(200).json({ message: "Photo uploaded successfully", snack: updatedSnack });
  } catch (error) {
    console.error(error);
    res.status(500).send('Error occurred while updating snack photo');
  }
});

/**
 * Update Snack
 * @route PUT /api/snack/:snackid
 * @method PUT
 * @access Private
 */
router.put("/:snackid", asyncHandler(async (req, res) => {
  const { error } = validateUpdateSnack(req.body);
  if (error) {
    return res.status(400).json({ message: error.details[0].message });
  }

  const snackU = await Snack.findByIdAndUpdate(req.params.snackid, {
    $set: req.body
  }, { new: true });

  if (snackU) {
    res.status(200).json(snackU);
  } else {
    res.status(404).json({ message: "Snack not found" });
  }
}));

/**
 * Delete Snack
 * @route DELETE /api/snack/:snackid
 * @method DELETE
 * @access Private
 */
router.delete("/:snackid", asyncHandler(async (req, res) => {
  const snackD = await Snack.findByIdAndDelete(req.params.snackid);
  if (snackD) {
    res.status(200).json({ message: "Snack has been deleted" });
  } else {
    res.status(404).json({ message: "Snack not found" });
  }
}));

/**
 * Delete all snacks
 * @route DELETE /api/snacks
 * @method DELETE
 * @access Private
 */
router.delete('/', asyncHandler(async (req, res) => {
  const result = await Snack.deleteMany({});
  if (result.deletedCount > 0) {
    res.status(200).json({ message: 'All snacks have been deleted successfully.' });
  } else {
    res.status(404).json({ message: 'No snacks to delete.' });
  }
}));

///////////////////////////////////////////////////////////////////////////////

// get all Snack
router.get('/getSnack', async (req, res) => {
  const snacks = await Snack.find();
  res.send(snacks);
});



module.exports = router;
