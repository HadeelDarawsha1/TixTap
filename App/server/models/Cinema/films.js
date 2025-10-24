const mongoose = require('mongoose');
const Schema = mongoose.Schema;

const filmSchema = new Schema({
    rank: Number,
    title: String,
    thumbnail: String,
    rating: String,
    id: String,
    year: Number,
    image: String,
    big_image: String,
    description: String,
    trailer: String,
    trailer_embed_link: String,
    trailer_youtube_id: String,
    genre: [String],
    director: [String],
    writers: [String],
    imdbid: String,
    imdb_link: String
});

const Film = mongoose.model('film', filmSchema);

module.exports = Film;
