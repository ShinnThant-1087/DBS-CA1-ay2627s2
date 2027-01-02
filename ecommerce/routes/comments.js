const express = require("express");
const router = express.Router();
const commentsController = require("../controllers/commentsController");
const { verifyToken } = require("../middleware/auth");

router.use(verifyToken);

router.post("/", commentsController.create);
router.get("/review/:reviewId", commentsController.retrieveByReview);
router.delete("/:commentId", commentsController.delete);

module.exports = router;
