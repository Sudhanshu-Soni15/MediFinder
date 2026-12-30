<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:url var="searchRouteUrl" value="/search" />
<c:url var="pharmacySignupUrl" value="/pharmacy_signup.jsp" />
<c:url var="loginUrl" value="/login.jsp" />

<jsp:include page="/includes/hero.jsp" />

<!-- Browse Medicines (Real Catalogue & Listing Data) -->
<section id="browse-medicines" class="scroll-mt-24 bg-white px-4 py-12 sm:px-6 sm:py-16">
  <div class="mx-auto max-w-7xl">
    <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <p class="text-xs font-semibold uppercase tracking-[0.22em] text-teal">Explore listings</p>
        <h2 class="mt-2 text-2xl font-bold tracking-tight text-ink sm:text-3xl">Browse medicines</h2>
        <p class="mt-2 max-w-2xl text-sm text-slate-600 sm:text-base">
          Jump straight into active pharmacy listings by category, active salt, or brand.
        </p>
      </div>
      <a href="${searchRouteUrl}" class="inline-flex w-full items-center justify-center rounded-full border border-orange-200 bg-orange-50 px-5 py-2.5 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100 focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100 sm:w-auto">
        View all listings
      </a>
    </div>

    <c:choose>
      <c:when test="${empty homepageCategories and empty homepageGenericNames and empty homepageBrands}">
        <div class="mt-8 rounded-2xl border border-dashed border-slate-300 bg-slate-50/80 px-6 py-10 text-center">
          <p class="text-sm font-medium text-slate-700 sm:text-base">
            Categories, active salts, and brands will appear here once pharmacies publish medicine listings.
          </p>
          <a href="${searchRouteUrl}" class="mt-5 inline-flex items-center justify-center rounded-full bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-2.5 text-sm font-semibold text-white shadow-sm transition hover:shadow-md focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
            Browse all listings
          </a>
        </div>
      </c:when>
      <c:otherwise>
        <div class="mt-8 space-y-8">
          <c:if test="${not empty homepageCategories}">
            <div>
              <h3 class="text-sm font-semibold uppercase tracking-[0.18em] text-slate-500">Browse by Category</h3>
              <div class="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
                <c:forEach var="cat" items="${homepageCategories}">
                  <c:url var="catSearchUrl" value="/search">
                    <c:param name="query" value="${cat.name}" />
                  </c:url>
                  <a href="${catSearchUrl}" class="group flex items-center gap-3.5 rounded-2xl border border-slate-100 bg-[#fffaf5] p-4 shadow-sm transition hover:border-orange-200 hover:bg-white hover:shadow-md focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
                    <span class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-orange-100 text-orange-600 transition group-hover:bg-gradient-to-r group-hover:from-orange-500 group-hover:to-pink-500 group-hover:text-white" aria-hidden="true">
                      <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <rect x="4" y="4" width="7" height="7" rx="1.5" />
                        <rect x="13" y="4" width="7" height="7" rx="1.5" />
                        <rect x="4" y="13" width="7" height="7" rx="1.5" />
                        <rect x="13" y="13" width="7" height="7" rx="1.5" />
                      </svg>
                    </span>
                    <span class="min-w-0">
                      <span class="block truncate text-sm font-semibold text-ink"><c:out value="${cat.name}" /></span>
                      <span class="mt-0.5 block text-xs text-slate-500">
                        <c:out value="${cat.listingCount}" /> <c:choose><c:when test="${cat.listingCount eq 1}">listing</c:when><c:otherwise>listings</c:otherwise></c:choose>
                      </span>
                    </span>
                  </a>
                </c:forEach>
              </div>
            </div>
          </c:if>

          <c:if test="${not empty homepageGenericNames}">
            <div>
              <h3 class="text-sm font-semibold uppercase tracking-[0.18em] text-slate-500">Browse by Active Salt</h3>
              <div class="mt-3 flex flex-wrap gap-2.5">
                <c:forEach var="salt" items="${homepageGenericNames}">
                  <c:url var="saltSearchUrl" value="/search">
                    <c:param name="query" value="${salt.name}" />
                  </c:url>
                  <a href="${saltSearchUrl}" class="inline-flex min-h-[40px] items-center gap-2 rounded-full border border-slate-200 bg-white px-4 py-2 text-sm font-medium text-ink shadow-sm transition hover:border-orange-300 hover:bg-orange-50 hover:text-orange-700 focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
                    <span><c:out value="${salt.name}" /></span>
                    <span class="rounded-full bg-slate-100 px-2 py-0.5 text-xs font-semibold text-slate-600"><c:out value="${salt.listingCount}" /></span>
                  </a>
                </c:forEach>
              </div>
            </div>
          </c:if>

          <c:if test="${not empty homepageBrands}">
            <div>
              <h3 class="text-sm font-semibold uppercase tracking-[0.18em] text-slate-500">Browse by Brand</h3>
              <div class="mt-3 flex flex-wrap gap-2.5">
                <c:forEach var="brand" items="${homepageBrands}">
                  <c:url var="brandSearchUrl" value="/search">
                    <c:param name="query" value="${brand.name}" />
                  </c:url>
                  <a href="${brandSearchUrl}" class="inline-flex min-h-[40px] items-center gap-2 rounded-full border border-orange-100 bg-orange-50/70 px-4 py-2 text-sm font-medium text-ink shadow-sm transition hover:border-orange-300 hover:bg-orange-100/80 hover:text-orange-700 focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
                    <span><c:out value="${brand.name}" /></span>
                    <span class="rounded-full bg-white px-2 py-0.5 text-xs font-semibold text-orange-600"><c:out value="${brand.listingCount}" /></span>
                  </a>
                </c:forEach>
              </div>
            </div>
          </c:if>
        </div>
      </c:otherwise>
    </c:choose>
  </div>
</section>

<!-- Why MediFinder -->
<section class="bg-[#fff7ed] px-4 py-12 sm:px-6 sm:py-16">
  <div class="mx-auto max-w-7xl">
    <div class="max-w-2xl">
      <p class="text-xs font-semibold uppercase tracking-[0.22em] text-teal">Why MediFinder</p>
      <h2 class="mt-2 text-2xl font-bold tracking-tight text-ink sm:text-3xl">Everything you need to compare before ordering</h2>
    </div>

    <div class="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
      <article class="rounded-2xl border border-orange-100/80 bg-white p-6 shadow-soft">
        <span class="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-orange-50 text-orange-600" aria-hidden="true">
          <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
            <path stroke-linecap="round" stroke-linejoin="round" d="M7 7h10l3 4-8 8-8-8 3-4z" />
            <circle cx="15" cy="11" r="1.2" fill="currentColor" stroke="none" />
          </svg>
        </span>
        <h3 class="mt-4 text-xs font-bold uppercase tracking-[0.16em] text-ink">Price comparison</h3>
        <p class="mt-2 text-sm leading-6 text-slate-600">
          Compare pharmacy-listed prices for the same catalogue product.
        </p>
      </article>

      <article class="rounded-2xl border border-orange-100/80 bg-white p-6 shadow-soft">
        <span class="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-orange-50 text-orange-600" aria-hidden="true">
          <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
            <path stroke-linecap="round" stroke-linejoin="round" d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4" />
          </svg>
        </span>
        <h3 class="mt-4 text-xs font-bold uppercase tracking-[0.16em] text-ink">Stock visibility</h3>
        <p class="mt-2 text-sm leading-6 text-slate-600">
          Check the stock quantity listed by each pharmacy.
        </p>
      </article>

      <article class="rounded-2xl border border-orange-100/80 bg-white p-6 shadow-soft">
        <span class="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-orange-50 text-orange-600" aria-hidden="true">
          <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
            <path stroke-linecap="round" stroke-linejoin="round" d="M12 21s7-5.5 7-11a7 7 0 1 0-14 0c0 5.5 7 11 7 11z" />
            <circle cx="12" cy="10" r="2.5" />
          </svg>
        </span>
        <h3 class="mt-4 text-xs font-bold uppercase tracking-[0.16em] text-ink">Pharmacy distance</h3>
        <p class="mt-2 text-sm leading-6 text-slate-600">
          Compare pharmacy distances when you choose to share your location.
        </p>
      </article>

      <article class="rounded-2xl border border-orange-100/80 bg-white p-6 shadow-soft">
        <span class="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-orange-50 text-orange-600" aria-hidden="true">
          <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
            <path stroke-linecap="round" stroke-linejoin="round" d="M3 10h18M7 15h3m-6 4h16a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1z" />
          </svg>
        </span>
        <h3 class="mt-4 text-xs font-bold uppercase tracking-[0.16em] text-ink">Pickup or COD delivery</h3>
        <p class="mt-2 text-sm leading-6 text-slate-600">
          Choose pharmacy pickup or home delivery with Cash on Delivery.
        </p>
      </article>
    </div>
  </div>
</section>

<!-- Transparent Pricing -->
<section id="pricing" class="scroll-mt-24 bg-white px-4 py-12 sm:px-6 sm:py-16">
  <div class="mx-auto max-w-7xl">
    <div class="grid gap-8 rounded-3xl border border-orange-100 bg-[#fffaf5] p-6 shadow-soft sm:p-8 lg:grid-cols-[1.25fr_0.95fr] lg:items-center lg:p-10">
      <div>
        <p class="text-xs font-semibold uppercase tracking-[0.22em] text-teal">Transparent pricing</p>
        <h2 class="mt-2 text-2xl font-bold tracking-tight text-ink sm:text-3xl">Know what you're comparing.</h2>
        <p class="mt-3 max-w-2xl text-sm leading-6 text-slate-600 sm:text-base">
          Prices on MediFinder are provided by individual pharmacies and displayed per pack. Check the package size and stock details before adding a product to your cart.
        </p>
      </div>

      <div class="divide-y divide-slate-100 rounded-2xl border border-slate-100 bg-white px-5 py-2 shadow-sm">
        <div class="flex items-center justify-between gap-4 py-3.5 text-sm">
          <span class="font-medium text-slate-600">Medicine Price</span>
          <span class="text-right font-semibold text-ink">Per pack, pharmacy-listed</span>
        </div>
        <div class="flex items-center justify-between gap-4 py-3.5 text-sm">
          <span class="font-medium text-slate-600">Pharmacy Pickup</span>
          <span class="font-semibold text-emerald-700">&#8377;0 delivery fee</span>
        </div>
        <div class="flex items-center justify-between gap-4 py-3.5 text-sm">
          <span class="font-medium text-slate-600">Home Delivery (COD)</span>
          <span class="font-semibold text-ink">&#8377;20 flat delivery fee</span>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- Nearby Pharmacies -->
<section id="nearby-pharmacies" class="scroll-mt-24 bg-slate-50 px-4 py-12 sm:px-6 sm:py-16">
  <div class="mx-auto max-w-7xl">
    <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <p class="text-xs font-semibold uppercase tracking-[0.22em] text-teal">Local pharmacies</p>
        <h2 class="mt-2 text-2xl font-bold tracking-tight text-ink sm:text-3xl">Pharmacies on MediFinder</h2>
        <p class="mt-2 text-sm text-slate-600 sm:text-base">
          Explore pharmacies listing medicines on the platform.
        </p>
      </div>

      <c:if test="${not empty featuredPharmacies and not homepageLocationEnabled}">
        <a href="#heroLocationBtn" class="inline-flex w-full items-center justify-center gap-2 rounded-full border border-orange-200 bg-white px-4 py-2 text-xs font-semibold text-orange-600 shadow-sm transition hover:border-orange-300 hover:bg-orange-50 focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100 sm:w-auto sm:text-sm">
          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <circle cx="12" cy="12" r="3" />
            <path stroke-linecap="round" d="M12 2v3M12 19v3M2 12h3M19 12h3" />
          </svg>
          Share location for distances
        </a>
      </c:if>
    </div>

    <c:choose>
      <c:when test="${empty featuredPharmacies}">
        <div class="mt-8 rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-10 text-center">
          <p class="text-sm font-medium text-slate-700 sm:text-base">
            No registered pharmacies have published medicine listings yet.
          </p>
          <a href="${pharmacySignupUrl}" class="mt-5 inline-flex items-center justify-center rounded-full border border-orange-200 bg-orange-50 px-6 py-2.5 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100 focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
            Register your pharmacy
          </a>
        </div>
      </c:when>
      <c:otherwise>
        <div class="mt-8 grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
          <c:forEach var="pharmacy" items="${featuredPharmacies}">
            <c:set var="rawAddress" value="${pharmacy.address}" />
            <article class="flex h-full flex-col rounded-2xl border border-slate-100 bg-white p-5 shadow-soft transition hover:shadow-lg">
              <div class="flex items-start justify-between gap-3">
                <span class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-orange-50 text-orange-600" aria-hidden="true">
                  <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M3 21h18M5 21V7l7-4 7 4v14M9 21v-6h6v6M12 7v4m-2-2h4" />
                  </svg>
                </span>
                <c:if test="${homepageLocationEnabled and not empty pharmacy.distanceKm}">
                  <span class="rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-700">
                    <fmt:formatNumber value="${pharmacy.distanceKm}" maxFractionDigits="1" /> km away
                  </span>
                </c:if>
              </div>

              <h3 class="mt-4 text-base font-bold text-ink">
                <c:out value="${pharmacy.name}" />
              </h3>

              <p class="mt-1.5 text-sm leading-5 text-slate-500">
                <c:choose>
                  <c:when test="${empty rawAddress}">Address not listed</c:when>
                  <c:when test="${fn:length(rawAddress) gt 85}">
                    <c:out value="${fn:substring(rawAddress, 0, 82)}" />...
                  </c:when>
                  <c:otherwise>
                    <c:out value="${rawAddress}" />
                  </c:otherwise>
                </c:choose>
              </p>

              <p class="mt-4 text-xs font-semibold uppercase tracking-[0.12em] text-slate-500">
                <c:out value="${pharmacy.listingCount}" /> <c:choose><c:when test="${pharmacy.listingCount eq 1}">active listing</c:when><c:otherwise>active listings</c:otherwise></c:choose>
              </p>

              <c:url var="pharmacySearchUrl" value="/search">
                <c:param name="pharmacyId" value="${pharmacy.pharmacyId}" />
              </c:url>
              <a href="${pharmacySearchUrl}" class="mt-5 inline-flex w-full items-center justify-center rounded-xl border border-orange-200 bg-orange-50 px-4 py-2.5 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100 focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
                Browse Medicines
              </a>
            </article>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </div>
</section>

<!-- How MediFinder Works -->
<section id="how-it-works" class="scroll-mt-24 bg-[#fff7ed] px-4 py-12 sm:px-6 sm:py-16">
  <div class="mx-auto max-w-7xl">
    <div class="rounded-3xl bg-[#2b1f1b] p-6 text-white shadow-soft sm:p-10 lg:p-12">
      <div class="flex flex-col gap-6 lg:flex-row lg:items-end lg:justify-between">
        <div>
          <p class="text-xs font-semibold uppercase tracking-[0.22em] text-amber-300">Simple flow</p>
          <h2 class="mt-2 text-2xl font-bold tracking-tight sm:text-3xl">How MediFinder works</h2>
        </div>
        <a href="${searchRouteUrl}" class="inline-flex w-full items-center justify-center rounded-full bg-white px-6 py-3 text-sm font-semibold text-[#2b1f1b] transition hover:bg-orange-50 focus:outline-none focus-visible:ring-4 focus-visible:ring-white/30 sm:w-auto">
          Start Searching
        </a>
      </div>

      <ol class="mt-8 grid gap-6 md:grid-cols-3 md:gap-8">
        <li class="rounded-2xl border border-white/10 bg-white/5 p-5">
          <span class="text-xs font-bold uppercase tracking-[0.2em] text-amber-300">01</span>
          <h3 class="mt-3 text-sm font-bold uppercase tracking-[0.12em] text-white">Search your medicine</h3>
          <p class="mt-2 text-sm leading-6 text-white/75">
            Search by product name, brand or active salt. No account is required.
          </p>
        </li>
        <li class="rounded-2xl border border-white/10 bg-white/5 p-5">
          <span class="text-xs font-bold uppercase tracking-[0.2em] text-amber-300">02</span>
          <h3 class="mt-3 text-sm font-bold uppercase tracking-[0.12em] text-white">Compare pharmacy offers</h3>
          <p class="mt-2 text-sm leading-6 text-white/75">
            Check listed prices, available stock, package details and distance.
          </p>
        </li>
        <li class="rounded-2xl border border-white/10 bg-white/5 p-5">
          <span class="text-xs font-bold uppercase tracking-[0.2em] text-amber-300">03</span>
          <h3 class="mt-3 text-sm font-bold uppercase tracking-[0.12em] text-white">Sign in, add to cart &amp; order</h3>
          <p class="mt-2 text-sm leading-6 text-white/75">
            Log in when you're ready to add a product, then choose pickup or home delivery.
          </p>
        </li>
      </ol>
    </div>
  </div>
</section>

<!-- Pharmacy Onboarding -->
<section id="for-pharmacies" class="scroll-mt-24 bg-[#fff7ed] px-4 pb-12 sm:px-6 sm:pb-16">
  <div class="mx-auto max-w-7xl">
    <div class="flex flex-col gap-6 rounded-3xl border border-orange-100 bg-white p-6 shadow-soft sm:p-8 lg:flex-row lg:items-center lg:justify-between lg:p-10">
      <div class="max-w-2xl">
        <p class="text-xs font-semibold uppercase tracking-[0.22em] text-teal">For pharmacies</p>
        <h2 class="mt-2 text-2xl font-bold tracking-tight text-ink sm:text-3xl">List your pharmacy on MediFinder.</h2>
        <p class="mt-3 text-sm leading-6 text-slate-600 sm:text-base">
          Choose products from the shared medicine catalogue, set your own prices and stock, and manage customer orders from one dashboard.
        </p>
      </div>
      <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
        <a href="${pharmacySignupUrl}" class="inline-flex items-center justify-center rounded-full bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-sm transition hover:shadow-md focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
          Register your Pharmacy
        </a>
        <a href="${loginUrl}" class="inline-flex items-center justify-center rounded-full border border-slate-200 bg-white px-6 py-3 text-sm font-semibold text-ink transition hover:border-slate-300 hover:bg-slate-50 focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
          Pharmacy Login
        </a>
      </div>
    </div>
  </div>
</section>

<!-- FAQs -->
<section id="faqs" class="scroll-mt-24 bg-white px-4 py-12 sm:px-6 sm:py-16">
  <div class="mx-auto max-w-4xl">
    <div class="text-center">
      <p class="text-xs font-semibold uppercase tracking-[0.22em] text-teal">FAQs</p>
      <h2 class="mt-2 text-2xl font-bold tracking-tight text-ink sm:text-3xl">Frequently asked questions</h2>
    </div>

    <div class="mt-8 space-y-3">
      <details class="group rounded-2xl border border-slate-200 bg-white px-5 py-4 transition open:border-orange-200 open:bg-[#fffaf5]">
        <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-sm font-semibold text-ink focus:outline-none sm:text-base">
          <span>Can I search and compare medicines without creating an account?</span>
          <svg class="h-5 w-5 shrink-0 text-slate-400 group-open:rotate-180 group-open:text-orange-500 motion-safe:transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6" />
          </svg>
        </summary>
        <p class="mt-3 text-sm leading-6 text-slate-600">
          Yes. Guests can search, view product details and compare pharmacy offers.
        </p>
      </details>

      <details class="group rounded-2xl border border-slate-200 bg-white px-5 py-4 transition open:border-orange-200 open:bg-[#fffaf5]">
        <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-sm font-semibold text-ink focus:outline-none sm:text-base">
          <span>Can I search by salt or generic name?</span>
          <svg class="h-5 w-5 shrink-0 text-slate-400 group-open:rotate-180 group-open:text-orange-500 motion-safe:transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6" />
          </svg>
        </summary>
        <p class="mt-3 text-sm leading-6 text-slate-600">
          Yes. Search supports product name, brand, generic name and composition.
        </p>
      </details>

      <details class="group rounded-2xl border border-slate-200 bg-white px-5 py-4 transition open:border-orange-200 open:bg-[#fffaf5]">
        <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-sm font-semibold text-ink focus:outline-none sm:text-base">
          <span>How are pharmacy prices compared?</span>
          <svg class="h-5 w-5 shrink-0 text-slate-400 group-open:rotate-180 group-open:text-orange-500 motion-safe:transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6" />
          </svg>
        </summary>
        <p class="mt-3 text-sm leading-6 text-slate-600">
          Prices are shown per pack for matching catalogue products.
        </p>
      </details>

      <details class="group rounded-2xl border border-slate-200 bg-white px-5 py-4 transition open:border-orange-200 open:bg-[#fffaf5]">
        <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-sm font-semibold text-ink focus:outline-none sm:text-base">
          <span>Can I order medicines from multiple pharmacies in one cart?</span>
          <svg class="h-5 w-5 shrink-0 text-slate-400 group-open:rotate-180 group-open:text-orange-500 motion-safe:transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6" />
          </svg>
        </summary>
        <p class="mt-3 text-sm leading-6 text-slate-600">
          No. The existing cart supports one pharmacy per order.
        </p>
      </details>

      <details class="group rounded-2xl border border-slate-200 bg-white px-5 py-4 transition open:border-orange-200 open:bg-[#fffaf5]">
        <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-sm font-semibold text-ink focus:outline-none sm:text-base">
          <span>What delivery and payment methods are supported?</span>
          <svg class="h-5 w-5 shrink-0 text-slate-400 group-open:rotate-180 group-open:text-orange-500 motion-safe:transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6" />
          </svg>
        </summary>
        <p class="mt-3 text-sm leading-6 text-slate-600">
          Pharmacy pickup and home delivery with Cash on Delivery. No online payment currently.
        </p>
      </details>

      <details class="group rounded-2xl border border-slate-200 bg-white px-5 py-4 transition open:border-orange-200 open:bg-[#fffaf5]">
        <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-sm font-semibold text-ink focus:outline-none sm:text-base">
          <span>Do I have to share my location?</span>
          <svg class="h-5 w-5 shrink-0 text-slate-400 group-open:rotate-180 group-open:text-orange-500 motion-safe:transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6" />
          </svg>
        </summary>
        <p class="mt-3 text-sm leading-6 text-slate-600">
          No. Location is optional; sharing it enables distance information and sorting.
        </p>
      </details>
    </div>
  </div>
</section>
