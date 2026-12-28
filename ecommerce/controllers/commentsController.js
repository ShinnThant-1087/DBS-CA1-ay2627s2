const commentsModel = require("../models/commentsModel");

module.exports.create = (req, res) => {
  const memberId = req.user.id;
  const { reviewId, ogCommentId, commentText } = req.body;

  commentsModel
    .create(reviewId, memberId, ogCommentId || null, commentText)
    .then(() => res.status(201).json({ message: "Comment created." }))
    .catch((err) => res.status(400).json({ error: err.message }));
};

module.exports.retrieveByReview = (req, res) => {
  const { reviewId } = req.params;

  commentsModel
    .retrieveByReview(reviewId)
    .then((comments) => res.status(200).json({ comments }))
    .catch((err) => res.status(500).json({ error: err.message }));
};

module.exports.delete = (req, res) => {
  const memberId = req.user.id;
  const { commentId } = req.params;

  commentsModel
    .deleteById(memberId, commentId)
    .then(() => res.status(200).json({ message: "Comment deleted." }))
    .catch((err) => res.status(400).json({ error: err.message }));
};
