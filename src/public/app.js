"use strict";

const API_BASE = "";
const tokenInput = document.getElementById("apiToken");

async function apiRequest(path, options = {}) {
  const headers = {
    Accept: "application/json",
    ...(options.body ? { "Content-Type": "application/json" } : {}),
    ...(options.headers || {}),
  };

  const token = tokenInput?.value.trim();
  if (token) headers.Authorization = `Bearer ${token}`;

  const response = await fetch(`${API_BASE}${path}`, { ...options, headers });
  const text = await response.text();

  let data;
  try {
    data = text ? JSON.parse(text) : {};
  } catch {
    data = { message: text };
  }

  if (!response.ok) {
    throw new Error(
      data.error || data.message || `Request failed (${response.status})`,
    );
  }

  return data;
}

function showResult(elementId, data) {
  const element = document.getElementById(elementId);
  if (!element) return;

  element.replaceChildren();
  const pre = document.createElement("pre");
  pre.textContent = JSON.stringify(data, null, 2);
  element.appendChild(pre);
}

function showMessage(elementId, message, isError = false) {
  const element = document.getElementById(elementId);
  if (!element) return;

  element.textContent = message;
  element.classList.toggle("error", isError);
}

function value(form, name, fallback = "") {
  return new FormData(form).get(name)?.toString().trim() || fallback;
}

function numberValue(form, name, fallback = 0) {
  const parsed = Number(value(form, name, String(fallback)));
  return Number.isFinite(parsed) ? parsed : fallback;
}

function handleForm(formId, onSubmit) {
  const form = document.getElementById(formId);
  if (!form) return;

  form.addEventListener("submit", async (event) => {
    event.preventDefault();

    try {
      await onSubmit(form);
    } catch (error) {
      const outputId = form.dataset.output;
      if (outputId) showMessage(outputId, error.message, true);
      else window.alert(error.message);
    }
  });
}

document.addEventListener("DOMContentLoaded", () => {
  handleForm("stockSearchForm", async (form) => {
    const ticker = value(form, "ticker").toUpperCase();
    if (!ticker) throw new Error("Enter a stock ticker.");

    const result = await apiRequest(`/stocks/${encodeURIComponent(ticker)}`);
    showResult("stockResults", result);
  });

  handleForm("priceHistoryForm", async (form) => {
    const ticker = value(form, "ticker").toUpperCase();
    const days = numberValue(form, "days", 30);
    if (!ticker) throw new Error("Enter a stock ticker.");

    const result = await apiRequest(
      `/stocks/${encodeURIComponent(ticker)}?days=${encodeURIComponent(days)}`,
    );
    showResult("historyResults", result);
  });

  handleForm("portfolioForm", async () => {
    const result = await apiRequest("/portfolio");
    showResult("portfolioResults", result);
  });

  handleForm("transactionsForm", async () => {
    const result = await apiRequest("/transactions");
    showResult("transactionsResults", result);
  });

  handleForm("financialsForm", async (form) => {
    const ticker = value(form, "ticker").toUpperCase();
    if (!ticker) throw new Error("Enter a stock ticker.");

    const result = await apiRequest(
      `/financials/${encodeURIComponent(ticker)}`,
    );
    showResult("financialsResults", result);
  });

  handleForm("analysesForm", async () => {
    const result = await apiRequest("/analyses");
    showResult("analysesResults", result);
  });

  handleForm("tradeForm", async (form) => {
    if (!tokenInput?.value.trim()) {
      throw new Error("Enter your API token before placing a trade.");
    }

    const trade = {
      ticker: value(form, "ticker").toUpperCase(),
      side: value(form, "side"),
      quantity: numberValue(form, "quantity"),
      price: numberValue(form, "price"),
    };

    if (!trade.ticker) throw new Error("Enter a stock ticker.");
    if (!trade.side) throw new Error("Choose buy or sell.");
    if (trade.quantity <= 0)
      throw new Error("Quantity must be greater than zero.");
    if (trade.price <= 0) throw new Error("Price must be greater than zero.");

    const result = await apiRequest("/trades", {
      method: "POST",
      body: JSON.stringify(trade),
    });

    showResult("tradeResults", result);

    // Refresh the portfolio and transaction history after the trade.
    const [portfolio, transactions] = await Promise.all([
      apiRequest("/portfolio"),
      apiRequest("/transactions"),
    ]);

    showResult("portfolioResults", portfolio);
    showResult("transactionsResults", transactions);
  });

  handleForm("accountForm", async (form) => {
    if (!tokenInput?.value.trim()) {
      throw new Error("Enter your API token before creating an account.");
    }

    const account = {
      name: value(form, "name"),
      account_type: value(form, "account_type"),
    };

    if (!account.name) throw new Error("Enter an account name.");

    const result = await apiRequest("/accounts", {
      method: "POST",
      body: JSON.stringify(account),
    });

    showResult("accountResults", result);
  });

  const loadAccountsButton = document.getElementById("loadAccounts");
  loadAccountsButton?.addEventListener("click", async () => {
    try {
      const result = await apiRequest("/accounts");
      showResult("accountResults", result);
    } catch (error) {
      showMessage("accountResults", error.message, true);
    }
  });
});
