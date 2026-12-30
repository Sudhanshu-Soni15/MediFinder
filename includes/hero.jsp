<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:url var="searchRouteUrl" value="/search" />
<c:url var="setLocationUrl" value="/set-location" />
<c:url var="homeRefreshUrl" value="/home.jsp" />
<c:set var="heroLocationEnabled" value="${requestScope.homepageLocationEnabled eq true}" />

<section class="section relative z-0 overflow-hidden px-4 py-12 sm:px-6 sm:py-16 lg:py-20" style="background: var(--bg-gradient)">
  <div class="pointer-events-none absolute right-10 top-12 h-64 w-64 rounded-full bg-teal/20 blur-3xl"></div>
  <div class="pointer-events-none absolute -bottom-16 -left-12 h-64 w-64 rounded-full bg-coral/15 blur-3xl"></div>

  <div class="relative mx-auto max-w-4xl text-center">
    <p class="inline-flex items-center gap-2 rounded-full border border-orange-100 bg-white/80 px-4 py-1.5 text-[11px] font-semibold uppercase tracking-[0.22em] text-teal shadow-sm sm:text-xs">
      Medicine discovery &amp; price comparison
    </p>

    <h1 class="mt-5 text-3xl font-bold leading-tight tracking-tight text-ink sm:text-5xl lg:text-[3.4rem]">
      Search medicines.
      <span class="serif italic text-orange-600">Compare</span>
      nearby pharmacy prices.
    </h1>

    <p class="mx-auto mt-4 max-w-2xl text-sm leading-6 text-slate-600 sm:mt-5 sm:text-base sm:leading-7">
      Check pharmacy-listed prices, available stock and distance. Search by product name, brand or active salt before signing in to order.
    </p>

    <form action="${searchRouteUrl}" method="get" role="search" class="mx-auto mt-8 max-w-3xl rounded-3xl border border-white/80 bg-white/90 p-2.5 shadow-soft backdrop-blur-sm sm:rounded-full">
      <div class="flex flex-col gap-2.5 sm:flex-row sm:items-center">
        <div class="relative flex-1">
          <span class="pointer-events-none absolute inset-y-0 left-4 flex items-center text-slate-400" aria-hidden="true">
            <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path stroke-linecap="round" stroke-linejoin="round" d="M21 21l-4.35-4.35M10.5 18a7.5 7.5 0 1 1 0-15 7.5 7.5 0 0 1 0 15z" />
            </svg>
          </span>
          <input
            id="heroSearchQuery"
            name="query"
            type="search"
            autocomplete="off"
            placeholder="Brufen, Ibuprofen, Dolo 650..."
            aria-label="Search medicines by product name, brand or active salt"
            class="w-full rounded-2xl border border-slate-200 bg-white py-3.5 pl-12 pr-4 text-sm text-ink placeholder-slate-400 outline-none transition focus:border-orange-300 focus:ring-4 focus:ring-orange-100 sm:rounded-full sm:border-transparent sm:text-base"
          />
        </div>
        <button
          type="submit"
          class="inline-flex min-h-[48px] w-full shrink-0 items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-7 py-3 text-sm font-semibold text-white shadow-md transition hover:shadow-lg focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-200 sm:w-auto sm:rounded-full sm:text-base">
          Search Medicines
        </button>
      </div>
    </form>

    <p class="mt-3 text-xs font-medium text-slate-500 sm:text-sm">
      Search by medicine, brand or salt.
    </p>

    <div class="mt-5 flex flex-col items-center justify-center gap-2">
      <button
        id="heroLocationBtn"
        type="button"
        data-location-enabled="${heroLocationEnabled}"
        data-location-url="${setLocationUrl}"
        data-refresh-url="${homeRefreshUrl}"
        class="inline-flex min-h-[40px] items-center justify-center gap-2 rounded-full border px-4 py-2 text-xs font-semibold transition focus:outline-none focus-visible:ring-4 focus-visible:ring-orange-100 disabled:cursor-not-allowed disabled:opacity-70 sm:text-sm ${heroLocationEnabled ? 'border-emerald-200 bg-emerald-50 text-emerald-700 hover:bg-emerald-100/70' : 'border-orange-200 bg-white/90 text-orange-600 hover:border-orange-300 hover:bg-orange-50'}">
        <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
          <circle cx="12" cy="12" r="3" />
          <path stroke-linecap="round" d="M12 2v3M12 19v3M2 12h3M19 12h3" />
        </svg>
        <span id="heroLocationBtnLabel">
          <c:choose>
            <c:when test="${heroLocationEnabled}">Location enabled</c:when>
            <c:otherwise>Use my location</c:otherwise>
          </c:choose>
        </span>
      </button>
      <p id="heroLocationStatus" aria-live="polite" class="min-h-[1.25rem] max-w-md text-xs ${heroLocationEnabled ? 'text-emerald-700' : 'text-slate-500'}">
        <c:choose>
          <c:when test="${heroLocationEnabled}">Distances enabled for nearby pharmacies and search results.</c:when>
          <c:otherwise>Optional: share location to see pharmacy distances.</c:otherwise>
        </c:choose>
      </p>
    </div>
  </div>
</section>

<script>
  (function () {
    function initHeroLocation() {
      var btn = document.getElementById("heroLocationBtn");
      var label = document.getElementById("heroLocationBtnLabel");
      var status = document.getElementById("heroLocationStatus");
      if (!btn) {
        return;
      }

      var locationUrl = btn.getAttribute("data-location-url") || "set-location";
      var refreshUrl = btn.getAttribute("data-refresh-url") || "home.jsp";
      var enabled = btn.getAttribute("data-location-enabled") === "true";
      var idleLabel = enabled ? "Location enabled" : "Use my location";

      function setStatus(text, tone) {
        if (!status) {
          return;
        }
        status.textContent = text;
        status.classList.remove("text-slate-500", "text-emerald-700", "text-red-600");
        if (tone === "success") {
          status.classList.add("text-emerald-700");
        } else if (tone === "error") {
          status.classList.add("text-red-600");
        } else {
          status.classList.add("text-slate-500");
        }
      }

      function setBusy(busy) {
        btn.disabled = busy;
        if (label) {
          label.textContent = busy ? "Getting location..." : idleLabel;
        }
      }

      btn.addEventListener("click", function () {
        if (!navigator.geolocation) {
          setStatus("Location is not supported by your browser. Search still works normally.", "error");
          return;
        }

        setBusy(true);
        setStatus("Requesting browser location permission...", "neutral");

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

                enabled = true;
                idleLabel = "Location enabled";
                btn.setAttribute("data-location-enabled", "true");
                btn.classList.remove("border-orange-200", "bg-white/90", "text-orange-600", "hover:border-orange-300", "hover:bg-orange-50");
                btn.classList.add("border-emerald-200", "bg-emerald-50", "text-emerald-700");
                if (label) {
                  label.textContent = "Location enabled";
                }
                setStatus("Location enabled. Refreshing nearby pharmacies...", "success");
                window.setTimeout(function () {
                  window.location.assign(refreshUrl);
                }, 350);
              })
              .catch(function () {
                setBusy(false);
                setStatus(
                  enabled
                    ? "Unable to update location right now. Keeping your saved location."
                    : "Unable to save location right now. You can still search medicines normally.",
                  "error"
                );
              });
          },
          function (error) {
            setBusy(false);
            var msg = "Location unavailable right now. You can still search medicines normally.";
            if (error && error.code === 1) {
              msg = "Location permission denied. You can still search medicines normally.";
            } else if (error && error.code === 3) {
              msg = "Location request timed out. You can still search medicines normally.";
            }
            setStatus(msg, "error");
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
      document.addEventListener("DOMContentLoaded", initHeroLocation);
    } else {
      initHeroLocation();
    }
  })();
</script>
