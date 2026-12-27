const express = require("express");
const router = express.Router();
const reviewsController = require("../controllers/reviewsController");
const { verifyToken } = require("../middleware/jwtMiddleware");

router.use(verifyToken);

router.post("/", reviewsController.create);
router.get("/", reviewsController.retrieveAll);
router.put("/:reviewId", reviewsController.update);
router.delete("/:reviewId", reviewsController.delete);

module.exports = router;
