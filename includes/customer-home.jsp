<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

<c:if test="${sessionScope.role eq 'USER'}">
  <c:url var="customerSearchUrl" value="/search.jsp" />
  <c:url var="customerCartUrl" value="/cart.jsp" />
  <c:url var="customerOrdersUrl" value="/my_orders.jsp" />

  <section class="relative overflow-hidden px-4 py-12 sm:px-6 sm:py-16 lg:py-24" style="background: var(--bg-gradient)">
    <div class="absolute right-20 top-20 h-72 w-72 rounded-full bg-teal/30 blur-3xl"></div>
    <div class="absolute -bottom-10 -left-10 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>

    <div class="relative mx-auto max-w-6xl">
      <div class="glass rounded-3xl p-8 shadow-soft sm:p-10">
        <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">Customer Home</p>
        <h1 class="mt-4 text-4xl font-bold text-ink sm:text-5xl">Find medicines near you, <c:out value="${sessionScope.userName}" />.</h1>
        <p class="mt-4 max-w-2xl text-base text-slate-600 sm:text-lg">
          Search nearby pharmacy listings, compare prices and availability, and choose pickup or home delivery.
        </p>

        <div class="mt-8 grid gap-3 sm:grid-cols-3">
          <a href="<c:out value='${customerSearchUrl}' />" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-4 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
            Search Medicines
          </a>
          <a href="<c:out value='${customerCartUrl}' />" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-6 py-4 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
            View Cart
          </a>
          <a href="<c:out value='${customerOrdersUrl}' />" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-6 py-4 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
            My Orders
          </a>
        </div>
      </div>

      <section class="mt-8" aria-labelledby="customerFeaturesTitle">
        <h2 id="customerFeaturesTitle" class="sr-only">Customer features</h2>
        <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <article class="glass rounded-2xl p-5 shadow-soft">
            <h3 class="font-bold text-ink">Find Medicines</h3>
            <p class="mt-2 text-sm text-slate-600">Search available pharmacy listings for the medicine you need.</p>
          </article>
          <article class="glass rounded-2xl p-5 shadow-soft">
            <h3 class="font-bold text-ink">Compare Prices</h3>
            <p class="mt-2 text-sm text-slate-600">Compare listed prices across pharmacies.</p>
          </article>
          <article class="glass rounded-2xl p-5 shadow-soft">
            <h3 class="font-bold text-ink">Nearby Pharmacies</h3>
            <p class="mt-2 text-sm text-slate-600">View pharmacy distances using your saved location.</p>
          </article>
          <article class="glass rounded-2xl p-5 shadow-soft">
            <h3 class="font-bold text-ink">Track Orders</h3>
            <p class="mt-2 text-sm text-slate-600">Review your orders and their current status.</p>
          </article>
        </div>
      </section>

      <section class="mt-8 rounded-3xl border border-orange-100 bg-white/70 p-6 shadow-soft sm:p-8">
        <h2 class="text-2xl font-bold text-ink">How it works</h2>
        <ol class="mt-4 grid gap-4 sm:grid-cols-3">
          <li class="rounded-2xl bg-white/80 p-4 text-sm text-slate-600"><span class="mb-2 block text-xs font-semibold uppercase tracking-[0.2em] text-teal">01</span>Search for your medicine.</li>
          <li class="rounded-2xl bg-white/80 p-4 text-sm text-slate-600"><span class="mb-2 block text-xs font-semibold uppercase tracking-[0.2em] text-teal">02</span>Compare price, listed stock and pharmacy distance.</li>
          <li class="rounded-2xl bg-white/80 p-4 text-sm text-slate-600"><span class="mb-2 block text-xs font-semibold uppercase tracking-[0.2em] text-teal">03</span>Place an order for pickup or home delivery.</li>
        </ol>
      </section>
    </div>
  </section>

  <!-- Floating location button -->
  <div id="locationWidget" style="position:fixed;bottom:24px;right:24px;z-index:9999;">
    <button onclick="document.getElementById('locationModal').style.display='flex'"
      style="background:linear-gradient(to right,#f97316,#fb7185);color:white;border:none;border-radius:9999px;padding:12px 20px;font-size:14px;font-weight:600;cursor:pointer;box-shadow:0 4px 20px rgba(0,0,0,0.2);display:flex;align-items:center;gap:8px;">
      <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3"/></svg>
      <span id="locationBtnLabel">Set My Location</span>
    </button>
  </div>

  <!-- Location Modal -->
  <div id="locationModal" style="display:none;position:fixed;inset:0;z-index:10000;background:rgba(0,0,0,0.4);align-items:center;justify-content:center;">
    <div style="background:white;border-radius:24px;padding:32px;max-width:420px;width:90%;box-shadow:0 20px 60px rgba(0,0,0,0.3);">
      <h2 style="font-size:20px;font-weight:700;color:#2b1f1b;margin:0 0 8px;">Set Your Location</h2>
      <p style="font-size:14px;color:#64748b;margin:0 0 20px;">We use your location to show distance to nearby pharmacies.</p>
      <div id="locationStatus" style="font-size:13px;color:#64748b;margin-bottom:16px;">Click the button below to detect your GPS location.</div>
      <button onclick="detectLocation()"
        style="width:100%;background:linear-gradient(to right,#f97316,#fb7185);color:white;border:none;border-radius:12px;padding:12px;font-size:14px;font-weight:600;cursor:pointer;margin-bottom:12px;">
        Detect My Location
      </button>
      <button onclick="document.getElementById('locationModal').style.display='none'"
        style="width:100%;background:#f1f5f9;color:#2b1f1b;border:none;border-radius:12px;padding:12px;font-size:14px;font-weight:600;cursor:pointer;">
        Cancel
      </button>
    </div>
  </div>

  <script>
    // Show label if location already saved
    (function() {
      var saved = sessionStorage.getItem('mf_location_set');
      if (saved) {
        var el = document.getElementById('locationBtnLabel');
        if (el) el.textContent = 'Location Set ✓';
      }
    })();

    function detectLocation() {
      var statusEl = document.getElementById('locationStatus');
      if (!navigator.geolocation) {
        statusEl.style.color = '#ef4444';
        statusEl.textContent = 'Geolocation is not supported by your browser.';
        return;
      }
      statusEl.style.color = '#64748b';
      statusEl.textContent = 'Detecting your location...';
      navigator.geolocation.getCurrentPosition(
        function(pos) {
          var lat = pos.coords.latitude;
          var lng = pos.coords.longitude;
          statusEl.textContent = 'Got location (' + lat.toFixed(4) + ', ' + lng.toFixed(4) + '). Saving...';
          fetch('set-location', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'lat=' + lat + '&lng=' + lng
          }).then(function(r) {
            if (r.ok) {
              statusEl.style.color = '#16a34a';
              statusEl.textContent = 'Location saved! Distance values will now reflect your position.';
              sessionStorage.setItem('mf_location_set', '1');
              var btn = document.getElementById('locationBtnLabel');
              if (btn) btn.textContent = 'Location Set ✓';
              setTimeout(function() {
                document.getElementById('locationModal').style.display = 'none';
              }, 1500);
            } else {
              statusEl.style.color = '#ef4444';
              statusEl.textContent = 'Failed to save location. Please try again.';
            }
          }).catch(function() {
            statusEl.style.color = '#ef4444';
            statusEl.textContent = 'Network error. Please try again.';
          });
        },
        function(err) {
          statusEl.style.color = '#ef4444';
          statusEl.textContent = 'Location access denied. Please allow location in browser settings.';
        }
      );
    }
  </script>
</c:if>
