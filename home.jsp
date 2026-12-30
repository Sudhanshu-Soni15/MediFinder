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

              <c:choose>
                <c:when test="${sessionScope.role eq 'ADMIN'}">
                  <div class="mt-8 grid gap-4 sm:grid-cols-2">
                    <a href="admin_panel.jsp" class="inline-flex items-center justify-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-4 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl">
                      Open Admin Panel
                    </a>
                    <a href="logout.jsp" class="inline-flex items-center justify-center rounded-2xl border border-orange-200 bg-orange-50 px-6 py-4 text-sm font-semibold text-orange-600 transition hover:border-orange-300 hover:bg-orange-100">
                      Logout
                    </a>
                  </div>
                </c:when>
                <c:otherwise>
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
                </c:otherwise>
              </c:choose>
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
