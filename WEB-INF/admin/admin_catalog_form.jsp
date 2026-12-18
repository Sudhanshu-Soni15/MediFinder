<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>

<c:url var="catalogueUrl" value="/admin/catalogue" />
<c:set var="existingImagePath" value="${medicine.image_path}" />
<c:set var="lowerExistingImagePath" value="${fn:toLowerCase(existingImagePath)}" />
<c:set var="existingImagePathSafe" value="${not empty existingImagePath
  and fn:startsWith(existingImagePath, 'images/medicines/')
  and not fn:contains(existingImagePath, '..')
  and not fn:contains(existingImagePath, '\\')
  and not fn:contains(existingImagePath, '//')
  and not fn:contains(existingImagePath, ':')
  and not fn:contains(existingImagePath, '?')
  and not fn:contains(existingImagePath, '#')
  and not fn:contains(existingImagePath, '%')
  and (fn:endsWith(lowerExistingImagePath, '.jpg')
    or fn:endsWith(lowerExistingImagePath, '.jpeg')
    or fn:endsWith(lowerExistingImagePath, '.png')
    or fn:endsWith(lowerExistingImagePath, '.webp'))}" />
<c:if test="${existingImagePathSafe}">
  <c:url var="existingImageUrl" value="/${existingImagePath}" />
</c:if>

<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <c:choose>
    <c:when test="${formMode eq 'update'}">
      <title>MediFinder | Edit Catalogue Medicine</title>
    </c:when>
    <c:otherwise>
      <title>MediFinder | Add Catalogue Medicine</title>
    </c:otherwise>
  </c:choose>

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
    textarea {
      resize: vertical;
    }
  </style>
</head>
<body class="text-ink">
  <div class="min-h-screen flex flex-col">
    <jsp:include page="/includes/navbar.jsp" />

    <main class="flex-1" style="background: var(--bg-gradient)">
      <section class="px-4 py-10 sm:px-6 sm:py-14">
        <div class="mx-auto max-w-5xl">
          <div class="glass rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
              <div>
                <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">Shared catalogue</p>
                <c:choose>
                  <c:when test="${formMode eq 'update'}">
                    <h1 class="mt-2 text-3xl font-bold text-ink sm:text-4xl">Edit Medicine</h1>
                    <p class="mt-2 text-sm text-slate-600 sm:text-base">Update the shared product details below.</p>
                  </c:when>
                  <c:otherwise>
                    <h1 class="mt-2 text-3xl font-bold text-ink sm:text-4xl">Add New Medicine</h1>
                    <p class="mt-2 text-sm text-slate-600 sm:text-base">Enter the product information for the shared catalogue.</p>
                  </c:otherwise>
                </c:choose>
              </div>
              <a href="${fn:escapeXml(catalogueUrl)}" class="inline-flex items-center justify-center self-start rounded-2xl border border-orange-200 bg-orange-50 px-5 py-3 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                Back to Catalogue
              </a>
            </div>

            <c:if test="${formMode eq 'update'}">
              <div class="mt-6 flex flex-wrap items-center gap-3 rounded-2xl border border-slate-200 bg-white/70 px-4 py-3">
                <span class="text-sm font-semibold text-slate-700">Catalogue status</span>
                <c:choose>
                  <c:when test="${medicine.is_active eq true}">
                    <span class="rounded-full bg-emerald-100 px-3 py-1 text-xs font-semibold text-emerald-700">Active</span>
                  </c:when>
                  <c:otherwise>
                    <span class="rounded-full bg-slate-100 px-3 py-1 text-xs font-semibold text-slate-600">Inactive</span>
                  </c:otherwise>
                </c:choose>
                <span class="text-xs text-slate-500">Change status from the catalogue list.</span>
              </div>
            </c:if>

            <c:if test="${not empty errorMessage}">
              <div class="mt-6 rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-semibold text-red-700" role="alert">
                <c:out value="${errorMessage}" />
              </div>
            </c:if>

            <c:if test="${not empty validationErrors}">
              <div class="mt-4 rounded-2xl border border-red-200 bg-red-50 px-4 py-4 text-sm text-red-700" role="alert">
                <p class="font-semibold">Please review these fields:</p>
                <ul class="mt-2 list-disc space-y-1 pl-5">
                  <c:forEach var="validationError" items="${validationErrors}">
                    <li><c:out value="${validationError}" /></li>
                  </c:forEach>
                </ul>
              </div>
            </c:if>

            <form method="post" enctype="multipart/form-data" action="${fn:escapeXml(catalogueUrl)}" class="mt-8 space-y-6">
              <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}" />
              <c:choose>
                <c:when test="${formMode eq 'update'}">
                  <input type="hidden" name="action" value="update" />
                  <input type="hidden" name="catalogId" value="${fn:escapeXml(catalogId)}" />
                </c:when>
                <c:otherwise>
                  <input type="hidden" name="action" value="create" />
                </c:otherwise>
              </c:choose>

              <section class="rounded-2xl border border-slate-200 bg-white/80 p-5 sm:p-6" aria-labelledby="essentialInfoHeading">
                <div class="mb-5">
                  <h2 id="essentialInfoHeading" class="text-lg font-bold text-ink">Essential Product Information</h2>
                  <p class="mt-1 text-sm text-slate-600">Enter the product name. Add ingredient and package details when known.</p>
                </div>
                <div class="grid gap-5 sm:grid-cols-2">
                  <div class="sm:col-span-2">
                    <label for="medicine_name" class="mb-2 block text-sm font-semibold text-ink">Product name <span class="text-red-500" aria-hidden="true">*</span></label>
                    <input id="medicine_name" name="medicine_name" type="text" required maxlength="150" value="${fn:escapeXml(medicine.medicine_name)}" placeholder="Brufen 400 Tablet" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="generic_name" class="mb-2 block text-sm font-semibold text-ink">Active ingredient / Salt</label>
                    <input id="generic_name" name="generic_name" type="text" maxlength="150" value="${fn:escapeXml(medicine.generic_name)}" placeholder="Ibuprofen, if applicable" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="brand_name" class="mb-2 block text-sm font-semibold text-ink">Brand name</label>
                    <input id="brand_name" name="brand_name" type="text" maxlength="150" value="${fn:escapeXml(medicine.brand_name)}" placeholder="Brufen" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="manufacturer" class="mb-2 block text-sm font-semibold text-ink">Manufacturer</label>
                    <input id="manufacturer" name="manufacturer" type="text" maxlength="150" value="${fn:escapeXml(medicine.manufacturer)}" placeholder="Manufacturer name" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="strength" class="mb-2 block text-sm font-semibold text-ink">Strength</label>
                    <input id="strength" name="strength" type="text" maxlength="100" value="${fn:escapeXml(medicine.strength)}" placeholder="400 mg" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="dosage_form" class="mb-2 block text-sm font-semibold text-ink">Dosage form</label>
                    <input id="dosage_form" name="dosage_form" type="text" maxlength="80" value="${fn:escapeXml(medicine.dosage_form)}" placeholder="Tablet, capsule, syrup" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="category" class="mb-2 block text-sm font-semibold text-ink">Category</label>
                    <input id="category" name="category" type="text" maxlength="100" value="${fn:escapeXml(medicine.category)}" placeholder="Category, if known" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="package_description" class="mb-2 block text-sm font-semibold text-ink">Pack description</label>
                    <input id="package_description" name="package_description" type="text" maxlength="150" value="${fn:escapeXml(medicine.package_description)}" placeholder="15 tablets/strip" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="units_per_pack" class="mb-2 block text-sm font-semibold text-ink">Units per pack</label>
                    <input id="units_per_pack" name="units_per_pack" type="number" min="1" step="1" value="${fn:escapeXml(medicine.units_per_pack)}" placeholder="15" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                  <div>
                    <label for="unit_label" class="mb-2 block text-sm font-semibold text-ink">Unit label</label>
                    <input id="unit_label" name="unit_label" type="text" maxlength="40" value="${fn:escapeXml(medicine.unit_label)}" placeholder="tablets, capsules, ml" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100" />
                  </div>
                </div>
                <p class="mt-4 text-xs text-slate-500">Ingredient, strength, dosage, and pack details may be left blank when they are unknown or not applicable.</p>
              </section>

              <section class="rounded-2xl border border-slate-200 bg-white/80 p-5 sm:p-6" aria-labelledby="imageHeading">
                <div class="mb-5">
                  <h2 id="imageHeading" class="text-lg font-bold text-ink">Product Image</h2>
                  <p class="mt-1 text-sm text-slate-600">Choose a product image from your computer. A selected image replaces the current image after you save.</p>
                </div>
                <div class="grid gap-5 sm:grid-cols-[minmax(0,1fr)_12rem] sm:items-start">
                  <div>
                    <label for="medicineImage" class="mb-2 block text-sm font-semibold text-ink">Select product image</label>
                    <input id="medicineImage" name="medicineImage" type="file" accept="image/jpeg,image/png,image/webp,.jpg,.jpeg,.png,.webp" aria-describedby="imageUploadHelp imageSelectionInfo" class="block w-full cursor-pointer rounded-xl border border-slate-200 bg-white text-sm text-slate-600 file:mr-4 file:rounded-lg file:border-0 file:bg-orange-50 file:px-4 file:py-3 file:text-sm file:font-semibold file:text-orange-600 hover:file:bg-orange-100 focus:outline-none focus:ring-4 focus:ring-orange-100" />
                    <p id="imageUploadHelp" class="mt-2 text-xs leading-5 text-slate-500">Supported formats: JPEG/JPG, PNG, and WEBP. Maximum file size: 5 MB. Selecting a new image replaces the current product image after saving. Leave this empty to keep the saved image.</p>
                    <p id="imageSelectionInfo" class="mt-2 min-h-5 text-xs font-medium text-slate-600" aria-live="polite"></p>
                    <button id="clearMedicineImage" type="button" class="mt-3 inline-flex items-center justify-center rounded-xl border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-600 transition hover:bg-slate-50 focus:outline-none focus:ring-4 focus:ring-orange-100">Clear selection</button>
                  </div>
                  <div id="imagePreview" data-existing-image-url="${existingImagePathSafe ? fn:escapeXml(existingImageUrl) : ''}" class="rounded-xl border border-dashed border-slate-300 bg-slate-50 p-3">
                    <c:choose>
                      <c:when test="${existingImagePathSafe}">
                        <img id="medicineImagePreview" src="${fn:escapeXml(existingImageUrl)}" alt="Current medicine image preview" class="h-36 w-full rounded-lg bg-white object-contain" />
                        <div id="imagePreviewFallback" class="hidden h-36 flex-col items-center justify-center rounded-lg bg-white px-3 text-center text-xs text-slate-500">
                          <span class="mb-2 grid h-10 w-10 place-items-center rounded-full bg-orange-50 text-orange-500" aria-hidden="true">IMG</span>
                          <span>No image preview available</span>
                        </div>
                      </c:when>
                      <c:otherwise>
                        <img id="medicineImagePreview" alt="Medicine image preview" class="hidden h-36 w-full rounded-lg bg-white object-contain" />
                        <div id="imagePreviewFallback" class="flex h-36 flex-col items-center justify-center rounded-lg bg-white px-3 text-center text-xs text-slate-500">
                          <span class="mb-2 grid h-10 w-10 place-items-center rounded-full bg-orange-50 text-orange-500" aria-hidden="true">IMG</span>
                          <span>No image selected</span>
                        </div>
                      </c:otherwise>
                    </c:choose>
                    <p id="imagePreviewMessage" class="mt-2 min-h-4 text-center text-[11px] text-slate-500" aria-live="polite"></p>
                  </div>
                </div>
              </section>

              <details class="rounded-2xl border border-slate-200 bg-white/80 p-5 sm:p-6">
                <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-lg font-bold text-ink focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100">
                  <span>Additional Medicine Information</span>
                  <span class="rounded-full bg-orange-50 px-3 py-1 text-sm font-semibold text-orange-600" aria-hidden="true">Optional</span>
                </summary>
                <p class="mt-2 text-sm text-slate-600">These details are optional. Leave them blank if they are unknown or have not been verified.</p>
                <div class="mt-6 space-y-5">
                  <div>
                    <label for="composition" class="mb-2 block text-sm font-semibold text-ink">Detailed composition</label>
                    <textarea id="composition" name="composition" rows="3" maxlength="10000" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100"><c:out value="${medicine.composition}" /></textarea>
                  </div>
                  <div>
                    <label for="description" class="mb-2 block text-sm font-semibold text-ink">Description</label>
                    <textarea id="description" name="description" rows="4" maxlength="10000" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100"><c:out value="${medicine.description}" /></textarea>
                  </div>
                  <div>
                    <label for="key_benefits" class="mb-2 block text-sm font-semibold text-ink">Key benefits</label>
                    <textarea id="key_benefits" name="key_benefits" rows="3" maxlength="10000" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100"><c:out value="${medicine.key_benefits}" /></textarea>
                  </div>
                  <div>
                    <label for="directions_for_use" class="mb-2 block text-sm font-semibold text-ink">Directions for use</label>
                    <textarea id="directions_for_use" name="directions_for_use" rows="3" maxlength="10000" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100"><c:out value="${medicine.directions_for_use}" /></textarea>
                  </div>
                  <div>
                    <label for="safety_information" class="mb-2 block text-sm font-semibold text-ink">Safety information</label>
                    <textarea id="safety_information" name="safety_information" rows="3" maxlength="10000" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100"><c:out value="${medicine.safety_information}" /></textarea>
                  </div>
                  <div class="max-w-md">
                    <label for="prescription_required" class="mb-2 block text-sm font-semibold text-ink">Prescription status</label>
                    <select id="prescription_required" name="prescription_required" class="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100">
                      <option value="" ${empty medicine.prescription_required ? 'selected' : ''}>Not verified</option>
                      <option value="true" ${medicine.prescription_required eq true or medicine.prescription_required eq 'true' ? 'selected' : ''}>Yes</option>
                      <option value="false" ${medicine.prescription_required eq false or medicine.prescription_required eq 'false' ? 'selected' : ''}>No</option>
                    </select>
                    <p class="mt-2 text-xs text-slate-500">Choose “Not verified” when this information has not been confirmed.</p>
                  </div>
                </div>
              </details>
<div class="flex flex-col-reverse gap-3 sm:flex-row sm:justify-end">
                <a href="${fn:escapeXml(catalogueUrl)}" class="inline-flex items-center justify-center rounded-2xl border border-slate-200 bg-white px-6 py-3 text-sm font-semibold text-slate-700 transition hover:bg-slate-50">Cancel</a>
                <c:choose>
                  <c:when test="${formMode eq 'update'}">
                    <button type="submit" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">Save Changes</button>
                  </c:when>
                  <c:otherwise>
                    <button type="submit" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">Add Medicine</button>
                  </c:otherwise>
                </c:choose>
              </div>
            </form>
          </div>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <script>
    (function () {
      const fileInput = document.getElementById("medicineImage");
      const previewBox = document.getElementById("imagePreview");
      const previewImage = document.getElementById("medicineImagePreview");
      const fallback = document.getElementById("imagePreviewFallback");
      const message = document.getElementById("imagePreviewMessage");
      const selectionInfo = document.getElementById("imageSelectionInfo");
      const clearButton = document.getElementById("clearMedicineImage");
      if (!fileInput || !previewBox || !previewImage || !fallback || !message || !selectionInfo || !clearButton) return;

      const existingImageUrl = previewBox.dataset.existingImageUrl || "";
      const maxFileSize = 5 * 1024 * 1024;
      const allowedExtensions = ["jpg", "jpeg", "png", "webp"];
      let selectedObjectUrl = null;

      function revokeSelectedObjectUrl() {
        if (selectedObjectUrl) {
          URL.revokeObjectURL(selectedObjectUrl);
          selectedObjectUrl = null;
        }
      }

      function showSavedImageOrFallback(statusMessage) {
        revokeSelectedObjectUrl();
        previewImage.onload = function () {
          previewImage.classList.remove("hidden");
          fallback.classList.add("hidden");
          fallback.classList.remove("flex");
          message.textContent = statusMessage || "Current saved image";
        };
        previewImage.onerror = function () {
          previewImage.classList.add("hidden");
          previewImage.removeAttribute("src");
          fallback.classList.remove("hidden");
          fallback.classList.add("flex");
          message.textContent = existingImageUrl ? "The saved image could not be loaded." : (statusMessage || "No saved image.");
        };

        if (existingImageUrl) {
          if (previewImage.getAttribute("src") !== existingImageUrl) {
            previewImage.src = existingImageUrl;
          } else if (previewImage.complete && previewImage.naturalWidth > 0) {
            previewImage.onload();
          } else if (previewImage.complete) {
            previewImage.onerror();
          }
        } else {
          previewImage.onload = null;
          previewImage.onerror = null;
          previewImage.removeAttribute("src");
          previewImage.classList.add("hidden");
          fallback.classList.remove("hidden");
          fallback.classList.add("flex");
          message.textContent = statusMessage || "No saved image. Choose an image to preview it.";
        }
      }

      function formatFileSize(bytes) {
        return bytes >= 1024 * 1024
          ? (bytes / (1024 * 1024)).toFixed(2) + " MB"
          : Math.max(1, Math.round(bytes / 1024)) + " KB";
      }

      function rejectSelection(reason) {
        fileInput.value = "";
        selectionInfo.textContent = reason;
        showSavedImageOrFallback(reason);
      }

      fileInput.addEventListener("change", function () {
        const file = fileInput.files && fileInput.files[0];
        if (!file) {
          selectionInfo.textContent = "";
          showSavedImageOrFallback();
          return;
        }

        const fileName = file.name || "";
        const dot = fileName.lastIndexOf(".");
        const extension = dot >= 0 ? fileName.substring(dot + 1).toLowerCase() : "";
        if (allowedExtensions.indexOf(extension) < 0) {
          rejectSelection("Choose a JPEG, PNG, or WEBP image.");
          return;
        }
        if (file.size > maxFileSize) {
          rejectSelection("The image must be 5 MB or smaller.");
          return;
        }

        revokeSelectedObjectUrl();
        try {
          selectedObjectUrl = URL.createObjectURL(file);
        } catch (error) {
          rejectSelection("The selected image preview is unavailable in this browser.");
          return;
        }
        previewImage.onload = function () {
          previewImage.classList.remove("hidden");
          fallback.classList.add("hidden");
          fallback.classList.remove("flex");
          message.textContent = "Preview of selected image";
        };
        previewImage.onerror = function () {
          rejectSelection("The selected file could not be previewed. Choose a valid image file.");
        };
        previewImage.src = selectedObjectUrl;
        selectionInfo.textContent = "Selected: " + fileName + " (" + formatFileSize(file.size) + "). It will replace the saved image after saving.";
      });

      clearButton.addEventListener("click", function () {
        fileInput.value = "";
        selectionInfo.textContent = "Image selection cleared.";
        showSavedImageOrFallback("Image selection cleared.");
      });

      window.addEventListener("pagehide", revokeSelectedObjectUrl);
      showSavedImageOrFallback();
    })();
  </script>
</body>
</html>
