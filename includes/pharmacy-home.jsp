<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

<c:url var="pharmacyDashboardUrl" value="/pharmacy_dashboard.jsp" />
<c:url var="pharmacyOrdersUrl" value="/pharmacy_orders.jsp" />
<c:url var="pharmacyAddMedicineUrl" value="/pharmacy_dashboard.jsp">
  <c:param name="openAddMedicine" value="1" />
</c:url>

<section class="relative overflow-hidden px-4 py-12 sm:px-6 sm:py-16 lg:py-24" style="background: var(--bg-gradient)">
  <div class="absolute right-20 top-20 h-72 w-72 rounded-full bg-teal/30 blur-3xl"></div>
  <div class="absolute -bottom-10 -left-10 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>

  <div class="relative mx-auto max-w-6xl">
    <div class="glass rounded-3xl p-8 shadow-soft sm:p-10">
      <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">Pharmacy workspace</p>
      <h1 class="mt-4 text-4xl font-bold text-ink sm:text-5xl">Welcome, <c:out value="${sessionScope.userName}" /></h1>
      <p class="mt-4 max-w-2xl text-base text-slate-600 sm:text-lg">
        Manage your medicine listings, stock and customer orders from your MediFinder pharmacy workspace.
      </p>

      <div class="mt-8 flex flex-col gap-3 sm:flex-row">
        <a href="<c:out value='${pharmacyDashboardUrl}' />" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-4 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
          Go to Dashboard
        </a>
        <a href="<c:out value='${pharmacyAddMedicineUrl}' />" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-6 py-4 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
          Add Medicine
        </a>
      </div>
    </div>

    <div class="mt-8 grid gap-4 md:grid-cols-3">
      <a href="<c:out value='${pharmacyDashboardUrl}' />" class="glass rounded-3xl p-6 shadow-soft transition hover:-translate-y-1 hover:shadow-lg">
        <p class="text-xs font-semibold uppercase tracking-[0.2em] text-teal">Inventory</p>
        <h2 class="mt-3 text-xl font-bold text-ink">Manage your inventory</h2>
        <p class="mt-2 text-sm text-slate-600">Review your listed products, prices and available stock.</p>
      </a>
      <a href="<c:out value='${pharmacyOrdersUrl}' />" class="glass rounded-3xl p-6 shadow-soft transition hover:-translate-y-1 hover:shadow-lg">
        <p class="text-xs font-semibold uppercase tracking-[0.2em] text-teal">Orders</p>
        <h2 class="mt-3 text-xl font-bold text-ink">Review customer orders</h2>
        <p class="mt-2 text-sm text-slate-600">Check incoming orders and their current progress.</p>
      </a>
      <a href="<c:out value='${pharmacyDashboardUrl}' />" class="glass rounded-3xl p-6 shadow-soft transition hover:-translate-y-1 hover:shadow-lg">
        <p class="text-xs font-semibold uppercase tracking-[0.2em] text-teal">Your listings</p>
        <h2 class="mt-3 text-xl font-bold text-ink">Keep listings up to date</h2>
        <p class="mt-2 text-sm text-slate-600">Update the price and stock customers see for your products.</p>
      </a>
    </div>

    <section class="mt-8 rounded-3xl border border-orange-100 bg-white/70 p-6 shadow-soft sm:p-8">
      <p class="text-xs font-semibold uppercase tracking-[0.2em] text-teal">A simple workflow</p>
      <h2 class="mt-3 text-2xl font-bold text-ink">How MediFinder works for your pharmacy</h2>
      <p class="mt-3 max-w-3xl text-sm leading-6 text-slate-600 sm:text-base">
        Choose products from the shared medicine catalogue, set your pharmacy's price and stock, then review and fulfil customer orders through your workspace.
      </p>
    </section>
  </div>
</section>
