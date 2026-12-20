<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>

<%@ page import="java.util.Map,java.math.BigDecimal"%>
<%@ page import="com.medifinder.dao.MedicineDAO,com.medifinder.dao.MedicineCatalogDAO"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%!
private boolean validPharmacyCsrfToken(javax.servlet.http.HttpSession session, String submitted) {
  Object expected = session.getAttribute("pharmacyCsrfToken");
  return expected instanceof String && submitted != null
      && java.security.MessageDigest.isEqual(
          ((String) expected).getBytes(java.nio.charset.StandardCharsets.UTF_8),
          submitted.getBytes(java.nio.charset.StandardCharsets.UTF_8));
}
%>
<%
if (session.getAttribute("userEmail") == null || !"PHARMACY".equals(session.getAttribute("role"))) {
  response.sendRedirect("login.jsp");
  return;
}

if (!"POST".equalsIgnoreCase(request.getMethod())) {
  response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Medicine listings must be submitted from the catalogue selection form.");
  return;
}
if (!validPharmacyCsrfToken(session, request.getParameter("_csrf"))) {
  response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid security token.");
  return;
}
String pharmacyCsrfToken = (String) session.getAttribute("pharmacyCsrfToken");

String catalogIdText = request.getParameter("catalog_id");
String price = request.getParameter("price");
String stock = request.getParameter("stock");
catalogIdText = catalogIdText == null ? "" : catalogIdText.trim();
price = price == null ? "" : price.trim();
stock = stock == null ? "" : stock.trim();
String error = null;
Integer catalogId = null;
Map<String, Object> catalogueMedicine = null;
boolean catalogueActive = false;

try {
  if (!catalogIdText.matches("[1-9][0-9]*")) {
    error = "Select a valid catalogue medicine.";
  } else {
    catalogId = Integer.valueOf(catalogIdText);
    catalogueMedicine = new MedicineCatalogDAO().getMedicineByCatalogId(catalogId.intValue());
    catalogueActive = catalogueMedicine != null && Boolean.TRUE.equals(catalogueMedicine.get("is_active"));
    if (!catalogueActive) {
      error = "That medicine is no longer active in the catalogue. Choose an active product.";
    }
  }
} catch (NumberFormatException ex) {
  error = "Select a valid catalogue medicine.";
} catch (RuntimeException ex) {
  application.log("Could not verify selected medicine catalogue entry.", ex);
  error = "The medicine catalogue is temporarily unavailable. Please try again.";
}

BigDecimal sellingPrice = null;
Integer availableStock = null;
if (error == null) {
  if (!price.matches("[0-9]+(?:\\.[0-9]{1,2})?")) {
    error = "Enter a valid positive selling price.";
  } else {
    try {
      sellingPrice = new BigDecimal(price);
      if (sellingPrice.compareTo(BigDecimal.ZERO) <= 0) {
        error = "Enter a valid positive selling price.";
      }
    } catch (NumberFormatException ex) {
      error = "Enter a valid positive selling price.";
    }
  }
  if (error == null) {
    if (!stock.matches("[0-9]+")) {
      error = "Stock must be a non-negative whole number.";
    } else {
      try {
        availableStock = Integer.valueOf(stock);
      } catch (NumberFormatException ex) {
        error = "Stock must be a non-negative whole number.";
      }
    }
  }
}

if (error == null) {
  try {
    String pharmacyEmail = String.valueOf(session.getAttribute("userEmail"));
    String pharmacyName = String.valueOf(session.getAttribute("userName"));
    boolean added = new MedicineDAO().addCatalogueMedicineListing(
        catalogId.intValue(), pharmacyEmail, pharmacyName, sellingPrice, availableStock.intValue());
    if (added) {
      response.sendRedirect("pharmacy_dashboard.jsp?listing=added");
      return;
    }
    error = "This medicine is inactive or is already listed by your pharmacy.";
  } catch (RuntimeException ex) {
    application.log("Could not add pharmacy catalogue listing.", ex);
    error = "The medicine could not be added. Please try again.";
  }
}

request.setAttribute("error", error);
request.setAttribute("catalogueMedicine", catalogueMedicine);
request.setAttribute("catalogueActive", Boolean.valueOf(catalogueActive));
request.setAttribute("pharmacyCsrfToken", pharmacyCsrfToken);
request.setAttribute("catalogId", catalogId);
request.setAttribute("medicineFormPrice", price);
request.setAttribute("medicineFormStock", stock);
%>
<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Add Medicine</title>

  <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Spectral:ital,wght@0,400;0,600;1,600&display=swap" rel="stylesheet" />

  <script src="https://cdn.tailwindcss.com"></script>
  <script>
    tailwind.config = {
      theme: {
        extend: {
          colors: {
            ink: "#2b1f1b",
            fog: "#fff7ed",
            mint: "#f97316",
            teal: "#f59e0b",
            coral: "#fb7185",
          },
          boxShadow: {
            soft: "0 20px 60px -30px rgba(15, 23, 42, 0.45)",
          },
        },
      },
    };
  </script>

  <style>
    :root {
      --bg-gradient: radial-gradient(800px circle at 5% 10%, rgba(245, 158, 11, 0.2), transparent 40%),
        radial-gradient(700px circle at 95% 0%, rgba(251, 113, 133, 0.2), transparent 40%),
        linear-gradient(180deg, #fff7ed 0%, #f8fafc 100%);
    }

    body {
      font-family: "Space Grotesk", system-ui, -apple-system, sans-serif;
      background: #fff7ed;
      color: #2b1f1b;
      min-height: 100vh;
    }

    .glass {
      background: rgba(255, 255, 255, 0.75);
      backdrop-filter: blur(14px);
      border: 1px solid rgba(255, 255, 255, 0.7);
    }
  </style>
</head>

<body class="text-ink">
  <div class="min-h-screen flex flex-col">
    <jsp:include page="/includes/navbar.jsp">
      <jsp:param name="active" value="addmedicine" />
    </jsp:include>

    <main class="flex-1">
      <section class="relative overflow-hidden px-4 py-12 sm:px-6 sm:py-16" style="background: var(--bg-gradient)">
        <div class="absolute right-20 top-16 h-72 w-72 rounded-full bg-teal/20 blur-3xl"></div>
        <div class="absolute -bottom-8 left-0 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>

        <div class="mx-auto flex min-h-[70vh] max-w-6xl items-center justify-center">
          <div class="glass w-full max-w-lg rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="text-center">
              <div class="mx-auto grid h-14 w-14 place-items-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 text-base font-bold text-white shadow-md">
                MF
              </div>
              <h1 class="mt-5 text-3xl font-bold text-ink sm:text-4xl">Add Medicine</h1>
              <p class="mt-3 text-sm text-slate-600 sm:text-base">Publish a medicine listing for your pharmacy</p>
            </div>

            <form id="addMedicineForm" method="post" action="add_medicine.jsp" data-catalog-active="<c:out value='${catalogueActive}' />" class="mt-8 space-y-5">
              <c:if test="${not empty error}">
                <p class="rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-500">
                  <c:out value="${error}" />
                </p>
              </c:if>

              <input type="hidden" name="catalog_id" value="<c:out value='${catalogId}' />" />
              <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />
              <div class="rounded-2xl border border-orange-100 bg-orange-50/50 p-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Shared catalogue product</p>
                <c:choose>
                  <c:when test="${not empty catalogueMedicine}">
                    <h2 class="mt-2 text-xl font-bold text-ink"><c:out value="${catalogueMedicine.medicine_name}" /></h2>
                    <p class="mt-2 text-sm text-slate-600">
                      <c:if test="${not empty catalogueMedicine.brand_name}">Brand: <c:out value="${catalogueMedicine.brand_name}" /> · </c:if>
                      <c:if test="${not empty catalogueMedicine.generic_name}">Salt: <c:out value="${catalogueMedicine.generic_name}" /> · </c:if>
                      <c:if test="${not empty catalogueMedicine.manufacturer}"><c:out value="${catalogueMedicine.manufacturer}" /> · </c:if>
                      <c:if test="${not empty catalogueMedicine.strength}"><c:out value="${catalogueMedicine.strength}" /> </c:if>
                      <c:if test="${not empty catalogueMedicine.dosage_form}"><c:out value="${catalogueMedicine.dosage_form}" /> · </c:if>
                      <c:out value="${catalogueMedicine.package_description}" />
                    </p>
                    <p class="mt-2 text-sm text-slate-600"><c:out value="${catalogueMedicine.description}" /></p>
                  </c:when>
                  <c:otherwise>
                    <p class="mt-2 text-sm text-slate-600">Catalogue product details are unavailable. Return to the dashboard and choose an active medicine.</p>
                  </c:otherwise>
                </c:choose>
              </div>

              <div class="grid gap-5 sm:grid-cols-2">
                <div>
                  <label for="price" class="mb-2 block text-sm font-semibold text-ink">Your selling price (₹)</label>
                  <input id="price" name="price" type="number" min="0.01" step="0.01" value="<c:out value='${medicineFormPrice}' />" placeholder="e.g. 45.00" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                </div>

                <div>
                  <label for="stock" class="mb-2 block text-sm font-semibold text-ink">Available stock</label>
                  <input id="stock" name="stock" type="number" min="0" value="<c:out value='${medicineFormStock}' />" placeholder="Available units" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                </div>
              </div>

              <button id="addMedicineSubmitBtn" type="submit" <c:if test="${not catalogueActive or empty catalogId}">disabled</c:if> class="w-full rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl disabled:cursor-not-allowed disabled:opacity-60">
                Save Medicine
              </button>
            </form>

            <p class="mt-6 text-center text-sm text-slate-600">
              Return to
              <a href="pharmacy_dashboard.jsp" class="font-semibold text-orange-600 transition hover:text-orange-700">Pharmacy Dashboard</a>
            </p>
          </div>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <script>
    (function () {
      const form = document.getElementById("addMedicineForm");
      const priceInput = document.getElementById("price");
      const stockInput = document.getElementById("stock");
      const submitButton = document.getElementById("addMedicineSubmitBtn");

      function updateSubmitState() {
        submitButton.disabled =
          form.dataset.catalogActive !== "true" ||
          !document.querySelector('input[name="catalog_id"]').value ||
          priceInput.value.trim() === "" ||
          stockInput.value.trim() === "";
      }

      priceInput.addEventListener("input", updateSubmitState);
      stockInput.addEventListener("input", updateSubmitState);
      form.addEventListener("submit", updateSubmitState);
      updateSubmitState();
    })();
  </script>
</body>

</html>
