<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List,java.util.Map,java.math.BigDecimal,com.medifinder.dao.MedicineDAO,com.medifinder.dao.MedicineCatalogDAO"%>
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
private boolean isSafeCatalogueImagePath(String imagePath) {
  if (imagePath == null || imagePath.isEmpty() || imagePath.length() > 500
      || !imagePath.startsWith("images/medicines/") || imagePath.indexOf('\\') >= 0
      || imagePath.indexOf(':') >= 0 || imagePath.indexOf('?') >= 0
      || imagePath.indexOf('#') >= 0 || imagePath.indexOf('%') >= 0) return false;
  String[] segments = imagePath.split("/", -1);
  if (segments.length < 3 || !"images".equals(segments[0]) || !"medicines".equals(segments[1])) return false;
  for (int i = 2; i < segments.length; i++) {
    String segment = segments[i];
    if (segment.isEmpty() || ".".equals(segment) || "..".equals(segment)
        || segment.contains("..") || !segment.matches("[A-Za-z0-9._-]+")) return false;
  }
  String fileName = segments[segments.length - 1];
  int extensionStart = fileName.lastIndexOf('.');
  if (extensionStart <= 0) return false;
  String extension = fileName.substring(extensionStart + 1).toLowerCase(java.util.Locale.ROOT);
  return "jpg".equals(extension) || "jpeg".equals(extension)
      || "png".equals(extension) || "webp".equals(extension);
}
%>
<%
if (session.getAttribute("userEmail") == null || !"PHARMACY".equals(session.getAttribute("role"))) {
  response.sendRedirect("login.jsp");
  return;
}

String pharmacyEmail = String.valueOf(session.getAttribute("userEmail"));
MedicineDAO medicineDAO = new MedicineDAO();

String medicineId = request.getParameter("id");
String medicineName = request.getParameter("name");
String price = request.getParameter("price");
String stock = request.getParameter("stock");
String error = null;
boolean isPost = "POST".equalsIgnoreCase(request.getMethod());

medicineId = medicineId == null ? "" : medicineId.trim();
medicineName = medicineName == null ? "" : medicineName.trim();
price = price == null ? "" : price.trim();
stock = stock == null ? "" : stock.trim();

if (!isPost && !"GET".equalsIgnoreCase(request.getMethod())) {
  response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
  return;
}
if (isPost && !validPharmacyCsrfToken(session, request.getParameter("_csrf"))) {
  response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid security token.");
  return;
}
String pharmacyCsrfToken = isPost
    ? (String) session.getAttribute("pharmacyCsrfToken") : ensurePharmacyCsrfToken(session);
if (!medicineId.matches("[1-9][0-9]*")) {
  response.sendRedirect("pharmacy_dashboard.jsp");
  return;
}

Map<String, String> existing = null;
List<Map<String, String>> myMedicines = medicineDAO.getMedicinesByPharmacy(pharmacyEmail);
for (Map<String, String> medicine : myMedicines) {
  if (medicineId.equals(medicine.get("id"))) {
    existing = medicine;
    break;
  }
}
if (existing == null) {
  response.sendRedirect("pharmacy_dashboard.jsp");
  return;
}

String catalogIdText = existing.get("catalogId");
boolean catalogueLinked = catalogIdText != null && !catalogIdText.trim().isEmpty();
Map<String, Object> catalogueMedicine = null;
if (catalogueLinked) {
  try {
    catalogueMedicine = new MedicineCatalogDAO().getMedicineByCatalogId(Integer.parseInt(catalogIdText));
  } catch (NumberFormatException ex) {
    catalogueMedicine = null;
  } catch (RuntimeException ex) {
    application.log("Could not load shared medicine details for pharmacy listing.", ex);
    catalogueMedicine = null;
  }
  if (catalogueMedicine == null && !isPost) {
    error = "Shared catalogue product details could not be loaded.";
  }
}

if (!isPost) {
  medicineName = existing.get("name") == null ? "" : existing.get("name");
  price = existing.get("price") == null ? "" : existing.get("price");
  stock = existing.get("stock") == null ? "" : existing.get("stock");
}

if (isPost) {
  if (catalogueLinked && catalogueMedicine == null) {
    error = "Shared catalogue product details could not be loaded.";
  } else if ((!catalogueLinked && medicineName.isEmpty()) || price.isEmpty() || stock.isEmpty()) {
    error = "Enter a medicine name where editable, a selling price and stock.";
  } else if (!price.matches("[0-9]+(?:\\.[0-9]{1,2})?")) {
    error = "Enter a valid positive selling price.";
  } else if (!stock.matches("\\d+")) {
    error = "Stock must be a non-negative whole number.";
  } else {
    try {
      BigDecimal sellingPrice = new BigDecimal(price);
      if (sellingPrice.compareTo(BigDecimal.ZERO) <= 0) {
        error = "Enter a valid positive selling price.";
      } else {
        int availableStock = Integer.parseInt(stock);
        int listingId = Integer.parseInt(medicineId);
        boolean updated;
        if (catalogueLinked) {
          updated = medicineDAO.updateCatalogueMedicineListing(
              listingId, pharmacyEmail, sellingPrice, availableStock);
        } else {
          updated = medicineDAO.updateMedicine(
              medicineId, pharmacyEmail, medicineName, sellingPrice.doubleValue(),
              availableStock, 10, "1 strip = 10 tablets");
        }
        if (updated) {
          response.sendRedirect("pharmacy_dashboard.jsp?listing=updated");
          return;
        }
        error = "Could not update medicine. It may not belong to your pharmacy.";
      }
    } catch (NumberFormatException ex) {
      error = "Enter a valid selling price and non-negative whole stock value.";
    } catch (RuntimeException ex) {
      application.log("Could not update pharmacy medicine listing.", ex);
      error = "The medicine listing could not be updated. Please try again.";
    }
  }
}

request.setAttribute("error", error);
request.setAttribute("medicineFormId", medicineId);
request.setAttribute("medicineFormName", catalogueLinked && catalogueMedicine != null
    ? catalogueMedicine.get("medicine_name") : medicineName);
request.setAttribute("medicineFormPrice", price);
request.setAttribute("medicineFormStock", stock);
request.setAttribute("catalogueLinked", Boolean.valueOf(catalogueLinked));
request.setAttribute("catalogueMedicine", catalogueMedicine);
String catalogueImagePath = catalogueMedicine == null ? null : (String) catalogueMedicine.get("image_path");
boolean safeCatalogueImage = catalogueLinked && isSafeCatalogueImagePath(catalogueImagePath);
request.setAttribute("catalogueImageUrl", safeCatalogueImage
    ? request.getContextPath() + "/" + catalogueImagePath : null);
request.setAttribute("pharmacyCsrfToken", pharmacyCsrfToken);
%>

<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Edit Medicine</title>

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
      <section class="relative overflow-hidden px-4 py-12 sm:px-6 sm:py-16" style="background: var(--bg-gradient)">
        <div class="pointer-events-none absolute right-20 top-16 h-72 w-72 rounded-full bg-teal/20 blur-3xl"></div>
        <div class="pointer-events-none absolute -bottom-8 left-0 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>

        <div class="relative z-10 mx-auto flex min-h-[70vh] max-w-6xl items-center justify-center">
          <div class="glass w-full max-w-lg rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="text-center">
              <div class="mx-auto grid h-14 w-14 place-items-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 text-base font-bold text-white shadow-md">
                MF
              </div>
              <h1 class="mt-5 text-3xl font-bold text-ink sm:text-4xl">Edit Medicine</h1>
              <p class="mt-3 text-sm text-slate-600 sm:text-base">Update your medicine listing details</p>
            </div>

            <form id="editMedicineForm" method="post" action="edit_medicine.jsp" class="mt-8 space-y-5">
              <input type="hidden" name="id" value="<c:out value='${medicineFormId}' />" />
              <input type="hidden" name="_csrf" value="<c:out value='${pharmacyCsrfToken}' />" />

              <c:if test="${not empty error}">
                <p class="rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-500">
                  <c:out value="${error}" />
                </p>
              </c:if>

              <c:choose>
                <c:when test="${catalogueLinked}">
                  <div class="rounded-2xl border border-orange-100 bg-orange-50/50 p-4">
                    <p class="text-xs font-semibold uppercase tracking-[0.15em] text-slate-500">Shared Catalogue Product &#8212; Read Only</p>
                    <div class="mt-3 flex flex-col gap-4 sm:flex-row sm:items-start">
                      <div class="flex h-24 w-24 shrink-0 items-center justify-center overflow-hidden rounded-2xl border border-slate-200 bg-white text-center text-xs text-slate-400">
                        <c:choose>
                          <c:when test="${not empty catalogueImageUrl}">
                            <img src="<c:out value='${catalogueImageUrl}' />" alt="<c:out value='${catalogueMedicine.medicine_name}' /> product image" class="h-24 w-24 object-contain" loading="lazy" onerror="this.hidden=true; this.nextElementSibling.hidden=false;" />
                            <span hidden class="px-2">Image unavailable</span>
                          </c:when>
                          <c:otherwise>
                            <span class="px-2">Image unavailable</span>
                          </c:otherwise>
                        </c:choose>
                      </div>
                      <div class="min-w-0">
                        <h2 class="text-xl font-bold text-ink"><c:out value="${catalogueMedicine.medicine_name}" /></h2>
                        <div class="mt-2 flex flex-wrap gap-x-4 gap-y-1 text-sm text-slate-600">
                          <c:if test="${not empty catalogueMedicine.brand_name}"><span><strong>Brand:</strong> <c:out value="${catalogueMedicine.brand_name}" /></span></c:if>
                          <c:if test="${not empty catalogueMedicine.generic_name}"><span><strong>Active ingredient / Salt:</strong> <c:out value="${catalogueMedicine.generic_name}" /></span></c:if>
                          <c:if test="${not empty catalogueMedicine.manufacturer}"><span><strong>Manufacturer:</strong> <c:out value="${catalogueMedicine.manufacturer}" /></span></c:if>
                          <c:if test="${not empty catalogueMedicine.strength}"><span><strong>Strength:</strong> <c:out value="${catalogueMedicine.strength}" /></span></c:if>
                          <c:if test="${not empty catalogueMedicine.dosage_form}"><span><strong>Dosage form:</strong> <c:out value="${catalogueMedicine.dosage_form}" /></span></c:if>
                          <c:if test="${not empty catalogueMedicine.package_description}"><span><strong>Package:</strong> <c:out value="${catalogueMedicine.package_description}" /></span></c:if>
                        </div>
                      </div>
                    </div>
                  </div>
                </c:when>
                <c:otherwise>
                  <div>
                    <label for="name" class="mb-2 block text-sm font-semibold text-ink">Medicine Name</label>
                    <input id="name" name="name" type="text" value="<c:out value='${medicineFormName}' />" placeholder="Enter medicine name" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                  </div>
                </c:otherwise>
              </c:choose>

              <div class="grid gap-5 sm:grid-cols-2">
                <div>
                  <label for="price" class="mb-2 block text-sm font-semibold text-ink">Price</label>
                  <input id="price" name="price" type="text" value="<c:out value='${medicineFormPrice}' />" placeholder="e.g. 45" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                </div>

                <div>
                  <label for="stock" class="mb-2 block text-sm font-semibold text-ink">Stock</label>
                  <input id="stock" name="stock" type="number" min="0" value="<c:out value='${medicineFormStock}' />" placeholder="Available units" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                </div>
              </div>

              <button id="editMedicineSubmitBtn" type="submit" class="w-full rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl disabled:cursor-not-allowed disabled:opacity-60">
                Update Medicine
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
      const form = document.getElementById("editMedicineForm");
      const nameInput = document.getElementById("name");
      const priceInput = document.getElementById("price");
      const stockInput = document.getElementById("stock");
      const submitButton = document.getElementById("editMedicineSubmitBtn");

      function updateSubmitState() {
        submitButton.disabled =
          (nameInput && nameInput.value.trim() === "") ||
          priceInput.value.trim() === "" ||
          stockInput.value.trim() === "";
      }

      if (nameInput) nameInput.addEventListener("input", updateSubmitState);
      priceInput.addEventListener("input", updateSubmitState);
      stockInput.addEventListener("input", updateSubmitState);
      form.addEventListener("submit", updateSubmitState);
      updateSubmitState();
    })();
  </script>
</body>

</html>
