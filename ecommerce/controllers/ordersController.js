const saleOrdersModel = require("../models/ordersModel");

module.exports.getSummary = (req, res) => {
  const { startDate, endDate, status } = req.query;

  saleOrdersModel
    .getSummary(startDate, endDate, status)
    .then((summary) => res.status(200).json({ summary }))
    .catch((err) => res.status(500).json({ error: err.message }));
};
