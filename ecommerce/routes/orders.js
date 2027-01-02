const express = require("express");
const router = express.Router();
const saleOrdersController = require("../controllers/ordersController");
const { verifyToken, verifyAdmin } = require("../middleware/auth");

router.get(
  "/summary",
  verifyToken,
  verifyAdmin,
  saleOrdersController.getSaleOrderSummary,
);

module.exports = router;
