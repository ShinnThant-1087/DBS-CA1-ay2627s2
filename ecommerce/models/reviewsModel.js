const { query } = require("../config/database");

module.exports.create = function create(
  memberId,
  productId,
  rating,
  reviewText,
) {
  const sql = "CALL create_review($1, $2, $3, $4)";
  return query(sql, [memberId, productId, rating, reviewText]);
};

module.exports.update = function update(
  memberId,
  reviewId,
  rating,
  reviewText,
) {
  const sql = "CALL update_review($1, $2, $3, $4)";
  return query(sql, [memberId, reviewId, rating, reviewText]);
};

module.exports.deleteById = function deleteById(memberId, reviewId) {
  const sql = "CALL delete_review($1, $2)";
  return query(sql, [memberId, reviewId]);
};

module.exports.retrieveAll = function retrieveAll(memberId) {
  const sql = "SELECT * FROM get_reviews($1)";
  return query(sql, [memberId]).then((result) => result.rows);
};
