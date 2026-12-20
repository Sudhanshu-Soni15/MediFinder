<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ page import="com.medifinder.dao.UserDAO,com.medifinder.dao.PharmacyDAO,com.medifinder.dao.MedicineDAO,java.util.*,java.net.URLEncoder,java.nio.charset.StandardCharsets,java.security.MessageDigest,java.security.SecureRandom,javax.servlet.http.HttpSession,javax.servlet.http.HttpServletResponse"%>
<%
  HttpSession adminSession = request.getSession(false);
  if (adminSession == null || !"ADMIN".equals(adminSession.getAttribute("role"))) {
    response.sendRedirect("admin_login.jsp");
    return;
  }

  String[] deletionParameters = {"deleteUserId", "deletePharmacyId", "deleteMedicineId"};
  String selectedDeleteParameter = null;
  int deletionActionCount = 0;
  Map<String, String[]> submittedParameters = request.getParameterMap();
  for (String parameterName : deletionParameters) {
    if (submittedParameters.containsKey(parameterName)) {
      selectedDeleteParameter = parameterName;
      deletionActionCount++;
    }
  }

  String requestMethod = request.getMethod();
  if (!"POST".equalsIgnoreCase(requestMethod) && deletionActionCount > 0) {
    response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Deletion requires a POST request.");
    return;
  }

  if ("POST".equalsIgnoreCase(requestMethod)) {
    Object storedCsrfToken = adminSession.getAttribute("adminDashboardCsrfToken");
    String submittedCsrfToken = request.getParameter("_csrf");
    if (!(storedCsrfToken instanceof String) || submittedCsrfToken == null
        || !MessageDigest.isEqual(((String) storedCsrfToken).getBytes(StandardCharsets.UTF_8),
            submittedCsrfToken.getBytes(StandardCharsets.UTF_8))) {
      response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid security token.");
      return;
    }

    if (deletionActionCount != 1) {
      response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Submit exactly one deletion action.");
      return;
    }

    String submittedId = request.getParameter(selectedDeleteParameter);
    int deletionId;
    try {
      deletionId = Integer.parseInt(submittedId == null ? "" : submittedId.trim());
    } catch (NumberFormatException e) {
      response.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid positive deletion ID is required.");
      return;
    }
    if (deletionId <= 0) {
      response.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid positive deletion ID is required.");
      return;
    }

    UserDAO userDAO = new UserDAO();
    PharmacyDAO pharmacyDAO = new PharmacyDAO();
    MedicineDAO medicineDAO = new MedicineDAO();
    String message;
    String messageType;
    try {
      if ("deleteUserId".equals(selectedDeleteParameter)) {
        boolean deleted = userDAO.deleteUser(deletionId);
        message = deleted ? "User deleted successfully" : "Could not delete user";
      } else if ("deletePharmacyId".equals(selectedDeleteParameter)) {
        boolean deleted = pharmacyDAO.deletePharmacy(deletionId);
        message = deleted ? "Pharmacy deleted successfully" : "Could not delete pharmacy";
      } else {
        boolean deleted = medicineDAO.deleteMedicine(deletionId);
        message = deleted ? "Medicine deleted successfully" : "Could not delete medicine";
      }
      messageType = message.startsWith("Could not delete") ? "error" : "success";
    } catch (Exception e) {
      if ("deleteUserId".equals(selectedDeleteParameter)) {
        message = "Failed to delete user";
      } else if ("deletePharmacyId".equals(selectedDeleteParameter)) {
        message = "Failed to delete pharmacy";
      } else {
        message = "Failed to delete medicine";
      }
      messageType = "error";
    }

    response.sendRedirect("admin_panel.jsp?message="
        + URLEncoder.encode(message, StandardCharsets.UTF_8.name())
        + "&messageType=" + URLEncoder.encode(messageType, StandardCharsets.UTF_8.name()));
    return;
  }

  Object existingCsrfToken = adminSession.getAttribute("adminDashboardCsrfToken");
  String dashboardCsrfToken;
  if (existingCsrfToken instanceof String && !((String) existingCsrfToken).isEmpty()) {
    dashboardCsrfToken = (String) existingCsrfToken;
  } else {
    byte[] randomTokenBytes = new byte[32];
    new SecureRandom().nextBytes(randomTokenBytes);
    dashboardCsrfToken = java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(randomTokenBytes);
    adminSession.setAttribute("adminDashboardCsrfToken", dashboardCsrfToken);
  }
  request.setAttribute("adminDashboardCsrfToken", dashboardCsrfToken);

  String flashMessage = request.getParameter("message");
  String flashMessageType = request.getParameter("messageType");
  UserDAO userDAO = new UserDAO();
  PharmacyDAO pharmacyDAO = new PharmacyDAO();
  MedicineDAO medicineDAO = new MedicineDAO();

  List<Map<String, String>> users = userDAO.getAllUsers();
  List<Map<String, String>> pharmacies = pharmacyDAO.getAllPharmacies();
  Map<String, List<Map<String, String>>> pharmacyMedicines = new LinkedHashMap<String, List<Map<String, String>>>();
  for (Map<String, String> pharmacy : pharmacies) {
    String email = pharmacy.get("email");
    email = email == null ? "" : email.trim();
    pharmacyMedicines.put(email, email.isEmpty()
        ? new ArrayList<Map<String, String>>() : medicineDAO.getMedicinesByPharmacy(email));
  }
  request.setAttribute("users", users);
  request.setAttribute("pharmacies", pharmacies);
  request.setAttribute("pharmacyMedicines", pharmacyMedicines);
  request.setAttribute("flashMessage", flashMessage);
  request.setAttribute("flashMessageType", flashMessageType);
%><c:url var="adminPanelActionUrl" value="/admin_panel.jsp" />
<c:url var="medicineCatalogueUrl" value="/admin/catalogue" />
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Admin Panel</title>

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
      --bg-gradient: radial-gradient(800px circle at 5% 10%, rgba(245, 158, 11, 0.18), transparent 40%),
        radial-gradient(700px circle at 95% 0%, rgba(251, 113, 133, 0.15), transparent 40%),
        linear-gradient(180deg, #fff7ed 0%, #f8fafc 100%);
    }
    body {
      font-family: "Space Grotesk", system-ui, -apple-system, sans-serif;
      background: #fff7ed;
      color: #2b1f1b;
      min-height: 100vh;
    }
    .glass {
      background: rgba(255, 255, 255, 0.78);
      backdrop-filter: blur(14px);
      border: 1px solid rgba(255, 255, 255, 0.7);
    }
    .mono {
      font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace;
    }
    .modal-hidden {
      opacity: 0;
      pointer-events: none;
    }
    .modal-visible {
      opacity: 1;
      pointer-events: auto;
    }
    .modal-card-hidden {
      opacity: 0;
      transform: translateY(0.75rem) scale(0.95);
    }
    .modal-card-visible {
      opacity: 1;
      transform: translateY(0) scale(1);
    }
  </style>
</head>
<body class="text-ink">
  <div class="min-h-screen flex flex-col">
    <jsp:include page="/includes/navbar.jsp" />

    <main class="flex-1" style="background: var(--bg-gradient)">
      <section class="px-4 py-10 sm:px-6 sm:py-14">
        <div class="mx-auto max-w-7xl">
          <div class="glass rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">MediFinder</p>
                <h1 class="mt-2 text-3xl font-bold text-ink sm:text-4xl">Admin Panel</h1>
                <p class="mt-2 text-sm text-slate-600 sm:text-base">
                  Viewing all users, pharmacies, and pharmacy medicines.
                </p>
              </div>
              <div class="flex flex-wrap gap-3">
                <a href="home.jsp" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-5 py-3 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                  Back to Home
                </a>
                <a href="logout.jsp" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-5 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
                  Logout
                </a>
              </div>
            </div>

            <div class="mt-8 grid gap-4 sm:grid-cols-3">
              <div class="rounded-2xl border border-slate-200 bg-white/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Total Users</p>
                <p class="mt-2 text-2xl font-bold text-ink"><c:out value="${fn:length(users)}" /></p>
              </div>
              <div class="rounded-2xl border border-slate-200 bg-white/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Total Pharmacies</p>
                <p class="mt-2 text-2xl font-bold text-ink"><c:out value="${fn:length(pharmacies)}" /></p>
              </div>
              <div class="rounded-2xl border border-slate-200 bg-white/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Session</p>
                <p class="mt-2 text-sm text-slate-700">Role: <span class="mono"><c:out value="${sessionScope.role}" /></span></p>
                <p class="mt-1 text-sm text-slate-700">User: <span class="mono"><c:out value="${sessionScope.userName}" /></span></p>
              </div>
            </div>

            <section class="glass mt-8 rounded-3xl border border-orange-100 p-5 shadow-soft sm:p-6" aria-labelledby="catalogueManagementHeading">
              <div class="flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between">
                <div class="flex items-start gap-4">
                  <div class="grid h-12 w-12 shrink-0 place-items-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 text-white shadow-md" aria-hidden="true">
                    <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none">
                      <path d="M8.5 4.5a4 4 0 0 1 5.66 0l5.34 5.34a4 4 0 0 1-5.66 5.66L8.5 10.16a4 4 0 0 1 0-5.66Z" stroke="currentColor" stroke-width="1.8" />
                      <path d="m7.1 7.1 9.8 9.8M5.2 13.2l-1.4 1.4a4 4 0 0 0 5.66 5.66l1.4-1.4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                    </svg>
                  </div>
                  <div>
                    <h2 id="catalogueManagementHeading" class="text-xl font-bold text-ink">Medicine Catalogue Management</h2>
                    <p class="mt-2 max-w-3xl text-sm leading-6 text-slate-600">
                      Manage shared medicine information, including product details, composition, packaging and images used across all pharmacies.
                    </p>
                  </div>
                </div>
                <a href="${fn:escapeXml(medicineCatalogueUrl)}" class="inline-flex shrink-0 items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-5 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
                  Manage Medicine Catalogue
                </a>
              </div>
            </section>

            <c:if test="${not empty flashMessage}">
              <div class="mt-6 rounded-2xl border px-4 py-3 text-sm font-semibold shadow-soft ${flashMessageType eq 'success' ? 'border-emerald-200 bg-emerald-50 text-emerald-700' : 'border-red-200 bg-red-50 text-red-700'}">
                <c:out value="${flashMessage}" />
              </div>
            </c:if>

            <div class="mt-10 grid gap-8 lg:grid-cols-2">
              <!-- Users table -->
              <div class="glass rounded-3xl p-5 shadow-soft sm:p-6">
                <div class="flex items-end justify-between gap-4">
                  <div>
                    <h2 class="text-xl font-bold text-ink">Users</h2>
                    <p class="mt-1 text-sm text-slate-600">All registered users from `users` table.</p>
                  </div>
                </div>

                <div class="mt-5 overflow-hidden rounded-2xl border border-slate-200 bg-white/80">
                  <div class="overflow-x-auto">
                    <table class="min-w-full text-left text-sm">
                      <thead class="bg-slate-50 text-xs uppercase tracking-wider text-slate-600">
                        <tr>
                          <th class="px-4 py-3">ID</th>
                          <th class="px-4 py-3">Name</th>
                          <th class="px-4 py-3">Email</th>
                          <th class="px-4 py-3">Phone</th>
                          <th class="px-4 py-3">Role</th>
                          <th class="px-4 py-3">Lat</th>
                          <th class="px-4 py-3">Lng</th>
                          <th class="px-4 py-3">Actions</th>
                        </tr>
                      </thead>
                      <tbody class="divide-y divide-slate-200">
                        <c:forEach var="u" items="${users}">
                          <tr class="hover:bg-orange-50/50">
                            <td class="px-4 py-3 mono text-slate-700"><c:out value="${u.user_id}" /></td>
                            <td class="px-4 py-3 font-semibold text-ink"><c:out value="${u.name}" /></td>
                            <td class="px-4 py-3 text-slate-700"><c:out value="${u.email}" /></td>
                            <td class="px-4 py-3 text-slate-700"><c:out value="${u.phone}" /></td>
                            <td class="px-4 py-3"><span class="rounded-full bg-slate-100 px-3 py-1 text-xs font-semibold text-slate-700"><c:out value="${u.role}" /></span></td>
                            <td class="px-4 py-3 mono text-slate-700"><c:out value="${u.latitude}" /></td>
                            <td class="px-4 py-3 mono text-slate-700"><c:out value="${u.longitude}" /></td>
                            <td class="px-4 py-3">
                              <button type="button" data-delete-type="User" data-delete-param="deleteUserId" data-delete-id="<c:out value='${u.user_id}' />" data-delete-name="<c:out value='${u.name}' />" onclick="openDeleteModalFromTrigger(this); return false;" class="inline-flex items-center gap-2 rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-xs font-semibold text-red-600 transition hover:border-red-300 hover:bg-red-100">
                                <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                  <path d="M3 6h18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                                  <path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                                  <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                                  <path d="M10 11v6M14 11v6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                                </svg>
                                Delete
                              </button>
                            </td>
                          </tr>
                        </c:forEach>
                        <c:if test="${empty users}">
                          <tr>
                            <td class="px-4 py-6 text-center text-slate-500" colspan="8">No users found.</td>
                          </tr>
                        </c:if>
                      </tbody>
                    </table>
                  </div>
                </div>
              </div>

              <!-- Pharmacies + medicines -->
              <div class="glass rounded-3xl p-5 shadow-soft sm:p-6">
                <h2 class="text-xl font-bold text-ink">Pharmacies & Medicines</h2>
                <p class="mt-1 text-sm text-slate-600">All pharmacies with their medicines from `medicines` table.</p>

                <div class="mt-5 space-y-4">
                  <c:forEach var="p" items="${pharmacies}">
                    <div class="rounded-3xl border border-slate-200 bg-white/80 p-5">
                      <div class="flex flex-col gap-2 sm:flex-row sm:items-start sm:justify-between">
                        <div>
                          <p class="text-lg font-bold text-ink"><c:out value="${p.name}" /></p>
                          <p class="mt-1 text-sm text-slate-600"><c:out value="${p.address}" /></p>
                          <div class="mt-3 flex flex-wrap gap-2 text-xs text-slate-700">
                            <span class="rounded-full bg-slate-100 px-3 py-1 mono"><c:out value="${p.email}" /></span>
                            <span class="rounded-full bg-slate-100 px-3 py-1">Phone: <c:out value="${p.phone}" /></span>
                            <span class="rounded-full bg-slate-100 px-3 py-1 mono">Lat: <c:out value="${p.latitude}" /></span>
                            <span class="rounded-full bg-slate-100 px-3 py-1 mono">Lng: <c:out value="${p.longitude}" /></span>
                          </div>
                        </div>
                        <button type="button" data-delete-type="Pharmacy" data-delete-param="deletePharmacyId" data-delete-id="<c:out value='${p.pharmacy_id}' />" data-delete-name="<c:out value='${p.name}' />" onclick="openDeleteModalFromTrigger(this); return false;" class="inline-flex items-center justify-center gap-2 self-start rounded-xl border border-red-200 bg-red-50 px-4 py-2 text-sm font-semibold text-red-600 transition hover:border-red-300 hover:bg-red-100">
                          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                            <path d="M3 6h18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                            <path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                            <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                            <path d="M10 11v6M14 11v6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                          </svg>
                          Delete Pharmacy
                        </button>
                      </div>

                      <c:set var="pEmail" value="${p.email}" />
                      <c:set var="meds" value="${pharmacyMedicines[pEmail]}" />

                      <div class="mt-4 overflow-hidden rounded-2xl border border-slate-200">
                        <div class="overflow-x-auto">
                          <table class="min-w-full text-left text-sm bg-white">
                            <thead class="bg-slate-50 text-xs uppercase tracking-wider text-slate-600">
                              <tr>
                                <th class="px-4 py-3">Medicine</th>
                                <th class="px-4 py-3">Price</th>
                                <th class="px-4 py-3">Stock</th>
                                <th class="px-4 py-3">Rating</th>
                                <th class="px-4 py-3">Actions</th>
                              </tr>
                            </thead>
                            <tbody class="divide-y divide-slate-200">
                              <c:forEach var="m" items="${meds}">
                                <tr class="hover:bg-orange-50/50">
                                  <td class="px-4 py-3 font-semibold text-ink"><c:out value="${m.name}" /></td>
                                  <td class="px-4 py-3 mono text-slate-700"><c:out value="${m.price}" /></td>
                                  <td class="px-4 py-3 mono text-slate-700"><c:out value="${m.stock}" /></td>
                                  <td class="px-4 py-3 mono text-slate-700"><c:out value="${m.rating}" /></td>
                                  <td class="px-4 py-3">
                                    <button type="button" data-delete-type="Medicine" data-delete-param="deleteMedicineId" data-delete-id="<c:out value='${m.id}' />" data-delete-name="<c:out value='${m.name}' />" onclick="openDeleteModalFromTrigger(this); return false;" class="inline-flex items-center justify-center rounded-xl border border-red-200 bg-red-50 p-2 text-red-600 transition hover:border-red-300 hover:bg-red-100" title="Delete medicine" aria-label="Delete medicine">
                                      <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                        <path d="M3 6h18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                                        <path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                                        <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                                        <path d="M10 11v6M14 11v6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                                      </svg>
                                    </button>
                                  </td>
                                </tr>
                              </c:forEach>
                              <c:if test="${empty meds}">
                                <tr>
                                  <td class="px-4 py-4 text-center text-slate-500" colspan="5">No medicines found for this pharmacy.</td>
                                </tr>
                              </c:if>
                            </tbody>
                          </table>
                        </div>
                      </div>
                    </div>
                  </c:forEach>

                  <c:if test="${empty pharmacies}">
                    <div class="rounded-2xl border border-slate-200 bg-white/80 px-5 py-6 text-center text-slate-500">
                      No pharmacies found.
                    </div>
                  </c:if>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <!-- Reusable delete confirmation modal -->
  <div id="deleteModal" class="fixed inset-0 z-50 flex items-center justify-center px-4 py-6 transition-opacity duration-200 ease-out modal-hidden" aria-hidden="true">
    <div id="deleteModalOverlay" class="absolute inset-0 bg-slate-950/55 backdrop-blur-sm"></div>
    <div id="deleteModalCard" class="glass relative z-10 w-full max-w-md rounded-3xl p-6 shadow-soft transition duration-200 ease-out modal-card-hidden sm:p-7" role="dialog" aria-modal="true" aria-labelledby="deleteModalTitle" aria-describedby="deleteModalDescription">
      <!-- Modal header -->
      <div class="flex items-start gap-4">
        <div class="flex h-14 w-14 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-br from-orange-100 via-red-100 to-pink-100 text-red-600 shadow-sm">
          <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" aria-hidden="true">
            <path d="M12 9v4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
            <path d="M12 17h.01" stroke="currentColor" stroke-width="2" stroke-linecap="round" />
            <path d="M10.29 3.86 1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0Z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
          </svg>
        </div>
        <div class="min-w-0 flex-1">
          <p class="text-xs font-semibold uppercase tracking-[0.24em] text-red-500">Confirm Action</p>
          <h3 id="deleteModalTitle" class="mt-2 text-2xl font-bold text-ink">Delete Item</h3>
          <p id="deleteModalDescription" class="mt-2 text-sm leading-6 text-slate-600">
            Are you sure you want to delete this item?
          </p>
        </div>
      </div>

      <!-- Modal details -->
      <div class="mt-5 rounded-2xl border border-orange-100 bg-orange-50/80 px-4 py-3">
        <p class="text-xs font-semibold uppercase tracking-[0.18em] text-slate-500">Selected</p>
        <p id="deleteModalName" class="mt-2 break-words text-sm font-semibold text-ink">Item</p>
        <p class="mt-3 text-sm text-red-600">This action cannot be undone.</p>
      </div>

      <!-- Modal actions -->
      <div class="mt-6 flex flex-col-reverse gap-3 sm:flex-row sm:justify-end">
        <button id="deleteModalCancel" type="button" class="inline-flex items-center justify-center rounded-2xl border border-slate-200 bg-white/85 px-5 py-3 text-sm font-semibold text-slate-700 transition hover:border-slate-300 hover:bg-white">
          Cancel
        </button>
        <form id="deleteConfirmForm" method="post" action="${fn:escapeXml(adminPanelActionUrl)}" class="inline-flex">
          <input type="hidden" id="deleteConfirmId" value="" />
          <input type="hidden" name="_csrf" value="<c:out value='${adminDashboardCsrfToken}' />" />
          <button id="deleteModalConfirm" type="submit" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-red-500 to-orange-500 px-5 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
          Delete
        </button>
        </form>
      </div>
    </div>
  </div>

  <script>
    (function () {
      const modal = document.getElementById("deleteModal");
      const overlay = document.getElementById("deleteModalOverlay");
      const card = document.getElementById("deleteModalCard");
      const title = document.getElementById("deleteModalTitle");
      const description = document.getElementById("deleteModalDescription");
      const nameNode = document.getElementById("deleteModalName");
      const cancelButton = document.getElementById("deleteModalCancel");
      const confirmButton = document.getElementById("deleteModalConfirm");
      const confirmForm = document.getElementById("deleteConfirmForm");
      const confirmIdInput = document.getElementById("deleteConfirmId");
      const focusableSelector = 'a[href], button:not([disabled]), [tabindex]:not([tabindex="-1"])';
      let previousActiveElement = null;

      function getFocusableElements() {
        return Array.prototype.slice.call(modal.querySelectorAll(focusableSelector))
          .filter(function (element) {
            return element.offsetParent !== null;
          });
      }

      function trapFocus(event) {
        if (event.key !== "Tab") {
          return;
        }

        const focusableElements = getFocusableElements();
        if (!focusableElements.length) {
          event.preventDefault();
          return;
        }

        const firstElement = focusableElements[0];
        const lastElement = focusableElements[focusableElements.length - 1];

        if (event.shiftKey && document.activeElement === firstElement) {
          event.preventDefault();
          lastElement.focus();
        } else if (!event.shiftKey && document.activeElement === lastElement) {
          event.preventDefault();
          firstElement.focus();
        }
      }

      function closeDeleteModal() {
        modal.classList.remove("modal-visible");
        modal.classList.add("modal-hidden");
        card.classList.remove("modal-card-visible");
        card.classList.add("modal-card-hidden");
        modal.setAttribute("aria-hidden", "true");
        document.body.classList.remove("overflow-hidden");
        document.removeEventListener("keydown", handleKeydown);

        if (previousActiveElement && typeof previousActiveElement.focus === "function") {
          previousActiveElement.focus();
        }
      }

      function handleKeydown(event) {
        if (event.key === "Escape") {
          closeDeleteModal();
          return;
        }
        trapFocus(event);
      }

      // Reusable modal opener for all admin delete actions.
      window.openDeleteModal = function (type, name, deleteParameter, deleteId) {
        const safeType = type || "Item";
        const safeName = name && name.trim() ? name.trim() : safeType;

        previousActiveElement = document.activeElement;
        title.textContent = "Delete " + safeType;
        description.textContent = "Are you sure you want to delete this " + safeType.toLowerCase() + "?";
        nameNode.textContent = safeName;
        if (["deleteUserId", "deletePharmacyId", "deleteMedicineId"].indexOf(deleteParameter) === -1) return;
        confirmIdInput.name = deleteParameter;
        confirmIdInput.value = deleteId;
        confirmButton.disabled = false;
        confirmButton.textContent = "Delete";

        modal.classList.remove("modal-hidden");
        modal.classList.add("modal-visible");
        card.classList.remove("modal-card-hidden");
        card.classList.add("modal-card-visible");
        modal.setAttribute("aria-hidden", "false");
        document.body.classList.add("overflow-hidden");
        document.addEventListener("keydown", handleKeydown);

        window.setTimeout(function () {
          cancelButton.focus();
        }, 20);
      };

      // Reads modal data from the clicked delete trigger.
      window.openDeleteModalFromTrigger = function (trigger) {
        openDeleteModal(
          trigger.getAttribute("data-delete-type"),
          trigger.getAttribute("data-delete-name"),
          trigger.getAttribute("data-delete-param"),
          trigger.getAttribute("data-delete-id")
        );
      };

      confirmForm.addEventListener("submit", function (event) {
        if (confirmForm.dataset.submitting === "true") {
          event.preventDefault();
          return;
        }
        confirmForm.dataset.submitting = "true";
        confirmButton.disabled = true;
        confirmButton.textContent = "Deleting...";
      });
      overlay.addEventListener("click", closeDeleteModal);
      cancelButton.addEventListener("click", closeDeleteModal);
    })();
  </script>
</body>
</html>
