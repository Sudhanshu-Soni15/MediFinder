<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.medifinder.dao.MedicineDAO,java.util.ArrayList,java.util.List,java.util.Map"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%!
private Double parseHomepageCoordinate(Object rawValue, double min, double max) {
  if (rawValue == null) {
    return null;
  }
  final double parsed;
  if (rawValue instanceof Number) {
    parsed = ((Number) rawValue).doubleValue();
  } else {
    String text = String.valueOf(rawValue).trim();
    if (text.isEmpty()) {
      return null;
    }
    try {
      parsed = Double.parseDouble(text);
    } catch (NumberFormatException ignored) {
      return null;
    }
  }
  if (!Double.isFinite(parsed) || parsed < min || parsed > max) {
    return null;
  }
  return Double.valueOf(parsed);
}
%>
<%
Object sessionEmailObj = session.getAttribute("userEmail");
boolean isGuestHome = sessionEmailObj == null || String.valueOf(sessionEmailObj).trim().isEmpty();

if (isGuestHome) {
  List<Map<String, Object>> homepageCategories = new ArrayList<Map<String, Object>>();
  List<Map<String, Object>> homepageGenericNames = new ArrayList<Map<String, Object>>();
  List<Map<String, Object>> homepageBrands = new ArrayList<Map<String, Object>>();
  List<Map<String, Object>> featuredPharmacies = new ArrayList<Map<String, Object>>();

  Double guestLat = parseHomepageCoordinate(session.getAttribute("userLat"), -90.0, 90.0);
  Double guestLon = parseHomepageCoordinate(session.getAttribute("userLon"), -180.0, 180.0);
  if (guestLon == null) {
    guestLon = parseHomepageCoordinate(session.getAttribute("userLng"), -180.0, 180.0);
  }
  boolean homepageLocationEnabled = guestLat != null && guestLon != null;
  if (!homepageLocationEnabled) {
    guestLat = null;
    guestLon = null;
  }

  try {
    MedicineDAO medicineDAO = new MedicineDAO();
    Map<String, List<Map<String, Object>>> browseData = medicineDAO.getHomepageBrowseData();
    if (browseData != null) {
      if (browseData.get("categories") != null) {
        homepageCategories = browseData.get("categories");
      }
      if (browseData.get("genericNames") != null) {
        homepageGenericNames = browseData.get("genericNames");
      }
      if (browseData.get("brands") != null) {
        homepageBrands = browseData.get("brands");
      }
    }
    List<Map<String, Object>> loadedPharmacies = medicineDAO.getFeaturedPharmacies(guestLat, guestLon, 4);
    if (loadedPharmacies != null) {
      featuredPharmacies = loadedPharmacies;
    }
  } catch (Exception ex) {
    application.log("Failed to prepare public homepage data.", ex);
  }

  request.setAttribute("homepageCategories", homepageCategories);
  request.setAttribute("homepageGenericNames", homepageGenericNames);
  request.setAttribute("homepageBrands", homepageBrands);
  request.setAttribute("featuredPharmacies", featuredPharmacies);
  request.setAttribute("homepageLocationEnabled", Boolean.valueOf(homepageLocationEnabled));
}
%>

<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder - Find Medicines Near You</title>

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

    .serif {
      font-family: "Spectral", serif;
    }

    .glass {
      background: rgba(255, 255, 255, 0.75);
      backdrop-filter: blur(14px);
      border: 1px solid rgba(255, 255, 255, 0.7);
    }

    .floaty {
      animation: float 6s ease-in-out infinite;
    }

    @keyframes float {
      0%,
      100% {
        transform: translateY(0);
      }

      50% {
        transform: translateY(-12px);
      }
    }

    .stagger > * {
      animation: fadeUp 0.7s ease forwards;
      opacity: 0;
    }

    .stagger > *:nth-child(1) {
      animation-delay: 0.05s;
    }

    .stagger > *:nth-child(2) {
      animation-delay: 0.15s;
    }

    .stagger > *:nth-child(3) {
      animation-delay: 0.25s;
    }

    .stagger > *:nth-child(4) {
      animation-delay: 0.35s;
    }

    @keyframes fadeUp {
      from {
        opacity: 0;
        transform: translateY(16px);
      }

      to {
        opacity: 1;
        transform: translateY(0);
      }
    }

    @media (prefers-reduced-motion: reduce) {
      .floaty {
        animation: none;
      }

      .stagger > * {
        animation: none;
        opacity: 1;
      }

      .section {
        animation: none;
        opacity: 1;
      }
    }

    .section {
      animation: fadeUp 0.8s ease forwards;
    }
  </style>
</head>

<body class="text-ink" data-search-url="<c:url value='/search' />">
  <jsp:include page="/includes/navbar.jsp">
    <jsp:param name="active" value="home" />
  </jsp:include>

  <main>
    <c:choose>
      <c:when test="${empty sessionScope.userEmail}">
        <jsp:include page="/includes/guest-home.jsp" />
      </c:when>
      <c:otherwise>
        <c:choose>
          <c:when test="${sessionScope.role eq 'PHARMACY'}">
            <jsp:include page="/includes/pharmacy-home.jsp" />
          </c:when>
          <c:when test="${sessionScope.role eq 'USER'}">
            <jsp:include page="/includes/customer-home.jsp" />
          </c:when>
          <c:when test="${sessionScope.role eq 'ADMIN'}">
            <c:url var="adminCatalogueUrl" value="/admin/catalogue" />
            <c:url var="adminPanelUrl" value="/admin_panel.jsp" />

            <style>
              .mf-admin-home {
                position: relative;
                overflow-x: clip;
                background-color: #fcf8f3;
                background-image: linear-gradient(180deg, #fcf8f3 0%, #f8f3ec 100%);
                padding: 2.75rem 1rem 4rem;
              }

              .mf-admin-home::before {
                content: "";
                position: absolute;
                top: 0;
                right: 0;
                bottom: 0;
                width: 42%;
                pointer-events: none;
                background-image: radial-gradient(rgba(43, 31, 27, 0.07) 1px, transparent 1px);
                background-size: 22px 22px;
                mask-image: linear-gradient(90deg, transparent 0%, rgba(0, 0, 0, 0.75) 55%, rgba(0, 0, 0, 0.9) 100%);
                -webkit-mask-image: linear-gradient(90deg, transparent 0%, rgba(0, 0, 0, 0.75) 55%, rgba(0, 0, 0, 0.9) 100%);
              }

              .mf-admin-home-inner {
                position: relative;
                z-index: 1;
                max-width: 72rem;
                margin: 0 auto;
              }

              .mf-admin-home-welcome {
                display: grid;
                grid-template-columns: minmax(0, 1fr);
                gap: 2rem;
                align-items: center;
                padding-bottom: 2.25rem;
                border-bottom: 1px solid #e9dfd3;
              }

              .mf-admin-home-eyebrow {
                display: inline-flex;
                align-items: center;
                gap: 0.6rem;
                margin: 0;
                font-size: 0.72rem;
                font-weight: 700;
                letter-spacing: 0.2em;
                text-transform: uppercase;
                color: #9a4a1a;
              }

              .mf-admin-home-eyebrow-bar {
                width: 1.65rem;
                height: 2px;
                border-radius: 999px;
                background: linear-gradient(90deg, #f97316, #ec4899);
                flex-shrink: 0;
              }

              .mf-admin-home-title {
                margin: 0.95rem 0 0;
                font-size: clamp(2rem, 4.5vw, 3.1rem);
                font-weight: 700;
                line-height: 1.08;
                letter-spacing: -0.035em;
                color: #211714;
              }

              .mf-admin-home-desc {
                margin: 0.9rem 0 0;
                max-width: 38rem;
                font-size: 1rem;
                line-height: 1.65;
                color: #5b4d46;
              }

              .mf-admin-home-art {
                display: none;
              }

              .mf-admin-home-shortcuts {
                margin-top: 2.25rem;
                display: grid;
                grid-template-columns: minmax(0, 1fr);
                gap: 1.25rem;
              }

              .mf-admin-home-card {
                position: relative;
                display: flex;
                flex-direction: column;
                height: 100%;
                padding: 1.65rem;
                border-radius: 1.25rem;
                background: #ffffff;
                border: 1px solid #e7dbce;
                box-shadow: 0 18px 40px -30px rgba(33, 23, 20, 0.35);
                text-decoration: none;
                color: inherit;
                overflow: hidden;
                transition: transform 160ms ease, border-color 160ms ease, box-shadow 160ms ease;
              }

              .mf-admin-home-card::before {
                content: "";
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                height: 3px;
                background: linear-gradient(90deg, #f97316, #ec4899);
                opacity: 0;
                transition: opacity 160ms ease;
              }

              .mf-admin-home-card:hover {
                transform: translateY(-2px);
                border-color: #f3c49d;
                box-shadow: 0 24px 48px -28px rgba(33, 23, 20, 0.42);
              }

              .mf-admin-home-card:hover::before,
              .mf-admin-home-card:focus-visible::before {
                opacity: 1;
              }

              .mf-admin-home-card:focus-visible {
                outline: 3px solid rgba(249, 115, 22, 0.32);
                outline-offset: 2px;
                border-color: #f97316;
              }

              .mf-admin-home-card-icon {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 2.9rem;
                height: 2.9rem;
                border-radius: 0.9rem;
                flex-shrink: 0;
              }

              .mf-admin-home-card-icon--catalogue {
                background: #fff3e6;
                color: #ea580c;
                border: 1px solid #fde2c4;
              }

              .mf-admin-home-card-icon--panel {
                background: #f4efe9;
                color: #211714;
                border: 1px solid #e5d9cc;
              }

              .mf-admin-home-card-title {
                margin: 1.25rem 0 0;
                font-size: 1.25rem;
                font-weight: 700;
                letter-spacing: -0.02em;
                color: #211714;
              }

              .mf-admin-home-card-text {
                margin: 0.55rem 0 0;
                font-size: 0.92rem;
                line-height: 1.6;
                color: #5f524b;
              }

              .mf-admin-home-card-action {
                margin-top: auto;
                padding-top: 1.5rem;
                display: inline-flex;
                align-items: center;
                gap: 0.45rem;
                font-size: 0.9rem;
                font-weight: 600;
                color: #c2410c;
              }

              .mf-admin-home-card-arrow {
                width: 1rem;
                height: 1rem;
                transition: transform 160ms ease;
              }

              .mf-admin-home-card:hover .mf-admin-home-card-arrow {
                transform: translateX(3px);
              }

              .mf-admin-home-overview {
                margin-top: 2rem;
                padding: 1.65rem;
                border-radius: 1.25rem;
                background: rgba(255, 255, 255, 0.8);
                border: 1px solid #e9dfd3;
              }

              .mf-admin-home-overview-title {
                margin: 0;
                font-size: 0.72rem;
                font-weight: 700;
                letter-spacing: 0.18em;
                text-transform: uppercase;
                color: #7c6d65;
              }

              .mf-admin-home-overview-grid {
                margin-top: 1.15rem;
                display: grid;
                grid-template-columns: minmax(0, 1fr);
                gap: 1.25rem;
              }

              .mf-admin-home-overview-item {
                padding-top: 1rem;
                border-top: 1px solid #efe7dc;
              }

              .mf-admin-home-overview-item:first-child {
                padding-top: 0;
                border-top: 0;
              }

              .mf-admin-home-overview-heading {
                margin: 0;
                display: flex;
                align-items: center;
                gap: 0.55rem;
                font-size: 0.95rem;
                font-weight: 700;
                color: #211714;
              }

              .mf-admin-home-overview-dot {
                width: 0.45rem;
                height: 0.45rem;
                border-radius: 999px;
                background: linear-gradient(135deg, #f97316, #ec4899);
                flex-shrink: 0;
              }

              .mf-admin-home-overview-text {
                margin: 0.45rem 0 0;
                font-size: 0.87rem;
                line-height: 1.58;
                color: #61534b;
              }

              @media (min-width: 640px) {
                .mf-admin-home {
                  padding: 3.5rem 1.5rem 4.75rem;
                }

                .mf-admin-home-shortcuts {
                  grid-template-columns: repeat(2, minmax(0, 1fr));
                  gap: 1.5rem;
                }

                .mf-admin-home-card {
                  padding: 1.9rem;
                }

                .mf-admin-home-overview {
                  padding: 1.9rem;
                }
              }

              @media (min-width: 768px) {
                .mf-admin-home-welcome {
                  grid-template-columns: minmax(0, 1.35fr) minmax(0, 0.65fr);
                  gap: 2.5rem;
                }

                .mf-admin-home-art {
                  display: flex;
                  justify-content: flex-end;
                }

                .mf-admin-home-overview-grid {
                  grid-template-columns: repeat(3, minmax(0, 1fr));
                  gap: 1.75rem;
                }

                .mf-admin-home-overview-item {
                  padding-top: 0;
                  border-top: 0;
                  padding-left: 1.25rem;
                  border-left: 1px solid #ece2d6;
                }

                .mf-admin-home-overview-item:first-child {
                  padding-left: 0;
                  border-left: 0;
                }
              }

              @media (prefers-reduced-motion: reduce) {
                .mf-admin-home-card,
                .mf-admin-home-card::before,
                .mf-admin-home-card-arrow {
                  transition: none;
                }
              }
            </style>

            <section class="mf-admin-home" aria-labelledby="mfAdminHomeTitle">
              <div class="mf-admin-home-inner">
                <div class="mf-admin-home-welcome">
                  <div>
                    <p class="mf-admin-home-eyebrow">
                      <span class="mf-admin-home-eyebrow-bar" aria-hidden="true"></span>
                      <span>Admin workspace</span>
                    </p>
                    <h1 id="mfAdminHomeTitle" class="mf-admin-home-title">Welcome back, Admin.</h1>
                    <p class="mf-admin-home-desc">
                      Manage MediFinder's shared medicine catalogue and platform administration from one place.
                    </p>
                  </div>

                  <div class="mf-admin-home-art" aria-hidden="true">
                    <svg width="212" height="146" viewBox="0 0 212 146" fill="none" xmlns="http://www.w3.org/2000/svg">
                      <rect x="28" y="18" width="166" height="110" rx="16" fill="#f3e9dd" stroke="#e2d4c4" stroke-width="1.2" />
                      <rect x="14" y="10" width="166" height="110" rx="16" fill="#ffffff" stroke="#e5d9cb" stroke-width="1.4" />
                      <rect x="30" y="28" width="38" height="38" rx="11" fill="#fff2e4" stroke="#fbd4ad" stroke-width="1.2" />
                      <g transform="rotate(-35 49 47)">
                        <rect x="38" y="40.5" width="22" height="13" rx="6.5" fill="#f97316" />
                        <path d="M49 40.5 H53.5 A6.5 6.5 0 0 1 53.5 53.5 H49 Z" fill="#ec4899" />
                        <line x1="49" y1="40.5" x2="49" y2="53.5" stroke="#ffffff" stroke-width="1.2" />
                      </g>
                      <rect x="82" y="32" width="76" height="9" rx="4.5" fill="#211714" />
                      <rect x="82" y="49" width="52" height="7" rx="3.5" fill="#dfd2c3" />
                      <line x1="30" y1="81" x2="164" y2="81" stroke="#efe6da" stroke-width="1.2" />
                      <circle cx="38" cy="98" r="5" fill="#34d399" />
                      <rect x="52" y="94.5" width="60" height="7" rx="3.5" fill="#dfd2c3" />
                      <rect x="130" y="92" width="34" height="12" rx="6" fill="#fff3e6" stroke="#fbd4ad" stroke-width="1" />
                    </svg>
                  </div>
                </div>

                <div class="mf-admin-home-shortcuts">
                  <a href="${adminCatalogueUrl}" class="mf-admin-home-card">
                    <span class="mf-admin-home-card-icon mf-admin-home-card-icon--catalogue" aria-hidden="true">
                      <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M20 7.5l-8-4-8 4m16 0l-8 4m8-4v9l-8 4m0-9l-8-4m8 4v9m-8-13v9l8 4" />
                      </svg>
                    </span>
                    <h2 class="mf-admin-home-card-title">Medicine Catalogue</h2>
                    <p class="mf-admin-home-card-text">
                      Add, update, organize and manage the shared medicine catalogue.
                    </p>
                    <span class="mf-admin-home-card-action">
                      <span>Manage Catalogue</span>
                      <svg class="mf-admin-home-card-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M5 12h14m-5-5l5 5-5 5" />
                      </svg>
                    </span>
                  </a>

                  <a href="${adminPanelUrl}" class="mf-admin-home-card">
                    <span class="mf-admin-home-card-icon mf-admin-home-card-icon--panel" aria-hidden="true">
                      <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <rect x="3" y="3" width="8" height="8" rx="2" />
                        <rect x="13" y="3" width="8" height="5" rx="2" />
                        <rect x="13" y="10" width="8" height="11" rx="2" />
                        <rect x="3" y="13" width="8" height="8" rx="2" />
                      </svg>
                    </span>
                    <h2 class="mf-admin-home-card-title">Admin Panel</h2>
                    <p class="mf-admin-home-card-text">
                      Access the existing administrator controls.
                    </p>
                    <span class="mf-admin-home-card-action">
                      <span>Open Admin Panel</span>
                      <svg class="mf-admin-home-card-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M5 12h14m-5-5l5 5-5 5" />
                      </svg>
                    </span>
                  </a>
                </div>

                <section class="mf-admin-home-overview" aria-labelledby="mfAdminOverviewTitle">
                  <h2 id="mfAdminOverviewTitle" class="mf-admin-home-overview-title">Administration overview</h2>
                  <div class="mf-admin-home-overview-grid">
                    <div class="mf-admin-home-overview-item">
                      <h3 class="mf-admin-home-overview-heading">
                        <span class="mf-admin-home-overview-dot" aria-hidden="true"></span>
                        <span>Medicine Catalogue</span>
                      </h3>
                      <p class="mf-admin-home-overview-text">
                        Maintain shared medicine information such as name, brand, manufacturer, composition and dosage details.
                      </p>
                    </div>
                    <div class="mf-admin-home-overview-item">
                      <h3 class="mf-admin-home-overview-heading">
                        <span class="mf-admin-home-overview-dot" aria-hidden="true"></span>
                        <span>Catalogue Quality</span>
                      </h3>
                      <p class="mf-admin-home-overview-text">
                        Keep catalogue entries organized and active/inactive status appropriately managed.
                      </p>
                    </div>
                    <div class="mf-admin-home-overview-item">
                      <h3 class="mf-admin-home-overview-heading">
                        <span class="mf-admin-home-overview-dot" aria-hidden="true"></span>
                        <span>Platform Administration</span>
                      </h3>
                      <p class="mf-admin-home-overview-text">
                        Access the existing admin management tools.
                      </p>
                    </div>
                  </div>
                </section>
              </div>
            </section>
          </c:when>
          <c:otherwise>
        <section class="relative overflow-hidden px-4 py-12 sm:px-6 sm:py-16 lg:py-24" style="background: var(--bg-gradient)">
          <div class="absolute right-20 top-20 h-72 w-72 rounded-full bg-teal/30 blur-3xl"></div>
          <div class="absolute -bottom-10 -left-10 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>

          <div class="mx-auto max-w-6xl">
            <div class="glass rounded-3xl p-8 shadow-soft sm:p-10">
              <p class="text-xs font-semibold uppercase tracking-[0.25em] text-teal">Unified MediFinder</p>
              <h1 class="mt-4 text-4xl font-bold text-ink sm:text-5xl">Welcome back, <c:out value="${sessionScope.userName}" /></h1>
              <p class="mt-4 max-w-2xl text-base text-slate-600 sm:text-lg">
                MediFinder keeps medicine discovery and pharmacy operations inside one shared platform. Choose your next action below.
              </p>

              <div class="mt-8 grid gap-4 sm:grid-cols-3">
                <a href="search.jsp" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-4 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
                  Search Medicines
                </a>
                <a href="cart.jsp" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-6 py-4 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                  View Cart
                </a>
                <a href="my_orders.jsp" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-6 py-4 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                  My Orders
                </a>
              </div>
            </div>
          </div>
        </section>

        <jsp:include page="/includes/features.jsp" />
          </c:otherwise>
        </c:choose>
      </c:otherwise>
    </c:choose>
  </main>
  

  <jsp:include page="/includes/footer.jsp" />

  <script src="js/main.js"></script>

</body>

</html>
