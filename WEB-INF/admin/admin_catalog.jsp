<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>

<c:url var="adminPanelUrl" value="/admin_panel.jsp" />
<c:url var="newMedicineUrl" value="/admin/catalogue">
  <c:param name="action" value="new" />
</c:url>
<c:url var="catalogueUrl" value="/admin/catalogue" />

<c:set var="activeCount" value="0" />
<c:forEach var="medicine" items="${medicines}">
  <c:if test="${medicine.is_active eq true}">
    <c:set var="activeCount" value="${activeCount + 1}" />
  </c:if>
</c:forEach>

<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Medicine Catalogue</title>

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
  </style>
</head>
<body class="text-ink">
  <div class="min-h-screen flex flex-col">
    <jsp:include page="/includes/navbar.jsp" />

    <main class="flex-1" style="background: var(--bg-gradient)">
      <section class="px-4 py-10 sm:px-6 sm:py-14">
        <div class="mx-auto max-w-7xl">
          <div class="glass rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">Admin tools</p>
                <h1 class="mt-2 text-3xl font-bold text-ink sm:text-4xl">Medicine Catalogue</h1>
                <p class="mt-2 max-w-2xl text-sm text-slate-600 sm:text-base">
                  Manage shared medicine information used across MediFinder.
                </p>
              </div>
              <div class="flex flex-wrap gap-3">
                <a href="${fn:escapeXml(adminPanelUrl)}" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-5 py-3 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                  Back to Admin Panel
                </a>
                <a href="${fn:escapeXml(newMedicineUrl)}" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-5 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
                  Add New Medicine
                </a>
              </div>
            </div>

            <c:if test="${not empty status}">
              <c:choose>
                <c:when test="${status eq 'created'}">
                  <div class="mt-6 rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-700" role="status">Medicine added to the catalogue.</div>
                </c:when>
                <c:when test="${status eq 'updated'}">
                  <div class="mt-6 rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-700" role="status">Medicine details updated.</div>
                </c:when>
                <c:when test="${status eq 'activated'}">
                  <div class="mt-6 rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-700" role="status">Medicine activated.</div>
                </c:when>
                <c:when test="${status eq 'deactivated'}">
                  <div class="mt-6 rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm font-semibold text-emerald-700" role="status">Medicine deactivated.</div>
                </c:when>
              </c:choose>
            </c:if>

            <c:if test="${not empty errorMessage}">
              <div class="mt-6 rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-semibold text-red-700" role="alert">
                <c:out value="${errorMessage}" />
              </div>
            </c:if>

            <div class="mt-8 grid gap-4 sm:grid-cols-3">
              <div class="rounded-2xl border border-slate-200 bg-white/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Total medicines</p>
                <p class="mt-2 text-2xl font-bold text-ink"><c:out value="${fn:length(medicines)}" /></p>
              </div>
              <div class="rounded-2xl border border-emerald-200 bg-emerald-50/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-emerald-700">Active</p>
                <p class="mt-2 text-2xl font-bold text-emerald-800"><c:out value="${activeCount}" /></p>
              </div>
              <div class="rounded-2xl border border-slate-200 bg-slate-100/80 px-5 py-4">
                <p class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-500">Inactive</p>
                <p class="mt-2 text-2xl font-bold text-slate-700"><c:out value="${fn:length(medicines) - activeCount}" /></p>
              </div>
            </div>

            <div class="mt-8 space-y-3 rounded-2xl border border-orange-100 bg-white/70 p-4">
              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <label class="sr-only" for="medicineSearch">Search product, salt, brand or manufacturer</label>
                <input id="medicineSearch" type="search" placeholder="Search product, salt, brand or manufacturer..." class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100 sm:flex-1" />
                <label class="sr-only" for="categoryFilter">Filter by category</label>
                <select id="categoryFilter" class="rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100 sm:w-56">
                  <option value="all">All categories</option>
                  <c:forEach var="category" items="${categories}">
                    <c:if test="${not empty category}">
                      <option value="${fn:escapeXml(fn:toLowerCase(fn:trim(category)))}"><c:out value="${category}" /></option>
                    </c:if>
                  </c:forEach>
                </select>
                <label class="sr-only" for="statusFilter">Filter by status</label>
                <select id="statusFilter" class="rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100 sm:w-48">
                  <option value="all">All statuses</option>
                  <option value="active">Active</option>
                  <option value="inactive">Inactive</option>
                </select>
                <button id="clearFilters" type="button" class="inline-flex shrink-0 items-center justify-center rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-semibold text-slate-600 transition hover:bg-slate-50 focus:outline-none focus:ring-4 focus:ring-orange-100">Clear Filters</button>
              </div>
              <p class="text-sm text-slate-600" role="status" aria-live="polite">
                Showing <span id="visibleMedicineCount"><c:out value="${fn:length(medicines)}" /></span> of <span id="totalMedicineCount"><c:out value="${fn:length(medicines)}" /></span> medicines
              </p>
            </div>

            <c:choose>
              <c:when test="${empty medicines}">
                <div class="mt-6 rounded-2xl border border-dashed border-orange-200 bg-white/70 px-6 py-12 text-center">
                  <h2 class="text-lg font-bold text-ink">The catalogue is empty</h2>
                  <p class="mt-2 text-sm text-slate-600">Add a medicine to begin building the shared catalogue.</p>
                </div>
              </c:when>
              <c:otherwise>
                <div class="mt-6 overflow-hidden rounded-2xl border border-slate-200 bg-white/90">
                  <div class="overflow-x-auto">
                    <table class="min-w-full text-left text-sm">
                      <thead class="bg-slate-50 text-xs uppercase tracking-wider text-slate-600">
                        <tr>
                          <th scope="col" class="px-4 py-3">Product</th>
                          <th scope="col" class="px-4 py-3">Manufacturer</th>
                          <th scope="col" class="px-4 py-3">Category</th>
                          <th scope="col" class="px-4 py-3">Strength / Dosage Form</th>
                          <th scope="col" class="px-4 py-3">Package</th>
                          <th scope="col" class="px-4 py-3">Status</th>
                          <th scope="col" class="px-4 py-3">Actions</th>
                        </tr>
                      </thead>
                      <tbody id="medicineTableBody" class="divide-y divide-slate-200">
                        <c:forEach var="medicine" items="${medicines}">
                          <c:url var="editMedicineUrl" value="/admin/catalogue">
                            <c:param name="action" value="edit" />
                            <c:param name="catalogId" value="${medicine.catalog_id}" />
                          </c:url>
                          <tr data-search="${fn:escapeXml(medicine.medicine_name)} ${fn:escapeXml(medicine.generic_name)} ${fn:escapeXml(medicine.brand_name)} ${fn:escapeXml(medicine.manufacturer)} ${fn:escapeXml(medicine.composition)} ${fn:escapeXml(medicine.category)} ${fn:escapeXml(medicine.strength)} ${fn:escapeXml(medicine.dosage_form)} ${fn:escapeXml(medicine.package_description)}" data-category="${empty medicine.category ? '' : fn:escapeXml(fn:toLowerCase(fn:trim(medicine.category)))}" data-status="${medicine.is_active eq true ? 'active' : 'inactive'}" class="hover:bg-orange-50/50">
                            <td class="min-w-64 px-4 py-3">
                              <div class="flex items-start gap-3">
                                <div class="grid h-14 w-14 shrink-0 place-items-center overflow-hidden rounded-xl border border-slate-200 bg-slate-50">
                                  <c:if test="${not empty medicine.image_url}">
                                    <img data-catalogue-image src="${fn:escapeXml(medicine.image_url)}" alt="Product image for ${fn:escapeXml(medicine.medicine_name)}" loading="lazy" class="h-14 w-14 rounded-xl object-contain" />
                                  </c:if>
                                  <span data-image-placeholder class="grid h-14 w-14 ${not empty medicine.image_url ? 'hidden' : ''} place-items-center text-[10px] font-semibold uppercase tracking-wide text-slate-400" role="img" aria-label="No image available">No image</span>
                                </div>
                                <div class="min-w-0">
                                  <p class="font-semibold leading-5 text-ink"><c:out value="${medicine.medicine_name}" /></p>
                                  <c:if test="${not empty medicine.generic_name}">
                                    <p class="mt-1 text-xs text-slate-600">Salt: <c:out value="${medicine.generic_name}" /></p>
                                  </c:if>
                                  <c:if test="${not empty medicine.brand_name}">
                                    <p class="mt-1 text-xs text-slate-600">Brand: <c:out value="${medicine.brand_name}" /></p>
                                  </c:if>
                                  <p class="mt-1 mono text-[10px] text-slate-400">ID: <c:out value="${medicine.catalog_id}" /></p>
                                </div>
                              </div>
                            </td>
                            <td class="min-w-40 px-4 py-3 text-slate-700"><c:out value="${medicine.manufacturer}" /></td>
                            <td class="min-w-32 px-4 py-3 text-slate-700"><c:out value="${medicine.category}" /></td>
                            <td class="min-w-40 px-4 py-3 text-slate-700">
                              <c:choose>
                                <c:when test="${not empty medicine.strength and not empty medicine.dosage_form}">
                                  <c:out value="${medicine.strength}" /> / <c:out value="${medicine.dosage_form}" />
                                </c:when>
                                <c:when test="${not empty medicine.strength}"><c:out value="${medicine.strength}" /></c:when>
                                <c:when test="${not empty medicine.dosage_form}"><c:out value="${medicine.dosage_form}" /></c:when>
                                <c:otherwise><span class="text-slate-400">—</span></c:otherwise>
                              </c:choose>
                            </td>
                            <td class="min-w-36 px-4 py-3 text-slate-700"><c:out value="${medicine.package_description}" /></td>
                            <td class="whitespace-nowrap px-4 py-3">
                              <c:choose>
                                <c:when test="${medicine.is_active eq true}">
                                  <span class="inline-flex rounded-full bg-emerald-100 px-3 py-1 text-xs font-semibold text-emerald-700">Active</span>
                                </c:when>
                                <c:otherwise>
                                  <span class="inline-flex rounded-full bg-slate-100 px-3 py-1 text-xs font-semibold text-slate-600">Inactive</span>
                                </c:otherwise>
                              </c:choose>
                            </td>
                            <td class="whitespace-nowrap px-4 py-3">
                              <div class="flex items-center gap-2">
                                <a href="${fn:escapeXml(editMedicineUrl)}" class="inline-flex items-center justify-center rounded-xl border border-orange-200 bg-orange-50 px-3 py-2 text-xs font-semibold text-orange-700 transition hover:border-orange-300 hover:bg-orange-100">Edit</a>
                                <form method="post" action="${fn:escapeXml(catalogueUrl)}" class="inline">
                                  <input type="hidden" name="action" value="set-active" />
                                  <input type="hidden" name="catalogId" value="${fn:escapeXml(medicine.catalog_id)}" />
                                  <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}" />
                                  <c:choose>
                                    <c:when test="${medicine.is_active eq true}">
                                      <input type="hidden" name="active" value="false" />
                                      <button type="submit" class="inline-flex items-center justify-center rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-semibold text-slate-700 transition hover:border-slate-300 hover:bg-slate-50">Deactivate</button>
                                    </c:when>
                                    <c:otherwise>
                                      <input type="hidden" name="active" value="true" />
                                      <button type="submit" class="inline-flex items-center justify-center rounded-xl bg-gradient-to-r from-orange-500 to-pink-500 px-3 py-2 text-xs font-semibold text-white shadow transition hover:opacity-90">Activate</button>
                                    </c:otherwise>
                                  </c:choose>
                                </form>
                              </div>
                            </td>
                          </tr>
                        </c:forEach>
                        <tr id="noMatchingMedicines" class="hidden">
                          <td colspan="7" class="px-4 py-8 text-center text-slate-500">No medicines match your search or filters.</td>
                        </tr>
                      </tbody>
                    </table>
                  </div>
                </div>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <script>
    (function () {
      const searchInput = document.getElementById("medicineSearch");
      const categoryFilter = document.getElementById("categoryFilter");
      const statusFilter = document.getElementById("statusFilter");
      const clearFilters = document.getElementById("clearFilters");
      const visibleCountLabel = document.getElementById("visibleMedicineCount");
      const tableBody = document.getElementById("medicineTableBody");
      if (!searchInput || !categoryFilter || !statusFilter || !clearFilters || !visibleCountLabel) return;

      const rows = tableBody ? Array.from(tableBody.querySelectorAll("tr[data-search]")) : [];
      const emptyRow = document.getElementById("noMatchingMedicines");
      const imageElements = document.querySelectorAll("img[data-catalogue-image]");

      imageElements.forEach(function (image) {
        const placeholder = image.parentElement.querySelector("[data-image-placeholder]");
        function showPlaceholder() {
          image.classList.add("hidden");
          if (placeholder) placeholder.classList.remove("hidden");
        }
        image.addEventListener("error", showPlaceholder, { once: true });
        if (image.complete && image.naturalWidth === 0) showPlaceholder();
      });

      function filterMedicines() {
        const query = searchInput.value.trim().toLowerCase();
        const selectedCategory = categoryFilter.value;
        const selectedStatus = statusFilter.value;
        let visibleCount = 0;

        rows.forEach(function (row) {
          const matchesSearch = row.dataset.search.toLowerCase().includes(query);
          const matchesCategory = selectedCategory === "all" || row.dataset.category === selectedCategory;
          const matchesStatus = selectedStatus === "all" || row.dataset.status === selectedStatus;
          const visible = matchesSearch && matchesCategory && matchesStatus;
          row.classList.toggle("hidden", !visible);
          if (visible) visibleCount++;
        });

        visibleCountLabel.textContent = String(visibleCount);
        if (emptyRow) emptyRow.classList.toggle("hidden", rows.length === 0 || visibleCount !== 0);
      }

      searchInput.addEventListener("input", filterMedicines);
      categoryFilter.addEventListener("change", filterMedicines);
      statusFilter.addEventListener("change", filterMedicines);
      clearFilters.addEventListener("click", function () {
        searchInput.value = "";
        categoryFilter.value = "all";
        statusFilter.value = "all";
        filterMedicines();
      });
      filterMedicines();
    })();
  </script>
</body>
</html>
