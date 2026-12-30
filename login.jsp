<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="com.medifinder.dao.UserDAO,com.medifinder.dao.PharmacyDAO,com.medifinder.servlet.GoogleLoginServlet,java.net.URLEncoder"%>
<%
if (session.getAttribute("role") != null) {
    if ("PHARMACY".equals(session.getAttribute("role"))) {
        response.sendRedirect("pharmacy_dashboard.jsp");
    } else {
        response.sendRedirect("home.jsp");
    }
    return;
}

String email    = request.getParameter("email");
String password = request.getParameter("password");
String error    = null;
boolean isPost  = "POST".equalsIgnoreCase(request.getMethod());

email    = email == null ? "" : email.trim();
password = password == null ? "" : password.trim();

if (isPost) {
    if (email.isEmpty() || password.isEmpty()) {
        error = "Email and password are required.";
    } else {
        UserDAO userDAO = new UserDAO();
        String[] userResult = null;
        try {
            userResult = userDAO.loginUser(email, password);
        } catch (IllegalArgumentException ex) {
            error = ex.getMessage();
        }

        String[] result = userResult;
        if (error == null && result == null) {
            // Try pharmacy login
            PharmacyDAO pharmacyDAO = new PharmacyDAO();
            result = pharmacyDAO.loginPharmacy(email, password);
        }

        if (result != null) {
            String name = result[0];
            String role = result[1];
            request.getSession(true);
            request.changeSessionId();
            session.setAttribute("userEmail", email);
            session.setAttribute("userName", name);
            session.setAttribute("role", role);
            session.setAttribute("loginType", "password");
            if (result.length > 2) {
                session.setAttribute("userId", result[2]);
            }

            if ("PHARMACY".equals(role)) {
                GoogleLoginServlet.clearPendingMedicineContext(session);
                response.sendRedirect("pharmacy_dashboard.jsp");
            } else if ("USER".equals(role)) {
                String pendingRedirect = GoogleLoginServlet.consumePendingMedicineRedirect(
                        request, session, application);
                response.sendRedirect(pendingRedirect != null ? pendingRedirect : "home.jsp");
            } else {
                GoogleLoginServlet.clearPendingMedicineContext(session);
                response.sendRedirect("home.jsp");
            }
            return;
        } else if (error == null) {
            error = "Invalid email or password.";
        }
    }
}

request.setAttribute("error", error);
request.setAttribute("loginEmail", email);
%>
<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Login</title>

  <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Spectral:ital,wght@0,400;0,600;1,600&display=swap" rel="stylesheet" />

  <script src="https://cdn.tailwindcss.com"></script>
  <script src="https://accounts.google.com/gsi/client" async defer></script>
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
      --bg-gradient: radial-gradient(800px circle at 10% 10%, rgba(245, 158, 11, 0.22), transparent 40%),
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
    <jsp:include page="/includes/navbar.jsp" />

    <main class="flex-1">
      <section class="relative overflow-hidden px-4 py-12 sm:px-6 sm:py-16" style="background: var(--bg-gradient)">
        <div class="absolute right-20 top-16 h-72 w-72 rounded-full bg-teal/20 blur-3xl"></div>
        <div class="absolute -bottom-8 left-0 h-72 w-72 rounded-full bg-coral/20 blur-3xl"></div>

        <div class="mx-auto flex min-h-[70vh] max-w-6xl items-center justify-center">
          <div class="glass w-full max-w-md rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="text-center">
              <div class="mx-auto grid h-14 w-14 place-items-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 text-base font-bold text-white shadow-md">
                MF
              </div>
              <h1 class="mt-5 text-3xl font-bold text-ink sm:text-4xl">Welcome Back</h1>
              <p class="mt-3 text-sm text-slate-600 sm:text-base">Login to continue</p>
            </div>

            <div id="g_id_onload"
              data-client_id="831999247930-a79mpg2nupoa829ckfvi0t3vfhsio9bl.apps.googleusercontent.com"
              data-callback="handleGoogleLogin">
              </div>

            <div class="flex justify-center">
            <div class="g_id_signin"
                data-type="standard"
                data-shape="pill"
                data-theme="outline"
                data-text="continue_with"
                data-size="large"
                data-logo_alignment="left"
                data-width="320">
              </div>
             </div>

            <div class="my-6 flex items-center gap-4">
              <div class="h-px flex-1 bg-slate-200"></div>
              <span class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-400">or</span>
              <div class="h-px flex-1 bg-slate-200"></div>
            </div>

            <form id="loginForm" method="post" action="login.jsp" class="space-y-5">
              <c:if test="${not empty error}">
                <p class="rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-500">
                  <c:out value="${error}" />
                </p>
              </c:if>

              <div class="rounded-2xl border border-orange-200 bg-orange-50 px-4 py-3 text-sm text-orange-700">
                <p class="font-semibold">Demo credentials</p>
                <p class="mt-1">User: user@test.com / 1234</p>
                <p>Pharmacy: pharmacy@test.com / 1234</p>
              </div>

              <div>
                <label for="email" class="mb-2 block text-sm font-semibold text-ink">Email</label>
                <input id="email" name="email" type="email" value="<c:out value='${loginEmail}' />" placeholder="Enter your email" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
              </div>

              <div>
                <label for="password" class="mb-2 block text-sm font-semibold text-ink">Password</label>
                <input id="password" name="password" type="password" placeholder="Enter your password" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
              </div>

              <button id="loginSubmitBtn" type="submit" class="w-full rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl disabled:cursor-not-allowed disabled:opacity-60">
                Login
              </button>
            </form>

            <p class="mt-6 text-center text-sm text-slate-600">
              Don't have an account?
              <a href="signup.jsp" class="font-semibold text-orange-600 transition hover:text-orange-700">Sign up</a>
            </p>
          </div>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <script>
    (function () {
      const form = document.getElementById("loginForm");
      const emailInput = document.getElementById("email");
      const passwordInput = document.getElementById("password");
      const submitButton = document.getElementById("loginSubmitBtn");

      function updateSubmitState() {
        submitButton.disabled = emailInput.value.trim() === "" || passwordInput.value.trim() === "";
      }

      emailInput.addEventListener("input", updateSubmitState);
      passwordInput.addEventListener("input", updateSubmitState);
      form.addEventListener("submit", updateSubmitState);
      updateSubmitState();
    })();
  </script>

  <script>
  async function handleGoogleLogin(response) {
      console.log("Google Response:", response);

      const idToken = response.credential;

      console.log("JWT Token:", idToken);

      try {
          const fetchResponse = await fetch("google-login", {
              method: "POST",
              headers: {
                  "Content-Type": "application/json",
              },
              body: JSON.stringify({
                  token: idToken
              })
          });

          const serverResponse = await fetchResponse.json();

          console.log("Server Response:", serverResponse);

          if (!fetchResponse.ok || !serverResponse.success) {
              throw new Error(serverResponse.message || "Failed to login using Google.");
          }

          window.location.href = serverResponse.redirect;
      } catch (error) {
          console.error("Google login error:", error);
          alert(error.message || "Something went wrong!");
      }
  }
</script>
</body>

</html>
