const { query } = require("../config/database");

module.exports.create = (reviewId, memberId, ogCommentId, commentText) =>
  query("CALL create_comment($1, $2, $3, $4)", [
    reviewId,
    memberId,
    ogCommentId,
    commentText,
  ]);

module.exports.retrieveByReview = (reviewId) =>
  query("SELECT * FROM get_comments($1)", [reviewId]).then((res) => res.rows);

module.exports.deleteById = (memberId, commentId) =>
  query("CALL delete_comment($1, $2)", [memberId, commentId]);
