<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList,java.util.Collections,java.util.Comparator,java.util.LinkedHashMap,java.util.List,java.util.Map"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%
if (!Boolean.TRUE.equals(request.getAttribute("hasBackendMedicines"))) {
  request.getRequestDispatcher("/search").forward(request, response);
  return;
}

List<Map<String, String>> medicines =
    (List<Map<String, String>>) request.getAttribute("medicines");

if (medicines == null) {
    medicines = new ArrayList<>();
}
%>

<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Search Medicine</title>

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

    .serif {
      font-family: "Spectral", serif;
    }

    .glass {
      background: rgba(255, 255, 255, 0.75);
      backdrop-filter: blur(14px);
      border: 1px solid rgba(255, 255, 255, 0.7);
    }
  </style>
</head>

<body class="text-ink" data-search-url="<c:url value='/search.jsp' />">
  <div class="min-h-screen flex flex-col">
    <jsp:include page="/includes/navbar.jsp">
      <jsp:param name="active" value="search" />
    </jsp:include>

    <main class="flex-1">
      <section class="relative z-0 overflow-hidden px-4 py-12 sm:px-6 sm:py-16 lg:py-20" style="background: var(--bg-gradient)">
        <div class="absolute right-20 top-20 h-72 w-72 rounded-full bg-teal/30 blur-3xl"></div>
        <div class="absolute -bottom-10 -left-10 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>
        <div class="mx-auto flex max-w-5xl flex-col items-center text-center">
          <span class="inline-flex items-center gap-2 rounded-full bg-white/70 px-4 py-2 text-xs font-semibold uppercase tracking-[0.2em] text-teal">
            Smart pharmacy search
          </span>
          <h1 class="mt-6 text-4xl font-bold text-ink sm:text-5xl">Find Medicines Near You</h1>
          <p class="mt-4 max-w-2xl text-base text-slate-600 sm:text-lg">
            Search medicines and compare prices from nearby pharmacies
            instantly.
          </p>
          <div class="mt-8 w-full max-w-3xl">
            <!-- <div
              class="glass flex flex-col gap-3 rounded-2xl p-3 shadow-soft sm:flex-row sm:items-center sm:rounded-full">
              <div class="relative flex-1">
                <span
                  class="pointer-events-none absolute inset-y-0 left-4 flex items-center text-slate-400">
                  <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                      d="M21 21l-4.35-4.35M10 18a8 8 0 1 1 0-16 8 8 0 0 1 0 16z" />
                  </svg>
                </span>
                <input id="searchInput" type="text" name="query"
                  value="${searchQuery}"
                  placeholder="Search medicine (e.g. Paracetamol 500mg)"
                  class="w-full rounded-full border border-slate-200 bg-white py-3 pl-12 pr-4 text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-teal/50" />
              </div>
              <button type="button" data-search-trigger
                class="w-full rounded-full bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-md transition hover:scale-105 sm:w-auto">
                Search
              </button>
            </div> -->

            <form id="searchForm" action="search" method="get" class="glass flex flex-col gap-3 rounded-2xl p-3 shadow-soft sm:flex-row sm:items-center sm:rounded-full">
              <div class="relative flex-1">
                <input id="searchInput" type="text" name="query" value="${searchQuery}" placeholder="Search medicine (e.g. Paracetamol 500mg)" class="w-full rounded-full border border-slate-200 bg-white py-3 pl-12 pr-4 text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-teal/50" />
              </div>
              <input type="hidden" name="sort" value="${selectedSort}" />
              <input type="hidden" name="distance" value="${selectedDistance}" />
              <input type="hidden" name="rating" value="${selectedRating}" />
              <c:if test="${not empty selectedPharmacyId}">
                <input type="hidden" name="pharmacyId" value="<c:out value='${selectedPharmacyId}' />" />
              </c:if>
              <c:if test="${availabilityOnly}">
                <input type="hidden" name="availability" value="on" />
              </c:if>

              <button type="submit" class="w-full rounded-full bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-md transition hover:scale-105 sm:w-auto">
                Search
              </button>
            </form>
          </div>
        </div>
      </section>

      <section class="mx-auto w-full max-w-6xl px-4 pb-6 sm:px-6">
        <div class="rounded-2xl bg-white/80 p-4 shadow-soft sm:p-6">
          <form id="filtersForm" action="search" method="get">
            <input type="hidden" name="query" value="${searchQuery}" />
            <c:if test="${not empty selectedPharmacyId}">
              <input type="hidden" name="pharmacyId" value="<c:out value='${selectedPharmacyId}' />" />
            </c:if>
            <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              <div data-select-card data-select-target="sortPriceSelect" tabindex="0" role="button" aria-haspopup="listbox" aria-label="Sort medicines by price" class="flex cursor-pointer items-center justify-between rounded-xl border px-4 py-3 text-sm font-medium shadow-sm transition hover:shadow-md focus:outline-none focus:ring-2 focus:ring-teal/40 ${hasPriceFilter ? 'border-orange-200 bg-orange-50 text-orange-700' : 'border-transparent bg-white text-slate-600'}">
                <span class="flex items-center gap-2">
                  <svg class="h-4 w-4 text-teal" viewBox="0 0 24 24" fill="none" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 7h10l3 4-8 8-8-8 3-4z" />
                    <circle cx="15" cy="11" r="1.5" fill="currentColor" stroke="none" />
                  </svg>
                  Sort by Price
                </span>
                <select id="sortPriceSelect" name="sort" class="rounded-lg bg-transparent px-2 py-1 text-current focus:outline-none" aria-label="Sort by price" data-auto-submit="true">
                  <option value="">Any Price</option>
                  <option value="low" <c:if test="${selectedSort eq 'low'}">selected</c:if>>Low to High</option>
                  <option value="high" <c:if test="${selectedSort eq 'high'}">selected</c:if>>High to Low</option>
                </select>
              </div>

              <div data-select-card data-select-target="distanceSelect" tabindex="0" role="button" aria-haspopup="listbox" aria-label="Sort medicines by distance" class="flex cursor-pointer items-center justify-between rounded-xl border px-4 py-3 text-sm font-medium shadow-sm transition hover:shadow-md focus:outline-none focus:ring-2 focus:ring-teal/40 ${hasDistanceFilter ? 'border-orange-200 bg-orange-50 text-orange-700' : 'border-transparent bg-white text-slate-600'}">
                <span class="flex items-center gap-2">
                  <svg class="h-4 w-4 text-teal" viewBox="0 0 24 24" fill="none" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 22s7-7.5 7-12a7 7 0 1 0-14 0c0 4.5 7 12 7 12z" />
                    <circle cx="12" cy="10" r="2.5" />
                  </svg>
                  Sort by Distance
                </span>
                <select id="distanceSelect" name="distance" class="rounded-lg bg-transparent px-2 py-1 text-current focus:outline-none" aria-label="Sort by distance" data-auto-submit="true">
                  <option value="">Any Distance</option>
                  <option value="near" <c:if test="${selectedDistance eq 'near'}">selected</c:if>>Nearest</option>
                  <option value="far" <c:if test="${selectedDistance eq 'far'}">selected</c:if>>Farthest</option>
                </select>
              </div>

              <label class="flex cursor-pointer items-center gap-3 rounded-xl border px-4 py-3 text-sm font-medium shadow-sm transition hover:shadow-md ${hasAvailabilityFilter ? 'border-orange-200 bg-orange-50 text-orange-700' : 'border-transparent bg-white text-slate-600'}">
                <input type="checkbox" name="availability" value="on" class="h-4 w-4 rounded border-slate-300 text-teal focus:ring-teal" data-auto-submit="true" <c:if test="${availabilityOnly}">checked</c:if> />
                <span class="flex items-center gap-2">
                  <svg class="h-4 w-4 text-teal" viewBox="0 0 24 24" fill="none" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z" />
                  </svg>
                  In Stock Only
                </span>
              </label>

              <div data-select-card data-select-target="ratingSelect" tabindex="0" role="button" aria-haspopup="listbox" aria-label="Filter pharmacies by rating" class="flex cursor-pointer items-center justify-between rounded-xl border px-4 py-3 text-sm font-medium shadow-sm transition hover:shadow-md focus:outline-none focus:ring-2 focus:ring-teal/40 ${hasRatingFilter ? 'border-orange-200 bg-orange-50 text-orange-700' : 'border-transparent bg-white text-slate-600'}">
                <span class="flex items-center gap-2">
                  <svg class="h-4 w-4 text-teal" viewBox="0 0 24 24" fill="currentColor">
                    <path d="M12 17.3l-5.2 3 1.4-5.9L3 9.8l6-.5L12 3.7l3 5.6 6 .5-4.2 4.6 1.4 5.9z" />
                  </svg>
                  Pharmacy Rating
                </span>
                <select id="ratingSelect" name="rating" class="rounded-lg bg-transparent px-2 py-1 text-current focus:outline-none" aria-label="Filter by pharmacy rating" data-auto-submit="true">
                  <option value="">Any Rating</option>
                  <option value="4.0" <c:if test="${selectedRating eq '4.0'}">selected</c:if>>4.0+</option>
                  <option value="4.5" <c:if test="${selectedRating eq '4.5'}">selected</c:if>>4.5+</option>
                </select>
              </div>
            </div>
          </form>

          <c:if test="${(empty sessionScope.userEmail and empty sessionScope.role) or sessionScope.role eq 'USER'}">
            <c:set var="hasSessionLocation" value="${not empty sessionScope.userLat and (not empty sessionScope.userLon or not empty sessionScope.userLng)}" />
            <div id="locationControl" data-location-set="${hasSessionLocation}" class="mt-4 flex flex-col gap-3 rounded-xl border px-4 py-3 sm:flex-row sm:items-center sm:justify-between ${hasSessionLocation ? 'border-emerald-200 bg-emerald-50/70' : 'border-orange-100 bg-orange-50/60'}">
              <div class="flex min-w-0 items-start gap-3 sm:items-center">
                <span id="locationIconWrap" class="mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-full sm:mt-0 ${hasSessionLocation ? 'bg-emerald-100 text-emerald-700' : 'bg-white text-orange-500 shadow-sm'}" aria-hidden="true">
                  <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M12 21s7-5.5 7-11a7 7 0 1 0-14 0c0 5.5 7 11 7 11z" />
                    <circle cx="12" cy="10" r="2.5" />
                  </svg>
                </span>
                <div class="min-w-0 text-sm">
                  <div class="flex flex-wrap items-center gap-2">
                    <span id="locationStatusLabel" class="font-semibold ${hasSessionLocation ? 'text-emerald-800' : 'text-ink'}">
                      <c:choose>
                        <c:when test="${hasSessionLocation}">Location enabled</c:when>
                        <c:otherwise>Location not set</c:otherwise>
                      </c:choose>
                    </span>
                  </div>
                  <p id="locationStatusMessage" aria-live="polite" class="mt-0.5 text-xs sm:text-sm ${hasSessionLocation ? 'text-emerald-700' : 'text-slate-600'}">
                    <c:choose>
                      <c:when test="${hasSessionLocation}">Pharmacy distances reflect your saved location.</c:when>
                      <c:otherwise>Share your location to see pharmacy distances.</c:otherwise>
                    </c:choose>
                  </p>
                </div>
              </div>
              <button id="useLocationBtn" type="button" class="inline-flex w-full shrink-0 items-center justify-center gap-2 rounded-full px-4 py-2 text-sm font-semibold transition focus:outline-none focus:ring-4 focus:ring-orange-100 disabled:cursor-not-allowed disabled:opacity-70 sm:w-auto ${hasSessionLocation ? 'border border-orange-200 bg-white text-orange-600 hover:border-orange-300 hover:bg-orange-50' : 'bg-gradient-to-r from-orange-500 to-pink-500 text-white shadow-sm hover:scale-[1.02] hover:shadow-md'}">
                <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                  <circle cx="12" cy="12" r="3" />
                  <path stroke-linecap="round" d="M12 2v3M12 19v3M2 12h3M19 12h3" />
                </svg>
                <span id="useLocationBtnLabel">
                  <c:choose>
                    <c:when test="${hasSessionLocation}">Update Location</c:when>
                    <c:otherwise>Use My Location</c:otherwise>
                  </c:choose>
                </span>
              </button>
            </div>
          </c:if>
        </div>
      </section>

      <section class="mx-auto w-full max-w-6xl px-4 pb-16 sm:px-6">
        <c:if test="${not empty selectedPharmacyName}">
          <c:url var="allPharmaciesUrl" value="/search">
            <c:if test="${not empty searchQuery}"><c:param name="query" value="${searchQuery}" /></c:if>
            <c:if test="${not empty selectedSort}"><c:param name="sort" value="${selectedSort}" /></c:if>
            <c:if test="${not empty selectedDistance}"><c:param name="distance" value="${selectedDistance}" /></c:if>
            <c:if test="${not empty selectedRating}"><c:param name="rating" value="${selectedRating}" /></c:if>
            <c:if test="${availabilityOnly}"><c:param name="availability" value="on" /></c:if>
          </c:url>
          <div id="selectedPharmacyBanner" class="mb-6 flex flex-col gap-3 rounded-2xl border border-orange-200 bg-orange-50/80 px-5 py-3.5 shadow-sm sm:flex-row sm:items-center sm:justify-between">
            <p class="text-sm text-ink">
              Showing medicines from <span class="font-bold"><c:out value="${selectedPharmacyName}" /></span>
            </p>
            <a href="${allPharmaciesUrl}" class="inline-flex shrink-0 items-center justify-center rounded-full border border-orange-200 bg-white px-4 py-1.5 text-xs font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-50">
              Show all pharmacies
            </a>
          </div>
        </c:if>

        <c:if test="${empty medicines}">
          <div id="emptyState" class="flex flex-col items-center justify-center gap-3 rounded-2xl border border-dashed border-slate-300 bg-white/70 px-6 py-16 text-center text-slate-500">
            <c:choose>
              <c:when test="${invalidPharmacyFilter}">
                <p class="text-lg font-medium text-ink">The selected pharmacy could not be found.</p>
                <a href="<c:url value='/search' />" class="inline-flex items-center justify-center rounded-full border border-orange-200 bg-orange-50 px-5 py-2 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                  Browse all pharmacies
                </a>
              </c:when>
              <c:when test="${not empty selectedPharmacyName and empty searchQuery}">
                <p class="text-lg font-medium">No matching medicines found at <c:out value="${selectedPharmacyName}" />.</p>
                <a href="${allPharmaciesUrl}" class="inline-flex items-center justify-center rounded-full border border-orange-200 bg-orange-50 px-5 py-2 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                  Show all pharmacies
                </a>
              </c:when>
              <c:when test="${not empty selectedPharmacyName}">
                <p class="text-lg font-medium">No medicines found for &ldquo;<c:out value="${searchQuery}" />&rdquo; at <c:out value="${selectedPharmacyName}" />.</p>
                <a href="${allPharmaciesUrl}" class="inline-flex items-center justify-center rounded-full border border-orange-200 bg-orange-50 px-5 py-2 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                  Show all pharmacies
                </a>
              </c:when>
              <c:when test="${empty searchQuery}">
                <p class="text-lg font-medium">No medicines available yet. Ask a pharmacy partner to add listings.</p>
              </c:when>
              <c:otherwise>
                <p class="text-lg font-medium">No medicines found for "${searchQuery}"</p>
              </c:otherwise>
            </c:choose>
          </div>
        </c:if>

        <c:if test="${not empty medicines}">
          <div id="resultsGrid" class="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            <c:forEach var="med" items="${medicines}">
              <c:url var="detailUrl" value="/MedicineDetailsServlet">
                <c:param name="id" value="${med.id}" />
                <c:param name="pharmacyEmail" value="${med.pharmacyEmail}" />
              </c:url>

              <article class="result-card flex flex-col gap-4 rounded-xl border border-slate-100 bg-white p-5 shadow-soft transition duration-200 hover:-translate-y-1 hover:shadow-xl">
                <div class="flex items-start justify-between gap-4">
                  <div>
                    <h3 class="text-lg font-semibold text-ink">${med.name}</h3>
                    <p class="text-sm text-slate-500">${med.pharmacyName}</p>
                  </div>
                  <span class="rounded-full bg-mint/20 px-3 py-1 text-xs font-semibold text-mint">Listed</span>
                </div>
                <div class="flex items-center justify-between text-sm text-slate-600">
                  <span class="font-semibold text-ink">&#8377;<c:out value="${empty med.price ? '0' : med.price}" /></span>
                  <span>Stock: <c:out value="${empty med.stock ? '0' : med.stock}" /></span>
                </div>
                <div class="text-sm text-slate-600">
                  Distance:
                  <c:choose>
                    <c:when test="${empty med.distance or med.distance eq 'N/A'}">N/A</c:when>
                    <c:otherwise><fmt:formatNumber value="${med.distance}" maxFractionDigits="1" /> km</c:otherwise>
                  </c:choose>
                </div>
                <div class="mt-auto">
                  <c:choose>
                    <c:when test="${sessionScope.role eq 'USER'}">
                      <div class="grid grid-cols-2 gap-3">
                        <a href="${detailUrl}" class="block w-full rounded-lg border border-orange-200 bg-orange-50 px-4 py-2 text-center text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                          View Details
                        </a>
                        <form method="post" action="MedicineDetailsServlet" class="w-full">
                          <input type="hidden" name="addToCart" value="true" />
                          <input type="hidden" name="id" value="${med.id}" />
                          <input type="hidden" name="name" value="${med.name}" />
                          <input type="hidden" name="price" value="${empty med.price ? '0' : med.price}" />
                          <input type="hidden" name="pharmacyName" value="${med.pharmacyName}" />
                          <input type="hidden" name="pharmacyEmail" value="${med.pharmacyEmail}" />
                          <input type="hidden" name="stripInfo" value="${empty med.stripInfo ? '1 strip = 10 tablets' : med.stripInfo}" />
                          <input type="hidden" name="tabletsPerStrip" value="${empty med.tabletsPerStrip ? '10' : med.tabletsPerStrip}" />
                          <input type="hidden" name="available" value="${not empty med.stock and med.stock ne '0'}" />
                          <input type="hidden" name="quantity" value="1" />
                          <button type="submit" class="block w-full rounded-lg border border-pink-200 bg-pink-50 px-4 py-2 text-center text-sm font-semibold text-pink-600 transition hover:border-pink-300 hover:bg-pink-100">
                            Add to Cart
                          </button>
                        </form>
                      </div>
                    </c:when>
                    <c:otherwise>
                      <a href="${detailUrl}" class="block w-full rounded-lg border border-orange-200 bg-orange-50 px-4 py-2 text-center text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                        View Details
                      </a>
                    </c:otherwise>
                  </c:choose>
                </div>
              </article>
            </c:forEach>
          </div>
        </c:if>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <script>
    (function () {
      var locationUrl = "<c:url value='/set-location' />";
      var searchRouteUrl = "<c:url value='/search' />";

      function buildReloadUrl() {
        var params = new URLSearchParams();
        var searchInput = document.getElementById("searchInput");
        var sortSelect = document.getElementById("sortPriceSelect");
        var distanceSelect = document.getElementById("distanceSelect");
        var ratingSelect = document.getElementById("ratingSelect");
        var availabilityInput = document.querySelector("#filtersForm input[name='availability']");
        var pharmacyIdInput = document.querySelector("#searchForm input[name='pharmacyId']");

        var query = searchInput ? searchInput.value.trim() : "";
        if (query) {
          params.set("query", query);
        }
        if (pharmacyIdInput && pharmacyIdInput.value) {
          params.set("pharmacyId", pharmacyIdInput.value);
        }
        if (sortSelect && sortSelect.value) {
          params.set("sort", sortSelect.value);
        }
        if (distanceSelect && distanceSelect.value) {
          params.set("distance", distanceSelect.value);
        }
        if (ratingSelect && ratingSelect.value) {
          params.set("rating", ratingSelect.value);
        }
        if (availabilityInput && availabilityInput.checked) {
          params.set("availability", "on");
        }

        var qs = params.toString();
        return qs ? (searchRouteUrl + "?" + qs) : searchRouteUrl;
      }

      function setButtonBusy(button, labelEl, busy, idleText) {
        if (button) {
          button.disabled = busy;
        }
        if (labelEl) {
          labelEl.textContent = busy ? "Getting location..." : idleText;
        }
      }

      function showStatus(control, iconWrap, labelEl, messageEl, state, labelText, messageText) {
        if (labelEl) {
          labelEl.textContent = labelText;
        }
        if (messageEl) {
          messageEl.textContent = messageText;
        }

        if (!control) {
          return;
        }

        control.classList.remove(
          "border-orange-100", "bg-orange-50/60",
          "border-emerald-200", "bg-emerald-50/70",
          "border-red-200", "bg-red-50/70"
        );
        if (labelEl) {
          labelEl.classList.remove("text-ink", "text-emerald-800", "text-red-700");
        }
        if (messageEl) {
          messageEl.classList.remove("text-slate-600", "text-emerald-700", "text-red-600");
        }
        if (iconWrap) {
          iconWrap.classList.remove(
            "bg-white", "text-orange-500", "shadow-sm",
            "bg-emerald-100", "text-emerald-700",
            "bg-red-100", "text-red-600"
          );
        }

        if (state === "success") {
          control.classList.add("border-emerald-200", "bg-emerald-50/70");
          if (labelEl) labelEl.classList.add("text-emerald-800");
          if (messageEl) messageEl.classList.add("text-emerald-700");
          if (iconWrap) iconWrap.classList.add("bg-emerald-100", "text-emerald-700");
        } else if (state === "error") {
          control.classList.add("border-red-200", "bg-red-50/70");
          if (labelEl) labelEl.classList.add("text-red-700");
          if (messageEl) messageEl.classList.add("text-red-600");
          if (iconWrap) iconWrap.classList.add("bg-red-100", "text-red-600");
        } else {
          control.classList.add("border-orange-100", "bg-orange-50/60");
          if (labelEl) labelEl.classList.add("text-ink");
          if (messageEl) messageEl.classList.add("text-slate-600");
          if (iconWrap) iconWrap.classList.add("bg-white", "text-orange-500", "shadow-sm");
        }
      }

      function initLocationControl() {
        var control = document.getElementById("locationControl");
        var button = document.getElementById("useLocationBtn");
        var btnLabel = document.getElementById("useLocationBtnLabel");
        var iconWrap = document.getElementById("locationIconWrap");
        var statusLabel = document.getElementById("locationStatusLabel");
        var statusMessage = document.getElementById("locationStatusMessage");

        if (!control || !button) {
          return;
        }

        var alreadyEnabled = control.getAttribute("data-location-set") === "true";
        var idleButtonText = alreadyEnabled ? "Update Location" : "Use My Location";
        var fallbackLabel = alreadyEnabled ? "Location enabled" : "Location not set";

        button.addEventListener("click", function () {
          if (!navigator.geolocation) {
            showStatus(
              control, iconWrap, statusLabel, statusMessage,
              "error",
              fallbackLabel,
              "Geolocation is not supported by your browser. You can continue searching medicines normally."
            );
            return;
          }

          setButtonBusy(button, btnLabel, true, idleButtonText);
          showStatus(
            control, iconWrap, statusLabel, statusMessage,
            alreadyEnabled ? "success" : "idle",
            fallbackLabel,
            "Requesting browser location permission..."
          );

          navigator.geolocation.getCurrentPosition(
            function (position) {
              var lat = position.coords.latitude;
              var lng = position.coords.longitude;

              fetch(locationUrl, {
                method: "POST",
                headers: {
                  "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8",
                },
                body: "lat=" + encodeURIComponent(lat) + "&lng=" + encodeURIComponent(lng),
              })
                .then(function (response) {
                  if (!response.ok) {
                    throw new Error("http_error");
                  }
                  return response.json();
                })
                .then(function (data) {
                  if (!data || data.status !== "ok") {
                    throw new Error("invalid_response");
                  }

                  control.setAttribute("data-location-set", "true");
                  showStatus(
                    control, iconWrap, statusLabel, statusMessage,
                    "success",
                    "Location enabled",
                    "Location saved. Reloading results with pharmacy distances..."
                  );
                  if (btnLabel) {
                    btnLabel.textContent = "Location enabled";
                  }

                  window.setTimeout(function () {
                    window.location.assign(buildReloadUrl());
                  }, 350);
                })
                .catch(function () {
                  setButtonBusy(button, btnLabel, false, idleButtonText);
                  showStatus(
                    control, iconWrap, statusLabel, statusMessage,
                    "error",
                    fallbackLabel,
                    alreadyEnabled
                      ? "Unable to update your location right now. Keeping your previously saved location."
                      : "Unable to save your location right now. Distances remain N/A until location is saved."
                  );
                });
            },
            function (error) {
              setButtonBusy(button, btnLabel, false, idleButtonText);
              var message = "Unable to retrieve your location. You can continue searching medicines normally.";
              if (error && error.code === 1) {
                message = "Location permission was denied. Allow location access in your browser settings to see pharmacy distances.";
              } else if (error && error.code === 2) {
                message = "Your location is currently unavailable. Please try again later; search still works normally.";
              } else if (error && error.code === 3) {
                message = "Location request timed out. Please try again; search still works normally.";
              }

              showStatus(
                control, iconWrap, statusLabel, statusMessage,
                "error",
                fallbackLabel,
                message
              );
            },
            {
              enableHighAccuracy: true,
              timeout: 15000,
              maximumAge: 0,
            }
          );
        });
      }

      if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", initLocationControl);
      } else {
        initLocationControl();
      }
    })();
  </script>
  <script>
    (function () {
      function submitForm(form) {
        if (!form) {
          return;
        }

        if (typeof form.requestSubmit === "function") {
          form.requestSubmit();
          return;
        }

        form.submit();
      }

      function openSelect(select) {
        if (!select) {
          return;
        }

        select.focus();
        if (typeof select.showPicker === "function") {
          select.showPicker();
          return;
        }

        select.click();
      }

      function initSortControls() {
        document.querySelectorAll("[data-auto-submit='true']").forEach(function (field) {
          field.addEventListener("change", function () {
            submitForm(field.form);
          });
        });

        document.querySelectorAll("[data-select-card]").forEach(function (card) {
          var selectId = card.getAttribute("data-select-target");
          var select = document.getElementById(selectId);
          if (!select) {
            return;
          }

          card.addEventListener("click", function (event) {
            if (event.target === select) {
              return;
            }

            openSelect(select);
          });

          card.addEventListener("keydown", function (event) {
            if (event.key === "Enter" || event.key === " ") {
              event.preventDefault();
              openSelect(select);
            }
          });
        });
      }

      if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", initSortControls);
      } else {
        initSortControls();
      }
    })();
  </script>
  <script src="js/main.js"></script>
</body>

</html>
