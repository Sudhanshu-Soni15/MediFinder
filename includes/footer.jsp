<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:url var="mfFooterHomeUrl" value="/home.jsp" />
<c:url var="mfFooterSearchUrl" value="/search" />
<c:url var="mfFooterLoginUrl" value="/login.jsp" />
<c:url var="mfFooterSignupUrl" value="/signup.jsp" />
<c:url var="mfFooterPharmacySignupUrl" value="/pharmacy_signup.jsp" />
<c:url var="mfFooterAdminLoginUrl" value="/admin/login" />
<c:url var="mfFooterCartUrl" value="/cart.jsp" />
<c:url var="mfFooterOrdersUrl" value="/my_orders.jsp" />
<c:url var="mfFooterLogoutUrl" value="/logout.jsp" />
<c:url var="mfFooterPharmacyDashboardUrl" value="/pharmacy_dashboard.jsp" />
<c:url var="mfFooterPharmacyOrdersUrl" value="/pharmacy_orders.jsp" />
<c:url var="mfFooterAddMedicineUrl" value="/pharmacy_dashboard.jsp">
  <c:param name="openAddMedicine" value="1" />
</c:url>
<c:url var="mfFooterAdminPanelUrl" value="/admin_panel.jsp" />
<c:url var="mfFooterAdminCatalogueUrl" value="/admin/catalogue" />

<footer class="bg-gradient-to-b from-[#1f0f0c] to-black py-12 text-gray-300 sm:py-14">
  <div class="mx-auto max-w-7xl px-4 sm:px-6">
    <c:choose>
      <c:when test="${sessionScope.role eq 'ADMIN'}">
        <div class="grid gap-10 sm:grid-cols-2 lg:grid-cols-[1.35fr_0.9fr_0.9fr]">
          <div>
            <div class="flex items-center gap-3">
              <div class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-gradient-to-r from-orange-500 to-pink-500 text-sm font-bold text-white shadow-md">
                MF
              </div>
              <p class="text-xl font-semibold text-white">MediFinder</p>
            </div>
            <p class="mt-4 max-w-sm text-sm leading-6 text-gray-400">
              Manage the shared medicine catalogue and platform administration.
            </p>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">Administration</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterHomeUrl}" class="w-fit transition hover:text-white">Home</a>
              <a href="${mfFooterAdminPanelUrl}" class="w-fit transition hover:text-white">Admin Panel</a>
              <a href="${mfFooterAdminCatalogueUrl}" class="w-fit transition hover:text-white">Medicine Catalogue</a>
            </div>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">Account</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterLogoutUrl}" class="w-fit transition hover:text-white">Logout</a>
            </div>
          </div>
        </div>
      </c:when>

      <c:when test="${sessionScope.role eq 'PHARMACY'}">
        <div class="grid gap-10 sm:grid-cols-2 lg:grid-cols-[1.35fr_0.9fr_0.9fr]">
          <div>
            <div class="flex items-center gap-3">
              <div class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-gradient-to-r from-orange-500 to-pink-500 text-sm font-bold text-white shadow-md">
                MF
              </div>
              <p class="text-xl font-semibold text-white">MediFinder</p>
            </div>
            <p class="mt-4 max-w-sm text-sm leading-6 text-gray-400">
              Manage medicine listings, prices, stock, and orders.
            </p>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">Workspace</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterHomeUrl}" class="w-fit transition hover:text-white">Home</a>
              <a href="${mfFooterPharmacyDashboardUrl}" class="w-fit transition hover:text-white">Dashboard</a>
              <a href="${mfFooterPharmacyOrdersUrl}" class="w-fit transition hover:text-white">Manage Orders</a>
              <a href="${mfFooterAddMedicineUrl}" class="w-fit transition hover:text-white">Add Medicine</a>
            </div>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">Account</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterLogoutUrl}" class="w-fit transition hover:text-white">Logout</a>
            </div>
          </div>
        </div>
      </c:when>

      <c:when test="${sessionScope.role eq 'USER'}">
        <div class="grid gap-10 sm:grid-cols-2 lg:grid-cols-[1.35fr_0.9fr_0.9fr]">
          <div>
            <div class="flex items-center gap-3">
              <div class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-gradient-to-r from-orange-500 to-pink-500 text-sm font-bold text-white shadow-md">
                MF
              </div>
              <p class="text-xl font-semibold text-white">MediFinder</p>
            </div>
            <p class="mt-4 max-w-sm text-sm leading-6 text-gray-400">
              Search medicines, compare prices, and manage orders.
            </p>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">Quick Links</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterHomeUrl}" class="w-fit transition hover:text-white">Home</a>
              <a href="${mfFooterSearchUrl}" class="w-fit transition hover:text-white">Search Medicines</a>
            </div>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">My Account</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterCartUrl}" class="w-fit transition hover:text-white">My Cart</a>
              <a href="${mfFooterOrdersUrl}" class="w-fit transition hover:text-white">My Orders</a>
              <a href="${mfFooterLogoutUrl}" class="w-fit transition hover:text-white">Logout</a>
            </div>
          </div>
        </div>
      </c:when>

      <c:otherwise>
        <div class="grid gap-10 sm:grid-cols-2 lg:grid-cols-[1.35fr_0.9fr_0.9fr]">
          <div>
            <div class="flex items-center gap-3">
              <div class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-gradient-to-r from-orange-500 to-pink-500 text-sm font-bold text-white shadow-md">
                MF
              </div>
              <p class="text-xl font-semibold text-white">MediFinder</p>
            </div>
            <p class="mt-4 max-w-sm text-sm leading-6 text-gray-400">
              Discover medicines and compare nearby pharmacy offers.
            </p>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">Explore</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterHomeUrl}" class="w-fit transition hover:text-white">Home</a>
              <a href="${mfFooterSearchUrl}" class="w-fit transition hover:text-white">Search Medicines</a>
              <a href="${mfFooterHomeUrl}#browse-medicines" class="w-fit transition hover:text-white">Browse Medicines</a>
              <a href="${mfFooterHomeUrl}#pricing" class="w-fit transition hover:text-white">Pricing</a>
              <a href="${mfFooterHomeUrl}#how-it-works" class="w-fit transition hover:text-white">How It Works</a>
              <a href="${mfFooterHomeUrl}#nearby-pharmacies" class="w-fit transition hover:text-white">Pharmacies</a>
              <a href="${mfFooterHomeUrl}#faqs" class="w-fit transition hover:text-white">FAQs</a>
            </div>
          </div>

          <div>
            <p class="text-xs font-semibold uppercase tracking-[0.18em] text-white/60">Account</p>
            <div class="mt-4 flex flex-col gap-2.5 text-sm text-gray-400">
              <a href="${mfFooterLoginUrl}" class="w-fit transition hover:text-white">Login</a>
              <a href="${mfFooterSignupUrl}" class="w-fit transition hover:text-white">Sign Up</a>
              <a href="${mfFooterPharmacySignupUrl}" class="w-fit transition hover:text-white">Register Pharmacy</a>
              <a href="${mfFooterAdminLoginUrl}" class="w-fit text-xs text-gray-500 transition hover:text-gray-300">Admin Login</a>
            </div>
          </div>
        </div>
      </c:otherwise>
    </c:choose>

    <div class="mt-10 flex flex-col gap-3 border-t border-white/10 pt-6 text-xs text-gray-400 sm:flex-row sm:items-center sm:justify-between sm:text-sm">
      <span>&copy; 2026 MediFinder. All rights reserved.</span>
      <span class="max-w-2xl text-gray-500 sm:text-right">
        Academic project demonstration. Medicine and pharmacy listings depend on information entered in the application. Not a medical service.
      </span>
    </div>
  </div>
</footer>
