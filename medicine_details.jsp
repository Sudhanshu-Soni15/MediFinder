<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Medicine Details</title>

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

<body class="text-ink">
  <jsp:include page="/includes/navbar.jsp">
    <jsp:param name="active" value="search" />
  </jsp:include>

  <main class="px-4 py-8 sm:px-6 sm:py-10">
    <div class="container mx-auto max-w-7xl">
      <nav class="flex flex-wrap items-center gap-y-2 text-sm text-slate-500">
        <a href="home.jsp" class="hover:text-ink">Home</a>
        <span class="px-2">/</span>
        <a href="search.jsp" class="hover:text-ink">Search Medicines</a>
        <span class="px-2">/</span>
        <span id="breadcrumbName" class="font-medium text-ink">
          <c:choose>
            <c:when test="${not empty medicine}"><c:out value="${medicine.name}" /></c:when>
            <c:otherwise>Medicine not found</c:otherwise>
          </c:choose>
        </span>
      </nav>

      <c:if test="${not empty param.cartMessage}">
        <div class="mt-6 rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-medium text-emerald-700 shadow-soft">
          <c:out value="${param.cartMessage}" />
        </div>
      </c:if>

      <c:if test="${not empty param.cartError}">
        <div class="mt-6 rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700 shadow-soft">
          <c:out value="${param.cartError}" />
        </div>
      </c:if>

      <c:choose>
        <c:when test="${empty medicine}">
          <div class="mt-6 rounded-2xl border border-dashed border-slate-300 bg-white/70 p-6 text-sm text-slate-500">
            Medicine not found
          </div>
        </c:when>
        <c:otherwise>
          <div class="mt-6 space-y-8">
            <section class="rounded-3xl bg-white p-6 shadow-soft sm:p-8">
              <div class="grid items-start gap-6 sm:grid-cols-[160px_1fr] lg:grid-cols-[192px_1fr]">
                <div class="flex min-h-32 items-center justify-center rounded-2xl border border-slate-100 bg-slate-50 p-4 sm:min-h-40 lg:min-h-48">
                  <c:choose>
                    <c:when test="${not empty medicine.imageUrl}">
                      <img src="<c:out value='${medicine.imageUrl}' />" alt="<c:out value='${medicine.name}' />" class="h-32 w-32 rounded-xl object-contain sm:h-40 sm:w-40 lg:h-48 lg:w-48" onerror="this.hidden=true; var fallback=this.parentElement.querySelector('[data-image-fallback]'); fallback.hidden=false; fallback.classList.remove('hidden'); fallback.classList.add('flex');" />
                      <div data-image-fallback hidden class="hidden h-32 w-32 items-center justify-center text-teal sm:h-40 sm:w-40 lg:h-48 lg:w-48">
                        <svg class="h-20 w-20" viewBox="0 0 120 120" fill="none" stroke="currentColor" stroke-width="4" aria-hidden="true">
                          <rect x="18" y="30" width="84" height="60" rx="16" fill="rgba(245,158,11,0.15)" stroke="currentColor" />
                          <line x1="40" y1="60" x2="80" y2="60" />
                          <line x1="60" y1="40" x2="60" y2="80" />
                        </svg>
                      </div>
                    </c:when>
                    <c:otherwise>
                      <div class="flex h-32 w-32 items-center justify-center text-teal sm:h-40 sm:w-40 lg:h-48 lg:w-48" aria-label="Product image unavailable">
                        <svg class="h-20 w-20" viewBox="0 0 120 120" fill="none" stroke="currentColor" stroke-width="4" aria-hidden="true">
                          <rect x="18" y="30" width="84" height="60" rx="16" fill="rgba(245,158,11,0.15)" stroke="currentColor" />
                          <line x1="40" y1="60" x2="80" y2="60" />
                          <line x1="60" y1="40" x2="60" y2="80" />
                        </svg>
                      </div>
                    </c:otherwise>
                  </c:choose>
                </div>
                <div>
                  <p class="text-xs uppercase tracking-[0.25em] text-slate-500">Medicine Details</p>
                  <h1 id="medicineName" class="mt-3 text-2xl font-bold text-ink sm:text-3xl"><c:out value="${medicine.name}" /></h1>
                  <div class="mt-4 flex flex-wrap gap-2 text-sm text-slate-600">
                    <c:if test="${not empty medicine.brandName}"><span class="rounded-full bg-orange-50 px-3 py-1">Brand: <c:out value="${medicine.brandName}" /></span></c:if>
                    <c:if test="${not empty medicine.genericName}"><span class="rounded-full bg-orange-50 px-3 py-1">Salt: <c:out value="${medicine.genericName}" /></span></c:if>
                    <c:if test="${not empty medicine.strength}"><span class="rounded-full bg-slate-100 px-3 py-1">Strength: <c:out value="${medicine.strength}" /></span></c:if>
                    <c:if test="${not empty medicine.dosageForm}"><span class="rounded-full bg-slate-100 px-3 py-1">Dosage form: <c:out value="${medicine.dosageForm}" /></span></c:if>
                  </div>
                  <div class="mt-5 grid gap-3 text-sm sm:grid-cols-2">
                    <c:if test="${not empty medicine.manufacturer}">
                      <p><span class="text-slate-500">Manufacturer:</span> <span class="font-semibold text-ink"><c:out value="${medicine.manufacturer}" /></span></p>
                    </c:if>
                    <c:if test="${not empty medicine.packageDescription}">
                      <p><span class="text-slate-500">Package:</span> <span class="font-semibold text-ink"><c:out value="${medicine.packageDescription}" /></span></p>
                    </c:if>
                    <c:if test="${not empty medicine.category}">
                      <p><span class="text-slate-500">Category:</span> <span class="font-semibold text-ink"><c:out value="${medicine.category}" /></span></p>
                    </c:if>
                    <c:if test="${not empty medicine.composition}">
                      <p class="sm:col-span-2"><span class="text-slate-500">Composition:</span> <span class="font-semibold text-ink"><c:out value="${medicine.composition}" /></span></p>
                    </c:if>
                  </div>
                  <p class="mt-4 text-sm text-slate-600">Prescription status:
                    <c:choose>
                      <c:when test="${medicine.prescriptionRequired ne null and medicine.prescriptionRequired}">Prescription required</c:when>
                      <c:when test="${medicine.prescriptionRequired ne null and not medicine.prescriptionRequired}">Not required</c:when>
                      <c:otherwise>Not specified</c:otherwise>
                    </c:choose>
                  </p>
                </div>
              </div>
            </section>

            <c:if test="${not empty medicine.description or not empty medicine.keyBenefits or not empty medicine.directionsForUse or not empty medicine.safetyInformation}">
              <details class="rounded-3xl bg-white p-6 shadow-soft sm:p-8">
                <summary class="cursor-pointer text-lg font-semibold text-ink">More product information</summary>
                <div class="mt-5 max-w-4xl space-y-4 text-sm leading-7 text-slate-600">
                  <c:if test="${not empty medicine.description}">
                    <section class="rounded-2xl border border-slate-100 bg-slate-50 p-4 sm:p-5"><h2 class="font-semibold text-ink">About this medicine</h2><p class="mt-2 whitespace-pre-line"><c:out value="${medicine.description}" /></p></section>
                  </c:if>
                  <c:if test="${not empty medicine.keyBenefits}">
                    <section class="rounded-2xl border border-slate-100 bg-slate-50 p-4 sm:p-5"><h2 class="font-semibold text-ink">Key benefits</h2><p class="mt-2 whitespace-pre-line"><c:out value="${medicine.keyBenefits}" /></p></section>
                  </c:if>
                  <c:if test="${not empty medicine.directionsForUse}">
                    <section class="rounded-2xl border border-slate-100 bg-slate-50 p-4 sm:p-5"><h2 class="font-semibold text-ink">Directions for use</h2><p class="mt-2 whitespace-pre-line"><c:out value="${medicine.directionsForUse}" /></p></section>
                  </c:if>
                  <c:if test="${not empty medicine.safetyInformation}">
                    <section class="rounded-2xl border border-slate-100 bg-slate-50 p-4 sm:p-5"><h2 class="font-semibold text-ink">Safety information</h2><p class="mt-2 whitespace-pre-line"><c:out value="${medicine.safetyInformation}" /></p></section>
                  </c:if>
                </div>
              </details>
            </c:if>

            <section class="space-y-5">
              <div class="rounded-3xl bg-white p-6 shadow-soft sm:p-8">
                <h2 class="text-2xl font-semibold text-ink">Pharmacy comparison</h2>
                <div class="mt-5 grid gap-4 sm:grid-cols-3">
                  <div class="rounded-2xl bg-slate-50 p-4">
                    <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Pharmacy listings</p>
                    <p class="mt-2 text-2xl font-semibold text-ink"><c:out value="${medicine.totalListings}" /></p>
                  </div>
                  <div class="rounded-2xl bg-slate-50 p-4">
                    <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Currently in stock</p>
                    <p class="mt-2 text-2xl font-semibold text-ink"><c:out value="${medicine.inStockListings}" /></p>
                  </div>
                  <div class="rounded-2xl bg-slate-50 p-4">
                    <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Lowest in-stock price</p>
                    <p class="mt-2 text-2xl font-semibold text-ink"><c:choose><c:when test="${empty medicine.lowestPrice}">N/A</c:when><c:otherwise>&#8377;<c:out value="${medicine.lowestPrice}" /></c:otherwise></c:choose></p>
                    <p class="mt-1 text-xs text-slate-500">Price per pack</p>
                  </div>
                </div>
              </div>

              <c:if test="${empty pharmacyResults}">
                <div class="rounded-2xl border border-dashed border-slate-300 bg-white/70 p-6 text-sm text-slate-500">
                  No pharmacy availability found.
                </div>
              </c:if>

              <div class="space-y-4">
                <c:forEach var="pharmacy" items="${pharmacyResults}" varStatus="pharmacyStatus">
                  <form method="post" action="MedicineDetailsServlet" class="flex flex-col gap-4 rounded-2xl bg-white p-5 shadow-soft transition hover:-translate-y-1 hover:shadow-xl">
                    <input type="hidden" name="addToCart" value="true" />
                    <input type="hidden" name="id" value="<c:out value='${pharmacy.medicineId}' />" />
                    <input type="hidden" name="name" value="<c:out value='${medicine.name}' />" />
                    <input type="hidden" name="price" value="<c:out value='${pharmacy.price}' />" />
                    <input type="hidden" name="pharmacyName" value="<c:out value='${pharmacy.name}' />" />
                    <input type="hidden" name="pharmacyEmail" value="<c:out value='${pharmacy.email}' />" />
                    <input type="hidden" name="stripInfo" value="<c:out value='${medicine.packageDescription}' />" />
                    <input type="hidden" name="tabletsPerStrip" value="<c:out value='${medicine.unitsPerPack}' />" />
                    <input type="hidden" name="available" value="<c:out value='${pharmacy.available}' />" />
                    <div class="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
                      <div>
                        <h3 class="text-lg font-semibold text-ink"><c:out value="${pharmacy.name}" /></h3>
                        <c:if test="${not empty pharmacy.address}"><p class="mt-1 text-sm text-slate-600"><c:out value="${pharmacy.address}" /></p></c:if>
                        <c:if test="${not empty pharmacy.phone}"><p class="mt-1 text-sm text-slate-600">Phone: <a href="tel:<c:out value='${pharmacy.phone}' />" class="font-medium text-orange-700 underline decoration-orange-200 underline-offset-2"><c:out value="${pharmacy.phone}" /></a></p></c:if>
                        <p class="mt-2 text-sm text-slate-500">Distance:
                          <c:choose>
                            <c:when test="${empty pharmacy.distance or pharmacy.distance eq 'N/A'}">N/A</c:when>
                            <c:otherwise><fmt:formatNumber value="${fn:replace(pharmacy.distance, ' km', '')}" maxFractionDigits="1" /> km</c:otherwise>
                          </c:choose>
                        </p>
                      </div>
                      <div class="flex flex-wrap items-center gap-2">
                        <c:choose>
                          <c:when test="${pharmacy.available}"><span class="rounded-full bg-emerald-100 px-3 py-1 text-xs font-semibold text-emerald-700">In stock</span></c:when>
                          <c:otherwise><span class="rounded-full bg-red-100 px-3 py-1 text-xs font-semibold text-red-600">Out of stock</span></c:otherwise>
                        </c:choose>
                        <c:if test="${pharmacy.bestPrice}"><span class="rounded-full bg-green-100 px-2 py-1 text-xs font-semibold text-green-700">Best Price</span></c:if>
                      </div>
                    </div>
                    <div class="grid gap-3 rounded-2xl border border-slate-100 bg-slate-50 p-4 sm:grid-cols-3 sm:items-center">
                      <p class="text-xl font-bold text-ink sm:text-2xl">&#8377;<c:out value="${pharmacy.price}" /><span class="ml-2 text-xs font-medium text-slate-500 sm:text-sm">per pack</span></p>
                      <p class="text-sm text-slate-600">Stock: <c:out value="${pharmacy.stock}" /> packs</p>
                      <p class="text-sm text-slate-600">Rating: &#9733; <c:out value="${pharmacy.rating}" /></p>
                    </div>
                    <div class="grid gap-4 rounded-2xl border border-slate-100 bg-slate-50 p-4 sm:grid-cols-[1fr_1fr_auto] sm:items-end">
                      <div>
                        <label for="qty-${pharmacyStatus.index}" class="mb-2 block text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Packs</label>
                        <input id="qty-${pharmacyStatus.index}" type="number" name="quantity" min="1" max="<c:out value='${pharmacy.stock}' />" value="1" data-quantity-input data-units-per-pack="<c:out value='${medicine.unitsPerPack}' />" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                      </div>
                      <div class="text-sm text-slate-600">
                        <p class="font-semibold text-ink"><c:out value="${medicine.packageDescription}" /></p>
                        <p class="mt-1">Total units: <span data-total-units><c:out value="${medicine.unitsPerPack}" /></span></p>
                      </div>
                      <button type="submit" class="inline-flex w-full items-center justify-center rounded-xl bg-gradient-to-r from-orange-500 to-pink-500 px-4 py-3 text-sm font-semibold text-white shadow-md transition hover:scale-[1.02] hover:shadow-lg disabled:cursor-not-allowed disabled:opacity-60 sm:w-auto" <c:if test="${not pharmacy.available or (not empty sessionScope.role and sessionScope.role ne 'USER')}">disabled</c:if>>
                        <c:choose>
                          <c:when test="${not pharmacy.available}">Out of Stock</c:when>
                          <c:when test="${sessionScope.role eq 'USER'}">Add to Cart</c:when>
                          <c:when test="${empty sessionScope.userEmail and empty sessionScope.role}">Login to add</c:when>
                          <c:otherwise>Customer account required</c:otherwise>
                        </c:choose>
                      </button>
                    </div>
                  </form>
                </c:forEach>
              </div>
            </section>
          </div>

          <c:if test="${not empty relatedMedicines}">
            <section class="mt-12">
              <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                <h2 class="text-2xl font-semibold text-ink">Related medicines</h2>
                <a href="<c:url value='/search.jsp' />" class="text-sm font-semibold text-teal">View all</a>
              </div>
              <div class="mt-6 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                <c:forEach var="related" items="${relatedMedicines}">
                  <c:url var="relatedUrl" value="/MedicineDetailsServlet"><c:param name="id" value="${related.id}" /></c:url>
                  <article class="rounded-2xl bg-white p-5 shadow-soft transition hover:-translate-y-1 hover:shadow-xl">
                    <h3 class="text-lg font-semibold text-ink"><c:out value="${related.name}" /></h3>
                    <p class="mt-2 text-sm text-slate-600"><c:out value="${related.description}" /></p>
                    <a href="<c:out value='${relatedUrl}' />" class="mt-4 block w-full rounded-lg bg-orange-500 px-4 py-2 text-center text-sm font-semibold text-white transition hover:bg-orange-600">View Details</a>
                  </article>
                </c:forEach>
              </div>
            </section>
          </c:if>
        </c:otherwise>
      </c:choose>
    </div>
  </main>

  <jsp:include page="/includes/footer.jsp" />

  <script>
    (function () {
      document.querySelectorAll("[data-quantity-input]").forEach(function (input) {
        var wrapper = input.closest("form");
        var totalTarget = wrapper ? wrapper.querySelector("[data-total-units]") : null;
        var unitsPerPack = parseInt(input.getAttribute("data-units-per-pack"), 10);

        if (!totalTarget) {
          return;
        }

        if (isNaN(unitsPerPack) || unitsPerPack < 1) {
          unitsPerPack = 10;
        }

        function updateTotal() {
          var quantity = parseInt(input.value, 10);
          if (isNaN(quantity) || quantity < 1) {
            quantity = 1;
            input.value = "1";
          }

          totalTarget.textContent = String(quantity * unitsPerPack);
        }

        input.addEventListener("input", updateTotal);
        input.addEventListener("change", updateTotal);
        updateTotal();
      });
    })();
  </script>
  <script src="js/main.js"></script>
</body>

</html>
