-- 1. Getting first 5 comments from collection “comments” with the following fields (No null fields are allowed)
db.comments.aggregate([
 {
    $match: {
      email: { $ne: null },
      text:  { $ne: null },
      movie_id: { $ne: null }
    }
  },

 {
    $lookup: {
      from: "movies",
      localField: "movie_id",
      foreignField: "_id",
      as: "movie"
    }
  },
  { $unwind: "$movie" },

 {
    $lookup: {
      from: "users",
      localField: "email",
      foreignField: "email",
      as: "user"
    }
  },
  { $unwind: "$user" },

 {
    $match: {
      "movie.title":   { $ne: null },
      "user.password": { $ne: null }
    }
  },

    { $sort: { _id: 1 } },
  { $limit: 5 },

  {
    $project: {
      _id: 0,
      commenterEmail: "$email",
      commentText:    "$text",
      movieTitle:     "$movie.title",
      commenterPassword: "$user.password"
    }
  }
]);


--  Solution of the query #2 from HW #19 based on lookup instead of $setWindowFields
db.movies.aggregate([
  {
    $match: {
      "tomatoes.viewer.rating": { $ne: null },
      $expr: { $gt: [ { $size: "$languages" }, 3 ] }
    }
  },
  {
    $lookup: {
      from: "movies",
      pipeline: [
        { $match: { "tomatoes.viewer.rating": { $ne: null } } },
        { $group: { _id: null, avgViewerRating: { $avg: "$tomatoes.viewer.rating" } } },
        { $project: { _id: 0, avgViewerRating: 1 } }
      ],
      as: "globalAvg"
    }
  },
  { $unwind: "$globalAvg" },

  {
    $match: {
      $expr: { $gt: [ "$tomatoes.viewer.rating", "$globalAvg.avgViewerRating" ] }
    }
  },

   {
    $project: {
      _id: 0,
      "Movie title": "$title",
      year: 1,
      actors: "$cast",
      "Viewer rating": "$tomatoes.viewer.rating"
    }
  }
]);

