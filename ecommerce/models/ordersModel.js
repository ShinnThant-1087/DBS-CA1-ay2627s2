const { query } = require("../database");

module.exports.getSummary = (startDate, endDate, status) =>
  query("SELECT * FROM get_sale_order_summary($1, $2, $3)", [
    startDate || null,
    endDate || null,
    status || null,
  ]).then((res) => res.rows);
