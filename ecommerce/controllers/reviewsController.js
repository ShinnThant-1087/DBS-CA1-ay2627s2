const reviewsModel = require("../models/reviewsModel");

module.exports.create = (req, res) => {
  const memberId = req.user.id;
  const { productId, rating, reviewText } = req.body;

  reviewsModel
    .create(memberId, productId, rating, reviewText)
    .then(() => res.status(201).json({ message: "Review created." }))
    .catch((err) => res.status(400).json({ error: err.message }));
};

module.exports.update = (req, res) => {
  const memberId = req.user.id;
  const { reviewId } = req.params;
  const { rating, reviewText } = req.body;

  reviewsModel
    .update(memberId, reviewId, rating, reviewText)
    .then(() => res.status(200).json({ message: "Review updated." }))
    .catch((err) => res.status(400).json({ error: err.message }));
};

module.exports.delete = (req, res) => {
  const memberId = req.user.id;
  const { reviewId } = req.params;

  reviewsModel
    .deleteById(memberId, reviewId)
    .then(() => res.status(200).json({ message: "Review deleted." }))
    .catch((err) => res.status(400).json({ error: err.message }));
};

module.exports.retrieveAll = (req, res) => {
  const memberId = req.user.id;

  reviewsModel
    .retrieveAll(memberId)
    .then((reviews) => res.status(200).json({ reviews }))
    .catch((err) => res.status(500).json({ error: err.message }));
};
