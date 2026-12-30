<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:url var="searchPageUrl" value="/search" />
<c:url var="homePageUrl" value="/home.jsp" />
<c:url var="loginPageUrl" value="/login.jsp" />
<c:url var="signupPageUrl" value="/signup.jsp" />
<c:url var="pharmacySignupPageUrl" value="/pharmacy_signup.jsp" />
<c:url var="adminLoginPageUrl" value="/admin_login.jsp" />
<footer class="bg-gradient-to-b from-[#1f0f0c] to-black py-14 text-gray-300 sm:py-16">
  <div class="mx-auto max-w-7xl px-4 sm:px-6">
    <div class="grid gap-10 sm:grid-cols-2 lg:grid-cols-4">
      <div>
        <div class="flex items-center gap-3">
          <div class="grid h-10 w-10 place-items-center rounded-xl bg-gradient-to-r from-orange-500 to-pink-500 text-sm font-bold text-white shadow-md">
            MF
          </div>
          <p class="text-xl font-semibold text-white">MediFinder</p>
        </div>
        <p class="mt-4 text-sm text-gray-400">
          MediFinder helps you locate medicines from nearby pharmacies,
          compare listed prices, and check stock before placing an order.
        </p>
        <ul class="mt-5 space-y-2 text-sm text-gray-400">
          <li class="flex items-center gap-2">
            <span class="inline-flex h-5 w-5 items-center justify-center rounded-full border border-white/20 text-[10px]">&#10003;</span>
            Compare medicine prices
          </li>
          <li class="flex items-center gap-2">
            <span class="inline-flex h-5 w-5 items-center justify-center rounded-full border border-white/20 text-[10px]">&#10003;</span>
            Find nearby pharmacies
          </li>
          <li class="flex items-center gap-2">
            <span class="inline-flex h-5 w-5 items-center justify-center rounded-full border border-white/20 text-[10px]">&#10003;</span>
            Search by brand or active salt
          </li>
        </ul>
      </div>

      <div>
        <p class="text-sm font-semibold uppercase tracking-widest text-white/60">Explore</p>
        <div class="mt-4 flex flex-col gap-3 text-sm text-gray-400">
          <a href="${homePageUrl}" class="transition hover:text-white">Home</a>
          <a href="${searchPageUrl}" class="transition hover:text-white">Search Medicines</a>
          <a href="${homePageUrl}#browse-medicines" class="transition hover:text-white">Browse</a>
          <a href="${homePageUrl}#pricing" class="transition hover:text-white">Pricing</a>
          <a href="${homePageUrl}#how-it-works" class="transition hover:text-white">How It Works</a>
          <a href="${homePageUrl}#nearby-pharmacies" class="transition hover:text-white">Pharmacies</a>
          <a href="${homePageUrl}#faqs" class="transition hover:text-white">FAQs</a>
        </div>
      </div>

      <div>
        <p class="text-sm font-semibold uppercase tracking-widest text-white/60">Accounts</p>
        <div class="mt-4 flex flex-col gap-3 text-sm text-gray-400">
          <a href="${loginPageUrl}" class="transition hover:text-white">Login</a>
          <a href="${signupPageUrl}" class="transition hover:text-white">Sign Up</a>
          <a href="${pharmacySignupPageUrl}" class="transition hover:text-white">Register Pharmacy</a>
          <a href="${adminLoginPageUrl}" class="text-xs text-gray-500 transition hover:text-gray-300">Admin Login</a>
        </div>
      </div>

      <div>
        <p class="text-sm font-semibold uppercase tracking-widest text-white/60">Contact</p>
        <div class="mt-4 space-y-3 text-sm text-gray-400">
          <p>support@medifinder.com</p>
          <p>+91 98765 43210</p>
          <p>Indore, India</p>
          <p class="pt-2 text-white/60">Mon-Sat: 9:00 AM - 9:00 PM</p>
        </div>
      </div>
    </div>

    <div class="mt-12 flex flex-col gap-3 border-t border-white/10 pt-6 text-xs text-gray-400 sm:flex-row sm:items-center sm:justify-between sm:text-sm">
      <span>&copy; 2026 MediFinder. All rights reserved.</span>
      <span class="max-w-2xl text-gray-500 sm:text-right">
        Academic project demonstration. Medicine and pharmacy listings depend on information entered in the application. Not a medical service.
      </span>
    </div>
  </div>
</footer>
