<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:url var="searchRouteUrl" value="/search" />
<c:url var="setLocationUrl" value="/set-location" />
<c:url var="homeRefreshUrl" value="/home.jsp" />
<c:set var="heroLocationEnabled" value="${requestScope.homepageLocationEnabled eq true}" />

<style>
  .mf-guest-hero {
    position: relative;
    overflow-x: clip;
    background-color: #fcf8f3;
    background-image:
      linear-gradient(108deg, #fcf8f3 0%, #fcf8f3 56%, #f6ede2 100%),
      radial-gradient(640px circle at 84% 24%, rgba(249, 115, 22, 0.08), transparent 62%);
    border-bottom: 1px solid #ece1d4;
    padding: 2.5rem 1rem 2.75rem;
  }

  .mf-guest-hero::before {
    content: "";
    position: absolute;
    inset: 0 0 0 50%;
    pointer-events: none;
    background-image: radial-gradient(rgba(43, 31, 27, 0.085) 1px, transparent 1px);
    background-size: 22px 22px;
    mask-image: linear-gradient(90deg, transparent 0%, rgba(0, 0, 0, 0.7) 35%, rgba(0, 0, 0, 0.9) 100%);
    -webkit-mask-image: linear-gradient(90deg, transparent 0%, rgba(0, 0, 0, 0.7) 35%, rgba(0, 0, 0, 0.9) 100%);
  }

  .mf-guest-hero-inner {
    position: relative;
    z-index: 1;
    max-width: 80rem;
    margin: 0 auto;
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: 2.5rem;
    align-items: center;
  }

  .mf-guest-hero-copy {
    min-width: 0;
  }

  .mf-guest-hero-eyebrow {
    display: inline-flex;
    align-items: center;
    gap: 0.65rem;
    margin: 0;
    font-size: 0.72rem;
    font-weight: 700;
    letter-spacing: 0.19em;
    text-transform: uppercase;
    color: #9a4a1a;
  }

  .mf-guest-hero-eyebrow-rule {
    width: 1.75rem;
    height: 2px;
    border-radius: 999px;
    background: linear-gradient(90deg, #f97316, #ec4899);
    flex-shrink: 0;
  }

  .mf-guest-hero-title {
    margin: 1.1rem 0 0;
    max-width: 13.5ch;
    font-family: "Space Grotesk", system-ui, -apple-system, sans-serif;
    font-size: clamp(2.15rem, 6.2vw, 3.85rem);
    font-weight: 700;
    line-height: 1.03;
    letter-spacing: -0.04em;
    color: #211714;
  }

  .mf-guest-hero-accent {
    position: relative;
    display: inline;
    background: linear-gradient(100deg, #ea580c 0%, #e11d48 100%);
    -webkit-background-clip: text;
    background-clip: text;
    color: transparent;
    padding-bottom: 0.04em;
    box-decoration-break: clone;
    -webkit-box-decoration-break: clone;
  }

  .mf-guest-hero-accent-wrap {
    position: relative;
    display: inline-block;
    z-index: 0;
  }

  .mf-guest-hero-accent-wrap::after {
    content: "";
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0.04em;
    height: 0.11em;
    border-radius: 999px;
    background: linear-gradient(90deg, rgba(249, 115, 22, 0.38), rgba(236, 72, 153, 0.34));
    z-index: -1;
  }

  .mf-guest-hero-desc {
    margin: 1.25rem 0 0;
    max-width: 34rem;
    font-size: 0.98rem;
    line-height: 1.65;
    color: #5b4d46;
  }

  .mf-guest-hero-search-form {
    margin: 1.75rem 0 0;
    max-width: 38rem;
    background: #ffffff;
    border: 1.5px solid #e2d5c7;
    border-radius: 1rem;
    padding: 0.45rem;
    box-shadow:
      0 18px 40px -28px rgba(33, 23, 20, 0.42),
      0 1px 0 rgba(255, 255, 255, 0.9) inset;
    transition: border-color 160ms ease, box-shadow 160ms ease;
  }

  .mf-guest-hero-search-form:focus-within {
    border-color: #f97316;
    box-shadow:
      0 0 0 4px rgba(249, 115, 22, 0.13),
      0 20px 42px -28px rgba(33, 23, 20, 0.45);
  }

  .mf-guest-hero-search-row {
    display: flex;
    flex-direction: column;
    gap: 0.45rem;
  }

  .mf-guest-hero-input-wrap {
    position: relative;
    flex: 1 1 auto;
    min-width: 0;
  }

  .mf-guest-hero-search-icon {
    position: absolute;
    left: 0.95rem;
    top: 50%;
    transform: translateY(-50%);
    width: 1.15rem;
    height: 1.15rem;
    color: #8b7b72;
    pointer-events: none;
  }

  .mf-guest-hero-input {
    width: 100%;
    border: 0;
    border-radius: 0.72rem;
    background: transparent;
    padding: 0.85rem 0.95rem 0.85rem 2.75rem;
    font-family: inherit;
    font-size: 0.96rem;
    color: #211714;
    outline: none;
  }

  .mf-guest-hero-input::placeholder {
    color: #9a8c84;
  }

  .mf-guest-hero-submit {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    min-height: 3rem;
    padding: 0.75rem 1.45rem;
    border: 0;
    border-radius: 0.72rem;
    background: linear-gradient(135deg, #f97316 0%, #ec4899 100%);
    color: #ffffff;
    font-family: inherit;
    font-size: 0.92rem;
    font-weight: 600;
    letter-spacing: -0.01em;
    white-space: nowrap;
    cursor: pointer;
    box-shadow: 0 10px 22px -14px rgba(236, 72, 153, 0.85);
    transition: transform 150ms ease, box-shadow 150ms ease, filter 150ms ease;
  }

  .mf-guest-hero-submit:hover {
    filter: brightness(1.03);
    box-shadow: 0 14px 26px -14px rgba(234, 88, 12, 0.8);
    transform: translateY(-1px);
  }

  .mf-guest-hero-submit:focus-visible {
    outline: 3px solid rgba(249, 115, 22, 0.35);
    outline-offset: 2px;
  }

  .mf-guest-hero-utility {
    margin-top: 0.9rem;
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 0.55rem 1rem;
  }

  .mf-guest-hero-loc-btn {
    display: inline-flex;
    align-items: center;
    gap: 0.45rem;
    min-height: 2.35rem;
    padding: 0.4rem 0.85rem;
    border: 1px solid #dfd2c4;
    border-radius: 0.65rem;
    background: rgba(255, 255, 255, 0.88);
    color: #3d2e28;
    font-family: inherit;
    font-size: 0.82rem;
    font-weight: 600;
    cursor: pointer;
    transition: border-color 150ms ease, background-color 150ms ease, color 150ms ease;
  }

  .mf-guest-hero-loc-btn:hover {
    border-color: #f97316;
    background: #fff7ed;
    color: #c2410c;
  }

  .mf-guest-hero-loc-btn:focus-visible {
    outline: 3px solid rgba(249, 115, 22, 0.28);
    outline-offset: 2px;
  }

  .mf-guest-hero-loc-btn:disabled {
    cursor: not-allowed;
    opacity: 0.68;
  }

  .mf-guest-hero-loc-btn--enabled {
    border-color: #a7f3d0;
    background: #ecfdf5;
    color: #047857;
  }

  .mf-guest-hero-loc-btn--enabled:hover {
    border-color: #6ee7b7;
    background: #d1fae5;
    color: #065f46;
  }

  .mf-guest-hero-loc-icon {
    width: 0.95rem;
    height: 0.95rem;
    flex-shrink: 0;
  }

  .mf-guest-hero-hint {
    margin: 0;
    font-size: 0.8rem;
    color: #7c6d65;
  }

  .mf-guest-hero-loc-status {
    margin: 0.4rem 0 0;
    min-height: 1.2rem;
    max-width: 34rem;
    font-size: 0.78rem;
    line-height: 1.45;
    color: #6d5e56;
  }

  .mf-guest-hero-loc-status--success {
    color: #047857;
  }

  .mf-guest-hero-loc-status--error {
    color: #b91c1c;
  }

  .mf-guest-hero-notes {
    margin: 1.6rem 0 0;
    padding: 1.05rem 0 0;
    border-top: 1px solid #e9dfd3;
    max-width: 36rem;
    display: flex;
    flex-wrap: wrap;
    gap: 0.5rem 1.35rem;
    list-style: none;
    font-size: 0.79rem;
    font-weight: 500;
    color: #63554d;
  }

  .mf-guest-hero-notes li {
    display: inline-flex;
    align-items: center;
    gap: 0.45rem;
  }

  .mf-guest-hero-notes-dot {
    width: 0.35rem;
    height: 0.35rem;
    border-radius: 999px;
    background: linear-gradient(135deg, #f97316, #ec4899);
    flex-shrink: 0;
  }

  /* Right Column: Stylized Neighborhood Map & Comparison Schematic */
  .mf-guest-hero-stage {
    position: relative;
    width: 100%;
    max-width: 34rem;
    margin: 0 auto;
  }

  .mf-guest-hero-backplate {
    display: none;
  }

  .mf-guest-hero-map-frame {
    position: relative;
    border-radius: 1.35rem;
    background: #ffffff;
    border: 1.5px solid #e3d6c8;
    padding: 0.6rem;
    box-shadow:
      0 26px 56px -34px rgba(33, 23, 20, 0.45),
      0 4px 12px -8px rgba(33, 23, 20, 0.16);
  }

  .mf-guest-hero-map-viewport {
    position: relative;
    border-radius: 0.95rem;
    overflow: hidden;
    background: #f4ebe0;
    border: 1px solid #eadfd2;
  }

  .mf-guest-hero-map-svg {
    display: block;
    width: 100%;
    height: auto;
    aspect-ratio: 460 / 340;
  }

  .mf-guest-hero-pulse {
    transform-origin: 224px 180px;
    animation: mf-guest-hero-radar 3.6s ease-out infinite;
  }

  @keyframes mf-guest-hero-radar {
    0% {
      transform: scale(0.72);
      opacity: 0.65;
    }
    100% {
      transform: scale(1.42);
      opacity: 0;
    }
  }

  .mf-guest-hero-origin-tag {
    position: absolute;
    top: 0.75rem;
    left: 0.75rem;
    display: inline-flex;
    align-items: center;
    gap: 0.4rem;
    padding: 0.34rem 0.68rem;
    border-radius: 0.55rem;
    background: rgba(255, 255, 255, 0.95);
    border: 1px solid #e4d8ca;
    font-size: 0.68rem;
    font-weight: 700;
    letter-spacing: 0.08em;
    text-transform: uppercase;
    color: #3a2b25;
    box-shadow: 0 8px 18px -14px rgba(33, 23, 20, 0.55);
  }

  .mf-guest-hero-origin-dot {
    width: 0.45rem;
    height: 0.45rem;
    border-radius: 999px;
    background: #f97316;
  }

  .mf-guest-hero-overlays {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: 0.6rem;
    margin-top: 0.6rem;
  }

  .mf-guest-hero-specimen {
    display: flex;
    align-items: center;
    gap: 0.75rem;
    padding: 0.7rem 0.85rem;
    border-radius: 0.9rem;
    background: #fffcf8;
    border: 1px solid #e7dbce;
  }

  .mf-guest-hero-blister {
    width: 3.35rem;
    height: 2.35rem;
    flex-shrink: 0;
  }

  .mf-guest-hero-specimen-kicker {
    margin: 0;
    font-size: 0.64rem;
    font-weight: 700;
    letter-spacing: 0.14em;
    text-transform: uppercase;
    color: #9a4a1a;
  }

  .mf-guest-hero-specimen-title {
    margin: 0.15rem 0 0;
    font-size: 0.8rem;
    font-weight: 700;
    color: #211714;
    letter-spacing: -0.01em;
  }

  .mf-guest-hero-legend {
    border-radius: 0.95rem;
    background: #211714;
    color: #f8f2ec;
    padding: 0.85rem 0.95rem;
    border: 1px solid rgba(255, 255, 255, 0.08);
  }

  .mf-guest-hero-legend-head {
    display: flex;
    align-items: center;
    gap: 0.4rem;
    margin: 0 0 0.65rem;
    font-size: 0.64rem;
    font-weight: 700;
    letter-spacing: 0.16em;
    text-transform: uppercase;
    color: #fdba74;
  }

  .mf-guest-hero-legend-rows {
    display: grid;
    gap: 0.5rem;
  }

  .mf-guest-hero-legend-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 0.75rem;
    padding-top: 0.48rem;
    border-top: 1px solid rgba(255, 255, 255, 0.09);
    font-size: 0.75rem;
  }

  .mf-guest-hero-legend-row:first-child {
    padding-top: 0;
    border-top: 0;
  }

  .mf-guest-hero-legend-label {
    font-weight: 600;
    color: #f5ece3;
  }

  .mf-guest-hero-bars {
    display: inline-flex;
    align-items: flex-end;
    gap: 0.22rem;
    height: 0.9rem;
  }

  .mf-guest-hero-bar {
    width: 0.32rem;
    border-radius: 2px;
    background: #f97316;
  }

  .mf-guest-hero-bar--mid {
    height: 0.62rem;
    background: rgba(251, 146, 60, 0.75);
  }

  .mf-guest-hero-bar--high {
    height: 0.88rem;
    background: #fb7185;
  }

  .mf-guest-hero-bar--low {
    height: 0.42rem;
    background: #fdba74;
  }

  .mf-guest-hero-stock-chip {
    display: inline-flex;
    align-items: center;
    gap: 0.34rem;
    font-size: 0.69rem;
    font-weight: 600;
    color: #86efac;
  }

  .mf-guest-hero-stock-dot {
    width: 0.42rem;
    height: 0.42rem;
    border-radius: 999px;
    background: #34d399;
  }

  .mf-guest-hero-dist-glyph {
    display: inline-flex;
    align-items: center;
    gap: 0.26rem;
    color: #e2d5c9;
    font-size: 0.69rem;
    font-weight: 500;
  }

  .mf-guest-hero-dist-line {
    width: 1.55rem;
    height: 0;
    border-top: 1.5px dashed #fb923c;
  }

  @media (min-width: 480px) {
    .mf-guest-hero-overlays {
      grid-template-columns: minmax(0, 0.85fr) minmax(0, 1.15fr);
      align-items: stretch;
    }
  }

  @media (min-width: 640px) {
    .mf-guest-hero {
      padding: 3.25rem 1.5rem 3.5rem;
    }

    .mf-guest-hero-search-row {
      flex-direction: row;
      align-items: center;
    }

    .mf-guest-hero-stage {
      padding: 1.25rem 0.9rem 1.5rem 1.25rem;
    }

    .mf-guest-hero-backplate {
      display: block;
      position: absolute;
      top: 0.55rem;
      right: 0;
      bottom: 2.3rem;
      left: 2.15rem;
      border-radius: 1.45rem;
      border: 1px solid #e2d4c5;
      background: linear-gradient(160deg, #fff5eb 0%, #f1e4d5 100%);
      transform: rotate(1.8deg);
    }

    .mf-guest-hero-map-svg {
      aspect-ratio: 460 / 375;
    }

    .mf-guest-hero-overlays {
      display: block;
      margin-top: 0;
    }

    .mf-guest-hero-specimen {
      position: absolute;
      top: 0;
      right: 0;
      z-index: 3;
      max-width: 11.75rem;
      box-shadow: 0 18px 34px -22px rgba(33, 23, 20, 0.45);
    }

    .mf-guest-hero-legend {
      position: absolute;
      left: 0;
      bottom: 0;
      z-index: 3;
      width: 14.75rem;
      box-shadow: 0 22px 42px -20px rgba(33, 23, 20, 0.6);
    }
  }

  @media (min-width: 1024px) {
    .mf-guest-hero {
      padding: 3.75rem 1.5rem 4.25rem;
    }

    .mf-guest-hero-inner {
      grid-template-columns: minmax(0, 1.1fr) minmax(0, 0.9fr);
      gap: 3.25rem;
    }

    .mf-guest-hero-stage {
      max-width: 33.5rem;
      margin: 0 0 0 auto;
    }
  }

  @media (prefers-reduced-motion: reduce) {
    .mf-guest-hero-pulse {
      animation: none;
      opacity: 0.35;
    }

    .mf-guest-hero-submit,
    .mf-guest-hero-loc-btn,
    .mf-guest-hero-search-form {
      transition: none;
    }
  }
</style>

<section class="mf-guest-hero" aria-labelledby="mfGuestHeroTitle">
  <div class="mf-guest-hero-inner">
    <!-- Left Column: Editorial Headline, Search & Optional Location -->
    <div class="mf-guest-hero-copy">
      <p class="mf-guest-hero-eyebrow">
        <span class="mf-guest-hero-eyebrow-rule" aria-hidden="true"></span>
        <span>Local pharmacy comparison</span>
      </p>

      <h1 id="mfGuestHeroTitle" class="mf-guest-hero-title">
        Your medicine.
        <span class="mf-guest-hero-accent-wrap"><span class="mf-guest-hero-accent">Better choices</span></span>
        nearby.
      </h1>

      <p class="mf-guest-hero-desc">
        Compare pharmacy-listed prices, stock availability, and distance across nearby stores &mdash; search by name, brand, or active salt before you order.
      </p>

      <form action="${searchRouteUrl}" method="get" role="search" class="mf-guest-hero-search-form">
        <div class="mf-guest-hero-search-row">
          <div class="mf-guest-hero-input-wrap">
            <svg class="mf-guest-hero-search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
              <path stroke-linecap="round" stroke-linejoin="round" d="M21 21l-4.35-4.35M10.5 18a7.5 7.5 0 1 1 0-15 7.5 7.5 0 0 1 0 15z" />
            </svg>
            <input
              id="heroSearchQuery"
              name="query"
              type="search"
              autocomplete="off"
              placeholder="Brufen, Ibuprofen, Dolo 650..."
              aria-label="Search medicines by product name, brand or active salt"
              class="mf-guest-hero-input"
            />
          </div>
          <button type="submit" class="mf-guest-hero-submit">
            Search Medicines
          </button>
        </div>
      </form>

      <div class="mf-guest-hero-utility">
        <button
          id="heroLocationBtn"
          type="button"
          data-location-enabled="${heroLocationEnabled}"
          data-location-url="${setLocationUrl}"
          data-refresh-url="${homeRefreshUrl}"
          class="mf-guest-hero-loc-btn ${heroLocationEnabled ? 'mf-guest-hero-loc-btn--enabled' : ''}">
          <svg class="mf-guest-hero-loc-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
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
        <p class="mf-guest-hero-hint">Search by medicine, brand or salt.</p>
      </div>

      <p
        id="heroLocationStatus"
        aria-live="polite"
        class="mf-guest-hero-loc-status ${heroLocationEnabled ? 'mf-guest-hero-loc-status--success' : ''}">
        <c:choose>
          <c:when test="${heroLocationEnabled}">Distances enabled for nearby pharmacies and search results.</c:when>
          <c:otherwise>Optional: share location to see pharmacy distances.</c:otherwise>
        </c:choose>
      </p>

      <ul class="mf-guest-hero-notes" aria-label="How comparison works">
        <li>
          <span class="mf-guest-hero-notes-dot" aria-hidden="true"></span>
          <span>No sign-in to browse</span>
        </li>
        <li>
          <span class="mf-guest-hero-notes-dot" aria-hidden="true"></span>
          <span>Per-pack pharmacy prices</span>
        </li>
        <li>
          <span class="mf-guest-hero-notes-dot" aria-hidden="true"></span>
          <span>Pickup or COD delivery</span>
        </li>
      </ul>
    </div>

    <!-- Right Column: Stylized Neighborhood Map & Comparison Schematic -->
    <div class="mf-guest-hero-stage" aria-hidden="true">
      <div class="mf-guest-hero-backplate"></div>

      <div class="mf-guest-hero-map-frame">
        <div class="mf-guest-hero-map-viewport">
          <svg class="mf-guest-hero-map-svg" viewBox="0 0 460 375" fill="none" xmlns="http://www.w3.org/2000/svg">
            <defs>
              <linearGradient id="mfHeroRouteA" x1="224" y1="180" x2="128" y2="112" gradientUnits="userSpaceOnUse">
                <stop stop-color="#f97316" />
                <stop offset="1" stop-color="#ea580c" />
              </linearGradient>
              <linearGradient id="mfHeroRouteC" x1="224" y1="180" x2="342" y2="274" gradientUnits="userSpaceOnUse">
                <stop stop-color="#f97316" />
                <stop offset="1" stop-color="#ec4899" />
              </linearGradient>
              <radialGradient id="mfHeroZone" cx="0" cy="0" r="1" gradientUnits="userSpaceOnUse" gradientTransform="translate(224 180) scale(134)">
                <stop stop-color="#f97316" stop-opacity="0.16" />
                <stop offset="0.62" stop-color="#fb7185" stop-opacity="0.06" />
                <stop offset="1" stop-color="#f97316" stop-opacity="0" />
              </radialGradient>
            </defs>

            <!-- Base parchment & city blocks -->
            <rect width="460" height="375" fill="#f3e9dd" />
            <path d="M-12 292 C72 260, 118 312, 206 286 C296 260, 358 318, 474 282 L474 375 L-12 375 Z" fill="#e9ddd0" />
            <rect x="26" y="26" width="84" height="58" rx="8" fill="#ece1d4" />
            <rect x="132" y="18" width="96" height="52" rx="8" fill="#f8f2ea" />
            <rect x="252" y="24" width="110" height="62" rx="8" fill="#ece1d4" />
            <rect x="382" y="34" width="66" height="80" rx="8" fill="#e9ddd0" />
            <rect x="20" y="110" width="68" height="90" rx="8" fill="#f8f2ea" />
            <rect x="108" y="96" width="82" height="66" rx="8" fill="#e8dcd0" />
            <rect x="218" y="102" width="102" height="60" rx="8" fill="#f8f2ea" />
            <rect x="342" y="124" width="98" height="68" rx="8" fill="#ece1d4" />
            <rect x="28" y="224" width="96" height="46" rx="8" fill="#ece1d4" />
            <rect x="150" y="206" width="106" height="58" rx="8" fill="#f8f2ea" />
            <rect x="280" y="212" width="86" height="54" rx="8" fill="#e9ddd0" />

            <!-- Arterial white roads -->
            <path d="M0 90 L460 112" stroke="#ffffff" stroke-width="10" stroke-linecap="round" />
            <path d="M0 198 L460 190" stroke="#ffffff" stroke-width="12" stroke-linecap="round" />
            <path d="M118 0 L98 375" stroke="#ffffff" stroke-width="9" stroke-linecap="round" />
            <path d="M238 0 L264 375" stroke="#ffffff" stroke-width="11" stroke-linecap="round" />
            <path d="M366 0 L338 375" stroke="#ffffff" stroke-width="8" stroke-linecap="round" />
            <path d="M0 296 L460 250" stroke="#ffffff" stroke-width="7" stroke-linecap="round" opacity="0.92" />

            <!-- Subtle minor grid streets -->
            <path d="M0 144 L460 156" stroke="#fbf7f2" stroke-width="3.5" opacity="0.85" />
            <path d="M180 0 L170 375" stroke="#fbf7f2" stroke-width="3.5" opacity="0.8" />
            <path d="M308 0 L298 375" stroke="#fbf7f2" stroke-width="3" opacity="0.75" />

            <!-- Distance zone -->
            <circle cx="224" cy="180" r="134" fill="url(#mfHeroZone)" />
            <circle cx="224" cy="180" r="120" stroke="#d9c6b2" stroke-width="1.25" stroke-dasharray="5 5" />
            <circle cx="224" cy="180" r="68" stroke="#e2a87c" stroke-width="1.2" stroke-dasharray="3 4" />
            <circle class="mf-guest-hero-pulse" cx="224" cy="180" r="34" stroke="#f97316" stroke-width="2" />

            <!-- Dashed Haversine routes from origin to markers -->
            <line x1="224" y1="180" x2="128" y2="112" stroke="url(#mfHeroRouteA)" stroke-width="2.2" stroke-dasharray="5 4" />
            <line x1="224" y1="180" x2="322" y2="138" stroke="#2b1f1b" stroke-width="1.8" stroke-dasharray="4 4" opacity="0.65" />
            <line x1="224" y1="180" x2="342" y2="274" stroke="url(#mfHeroRouteC)" stroke-width="2.2" stroke-dasharray="5 4" />

            <!-- Pharmacy Marker A (Orange) -->
            <g transform="translate(128, 112)">
              <circle cx="0" cy="4" r="19" fill="#f97316" fill-opacity="0.16" />
              <path d="M0 -28 C-11 -28 -19 -20 -19 -10 C-19 2 0 18 0 18 C0 18 19 2 19 -10 C19 -20 11 -28 0 -28 Z" fill="#f97316" stroke="#ffffff" stroke-width="2.5" />
              <rect x="-2.4" y="-17.5" width="4.8" height="14" rx="1.4" fill="#ffffff" />
              <rect x="-7" y="-12.9" width="14" height="4.8" rx="1.4" fill="#ffffff" />
              <rect x="-12" y="21" width="24" height="14" rx="7" fill="#ffffff" stroke="#e4d6c8" stroke-width="1" />
              <text x="0" y="31" text-anchor="middle" fill="#211714" font-family="Space Grotesk, sans-serif" font-size="9" font-weight="700">A</text>
            </g>

            <!-- Pharmacy Marker B (Dark Ink) -->
            <g transform="translate(322, 138)">
              <circle cx="0" cy="4" r="17" fill="#211714" fill-opacity="0.13" />
              <path d="M0 -26 C-10 -26 -17.5 -18.5 -17.5 -9.2 C-17.5 1.8 0 16.5 0 16.5 C0 16.5 17.5 1.8 17.5 -9.2 C17.5 -18.5 10 -26 0 -26 Z" fill="#211714" stroke="#ffffff" stroke-width="2.5" />
              <rect x="-2.2" y="-16" width="4.4" height="13" rx="1.2" fill="#ffffff" />
              <rect x="-6.5" y="-11.7" width="13" height="4.4" rx="1.2" fill="#ffffff" />
              <rect x="-12" y="19.5" width="24" height="14" rx="7" fill="#ffffff" stroke="#e4d6c8" stroke-width="1" />
              <text x="0" y="29.5" text-anchor="middle" fill="#211714" font-family="Space Grotesk, sans-serif" font-size="9" font-weight="700">B</text>
            </g>

            <!-- Pharmacy Marker C (Rose-Pink) -->
            <g transform="translate(342, 274)">
              <circle cx="0" cy="4" r="18" fill="#ec4899" fill-opacity="0.16" />
              <path d="M0 -26 C-10 -26 -17.5 -18.5 -17.5 -9.2 C-17.5 1.8 0 16.5 0 16.5 C0 16.5 17.5 1.8 17.5 -9.2 C17.5 -18.5 10 -26 0 -26 Z" fill="#ec4899" stroke="#ffffff" stroke-width="2.5" />
              <rect x="-2.2" y="-16" width="4.4" height="13" rx="1.2" fill="#ffffff" />
              <rect x="-6.5" y="-11.7" width="13" height="4.4" rx="1.2" fill="#ffffff" />
              <rect x="-12" y="19.5" width="24" height="14" rx="7" fill="#ffffff" stroke="#e4d6c8" stroke-width="1" />
              <text x="0" y="29.5" text-anchor="middle" fill="#211714" font-family="Space Grotesk, sans-serif" font-size="9" font-weight="700">C</text>
            </g>

            <!-- Center user origin beacon -->
            <circle cx="224" cy="180" r="14" fill="#ffffff" stroke="#211714" stroke-width="2" />
            <circle cx="224" cy="180" r="6" fill="#f97316" />

            <!-- Compass tick (bottom right corner) -->
            <g transform="translate(424, 336)" opacity="0.55">
              <circle cx="0" cy="0" r="15" stroke="#8a796e" stroke-width="1" />
              <path d="M0 -10 L3 0 L0 10 L-3 0 Z" fill="#211714" />
              <path d="M0 0 L3 0 L0 10 L-3 0 Z" fill="#f3e9dd" stroke="#211714" stroke-width="0.6" />
            </g>
          </svg>

          <span class="mf-guest-hero-origin-tag">
            <span class="mf-guest-hero-origin-dot"></span>
            <span>Search radius</span>
          </span>
        </div>
      </div>

      <!-- Anchored schematic overlays (no fabricated prices, names, or counts) -->
      <div class="mf-guest-hero-overlays">
        <div class="mf-guest-hero-specimen">
          <svg class="mf-guest-hero-blister" viewBox="0 0 64 46" fill="none" xmlns="http://www.w3.org/2000/svg">
            <rect x="2" y="2" width="60" height="42" rx="9" fill="#f8efe5" stroke="#d8c8b6" stroke-width="1.5" />
            <rect x="9" y="9" width="12" height="12" rx="6" fill="#ffffff" stroke="#e2d1be" stroke-width="1.2" />
            <rect x="11.5" y="12.5" width="7" height="5" rx="2.5" fill="#f97316" />
            <rect x="26" y="9" width="12" height="12" rx="6" fill="#ffffff" stroke="#e2d1be" stroke-width="1.2" />
            <rect x="28.5" y="12.5" width="7" height="5" rx="2.5" fill="#fb923c" />
            <rect x="43" y="9" width="12" height="12" rx="6" fill="#ffffff" stroke="#e2d1be" stroke-width="1.2" />
            <rect x="45.5" y="12.5" width="7" height="5" rx="2.5" fill="#ec4899" />
            <rect x="9" y="25" width="12" height="12" rx="6" fill="#ffffff" stroke="#e2d1be" stroke-width="1.2" />
            <rect x="11.5" y="28.5" width="7" height="5" rx="2.5" fill="#fb7185" />
            <rect x="26" y="25" width="12" height="12" rx="6" fill="#ffffff" stroke="#e2d1be" stroke-width="1.2" />
            <rect x="28.5" y="28.5" width="7" height="5" rx="2.5" fill="#f97316" />
            <rect x="43" y="25" width="12" height="12" rx="6" fill="#ffffff" stroke="#e2d1be" stroke-width="1.2" />
            <rect x="45.5" y="28.5" width="7" height="5" rx="2.5" fill="#fbbf24" />
          </svg>
          <div>
            <p class="mf-guest-hero-specimen-kicker">Catalogue</p>
            <p class="mf-guest-hero-specimen-title">Pack &amp; salt</p>
          </div>
        </div>

        <div class="mf-guest-hero-legend">
          <p class="mf-guest-hero-legend-head">Compare offers</p>
          <div class="mf-guest-hero-legend-rows">
            <div class="mf-guest-hero-legend-row">
              <span class="mf-guest-hero-legend-label">Price</span>
              <span class="mf-guest-hero-bars">
                <span class="mf-guest-hero-bar mf-guest-hero-bar--low"></span>
                <span class="mf-guest-hero-bar mf-guest-hero-bar--mid"></span>
                <span class="mf-guest-hero-bar mf-guest-hero-bar--high"></span>
              </span>
            </div>
            <div class="mf-guest-hero-legend-row">
              <span class="mf-guest-hero-legend-label">Availability</span>
              <span class="mf-guest-hero-stock-chip">
                <span class="mf-guest-hero-stock-dot"></span>
                <span>Listed stock</span>
              </span>
            </div>
            <div class="mf-guest-hero-legend-row">
              <span class="mf-guest-hero-legend-label">Distance</span>
              <span class="mf-guest-hero-dist-glyph">
                <span class="mf-guest-hero-dist-line"></span>
                <span>By location</span>
              </span>
            </div>
          </div>
        </div>
      </div>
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
        status.classList.remove("mf-guest-hero-loc-status--success", "mf-guest-hero-loc-status--error");
        if (tone === "success") {
          status.classList.add("mf-guest-hero-loc-status--success");
        } else if (tone === "error") {
          status.classList.add("mf-guest-hero-loc-status--error");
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
                btn.classList.add("mf-guest-hero-loc-btn--enabled");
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
