<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%
  if (!Boolean.TRUE.equals(request.getAttribute("adminDashboardPrepared"))) {
    request.getRequestDispatcher("/admin/dashboard").forward(request, response);
    return;
  }
%>
<c:url var="adminPanelActionUrl" value="/admin/dashboard" />
<c:url var="medicineCatalogueUrl" value="/admin/catalogue" />
<c:url var="resetPharmacyPasswordUrl" value="/admin/pharmacy-password-reset" />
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
    .mf-admin-panel-container {
      width: 100%;
      max-width: 96rem;
      margin-left: auto;
      margin-right: auto;
    }
    .mf-admin-panel-grid {
      display: grid;
      grid-template-columns: minmax(0, 1fr);
      align-items: start;
      gap: 1.5rem;
    }
    .mf-admin-panel-email {
      overflow-wrap: anywhere;
      word-break: normal;
    }
    .mf-admin-panel-modal-card {
      max-height: calc(100vh - 2rem);
      max-height: calc(100dvh - 2rem);
      overflow-y: auto;
      margin-top: auto;
      margin-bottom: auto;
    }
    @media (min-width: 1360px) {
      .mf-admin-panel-grid {
        grid-template-columns: minmax(0, 1fr) minmax(0, 1.12fr);
        gap: 1.75rem;
      }
    }
  </style>
</head>
<body class="text-ink">
  <div class="min-h-screen flex flex-col">
    <jsp:include page="/includes/navbar.jsp" />

    <main class="flex-1 overflow-x-clip" style="background: var(--bg-gradient)">
      <section class="px-4 py-8 sm:px-6 sm:py-12">
        <div class="mf-admin-panel-container">
          <div class="glass rounded-3xl p-4 shadow-soft sm:p-6 lg:p-8">
            <div class="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
              <div class="min-w-0">
                <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">MediFinder</p>
                <h1 class="mt-2 text-2xl font-bold text-ink sm:text-4xl">Admin Panel</h1>
                <p class="mt-2 text-sm text-slate-600 sm:text-base">
                  Viewing all users, pharmacies, and pharmacy medicines.
                </p>
              </div>
              <div class="flex flex-wrap gap-2.5 sm:shrink-0 sm:gap-3">
                <a href="home.jsp" class="inline-flex flex-1 items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-5 py-2.5 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100 sm:flex-none sm:py-3">
                  Back to Home
                </a>
                <a href="logout.jsp" class="inline-flex flex-1 items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-5 py-2.5 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl sm:flex-none sm:py-3">
                  Logout
                </a>
              </div>
            </div>

            <div class="mt-6 grid gap-3 sm:mt-8 sm:grid-cols-3 sm:gap-4">
              <div class="min-w-0 rounded-2xl border border-slate-200 bg-white/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Total Users</p>
                <p class="mt-2 text-2xl font-bold text-ink"><c:out value="${fn:length(users)}" /></p>
              </div>
              <div class="min-w-0 rounded-2xl border border-slate-200 bg-white/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Total Pharmacies</p>
                <p class="mt-2 text-2xl font-bold text-ink"><c:out value="${fn:length(pharmacies)}" /></p>
              </div>
              <div class="min-w-0 rounded-2xl border border-slate-200 bg-white/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Session</p>
                <p class="mt-2 text-sm text-slate-700">Role: <span class="mono"><c:out value="${sessionScope.role}" /></span></p>
                <p class="mt-1 break-words text-sm text-slate-700">User: <span class="mono"><c:out value="${sessionScope.userName}" /></span></p>
              </div>
            </div>

            <section class="glass mt-6 rounded-3xl border border-orange-100 p-4 shadow-soft sm:mt-8 sm:p-6" aria-labelledby="catalogueManagementHeading">
              <div class="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between lg:gap-6">
                <div class="flex min-w-0 items-start gap-3.5 sm:gap-4">
                  <div class="grid h-11 w-11 shrink-0 place-items-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 text-white shadow-md sm:h-12 sm:w-12" aria-hidden="true">
                    <svg class="h-5 w-5 sm:h-6 sm:w-6" viewBox="0 0 24 24" fill="none">
                      <path d="M8.5 4.5a4 4 0 0 1 5.66 0l5.34 5.34a4 4 0 0 1-5.66 5.66L8.5 10.16a4 4 0 0 1 0-5.66Z" stroke="currentColor" stroke-width="1.8" />
                      <path d="m7.1 7.1 9.8 9.8M5.2 13.2l-1.4 1.4a4 4 0 0 0 5.66 5.66l1.4-1.4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                    </svg>
                  </div>
                  <div class="min-w-0">
                    <h2 id="catalogueManagementHeading" class="text-lg font-bold text-ink sm:text-xl">Medicine Catalogue Management</h2>
                    <p class="mt-1.5 max-w-3xl text-sm leading-6 text-slate-600">
                      Manage shared medicine information, including product details, composition, packaging and images used across all pharmacies.
                    </p>
                  </div>
                </div>
                <a href="${fn:escapeXml(medicineCatalogueUrl)}" class="inline-flex w-full shrink-0 items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-5 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl sm:w-auto lg:self-center">
                  Manage Medicine Catalogue
                </a>
              </div>
            </section>

            <c:if test="${not empty flashMessage}">
              <div class="mt-6 rounded-2xl border px-4 py-3 text-sm font-semibold shadow-soft ${flashMessageType eq 'success' ? 'border-emerald-200 bg-emerald-50 text-emerald-700' : 'border-red-200 bg-red-50 text-red-700'}">
                <c:out value="${flashMessage}" />
              </div>
            </c:if>

            <div class="mf-admin-panel-grid mt-8 sm:mt-10">
              <!-- Users section -->
              <div class="glass min-w-0 rounded-3xl p-4 shadow-soft sm:p-6">
                <div class="flex items-end justify-between gap-4">
                  <div>
                    <h2 class="text-xl font-bold text-ink">Users</h2>
                    <p class="mt-1 text-sm text-slate-600">All registered customer and user accounts.</p>
                  </div>
                </div>

                <!-- Mobile card layout (<640px) -->
                <div class="mt-4 space-y-3 sm:hidden">
                  <c:forEach var="u" items="${users}">
                    <article class="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm">
                      <div class="flex items-start justify-between gap-3">
                        <div class="min-w-0">
                          <div class="flex flex-wrap items-center gap-2">
                            <span class="mono text-xs text-slate-500">#<c:out value="${u.user_id}" /></span>
                            <span class="inline-flex rounded-full bg-slate-100 px-2.5 py-0.5 text-[11px] font-semibold text-slate-700"><c:out value="${u.role}" /></span>
                          </div>
                          <h3 class="mt-1.5 text-sm font-bold text-ink"><c:out value="${u.name}" /></h3>
                        </div>
                        <button type="button" data-delete-type="User" data-delete-param="deleteUserId" data-delete-id="<c:out value='${u.user_id}' />" data-delete-name="<c:out value='${u.name}' />" onclick="openDeleteModalFromTrigger(this); return false;" class="inline-flex shrink-0 items-center gap-1.5 rounded-xl border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-600 transition hover:border-red-300 hover:bg-red-100">
                          <svg class="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                            <path d="M3 6h18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                            <path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                            <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                            <path d="M10 11v6M14 11v6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                          </svg>
                          Delete
                        </button>
                      </div>
                      <dl class="mt-3 space-y-1.5 border-t border-slate-100 pt-3 text-xs text-slate-700">
                        <div class="flex flex-col gap-0.5">
                          <dt class="font-semibold uppercase tracking-wider text-[10px] text-slate-400">Email</dt>
                          <dd class="mf-admin-panel-email text-[13px] text-slate-700"><c:out value="${u.email}" /></dd>
                        </div>
                        <c:if test="${not empty u.phone}">
                          <div class="flex flex-col gap-0.5">
                            <dt class="font-semibold uppercase tracking-wider text-[10px] text-slate-400">Phone</dt>
                            <dd class="text-[13px] text-slate-700"><c:out value="${u.phone}" /></dd>
                          </div>
                        </c:if>
                      </dl>
                    </article>
                  </c:forEach>
                  <c:if test="${empty users}">
                    <div class="rounded-2xl border border-slate-200 bg-white px-4 py-6 text-center text-sm text-slate-500">
                      No users found.
                    </div>
                  </c:if>
                </div>

                <!-- Tablet & desktop table layout (>=640px) -->
                <div class="mt-5 hidden overflow-hidden rounded-2xl border border-slate-200 bg-white sm:block">
                  <div class="overflow-x-auto">
                    <table class="min-w-full text-left text-[13px]">
                      <thead class="border-b border-slate-200 bg-slate-50 text-[11px] font-semibold uppercase tracking-wider text-slate-600">
                        <tr>
                          <th class="w-12 px-3 py-3 whitespace-nowrap">ID</th>
                          <th class="min-w-[7.5rem] px-3 py-3">Name</th>
                          <th class="min-w-[14rem] px-3 py-3">Email</th>
                          <th class="w-28 px-3 py-3 whitespace-nowrap">Phone</th>
                          <th class="w-20 px-3 py-3 whitespace-nowrap">Role</th>
                          <th class="w-24 px-3 py-3 text-right whitespace-nowrap">Actions</th>
                        </tr>
                      </thead>
                      <tbody class="divide-y divide-slate-100">
                        <c:forEach var="u" items="${users}">
                          <tr class="align-middle transition hover:bg-orange-50/40">
                            <td class="px-3 py-3 mono whitespace-nowrap text-slate-500"><c:out value="${u.user_id}" /></td>
                            <td class="px-3 py-3 font-semibold text-ink"><c:out value="${u.name}" /></td>
                            <td class="px-3 py-3 whitespace-nowrap text-slate-700"><c:out value="${u.email}" /></td>
                            <td class="px-3 py-3 whitespace-nowrap text-slate-700"><c:out value="${u.phone}" /></td>
                            <td class="px-3 py-3 whitespace-nowrap"><span class="inline-flex rounded-full bg-slate-100 px-2.5 py-0.5 text-[11px] font-semibold text-slate-700"><c:out value="${u.role}" /></span></td>
                            <td class="px-3 py-3 text-right whitespace-nowrap">
                              <button type="button" data-delete-type="User" data-delete-param="deleteUserId" data-delete-id="<c:out value='${u.user_id}' />" data-delete-name="<c:out value='${u.name}' />" onclick="openDeleteModalFromTrigger(this); return false;" class="inline-flex items-center gap-1.5 rounded-xl border border-red-200 bg-red-50 px-2.5 py-1.5 text-xs font-semibold text-red-600 transition hover:border-red-300 hover:bg-red-100">
                                <svg class="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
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
                            <td class="px-4 py-6 text-center text-slate-500" colspan="6">No users found.</td>
                          </tr>
                        </c:if>
                      </tbody>
                    </table>
                  </div>
                </div>
              </div>

              <!-- Pharmacies + medicines -->
              <div class="glass min-w-0 rounded-3xl p-4 shadow-soft sm:p-6">
                <h2 class="text-xl font-bold text-ink">Pharmacies & Medicines</h2>
                <p class="mt-1 text-sm text-slate-600">All registered pharmacies and their listed medicines.</p>

                <div class="mt-5 space-y-5">
                  <c:forEach var="p" items="${pharmacies}">
                    <article class="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm sm:p-5">
                      <!-- Pharmacy header (full width for readable name & address) -->
                      <div>
                        <h3 class="text-lg font-bold tracking-tight text-ink"><c:out value="${p.name}" /></h3>
                        <p class="mt-1 text-sm leading-6 text-slate-600"><c:out value="${p.address}" /></p>

                        <!-- Compact wrapping contact & location metadata -->
                        <div class="mt-3 flex flex-wrap items-center gap-2 text-xs text-slate-700">
                          <span class="mf-admin-panel-email inline-flex max-w-full items-center gap-1.5 rounded-lg border border-slate-200 bg-slate-50 px-2.5 py-1 mono">
                            <svg class="h-3.5 w-3.5 shrink-0 text-slate-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                              <rect x="3" y="5" width="18" height="14" rx="2" />
                              <path d="m3 7 9 6 9-6" />
                            </svg>
                            <c:out value="${p.email}" />
                          </span>
                          <span class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-slate-50 px-2.5 py-1 whitespace-nowrap">
                            <svg class="h-3.5 w-3.5 shrink-0 text-slate-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                              <path stroke-linecap="round" stroke-linejoin="round" d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 2 .7 2.9a2 2 0 0 1-.5 2.1L8.1 9.9a16 16 0 0 0 6 6l1.2-1.2a2 2 0 0 1 2.1-.5c.9.3 1.9.6 2.9.7A2 2 0 0 1 22 16.9Z" />
                            </svg>
                            <c:out value="${p.phone}" />
                          </span>
                          <c:if test="${not empty p.latitude and not empty p.longitude}">
                            <span class="inline-flex items-center rounded-lg border border-slate-100 bg-slate-50/70 px-2.5 py-1 mono text-[11px] text-slate-500 whitespace-nowrap">
                              <c:out value="${p.latitude}" />, <c:out value="${p.longitude}" />
                            </span>
                          </c:if>
                        </div>
                      </div>

                      <!-- Dedicated action row -->
                      <div class="mt-4 flex flex-wrap items-center gap-2.5 border-t border-slate-100 pt-3.5">
                        <button type="button" data-reset-pharmacy-id="<c:out value='${p.pharmacy_id}' />" data-reset-pharmacy-name="<c:out value='${p.name}' />" onclick="openResetPasswordModalFromTrigger(this); return false;" class="inline-flex items-center justify-center gap-1.5 rounded-xl border border-amber-200 bg-amber-50 px-3.5 py-2 text-xs font-semibold text-amber-800 transition hover:border-amber-300 hover:bg-amber-100 sm:text-sm">
                          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                            <circle cx="8" cy="12" r="4" stroke="currentColor" stroke-width="1.8" />
                            <path d="M12 12h9M18 12v3M21 12v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                          </svg>
                          Reset Password
                        </button>
                        <button type="button" data-delete-type="Pharmacy" data-delete-param="deletePharmacyId" data-delete-id="<c:out value='${p.pharmacy_id}' />" data-delete-name="<c:out value='${p.name}' />" onclick="openDeleteModalFromTrigger(this); return false;" class="inline-flex items-center justify-center gap-1.5 rounded-xl border border-red-200 bg-red-50 px-3.5 py-2 text-xs font-semibold text-red-600 transition hover:border-red-300 hover:bg-red-100 sm:text-sm">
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

                      <div class="mt-4 overflow-hidden rounded-xl border border-slate-200">
                        <div class="overflow-x-auto">
                          <table class="min-w-full bg-white text-left text-[13px]">
                            <thead class="border-b border-slate-200 bg-slate-50 text-[11px] font-semibold uppercase tracking-wider text-slate-600">
                              <tr>
                                <th class="min-w-[10rem] px-3.5 py-2.5">Medicine</th>
                                <th class="px-3 py-2.5 text-right whitespace-nowrap">Price</th>
                                <th class="px-3 py-2.5 text-right whitespace-nowrap">Stock</th>
                                <th class="px-3 py-2.5 text-right whitespace-nowrap">Rating</th>
                                <th class="w-16 px-3.5 py-2.5 text-right whitespace-nowrap">Actions</th>
                              </tr>
                            </thead>
                            <tbody class="divide-y divide-slate-100">
                              <c:forEach var="m" items="${meds}">
                                <tr class="align-middle transition hover:bg-orange-50/40">
                                  <td class="px-3.5 py-2.5 font-semibold text-ink"><c:out value="${m.name}" /></td>
                                  <td class="px-3 py-2.5 text-right mono tabular-nums whitespace-nowrap text-slate-700"><c:out value="${m.price}" /></td>
                                  <td class="px-3 py-2.5 text-right mono tabular-nums whitespace-nowrap text-slate-700"><c:out value="${m.stock}" /></td>
                                  <td class="px-3 py-2.5 text-right mono tabular-nums whitespace-nowrap text-slate-700"><c:out value="${m.rating}" /></td>
                                  <td class="px-3.5 py-2.5 text-right whitespace-nowrap">
                                    <button type="button" data-delete-type="Medicine" data-delete-param="deleteMedicineId" data-delete-id="<c:out value='${m.id}' />" data-delete-name="<c:out value='${m.name}' />" onclick="openDeleteModalFromTrigger(this); return false;" class="inline-flex h-8 w-8 items-center justify-center rounded-lg border border-red-200 bg-red-50 text-red-600 transition hover:border-red-300 hover:bg-red-100" title="Delete medicine" aria-label="Delete medicine">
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
                    </article>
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
  <div id="deleteModal" class="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto px-4 py-4 transition-opacity duration-200 ease-out modal-hidden sm:py-6" aria-hidden="true">
    <div id="deleteModalOverlay" class="fixed inset-0 bg-slate-950/55 backdrop-blur-sm"></div>
    <div id="deleteModalCard" class="glass mf-admin-panel-modal-card relative z-10 w-full max-w-md rounded-3xl p-5 shadow-soft transition duration-200 ease-out modal-card-hidden sm:p-7" role="dialog" aria-modal="true" aria-labelledby="deleteModalTitle" aria-describedby="deleteModalDescription">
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

  <!-- Pharmacy password reset confirmation + one-time temporary password modal -->
  <div id="resetPasswordModal" class="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto px-4 py-4 transition-opacity duration-200 ease-out modal-hidden sm:py-6" aria-hidden="true">
    <div id="resetPasswordOverlay" class="fixed inset-0 bg-slate-950/55 backdrop-blur-sm"></div>
    <div id="resetPasswordCard" class="glass mf-admin-panel-modal-card relative z-10 w-full max-w-md rounded-3xl p-5 shadow-soft transition duration-200 ease-out modal-card-hidden sm:p-7" role="dialog" aria-modal="true" aria-labelledby="resetPasswordTitle">
      <div id="resetPasswordConfirmView">
        <div class="flex items-start gap-4">
          <div class="flex h-14 w-14 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-br from-orange-100 to-pink-100 text-orange-600 shadow-sm">
            <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" aria-hidden="true">
              <circle cx="8" cy="12" r="4" stroke="currentColor" stroke-width="1.8" />
              <path d="M12 12h9M18 12v3M21 12v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
            </svg>
          </div>
          <div class="min-w-0 flex-1">
            <p class="text-xs font-semibold uppercase tracking-[0.24em] text-orange-600">Confirm Reset</p>
            <h3 id="resetPasswordTitle" class="mt-2 text-2xl font-bold text-ink">Reset Pharmacy Password</h3>
            <p class="mt-2 text-sm leading-6 text-slate-600">
              Generate a new one-time temporary password for this pharmacy?
            </p>
          </div>
        </div>

        <div class="mt-5 rounded-2xl border border-orange-100 bg-orange-50/80 px-4 py-3">
          <p class="text-xs font-semibold uppercase tracking-[0.18em] text-slate-500">Selected Pharmacy</p>
          <p id="resetPasswordPharmacyName" class="mt-2 break-words text-sm font-semibold text-ink">Pharmacy</p>
          <p class="mt-3 text-sm text-red-600">The existing password will immediately stop working.</p>
        </div>

        <p id="resetPasswordError" class="mt-4 hidden rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700" role="alert"></p>

        <div class="mt-6 flex flex-col-reverse gap-3 sm:flex-row sm:justify-end">
          <button id="resetPasswordCancel" type="button" class="inline-flex items-center justify-center rounded-2xl border border-slate-200 bg-white/85 px-5 py-3 text-sm font-semibold text-slate-700 transition hover:border-slate-300 hover:bg-white">
            Cancel
          </button>
          <button id="resetPasswordConfirm" type="button" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-5 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl disabled:cursor-not-allowed disabled:opacity-60">
            Confirm Reset
          </button>
        </div>
      </div>

      <div id="resetPasswordResultView" class="hidden">
        <p class="text-xs font-semibold uppercase tracking-[0.24em] text-emerald-700">Password Reset</p>
        <h3 class="mt-2 text-2xl font-bold text-ink">Temporary Password</h3>
        <p class="mt-2 text-sm text-slate-600">
          Generated for <span id="resetResultPharmacyName" class="font-semibold text-ink">Pharmacy</span>.
        </p>

        <div class="mt-5 flex flex-wrap items-center justify-between gap-2.5 rounded-2xl border border-slate-200 bg-white px-4 py-3 sm:flex-nowrap sm:gap-3">
          <span id="resetTempPasswordValue" class="mono min-w-0 select-all break-all text-sm font-bold text-ink sm:text-base"></span>
          <button id="resetPasswordCopyBtn" type="button" class="shrink-0 rounded-xl border border-orange-200 bg-orange-50 px-3 py-2 text-xs font-semibold text-orange-700 transition hover:border-orange-300 hover:bg-orange-100">
            Copy
          </button>
        </div>
        <p id="resetCopyStatus" class="sr-only" aria-live="polite"></p>

        <p class="mt-4 rounded-2xl border border-amber-200 bg-amber-50 px-4 py-3 text-xs leading-5 text-amber-900">
          This password is displayed only once and will not be shown again after you close this dialog or refresh the page. Share it only with the verified pharmacy owner.
        </p>

        <div class="mt-6 flex justify-end">
          <button id="resetPasswordDone" type="button" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
            Done
          </button>
        </div>
      </div>
    </div>
  </div>

  <script>
    (function () {
      const resetUrl = "<c:out value='${resetPharmacyPasswordUrl}' />";
      const csrfToken = "<c:out value='${adminDashboardCsrfToken}' />";
      const modal = document.getElementById("resetPasswordModal");
      const overlay = document.getElementById("resetPasswordOverlay");
      const card = document.getElementById("resetPasswordCard");
      const confirmView = document.getElementById("resetPasswordConfirmView");
      const resultView = document.getElementById("resetPasswordResultView");
      const pharmacyNameEl = document.getElementById("resetPasswordPharmacyName");
      const resultPharmacyNameEl = document.getElementById("resetResultPharmacyName");
      const errorEl = document.getElementById("resetPasswordError");
      const cancelBtn = document.getElementById("resetPasswordCancel");
      const confirmBtn = document.getElementById("resetPasswordConfirm");
      const tempPasswordEl = document.getElementById("resetTempPasswordValue");
      const copyBtn = document.getElementById("resetPasswordCopyBtn");
      const copyStatusEl = document.getElementById("resetCopyStatus");
      const doneBtn = document.getElementById("resetPasswordDone");
      let activePharmacyId = "";
      let submitting = false;
      let previousActiveElement = null;

      function clearSensitiveState() {
        tempPasswordEl.textContent = "";
        copyBtn.textContent = "Copy";
        if (copyStatusEl) {
          copyStatusEl.textContent = "";
        }
      }

      function closeModal() {
        clearSensitiveState();
        activePharmacyId = "";
        submitting = false;
        confirmBtn.disabled = false;
        confirmBtn.textContent = "Confirm Reset";
        errorEl.classList.add("hidden");
        errorEl.textContent = "";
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
          closeModal();
        }
      }

      function showError(message) {
        errorEl.textContent = message;
        errorEl.classList.remove("hidden");
      }

      window.openResetPasswordModalFromTrigger = function (trigger) {
        const pharmacyId = (trigger.getAttribute("data-reset-pharmacy-id") || "").trim();
        const pharmacyName = (trigger.getAttribute("data-reset-pharmacy-name") || "Pharmacy").trim();
        if (!pharmacyId) {
          return;
        }
        clearSensitiveState();
        previousActiveElement = document.activeElement;
        activePharmacyId = pharmacyId;
        pharmacyNameEl.textContent = pharmacyName;
        resultPharmacyNameEl.textContent = pharmacyName;
        confirmView.classList.remove("hidden");
        resultView.classList.add("hidden");
        errorEl.classList.add("hidden");
        errorEl.textContent = "";
        confirmBtn.disabled = false;
        confirmBtn.textContent = "Confirm Reset";
        submitting = false;

        modal.classList.remove("modal-hidden");
        modal.classList.add("modal-visible");
        card.classList.remove("modal-card-hidden");
        card.classList.add("modal-card-visible");
        modal.setAttribute("aria-hidden", "false");
        document.body.classList.add("overflow-hidden");
        document.addEventListener("keydown", handleKeydown);
        window.setTimeout(function () {
          cancelBtn.focus();
        }, 20);
      };

      confirmBtn.addEventListener("click", function () {
        if (submitting || !activePharmacyId) {
          return;
        }
        submitting = true;
        confirmBtn.disabled = true;
        confirmBtn.textContent = "Resetting...";
        errorEl.classList.add("hidden");

        fetch(resetUrl, {
          method: "POST",
          headers: {
            "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8",
          },
          cache: "no-store",
          body: "pharmacyId=" + encodeURIComponent(activePharmacyId) + "&_csrf=" + encodeURIComponent(csrfToken),
        })
          .then(function (response) {
            return response.json().then(function (data) {
              return { ok: response.ok, data: data };
            });
          })
          .then(function (result) {
            if (!result.ok || !result.data || !result.data.success || !result.data.temporaryPassword) {
              const msg = (result.data && result.data.message)
                ? result.data.message
                : "Unable to reset password. Existing password was not changed.";
              throw new Error(msg);
            }
            resultPharmacyNameEl.textContent = result.data.pharmacyName || pharmacyNameEl.textContent;
            tempPasswordEl.textContent = result.data.temporaryPassword;
            confirmView.classList.add("hidden");
            resultView.classList.remove("hidden");
            submitting = false;
            window.setTimeout(function () {
              copyBtn.focus();
            }, 20);
          })
          .catch(function (err) {
            submitting = false;
            confirmBtn.disabled = false;
            confirmBtn.textContent = "Confirm Reset";
            showError(err && err.message ? err.message : "Unable to reset password. Existing password was not changed.");
          });
      });

      function fallbackCopy(value) {
        const area = document.createElement("textarea");
        area.value = value;
        area.setAttribute("readonly", "");
        area.style.position = "fixed";
        area.style.opacity = "0";
        document.body.appendChild(area);
        area.select();
        try {
          return document.execCommand("copy");
        } catch (err) {
          return false;
        } finally {
          document.body.removeChild(area);
        }
      }

      copyBtn.addEventListener("click", function () {
        const value = tempPasswordEl.textContent || "";
        if (!value) {
          return;
        }
        function handleCopy(ok) {
          copyBtn.textContent = ok ? "Copied" : "Failed";
          if (copyStatusEl) {
            copyStatusEl.textContent = ok ? "Temporary password copied." : "Copy failed.";
          }
          window.setTimeout(function () {
            copyBtn.textContent = "Copy";
          }, 1400);
        }
        if (navigator.clipboard && typeof navigator.clipboard.writeText === "function") {
          navigator.clipboard.writeText(value).then(function () {
            handleCopy(true);
          }).catch(function () {
            handleCopy(fallbackCopy(value));
          });
        } else {
          handleCopy(fallbackCopy(value));
        }
      });

      overlay.addEventListener("click", closeModal);
      cancelBtn.addEventListener("click", closeModal);
      doneBtn.addEventListener("click", closeModal);
    })();
  </script>
</body>
</html>
