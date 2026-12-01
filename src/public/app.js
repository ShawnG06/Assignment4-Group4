"use strict";

const tokenInput = document.getElementById("api-token");
const byId = (id) => document.getElementById(id);

function formValues(form) {
  return Object.fromEntries(
    [...new FormData(form).entries()].map(([key, val]) => [
      key,
      String(val).trim(),
    ]),
  );
}

function queryString(values) {
  const query = new URLSearchParams();
  Object.entries(values).forEach(([key, val]) => {
    if (val !== "") query.set(key, val);
  });
  return query.toString();
}

async function apiRequest(path, options = {}) {
  const headers = { Accept: "application/json", ...(options.headers || {}) };
  if (options.body) headers["Content-Type"] = "application/json";
  const token = tokenInput?.value.trim();
  if (token) headers.Authorization = "Bearer " + token;

  const response = await fetch(path, { ...options, headers });
  const text = await response.text();
  let data = {};
  try {
    data = text ? JSON.parse(text) : {};
  } catch {
    data = { error: text || "The server returned an unreadable response." };
  }
  if (!response.ok) {
    throw new Error(
      data.error || data.message || "Request failed (" + response.status + ")",
    );
  }
  return data;
}

const LABELS = {
  tickersymbol: "Ticker",
  companyname: "Company",
  companyid: "Company ID",
  tradingdate: "Date",
  openingprice: "Open",
  closingprice: "Close",
  dailymax: "High",
  dailymin: "Low",
  price_date: "Price date",
  fiscalyear: "Fiscal year",
  modelaccuracy: "Model accuracy",
  signeddate: "Signed date",
  analysisuuid: "Analysis ID",
  stock: "Stock details",
  summary: "Portfolio summary",
};

const MONEY_KEY = /balance|value|price|amount|revenue|cost|total|^open|^close|dailymax|dailymin/i;
const NUMERIC = /^-?\d+(\.\d+)?(e[+-]?\d+)?$/i;

function label(key) {
  if (LABELS[key]) return LABELS[key];
  const words = key.replaceAll("_", " ");
  return words.charAt(0).toUpperCase() + words.slice(1);
}

function text(value, key = "") {
  if (value === null || value === undefined || value === "") return "—";
  if (typeof value === "object") return JSON.stringify(value);
  if (/year|id$|uuid/i.test(key)) return String(value);
  if (typeof value !== "boolean" && NUMERIC.test(String(value).trim())) {
    const number = Number(value);
    if (MONEY_KEY.test(key) && !/count|percent|accuracy|quantity|shares/i.test(key)) {
      return number.toLocaleString("en-US", { style: "currency", currency: "USD" });
    }
    return number.toLocaleString("en-US", { maximumFractionDigits: 2 });
  }
  return String(value);
}

function renderDetails(container, object) {
  const grid = document.createElement("div");
  grid.className = "metric-grid";
  Object.entries(object)
    .filter(([key]) => !/id$/i.test(key))
    .forEach(([key, value]) => {
      const card = document.createElement("div");
      card.className = "metric-card";
      const name = document.createElement("span");
      name.textContent = label(key);
      const content = document.createElement("strong");
      content.textContent = text(value, key);
      card.append(name, content);
      grid.appendChild(card);
    });
  container.appendChild(grid);
}

function renderTable(container, rows) {
  if (!rows.length) {
    const empty = document.createElement("p");
    empty.className = "helper-text";
    empty.textContent = "No matching records.";
    container.appendChild(empty);
    return;
  }
  const columns = [...new Set(rows.flatMap((row) => Object.keys(row)))];
  const wrap = document.createElement("div");
  wrap.className = "table-wrap";
  const table = document.createElement("table");
  table.className = "data-table";
  const head = table.createTHead().insertRow();
  columns.forEach((column) => {
    const cell = document.createElement("th");
    cell.scope = "col";
    cell.textContent = label(column);
    head.appendChild(cell);
  });
  const body = table.createTBody();
  rows.forEach((row) => {
    const tr = body.insertRow();
    columns.forEach((column) => {
      const cell = tr.insertCell();
      cell.textContent = text(row[column], column);
    });
  });
  wrap.appendChild(table);
  container.appendChild(wrap);
}

function renderResponse(id, data) {
  const container = byId(id);
  if (!container) return;
  container.replaceChildren();
  if (data && Array.isArray(data.stocks)) {
    const count = byId("stocks-count");
    if (count) count.textContent = data.count + " matching stock(s)";
    const rows = data.stocks.map((stock) => ({ ...stock }));
    const columns = [...new Set(rows.flatMap((row) => Object.keys(row)))];
    const wrap = document.createElement("div");
    wrap.className = "table-wrap";
    const table = document.createElement("table");
    table.className = "data-table";
    const head = table.createTHead().insertRow();
    [...columns, "history"].forEach((column) => {
      const cell = document.createElement("th");
      cell.scope = "col";
      cell.textContent =
        column === "history" ? "Action" : label(column);
      head.appendChild(cell);
    });
    const body = table.createTBody();
    rows.forEach((row) => {
      const tr = body.insertRow();
      columns.forEach((column) => {
        const cell = tr.insertCell();
        cell.textContent = text(row[column], column);
      });
      const actionCell = tr.insertCell();
      const button = document.createElement("button");
      button.type = "button";
      button.className = "link-button";
      button.textContent = "View history";
      button.addEventListener("click", () => {
        byId("history-ticker").value = row.tickersymbol || "";
        showView("stock-history");
        byId("stock-history-form").requestSubmit();
      });
      actionCell.appendChild(button);
    });
    wrap.appendChild(table);
    container.appendChild(wrap);
    return;
  }
  Object.entries(data || {}).forEach(([key, value]) => {
    if (Array.isArray(value)) {
      const heading = document.createElement("h3");
      heading.textContent = label(key);
      container.appendChild(heading);
      renderTable(container, value);
    } else if (value && typeof value === "object") {
      const heading = document.createElement("h3");
      heading.textContent = label(key);
      container.appendChild(heading);
      renderDetails(container, value);
    } else {
      const line = document.createElement("p");
      line.className = "helper-text";
      line.textContent = label(key) + ": " + text(value, key);
      container.appendChild(line);
    }
  });
}

function showError(id, error) {
  const container = byId(id);
  if (!container) return;
  container.replaceChildren();
  const message = document.createElement("div");
  message.className = "error-card";
  message.setAttribute("role", "alert");
  message.textContent = error.message || String(error);
  container.appendChild(message);
}

function bindForm(formId, outputId, handler) {
  const form = byId(formId);
  if (!form) return;
  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    const button = form.querySelector('button[type="submit"]');
    if (button) button.disabled = true;
    try {
      await handler(form);
    } catch (error) {
      showError(outputId, error);
    } finally {
      if (button) button.disabled = false;
    }
  });
}

function updateSelect(id, values, labelFor) {
  const select = byId(id);
  if (!select || !Array.isArray(values)) return;
  const selected = select.value;
  const first = select.options[0];
  select.replaceChildren(first);
  values.forEach((item) => {
    const option = document.createElement("option");
    option.value = typeof item === "object" ? item.companyid : item;
    option.textContent = labelFor ? labelFor(item) : String(item);
    select.appendChild(option);
  });
  if ([...select.options].some((option) => option.value === selected))
    select.value = selected;
}

function showView(name) {
  document.querySelectorAll(".view-panel").forEach((panel) => {
    const active = panel.dataset.panel === name;
    panel.hidden = !active;
    panel.classList.toggle("active", active);
  });
  document.querySelectorAll(".nav-link").forEach((link) => {
    const active = link.dataset.view === name;
    link.classList.toggle("active", active);
    if (active) link.setAttribute("aria-current", "page");
    else link.removeAttribute("aria-current");
  });
  const title = document.querySelector('.nav-link[data-view="' + name + '"]');
  const breadcrumb = byId("current-page-name");
  if (title && breadcrumb) breadcrumb.textContent = title.textContent.trim();
  byId("sidebar")?.classList.remove("open");
  byId("menu-toggle")?.setAttribute("aria-expanded", "false");
}

document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll(".nav-link").forEach((link) => {
    link.addEventListener("click", () => showView(link.dataset.view));
  });
  byId("menu-toggle")?.addEventListener("click", () => {
    const sidebar = byId("sidebar");
    const open = sidebar.classList.toggle("open");
    byId("menu-toggle").setAttribute("aria-expanded", String(open));
  });
  document.querySelectorAll("[data-use-demo]").forEach((button) => {
    button.addEventListener("click", () => {
      document.querySelectorAll('input[name="email"]').forEach((input) => {
        input.value = button.dataset.useDemo;
      });
      showView("portfolio");
      byId("portfolio-form").requestSubmit();
    });
  });

  bindForm("stocks-form", "stocks-output", async (form) => {
    const data = await apiRequest("/stocks?" + queryString(formValues(form)));
    renderResponse("stocks-output", data);
    updateSelect("stock-sector", data.sectors);
    updateSelect("stock-exchange", data.exchanges);
  });
  bindForm("stock-history-form", "stock-history-output", async (form) => {
    const values = formValues(form);
    const data = await apiRequest(
      "/stocks/" +
        encodeURIComponent(values.ticker.toUpperCase()) +
        "?" +
        queryString({ days: values.days }),
    );
    renderResponse("stock-history-output", data);
  });
  bindForm("portfolio-form", "portfolio-output", async (form) => {
    renderResponse(
      "portfolio-output",
      await apiRequest("/portfolio?" + queryString(formValues(form))),
    );
  });
  bindForm("transactions-form", "transactions-output", async (form) => {
    renderResponse(
      "transactions-output",
      await apiRequest("/transactions?" + queryString(formValues(form))),
    );
  });
  bindForm("financials-form", "financials-output", async (form) => {
    const data = await apiRequest(
      "/financials?" + queryString(formValues(form)),
    );
    renderResponse("financials-output", data);
    updateSelect("financial-year", data.fiscal_years);
    updateSelect(
      "financial-company",
      data.companies,
      (company) => company.companyname + " (" + company.sector + ")",
    );
  });
  bindForm("analyses-form", "analyses-output", async (form) => {
    const data = await apiRequest("/analyses?" + queryString(formValues(form)));
    renderResponse("analyses-output", {
      filters: data.filters,
      count: data.count,
      analyses: data.analyses,
    });
    updateSelect("analysis-sector", data.sectors);
  });
  bindForm("trade-form", "trade-output", async (form) => {
    if (!tokenInput?.value.trim())
      throw new Error("Enter the configured API_TOKEN before placing a trade.");
    const values = formValues(form);
    if (values.price === "") delete values.price;
    const result = await apiRequest("/trades", {
      method: "POST",
      body: JSON.stringify(values),
    });
    renderResponse("trade-output", result);
    const accountQuery = queryString({ email: values.email });
    const transactionsQuery = queryString({
      email: values.email,
      ticker: "",
      type: "",
    });
    const [portfolio, transactions] = await Promise.all([
      apiRequest("/portfolio?" + accountQuery),
      apiRequest("/transactions?" + transactionsQuery),
    ]);
    renderResponse("portfolio-output", portfolio);
    renderResponse("transactions-output", transactions);
  });
  bindForm("accounts-search-form", "accounts-output", async (form) => {
    const data = await apiRequest("/accounts?" + queryString(formValues(form)));
    const output = byId("accounts-output");
    output.replaceChildren();
    renderTable(output, data.accounts || []);
    output.querySelectorAll("tbody tr").forEach((row, index) => {
      const account = data.accounts[index];
      const button = document.createElement("button");
      button.type = "button";
      button.className = "link-button";
      button.textContent = "View account";
      button.addEventListener("click", async () => {
        try {
          renderResponse(
            "account-detail-output",
            await apiRequest("/accounts/" + encodeURIComponent(account.email)),
          );
        } catch (error) {
          showError("account-detail-output", error);
        }
      });
      row.insertCell().appendChild(button);
      const header = output.querySelector("thead tr");
      if (header && !header.dataset.actionAdded) {
        const th = document.createElement("th");
        th.scope = "col";
        th.textContent = "Action";
        header.appendChild(th);
        header.dataset.actionAdded = "true";
      }
    });
  });
  bindForm("account-create-form", "account-create-output", async (form) => {
    if (!tokenInput?.value.trim())
      throw new Error(
        "Enter the configured API_TOKEN before creating an account.",
      );
    const values = formValues(form);
    const result = await apiRequest("/accounts", {
      method: "POST",
      body: JSON.stringify(values),
    });
    renderResponse("account-create-output", result);
    const accounts = await apiRequest(
      "/accounts?" + queryString({ search: values.email }),
    );
    const output = byId("accounts-output");
    output.replaceChildren();
    renderTable(output, accounts.accounts || []);
  });

  byId("stocks-form").requestSubmit();
  byId("financials-form").requestSubmit();
  byId("analyses-form").requestSubmit();
});
