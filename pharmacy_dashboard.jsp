<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList,java.util.List,java.util.Map"%>
<%@ page import="com.medifinder.dao.MedicineDAO,com.medifinder.dao.OrderDAO"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%
if (session.getAttribute("userEmail") == null || !"PHARMACY".equals(session.getAttribute("role"))) {
  response.sendRedirect("login.jsp");
  return;
}

String pharmacyEmail = String.valueOf(session.getAttribute("userEmail"));
MedicineDAO medicineDAO = new MedicineDAO();
OrderDAO orderDAO = new OrderDAO();

String deleteId = request.getParameter("deleteId");
String dashboardMessage = null;
String dashboardMessageType = null;
boolean isPost = "POST".equalsIgnoreCase(request.getMethod());

if (deleteId != null && !deleteId.trim().isEmpty()) {
  boolean deleted = medicineDAO.deleteMedicine(deleteId.trim(), pharmacyEmail);
  if (deleted) {
    response.sendRedirect("pharmacy_dashboard.jsp");
    return;
  } else {
    dashboardMessage = "Could not delete medicine (not found or not yours).";
    dashboardMessageType = "error";
  }
}

if (isPost && request.getParameter("orderId") != null && request.getParameter("orderAction") != null) {
  String orderId = request.getParameter("orderId");
  String orderAction = request.getParameter("orderAction");

  // Determine target status from action
  String newStatus = null;
  String currentStatus = orderDAO.getOrderStatusForUser(orderId, null); // we'll fetch below

  // Re-fetch to validate transition
  List<Map<String, Object>> allOrders = orderDAO.getPharmacyOrders(pharmacyEmail);
  Map<String, Object> targetOrder = null;
  for (Map<String, Object> o : allOrders) {
    if (orderId.equals(String.valueOf(o.get("orderId")))) {
      targetOrder = o;
      break;
    }
  }

  if (targetOrder != null) {
    String status = String.valueOf(targetOrder.get("status"));
    String deliveryType = String.valueOf(targetOrder.get("deliveryType"));

    if ("accept".equals(orderAction) && "PLACED".equals(status)) {
      newStatus = "PREPARING";
      dashboardMessage = "Order accepted successfully.";
      dashboardMessageType = "success";
    } else if ("ready".equals(orderAction) && "PREPARING".equals(status)) {
      newStatus = "READY";
      dashboardMessage = "Order marked ready.";
      dashboardMessageType = "success";
    } else if ("dispatch".equals(orderAction) && "Home Delivery".equals(deliveryType) && "READY".equals(status)) {
      newStatus = "OUT FOR DELIVERY";
      dashboardMessage = "Order marked out for delivery.";
      dashboardMessageType = "success";
    } else if ("complete".equals(orderAction) && ("READY".equals(status) || "OUT FOR DELIVERY".equals(status))) {
      newStatus = "COMPLETED";
      dashboardMessage = "Order marked completed.";
      dashboardMessageType = "success";
    } else {
      dashboardMessage = "Selected status change is not valid.";
      dashboardMessageType = "error";
    }

    if (newStatus != null) {
      orderDAO.updateOrderStatus(orderId, pharmacyEmail, newStatus);
    }
  } else {
    dashboardMessage = "Order not found.";
    dashboardMessageType = "error";
  }
}

List<Map<String, String>> pharmacyMedicines = medicineDAO.getMedicinesByPharmacy(pharmacyEmail);
List<Map<String, Object>> pharmacyOrders = orderDAO.getPharmacyOrders(pharmacyEmail);

request.setAttribute("pharmacyMedicines", pharmacyMedicines);
request.setAttribute("pharmacyMedicineCount", Integer.valueOf(pharmacyMedicines.size()));
request.setAttribute("pharmacyOrders", pharmacyOrders);
request.setAttribute("pharmacyOrderCount", Integer.valueOf(pharmacyOrders.size()));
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
            <a href="add_medicine.jsp" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
              Add Medicine
            </a>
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
                  <c:url var="deleteMedicineUrl" value="/pharmacy_dashboard.jsp">
                    <c:param name="deleteId" value="${medicine.id}" />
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
                      <a href="${deleteMedicineUrl}" class="inline-flex items-center justify-center rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-semibold text-red-700 transition hover:border-red-300 hover:bg-red-100">
                        Delete
                      </a>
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
                          <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-4 py-3 text-sm font-semibold text-white shadow-lg shadow-orange-200/60 transition duration-200 hover:-translate-y-0.5 hover:shadow-xl focus:outline-none focus:ring-4 focus:ring-orange-100 disabled:cursor-not-allowed disabled:opacity-60">
                            Accept Order
                          </button>
                        </form>
                      </c:if>

                      <c:if test="${order.status eq 'PREPARING'}">
                        <form method="post" action="pharmacy_dashboard.jsp">
                          <input type="hidden" name="orderId" value="<c:out value='${order.orderId}' />" />
                          <input type="hidden" name="orderAction" value="ready" />
                          <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-4 py-3 text-sm font-semibold text-orange-700 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-orange-300 hover:bg-orange-100 hover:shadow-md focus:outline-none focus:ring-4 focus:ring-orange-100 disabled:cursor-not-allowed disabled:opacity-60">
                            Mark Ready
                          </button>
                        </form>
                      </c:if>

                      <c:if test="${order.deliveryType eq 'Home Delivery' and order.status eq 'READY'}">
                        <form method="post" action="pharmacy_dashboard.jsp">
                          <input type="hidden" name="orderId" value="<c:out value='${order.orderId}' />" />
                          <input type="hidden" name="orderAction" value="dispatch" />
                          <button type="submit" class="inline-flex w-full items-center justify-center rounded-2xl border border-indigo-200 bg-indigo-50 px-4 py-3 text-sm font-semibold text-indigo-700 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-indigo-300 hover:bg-indigo-100 hover:shadow-md focus:outline-none focus:ring-4 focus:ring-indigo-100 disabled:cursor-not-allowed disabled:opacity-60">
                            Out for Delivery
                          </button>
                        </form>
                      </c:if>

                      <c:if test="${(order.deliveryType eq 'Pickup from Pharmacy' and order.status eq 'READY') or (order.deliveryType eq 'Home Delivery' and order.status eq 'OUT FOR DELIVERY')}">
                        <form method="post" action="pharmacy_dashboard.jsp">
                          <input type="hidden" name="orderId" value="<c:out value='${order.orderId}' />" />
                          <input type="hidden" name="orderAction" value="complete" />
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
</body>

</html>
