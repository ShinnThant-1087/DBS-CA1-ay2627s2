const saleOrdersModel = require("../models/ordersModel");

module.exports.getSaleOrderSummary = async (req, res) => {
  try {
    const { startDate, endDate, status, gender, productType, sortBy } =
      req.query;

    const rows = await saleOrdersModel.getSaleOrderSummary(
      startDate,
      endDate,
      status,
      gender,
      productType,
      sortBy,
    );

    return res.status(200).json({
      success: true,
      data: rows,
    });
  } catch (err) {
    console.error("Error in getSaleOrderSummary:", err);
    return res.status(500).json({
      success: false,
      message: "Server error.",
    });
  }
};
