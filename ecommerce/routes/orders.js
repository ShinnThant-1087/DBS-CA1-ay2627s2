const express = require("express");
const router = express.Router();
const saleOrdersController = require("../controllers/ordersController");
const { verifyToken, verifyAdmin } = require("../middleware/jwtMiddleware");

router.get(
  "/summary",
  verifyToken,
  verifyAdmin,
  saleOrdersController.getSummary,
);

module.exports = router;
