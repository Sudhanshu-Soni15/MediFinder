<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList,java.util.List,java.util.Map"%>
<%@ page import="com.medifinder.dao.MedicineDAO,com.medifinder.dao.OrderDAO,com.medifinder.dao.MedicineCatalogDAO"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%!
private String ensurePharmacyCsrfToken(javax.servlet.http.HttpSession session) {
  Object current = session.getAttribute("pharmacyCsrfToken");
  if (current instanceof String && !((String) current).isEmpty()) return (String) current;
  synchronized (session) {
    current = session.getAttribute("pharmacyCsrfToken");
    if (current instanceof String && !((String) current).isEmpty()) return (String) current;
    byte[] bytes = new byte[32];
    new java.security.SecureRandom().nextBytes(bytes);
    String token = java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    session.setAttribute("pharmacyCsrfToken", token);
    return token;
  }
}
private boolean validPharmacyCsrfToken(javax.servlet.http.HttpSession session, String submitted) {
  Object expected = session.getAttribute("pharmacyCsrfToken");
  return expected instanceof String && submitted != null
      && java.security.MessageDigest.isEqual(
          ((String) expected).getBytes(java.nio.charset.StandardCharsets.UTF_8),
          submitted.getBytes(java.nio.charset.StandardCharsets.UTF_8));
}
private String nextPharmacyOrderStatus(String action, String currentStatus, String deliveryType) {
  if ("accept".equals(action) && "PLACED".equals(currentStatus)) return "PREPARING";
  if ("ready".equals(action) && "PREPARING".equals(currentStatus)) return "READY";
  if ("dispatch".equals(action) && "Home Delivery".equals(deliveryType)
      && "READY".equals(currentStatus)) return "OUT FOR DELIVERY";
  if ("complete".equals(action) && "Pickup from Pharmacy".equals(deliveryType)
      && "READY".equals(currentStatus)) return "COMPLETED";
  if ("complete".equals(action) && "Home Delivery".equals(deliveryType)
      && "OUT FOR DELIVERY".equals(currentStatus)) return "COMPLETED";
  return null;
}
%>
<%
if (session.getAttribute("userEmail") == null || !"PHARMACY".equals(session.getAttribute("role"))) {
  response.sendRedirect("login.jsp");
  return;
}

String pharmacyEmail = String.valueOf(session.getAttribute("userEmail"));
MedicineDAO medicineDAO = new MedicineDAO();
OrderDAO orderDAO = new OrderDAO();
String dashboardMessage = null;
String dashboardMessageType = null;
boolean isPost = "POST".equalsIgnoreCase(request.getMethod());
boolean deleteRequest = request.getParameterMap().containsKey("deleteId");
boolean hasOrderId = request.getParameterMap().containsKey("orderId");
boolean hasOrderAction = request.getParameterMap().containsKey("orderAction");
boolean orderRequest = hasOrderId || hasOrderAction;

if ((deleteRequest || orderRequest) && !isPost) {
  response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
  return;
}
if (deleteRequest || orderRequest) {
  if (!validPharmacyCsrfToken(session, request.getParameter("_csrf"))) {
    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid security token.");
    return;
  }
  if (deleteRequest && orderRequest) {
    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Submit one pharmacy action at a time.");
    return;
  }

  if (deleteRequest) {
    String deleteId = request.getParameter("deleteId");
    if (deleteId == null || !deleteId.trim().matches("[1-9][0-9]*")) {
      response.sendRedirect("pharmacy_dashboard.jsp?operation=delete-invalid");
      return;
    }
    try {
      int medicineId = Integer.parseInt(deleteId.trim());
      boolean deleted = medicineDAO.deletePharmacyMedicine(medicineId, pharmacyEmail);
      response.sendRedirect("pharmacy_dashboard.jsp?operation=" + (deleted ? "medicine-deleted" : "delete-failed"));
    } catch (NumberFormatException ex) {
      response.sendRedirect("pharmacy_dashboard.jsp?operation=delete-invalid");
    } catch (RuntimeException ex) {
      application.log("Could not delete pharmacy medicine listing.", ex);
      response.sendRedirect("pharmacy_dashboard.jsp?operation=delete-failed");
    }
    return;
  }

  if (!hasOrderId || !hasOrderAction) {
    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Order ID and action are required.");
    return;
  }
  String orderId = request.getParameter("orderId");
  String orderAction = request.getParameter("orderAction");
  if (orderId == null || !orderId.matches("[A-Za-z0-9_-]{1,60}")) {
    response.sendRedirect("pharmacy_dashboard.jsp?operation=order-invalid");
    return;
  }

  String operationResult = "order-invalid";
  try {
    List<Map<String, Object>> ownedOrders = orderDAO.getPharmacyOrders(pharmacyEmail);
    Map<String, Object> targetOrder = null;
    for (Map<String, Object> order : ownedOrders) {
      if (orderId.equals(String.valueOf(order.get("orderId")))) {
        targetOrder = order;
        break;
      }
    }
    if (targetOrder == null) {
      operationResult = "order-not-found";
    } else {
      String currentStatus = String.valueOf(targetOrder.get("status"));
      String deliveryType = String.valueOf(targetOrder.get("deliveryType"));
      String newStatus = nextPharmacyOrderStatus(orderAction, currentStatus, deliveryType);

      if (newStatus != null) {
        boolean updated = orderDAO.updateOrderStatusIfCurrent(orderId, pharmacyEmail, currentStatus, newStatus);
        operationResult = updated ? "order-updated" : "order-stale";
      }
    }
  } catch (RuntimeException ex) {
    application.log("Could not update pharmacy order status.", ex);
    operationResult = "order-failed";
  }
  response.sendRedirect("pharmacy_dashboard.jsp?operation=" + operationResult);
  return;
}

String pharmacyCsrfToken = ensurePharmacyCsrfToken(session);
List<Map<String, Object>> catalogueMedicines = new ArrayList<Map<String, Object>>();
try {
  catalogueMedicines = new MedicineCatalogDAO().getAllActiveMedicines();
} catch (RuntimeException ex) {
  application.log("Could not load active medicine catalogue for pharmacy dashboard.", ex);
}

if ("added".equals(request.getParameter("listing"))) {
  dashboardMessage = "Medicine listing added successfully.";
  dashboardMessageType = "success";
} else if ("updated".equals(request.getParameter("listing"))) {
  dashboardMessage = "Medicine listing updated successfully.";
  dashboardMessageType = "success";
}

String operation = request.getParameter("operation");
if ("medicine-deleted".equals(operation)) {
  dashboardMessage = "Medicine deleted successfully.";
  dashboardMessageType = "success";
} else if ("delete-invalid".equals(operation)) {
  dashboardMessage = "Select a valid medicine listing to delete.";
  dashboardMessageType = "error";
} else if ("delete-failed".equals(operation)) {
  dashboardMessage = "Could not delete medicine (not found or not yours).";
  dashboardMessageType = "error";
} else if ("order-updated".equals(operation)) {
  dashboardMessage = "Order status updated successfully.";
  dashboardMessageType = "success";
} else if ("order-invalid".equals(operation)) {
  dashboardMessage = "Selected status change is not valid.";
  dashboardMessageType = "error";
} else if ("order-not-found".equals(operation)) {
  dashboardMessage = "Order not found.";
  dashboardMessageType = "error";
} else if ("order-stale".equals(operation)) {
  dashboardMessage = "This order changed. Refresh the dashboard before updating it again.";
  dashboardMessageType = "error";
} else if ("order-failed".equals(operation)) {
  dashboardMessage = "Could not update order status. Please try again.";
  dashboardMessageType = "error";
}

List<Map<String, String>> pharmacyMedicines = medicineDAO.getMedicinesByPharmacy(pharmacyEmail);
List<Map<String, Object>> pharmacyOrders = orderDAO.getPharmacyOrders(pharmacyEmail);

request.setAttribute("pharmacyMedicines", pharmacyMedicines);
request.setAttribute("pharmacyMedicineCount", Integer.valueOf(pharmacyMedicines.size()));
request.setAttribute("pharmacyOrders", pharmacyOrders);
request.setAttribute("pharmacyOrderCount", Integer.valueOf(pharmacyOrders.size()));
request.setAttribute("catalogueMedicines", catalogueMedicines);
request.setAttribute("pharmacyCsrfToken", pharmacyCsrfToken);
request.setAttribute("dashboardMessage", dashboardMessage);
request.setAttribute("dashboardMessageType", dashboardMessageType);
%>
<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Pharmacy Dashboard</title>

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
      <jsp:param name="active" value="dashboard" />
    </jsp:include>

    <main class="flex-1">
      <section class="relative overflow-hidden px-4 py-12 sm:px-6 sm:py-16 lg:py-20" style="background: var(--bg-gradient)">
        <div class="pointer-events-none absolute right-20 top-16 h-72 w-72 rounded-full bg-teal/20 blur-3xl"></div>
        <div class="pointer-events-none absolute -bottom-8 left-0 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>

        <div class="relative z-10 mx-auto max-w-6xl">
          <div class="flex flex-col gap-5 lg:flex-row lg:items-end lg:justify-between">
            <div class="max-w-3xl">
              <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">Pharmacy portal</p>
              <h1 class="mt-4 text-4xl font-bold text-ink sm:text-5xl">Welcome, <c:out value="${sessionScope.userName}" /></h1>
              <p class="mt-4 text-base text-slate-600 sm:text-lg">
                Manage your pharmacy listings and keep medicines visible to MediFinder users.
              </p>
            </div>
            <button id="openMedicineCatalogue" type="button" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
              Add Medicine
            </button>
          </div>

          <div id="medicineCatalogueModal" class="fixed inset-0 z-[100] hidden items-center justify-center overflow-y-auto overscroll-contain bg-ink/60 p-4" role="dialog" aria-modal="true" aria-labelledby="medicineCatalogueTitle">
            <div class="glass flex w-full max-w-5xl flex-col overflow-hidden rounded-3xl bg-white p-5 shadow-2xl sm:p-8" style="max-height: calc(100vh - 32px); max-height: calc(100dvh - 32px);">
              <div class="flex shrink-0 items-start justify-between gap-4">
                <div>
                  <p class="text-xs font-semibold uppercase tracking-[0.2em] text-teal">Shared Admin catalogue</p>
                  <h2 id="medicineCatalogueTitle" class="mt-2 text-2xl font-bold text-ink">Select a medicine</h2>
                  <p class="mt-2 text-sm text-slate-600">Choose a shared product, then enter your pharmacy's price and stock.</p>
                </div>
                <button id="closeMedicineCatalogue" type="button" class="rounded-xl border border-slate-200 px-3 py-2 text-sm font-semibold text-slate-600" aria-label="Close medicine catalogue">Close</button>
              </div>

              <div class="min-h-0 flex-1 overflow-y-auto overscroll-contain">
              <c:choose>
                <c:when test="${empty catalogueMedicines}">
                  <div class="mt-6 rounded-2xl border border-dashed border-slate-300 bg-slate-50 p-8 text-center text-slate-600">
                    No active catalogue medicines are available right now.
                  </div>
                </c:when>
                <c:otherwise>
                  <label for="catalogueSearch" class="mt-6 mb-2 block text-sm font-semibold text-ink">Search medicines</label>
                  <input id="catalogueSearch" type="search" placeholder="Search product, brand, ingredient or manufacturer..." class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm outline-none focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" />
                  <p id="catalogueNoMatches" class="mt-4 hidden rounded-2xl bg-slate-50 p-4 text-sm text-slate-500">No active medicines match your search.</p>

                  <div id="catalogueChoices" class="mt-4 grid gap-3 sm:grid-cols-2">
                    <c:forEach var="catalogueMedicine" items="${catalogueMedicines}">
                      <c:set var="catalogueSearchText" value="${catalogueMedicine.medicine_name} ${catalogueMedicine.generic_name} ${catalogueMedicine.brand_name} ${catalogueMedicine.manufacturer} ${catalogueMedicine.strength} ${catalogueMedicine.dosage_form} ${catalogueMedicine.package_description}" />
                      <article class="catalogue-choice rounded-2xl border border-slate-200 bg-white p-4" data-search="<c:out value='${catalogueSearchText}' />">
                        <h3 class="font-bold text-ink"><c:out value="${catalogueMedicine.medicine_name}" /></h3>
                        <p class="mt-1 text-xs text-slate-500">
                          <c:if test="${not empty catalogueMedicine.brand_name}">Brand: <c:out value="${catalogueMedicine.brand_name}" /> · </c:if>
                          <c:if test="${not empty catalogueMedicine.generic_name}">Salt: <c:out value="${catalogueMedicine.generic_name}" /></c:if>
                        </p>
                        <p class="mt-2 text-xs text-slate-600">
                          <c:if test="${not empty catalogueMedicine.manufacturer}"><c:out value="${catalogueMedicine.manufacturer}" /> · </c:if>
                          <c:if test="${not empty catalogueMedicine.strength}"><c:out value="${catalogueMedicine.strength}" /> </c:if>
                          <c:if test="${not empty catalogueMedicine.dosage_form}"><c:out value="${catalogueMedicine.dosage_form}" /> · </c:if>
                          <c:out value="${catalogueMedicine.package_description}" />
                        </p>
                        <button type="button" class="select-catalogue-medicine mt-3 rounded-xl bg-orange-50 px-4 py-2 text-sm font-semibold text-orange-700 hover:bg-orange-100"
                          data-catalog-id="<c:out value='${catalogueMedicine.catalog_id}' />"
                          data-name="<c:out value='${catalogueMedicine.medicine_name}' />"
                          data-brand="<c:out value='${catalogueMedicine.brand_name}' />"
                          data-generic="<c:out value='${catalogueMedicine.generic_name}' />"
                          data-manufacturer="<c:out value='${catalogueMedicine.manufacturer}' />"
                          data-strength="<c:out value='${catalogueMedicine.strength}' />"
                          data-dosage="<c:out value='${catalogueMedicine.dosage_form}' />"
                          data-package="<c:out value='${catalogueMedicine.package_description}' />"
                          data-category="<c:out value='${catalogueMedicine.category}' />">Select medicine</button>
                      </article>
                    </c:forEach>
                  </div>

                  <form id="catalogueListingForm" method="post" action="add_medicine.jsp" class="mt-6 rounded-2xl border border-orange-100 bg-orange-50/50 p-4 sm:p-5">
                    <input id="selectedCatalogId" type="hidden" name="catalog_id" value="" />
                    <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />
                    <h3 class="font-bold text-ink">Selected product</h3>
                    <p id="selectedMedicineName" class="mt-2 text-lg font-semibold text-slate-400">Choose a medicine above</p>
                    <p id="selectedMedicineDetails" class="mt-1 text-sm text-slate-500">Shared product details are read-only.</p>
                    <div class="mt-4 grid gap-4 sm:grid-cols-2">
                      <div>
                        <label for="listingPrice" class="mb-2 block text-sm font-semibold text-ink">Your selling price (₹)</label>
                        <input id="listingPrice" name="price" type="number" min="0.01" step="0.01" required class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm" />
                      </div>
                      <div>
                        <label for="listingStock" class="mb-2 block text-sm font-semibold text-ink">Available stock</label>
                        <input id="listingStock" name="stock" type="number" min="0" step="1" required class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm" />
                      </div>
                    </div>
                    <button id="submitCatalogueListing" type="submit" disabled class="mt-4 rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-5 py-3 text-sm font-semibold text-white shadow-md disabled:cursor-not-allowed disabled:opacity-50">Add to my inventory</button>
                  </form>
                </c:otherwise>
              </c:choose>
              </div>
            </div>
          </div>

          <section class="glass mt-10 rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="flex items-center justify-between gap-4">
              <div>
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Your catalogue</p>
                <h2 class="mt-2 text-2xl font-bold text-ink">Medicines added by this pharmacy</h2>
              </div>
              <div class="rounded-2xl bg-white/90 px-4 py-3 text-sm font-semibold text-ink shadow-sm">
                <c:out value="${pharmacyMedicineCount}" /> items
              </div>
            </div>

            <c:if test="${empty pharmacyMedicines}">
              <div class="mt-8 rounded-3xl border border-dashed border-slate-300 bg-white/80 px-6 py-16 text-center text-slate-500">
                <p class="text-lg font-medium">No medicines added yet</p>
                <p class="mt-2 text-sm">Start by listing your first medicine to appear in user search results.</p>
              </div>
            </c:if>

            <c:if test="${not empty pharmacyMedicines}">
              <div class="mt-8 grid gap-6 md:grid-cols-2 xl:grid-cols-3">
                <c:forEach var="medicine" items="${pharmacyMedicines}">
                  <c:url var="editMedicineUrl" value="/edit_medicine.jsp">
                    <c:param name="id" value="${medicine.id}" />
                  </c:url>
                  <article class="rounded-3xl border p-5 shadow-sm transition duration-200 hover:-translate-y-1 hover:shadow-xl ${medicine.stock lt 10 ? 'border-red-200 bg-red-50/80' : 'border-white/80 bg-white/90'}">
                    <div class="flex items-start justify-between gap-4">
                      <div>
                        <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Medicine</p>
                        <h3 class="mt-2 text-xl font-bold text-ink"><c:out value="${medicine.name}" /></h3>
                      </div>
                      <c:if test="${medicine.stock lt 10}">
                        <span class="rounded-full bg-red-100 px-3 py-1 text-xs font-semibold text-red-700">Low Stock</span>
                      </c:if>
                    </div>
                    <div class="mt-5 grid gap-3 sm:grid-cols-2">
                      <div class="rounded-2xl bg-slate-50 p-4">
                        <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Price</p>
                        <p class="mt-2 text-sm font-semibold text-ink">&#8377;<c:out value="${medicine.price}" /></p>
                      </div>
                      <div class="rounded-2xl bg-slate-50 p-4">
                        <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Stock</p>
                        <p class="mt-2 text-sm font-semibold text-ink"><c:out value="${medicine.stock}" /></p>
                      </div>
                    </div>
                    <div class="mt-5 grid gap-3 sm:grid-cols-2">
                      <a href="${editMedicineUrl}" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-4 py-3 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                        Edit
                      </a>
                      <form method="post" action="pharmacy_dashboard.jsp">
                        <input type="hidden" name="deleteId" value="<c:out value='${medicine.id}' />" />
                        <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />
                        <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-semibold text-red-700 transition hover:border-red-300 hover:bg-red-100">Delete</button>
                      </form>
                    </div>
                  </article>
                </c:forEach>
              </div>
            </c:if>
          </section>

          <section class="glass mt-10 rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="flex items-center justify-between gap-4">
              <div>
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Incoming orders</p>
                <h2 class="mt-2 text-2xl font-bold text-ink">Orders for this pharmacy</h2>
              </div>
              <div class="rounded-2xl bg-white/90 px-4 py-3 text-sm font-semibold text-ink shadow-sm">
                <c:out value="${pharmacyOrderCount}" /> orders
              </div>
            </div>

            <c:if test="${not empty dashboardMessage}">
              <div class="mt-6 rounded-2xl border px-4 py-3 text-sm font-medium shadow-soft ${dashboardMessageType eq 'success' ? 'border-emerald-200 bg-emerald-50 text-emerald-700' : 'border-red-200 bg-red-50 text-red-700'}">
                <c:out value="${dashboardMessage}" />
              </div>
            </c:if>

            <c:if test="${empty pharmacyOrders}">
              <div class="mt-8 rounded-3xl border border-dashed border-orange-200 bg-white/80 px-6 py-16 text-center text-slate-500">
                <div class="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-orange-50 text-orange-500 shadow-sm">
                  <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                    <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4H6Z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                    <path d="M3 6h18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                    <path d="M16 10a4 4 0 0 1-8 0" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                  </svg>
                </div>
                <p class="mt-4 text-lg font-semibold text-ink">No incoming orders yet</p>
                <p class="mt-2 text-sm">Orders placed by MediFinder users will appear here.</p>
              </div>
            </c:if>

            <c:if test="${not empty pharmacyOrders}">
              <div class="mt-8 grid gap-6 xl:grid-cols-2">
                <c:forEach var="order" items="${pharmacyOrders}">
                  <article class="rounded-3xl border border-white/80 bg-white/90 p-5 shadow-sm transition duration-200 hover:-translate-y-1 hover:shadow-xl">
                    <div class="flex items-start justify-between gap-4">
                      <div class="min-w-0">
                        <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Order ID</p>
                        <h3 class="mt-2 break-words text-xl font-bold text-ink"><c:out value="${order.orderId}" /></h3>
                        <p class="mt-2 text-sm text-slate-500">
                          Ordered at: <c:out value="${order.createdAtDisplay}" />
                        </p>
                      </div>
                      <span class="shrink-0 rounded-full px-3.5 py-1.5 text-xs font-bold shadow-sm ${order.status eq 'PLACED' ? 'bg-amber-100 text-amber-700 ring-1 ring-amber-200' : order.status eq 'PREPARING' ? 'bg-blue-100 text-blue-700 ring-1 ring-blue-200' : order.status eq 'READY' ? 'bg-green-100 text-green-700 ring-1 ring-green-200' : order.status eq 'OUT FOR DELIVERY' ? 'bg-indigo-100 text-indigo-700 ring-1 ring-indigo-200' : order.status eq 'COMPLETED' ? 'bg-emerald-100 text-emerald-700 ring-1 ring-emerald-200' : 'bg-red-100 text-red-700 ring-1 ring-red-200'}">
                        <c:out value="${order.status}" />
                      </span>
                    </div>

                    <div class="mt-5 rounded-2xl border border-slate-100 bg-slate-50/80 p-4">
                      <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Customer Details</p>
                      <div class="mt-3 grid gap-3">
                        <div class="flex items-center gap-3 text-sm">
                          <span class="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-white text-orange-500 shadow-sm">
                            <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                              <path d="M20 21a8 8 0 0 0-16 0" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                              <path d="M12 13a5 5 0 1 0 0-10 5 5 0 0 0 0 10Z" stroke="currentColor" stroke-width="1.8" />
                            </svg>
                          </span>
                          <span class="font-semibold text-ink"><c:out value="${order.userName}" /></span>
                        </div>
                        <div class="flex items-center gap-3 text-sm">
                          <span class="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-white text-orange-500 shadow-sm">
                            <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                              <path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 2 .7 2.9a2 2 0 0 1-.5 2.1L8.1 9.9a16 16 0 0 0 6 6l1.2-1.2a2 2 0 0 1 2.1-.5c.9.3 1.9.6 2.9.7A2 2 0 0 1 22 16.9Z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                            </svg>
                          </span>
                          <c:choose>
                            <c:when test="${not empty order.customerPhone}">
                              <a href="tel:${order.customerPhone}" class="break-all font-semibold text-ink transition hover:text-orange-600">
                                <c:out value="${order.customerPhone}" />
                              </a>
                            </c:when>
                            <c:otherwise>
                              <span class="text-slate-600">Phone number not available</span>
                            </c:otherwise>
                          </c:choose>
                        </div>
                      </div>
                    </div>

                    <div class="mt-5 grid gap-3 sm:grid-cols-2">
                      <div class="rounded-2xl bg-slate-50 p-4">
                        <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Delivery Type</p>
                        <p class="mt-2 text-sm font-semibold text-ink"><c:out value="${order.deliveryType}" /></p>
                      </div>
                      <div class="rounded-2xl bg-slate-50 p-4">
                        <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Total</p>
                        <p class="mt-2 text-sm font-semibold text-ink">&#8377;<c:out value="${order.totalPrice}" /></p>
                      </div>
                    </div>

                    <div class="mt-4 rounded-2xl border border-orange-100 bg-orange-50/60 p-4">
                      <c:choose>
                        <c:when test="${order.deliveryType eq 'Pickup from Pharmacy'}">
                          <div class="flex gap-3">
                            <span class="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-white text-orange-500 shadow-sm">
                              <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4H6Z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                                <path d="M3 6h18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                              </svg>
                            </span>
                            <div>
                              <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Pickup Time</p>
                              <p class="mt-2 text-sm font-semibold text-ink"><c:out value="${order.pickupTime}" /></p>
                              <p class="mt-2 text-sm text-slate-600">Medicine reserved for selected pickup slot.</p>
                            </div>
                          </div>
                        </c:when>
                        <c:otherwise>
                          <div class="flex gap-3">
                            <span class="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-white text-orange-500 shadow-sm">
                              <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                <path d="M21 10c0 5.5-9 12-9 12S3 15.5 3 10a9 9 0 1 1 18 0Z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                                <path d="M12 13a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z" stroke="currentColor" stroke-width="1.8" />
                              </svg>
                            </span>
                            <div class="min-w-0">
                              <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Delivery Address</p>
                              <p class="mt-2 break-words text-sm font-semibold text-ink"><c:out value="${order.address}" /></p>
                              <p class="mt-2 text-sm text-slate-600">Delivery window: <c:out value="${order.deliveryTime}" /></p>
                              <p class="mt-1 text-sm text-slate-600">Pack securely before dispatch.</p>
                            </div>
                          </div>
                        </c:otherwise>
                      </c:choose>
                    </div>

                    <div class="mt-4 overflow-hidden rounded-2xl border border-slate-100 bg-slate-50/70">
                      <c:forEach var="item" items="${order.items}">
                        <div class="border-b border-slate-200/70 p-4 last:border-b-0">
                          <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                            <div class="min-w-0">
                              <p class="font-semibold text-ink"><c:out value="${item.name}" /></p>
                              <p class="mt-1 text-sm text-slate-600"><c:out value="${item.stripInfo}" /></p>
                            </div>
                            <div class="grid grid-cols-2 gap-2 text-sm sm:min-w-[150px]">
                              <div class="rounded-xl bg-white px-3 py-2 text-center shadow-sm">
                                <p class="text-xs uppercase tracking-[0.14em] text-slate-500">Qty</p>
                                <p class="mt-1 font-semibold text-ink"><c:out value="${item.quantity}" /></p>
                              </div>
                              <div class="rounded-xl bg-white px-3 py-2 text-center shadow-sm">
                                <p class="text-xs uppercase tracking-[0.14em] text-slate-500">Tablets</p>
                                <p class="mt-1 font-semibold text-ink">${item.quantity * item.tabletsPerStrip}</p>
                              </div>
                            </div>
                          </div>
                        </div>
                      </c:forEach>
                    </div>

                    <div class="mt-5 grid gap-3 sm:grid-cols-2">
                      <c:if test="${order.status eq 'PLACED'}">
                        <form method="post" action="pharmacy_dashboard.jsp">
                          <input type="hidden" name="orderId" value="<c:out value='${order.orderId}' />" />
                          <input type="hidden" name="orderAction" value="accept" />
                          <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />
                          <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-4 py-3 text-sm font-semibold text-white shadow-lg shadow-orange-200/60 transition duration-200 hover:-translate-y-0.5 hover:shadow-xl focus:outline-none focus:ring-4 focus:ring-orange-100 disabled:cursor-not-allowed disabled:opacity-60">
                            Accept Order
                          </button>
                        </form>
                      </c:if>

                      <c:if test="${order.status eq 'PREPARING'}">
                        <form method="post" action="pharmacy_dashboard.jsp">
                          <input type="hidden" name="orderId" value="<c:out value='${order.orderId}' />" />
                          <input type="hidden" name="orderAction" value="ready" />
                          <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />
                          <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-4 py-3 text-sm font-semibold text-orange-700 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-orange-300 hover:bg-orange-100 hover:shadow-md focus:outline-none focus:ring-4 focus:ring-orange-100 disabled:cursor-not-allowed disabled:opacity-60">
                            Mark Ready
                          </button>
                        </form>
                      </c:if>

                      <c:if test="${order.deliveryType eq 'Home Delivery' and order.status eq 'READY'}">
                        <form method="post" action="pharmacy_dashboard.jsp">
                          <input type="hidden" name="orderId" value="<c:out value='${order.orderId}' />" />
                          <input type="hidden" name="orderAction" value="dispatch" />
                          <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />
                          <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl border border-indigo-200 bg-indigo-50 px-4 py-3 text-sm font-semibold text-indigo-700 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-indigo-300 hover:bg-indigo-100 hover:shadow-md focus:outline-none focus:ring-4 focus:ring-indigo-100 disabled:cursor-not-allowed disabled:opacity-60">
                            Out for Delivery
                          </button>
                        </form>
                      </c:if>

                      <c:if test="${(order.deliveryType eq 'Pickup from Pharmacy' and order.status eq 'READY') or (order.deliveryType eq 'Home Delivery' and order.status eq 'OUT FOR DELIVERY')}">
                        <form method="post" action="pharmacy_dashboard.jsp">
                          <input type="hidden" name="orderId" value="<c:out value='${order.orderId}' />" />
                          <input type="hidden" name="orderAction" value="complete" />
                          <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />
                          <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-700 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-emerald-300 hover:bg-emerald-100 hover:shadow-md focus:outline-none focus:ring-4 focus:ring-emerald-100 disabled:cursor-not-allowed disabled:opacity-60">
                            Completed
                          </button>
                        </form>
                      </c:if>
                    </div>
                  </article>
                </c:forEach>
              </div>
            </c:if>
          </section>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>
  <script>
    (function () {
      const modal = document.getElementById("medicineCatalogueModal");
      const openButton = document.getElementById("openMedicineCatalogue");
      const closeButton = document.getElementById("closeMedicineCatalogue");
      if (!modal || !openButton || !closeButton) return;

      const searchInput = document.getElementById("catalogueSearch");
      const choices = Array.prototype.slice.call(document.querySelectorAll(".catalogue-choice"));
      const noMatches = document.getElementById("catalogueNoMatches");
      const catalogIdInput = document.getElementById("selectedCatalogId");
      const selectedName = document.getElementById("selectedMedicineName");
      const selectedDetails = document.getElementById("selectedMedicineDetails");
      const submitButton = document.getElementById("submitCatalogueListing");

      function closeModal() {
        modal.classList.add("hidden");
        modal.classList.remove("flex");
        document.documentElement.classList.remove("overflow-hidden");
        document.body.classList.remove("overflow-hidden");
        openButton.focus();
      }

      openButton.addEventListener("click", function () {
        document.documentElement.classList.add("overflow-hidden");
        document.body.classList.add("overflow-hidden");
        modal.classList.remove("hidden");
        modal.classList.add("flex");
        if (searchInput) searchInput.focus();
      });
      closeButton.addEventListener("click", closeModal);
      modal.addEventListener("click", function (event) {
        if (event.target === modal) closeModal();
      });
      document.addEventListener("keydown", function (event) {
        if (event.key === "Escape" && !modal.classList.contains("hidden")) closeModal();
      });

      if (searchInput) {
        searchInput.addEventListener("input", function () {
          const query = searchInput.value.trim().toLowerCase();
          let visibleCount = 0;
          choices.forEach(function (choice) {
            const visible = (choice.getAttribute("data-search") || "").toLowerCase().includes(query);
            choice.classList.toggle("hidden", !visible);
            if (visible) visibleCount += 1;
          });
          if (noMatches) noMatches.classList.toggle("hidden", visibleCount !== 0);
        });
      }

      document.querySelectorAll(".select-catalogue-medicine").forEach(function (button) {
        button.addEventListener("click", function () {
          catalogIdInput.value = button.dataset.catalogId || "";
          selectedName.textContent = button.dataset.name || "Selected medicine";
          const details = [
            button.dataset.brand ? "Brand: " + button.dataset.brand : "",
            button.dataset.generic ? "Salt: " + button.dataset.generic : "",
            button.dataset.manufacturer || "",
            [button.dataset.strength, button.dataset.dosage].filter(Boolean).join(" "),
            button.dataset.package || "",
            button.dataset.category ? "Category: " + button.dataset.category : ""
          ].filter(Boolean);
          selectedDetails.textContent = details.length ? details.join(" · ") : "Shared product details are read-only.";
          submitButton.disabled = !catalogIdInput.value;
        });
      });

      const currentUrl = new URL(window.location.href);
      if (currentUrl.searchParams.get("openAddMedicine") === "1") {
        openButton.click();
        currentUrl.searchParams.delete("openAddMedicine");
        window.history.replaceState(window.history.state, "", currentUrl.pathname + currentUrl.search + currentUrl.hash);
      }
    })();
  </script>
</body>

</html>
