// Basic instructions are provided to guide students.
// Students are required to implement any additional code deem necessary
// for their app to work.
document.addEventListener("DOMContentLoaded", () => {
  const token = localStorage.getItem("token");
  const role = localStorage.getItem("role");

  // Redirect non-admins away
  if (!token || parseInt(role) !== 1) {
    window.location.href = "/auth/login";
    return;
  }

  const username = localStorage.getItem("username") || "Admin";
  document.getElementById("navUsername").textContent = username;

  // Set default date range: last 6 months to today
  const today = new Date();
  const sixMonthsAgo = new Date();
  sixMonthsAgo.setMonth(today.getMonth() - 6);

  document.getElementById("endDate").value = formatDate(today);
  document.getElementById("startDate").value = formatDate(sixMonthsAgo);
});

function formatDate(date) {
  return date.toISOString().split("T")[0];
}

// =============================================================
// TODO: Implement this function to load the sales order summary
// This function should:
// 1. Read the filter values from the form
// 2. Send a GET request to the API endpoint with the filters
// 3. Display the results in the table
// 4. Update the stat cards with the summary data
// =============================================================
async function loadSummary() {
  // TODO: Students to implement this function
  const token = localStorage.getItem("token");
  const startDate = document.getElementById("startDate").value;
  const endDate = document.getElementById("endDate").value;
  const productType = document.getElementById("productCategory").value;
  const sortBy = document.getElementById("sortBy").value;
  const gender = document.getElementById("genderFilter").value;
  const status = document.getElementById("statusFilter").value;
  const msgEl = document.getElementById("message");

  if (startDate && endDate && startDate > endDate) {
    showMessage(msgEl, "Start date cannot be after end date.", "error");
    return;
  }

  msgEl.className = "message hidden";
  showLoadingRows();

  const params = new URLSearchParams();
  if (startDate) params.append("startDate", startDate);
  if (endDate) params.append("endDate", endDate);
  if (productType) params.append("productType", productType);
  if (sortBy) params.append("sortBy", sortBy);
  if (gender) params.append("gender", gender);
  if (status) params.append("status", status);

  try {
    const res = await fetch(`/api/orders/summary?${params.toString()}`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    const data = await res.json();

    if (res.ok && data.success) {
      const rows = data.data || [];
      renderTable(rows);
      updateStatCards(rows);
    } else {
      showMessage(msgEl, data.message || "Failed to load data.", "error");
      clearTable();
    }
  } catch (err) {
    showMessage(msgEl, "Server error. Please try again.", "error");
    clearTable();
  }
}

// =============================================================
// TODO: Implement this function to render the table
// This function should:
// 1. Accept an array of rows as a parameter
// 2. Loop through the rows and generate HTML table rows
// 3. Dispaly the rows in the table body
// =============================================================
function renderTable(rows) {
  // TODO: Students to implement this function
  const tbody = document.getElementById("summaryTableBody");
  const countEl = document.getElementById("resultCount");

  countEl.textContent = `${rows.length} group${rows.length !== 1 ? "s" : ""} found`;

  if (rows.length === 0) {
    tbody.innerHTML = `
      <tr>
        <td colspan="7" class="table-placeholder">
          <div class="placeholder-content">
            <div class="placeholder-icon">🔍</div>
            <p>No records match your filter criteria.</p>
          </div>
        </td>
      </tr>`;
    return;
  }

  tbody.innerHTML = rows
    .map((row) => {
      const statusClass =
        {
          COMPLETED: "status-completed",
          PACKING: "status-packing",
          CANCELLED: "status-cancelled",
        }[row.status] || "";

      const latestDate = row.latestOrderDt
        ? new Date(row.latestOrderDt).toLocaleDateString("en-SG", {
            day: "2-digit",
            month: "short",
            year: "numeric",
          })
        : "–";

      const revenue =
        row.totalRevenue !== undefined && row.totalRevenue !== null
          ? `S$${parseFloat(row.totalRevenue).toFixed(2)}`
          : "S$0.00";

      const genderLabel =
        row.gender === "M" ? "Male" : row.gender === "F" ? "Female" : "–";

      return `
        <tr>
          <td><span class="status-badge ${statusClass}">${row.status || "–"}</span></td>
          <td>${genderLabel}</td>
          <td>
            <span class="status-badge" style="background:#e8f4fd;color:#1b6ca8;">
              ${row.productType || "–"}
            </span>
          </td>
          <td>${row.totalOrders ?? 0}</td>
          <td>${row.totalItems ?? 0}</td>
          <td><strong>${revenue}</strong></td>
          <td>${latestDate}</td>
        </tr>`;
    })
    .join("");
}

// =============================================================
// TODO: Implement this function to update the stat cards
// This function should:
// 1. Accept an array of rows as a parameter
// 2. Calculate the total orders, total revenue, total customers
//    and average order value
// 3. Display the values in the stat cards
// =============================================================
function updateStatCards(rows) {
  // TODO: Students to implement this function
  const totalOrders = rows.reduce(
    (sum, r) => sum + parseInt(r.totalOrders || 0, 10),
    0,
  );
  const totalItems = rows.reduce(
    (sum, r) => sum + parseInt(r.totalItems || 0, 10),
    0,
  );
  const totalRevenue = rows.reduce(
    (sum, r) => sum + parseFloat(r.totalRevenue || 0),
    0,
  );
  const avgOrder = totalOrders > 0 ? totalRevenue / totalOrders : 0;

  document.getElementById("statTotalOrders").textContent = totalOrders;
  document.getElementById("statTotalRevenue").textContent =
    `S$${totalRevenue.toFixed(2)}`;
  document.getElementById("statTotalCustomers").textContent = totalItems;
  document.getElementById("statAvgOrder").textContent =
    `S$${avgOrder.toFixed(2)}`;
}

function showLoadingRows() {
  const tbody = document.getElementById("summaryTableBody");
  const countEl = document.getElementById("resultCount");
  countEl.textContent = "Loading...";

  tbody.innerHTML = Array(6)
    .fill(0)
    .map(
      () => `
    <tr class="loading-row">
      ${Array(7)
        .fill(0)
        .map(
          () => `
        <td><div class="loading-cell" style="width:${60 + Math.random() * 40}%"></div></td>
      `,
        )
        .join("")}
    </tr>`,
    )
    .join("");
}

function clearTable() {
  const tbody = document.getElementById("summaryTableBody");
  const countEl = document.getElementById("resultCount");
  countEl.textContent = "No data loaded";
  tbody.innerHTML = `
    <tr>
      <td colspan="10" class="table-placeholder">
        <div class="placeholder-content">
          <div class="placeholder-icon">📊</div>
          <p>Use the filters above and click <strong>Search</strong> to load data.</p>
        </div>
      </td>
    </tr>`;

  // Reset stat cards
  [
    "statTotalOrders",
    "statTotalRevenue",
    "statTotalCustomers",
    "statAvgOrder",
  ].forEach((id) => {
    document.getElementById(id).textContent = "–";
  });
}

function resetFilters() {
  const today = new Date();
  const sixMonthsAgo = new Date();
  sixMonthsAgo.setMonth(today.getMonth() - 6);

  document.getElementById("startDate").value = formatDate(sixMonthsAgo);
  document.getElementById("endDate").value = formatDate(today);
  document.getElementById("productCategory").value = "";
  document.getElementById("sortBy").value = "order_date";
  document.getElementById("genderFilter").value = "";
  document.getElementById("statusFilter").value = "";

  clearTable();
  document.getElementById("message").className = "message hidden";
}

// =============================================================
// TODO: Implement this function to export the table as CSV
// This function should:
// 1. Read the table rows from the HTML table
// 2. Convert the rows to CSV format
// 3. Trigger a file download
// =============================================================
function exportCSV() {
  // Optional: Students to implement this function
}

function showMessage(el, msg, type) {
  el.textContent = msg;
  el.className = `message ${type}`;
}

function logout() {
  localStorage.clear();
  window.location.href = "/auth/login";
}
