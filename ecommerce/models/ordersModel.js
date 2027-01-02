const { query } = require("../config/database");

module.exports.getSaleOrderSummary = async (
  startDate,
  endDate,
  status,
  gender,
  productType,
  sortBy,
) => {
  const sql = `
    SELECT 
      status,
      gender,
      product_type,
      total_orders,
      total_items,
      total_revenue,
      TO_CHAR(latest_order_dt, 'YYYY-MM-DD"T"HH24:MI:SS') AS latest_order_dt 
    FROM get_sale_order_summary(
      $1::DATE,
      $2::DATE,
      $3::VARCHAR(10),
      $4::CHAR(1),
      $5::VARCHAR(50),
      $6::VARCHAR(20)
    )
  `;

  const values = [
    startDate || null,
    endDate || null,
    status || null,
    gender || null,
    productType || null,
    sortBy || "revenue_desc",
  ];

  const result = await query(sql, values);
  return result.rows;
};
