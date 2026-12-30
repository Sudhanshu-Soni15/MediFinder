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

        <div class="mx-auto flex min-h-[70vh] max-w-6xl flex-col items-center justify-center gap-6">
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
            <p class="mt-3 text-center text-xs leading-5 text-slate-500">
              Forgot your pharmacy password? Contact the MediFinder administrator for a manual reset.
            </p>
          </div>

          <section aria-labelledby="demoAccessHeading" class="glass w-full max-w-2xl rounded-3xl p-5 shadow-soft sm:p-6">
            <div class="text-center">
              <h2 id="demoAccessHeading" class="text-lg font-bold text-ink sm:text-xl">Explore MediFinder Demo</h2>
              <p class="mt-1 text-xs text-slate-600 sm:text-sm">Use these dedicated accounts to explore customer and pharmacy workflows.</p>
            </div>

            <div class="mt-4 grid gap-3 sm:grid-cols-2">
              <div class="rounded-2xl border border-orange-200 bg-white/90 p-4 shadow-sm">
                <div class="flex items-center gap-2">
                  <span class="h-2.5 w-2.5 rounded-full bg-gradient-to-r from-orange-500 to-pink-500" aria-hidden="true"></span>
                  <h3 class="text-sm font-bold text-ink">Customer Demo</h3>
                </div>
                <div class="mt-3 space-y-2 text-xs">
                  <div class="flex items-center justify-between gap-2 rounded-xl border border-slate-100 bg-slate-50 px-2.5 py-2">
                    <div class="min-w-0">
                      <p class="text-[10px] font-semibold uppercase tracking-wider text-slate-400">Email</p>
                      <p class="truncate font-mono text-slate-700" title="demo.customer@example.com">demo.customer@example.com</p>
                    </div>
                    <button type="button" data-copy-value="demo.customer@example.com" aria-label="Copy Customer Demo email" class="shrink-0 rounded-lg border border-orange-200 bg-orange-50 px-2 py-1 text-[11px] font-semibold text-orange-700 transition hover:border-orange-300 hover:bg-orange-100 focus:outline-none focus-visible:ring-2 focus-visible:ring-orange-200">
                      Copy
                    </button>
                  </div>
                  <div class="flex items-center justify-between gap-2 rounded-xl border border-slate-100 bg-slate-50 px-2.5 py-2">
                    <div class="min-w-0">
                      <p class="text-[10px] font-semibold uppercase tracking-wider text-slate-400">Password</p>
                      <p class="truncate font-mono text-slate-700">DemoCustomer@123</p>
                    </div>
                    <button type="button" data-copy-value="DemoCustomer@123" aria-label="Copy Customer Demo password" class="shrink-0 rounded-lg border border-orange-200 bg-orange-50 px-2 py-1 text-[11px] font-semibold text-orange-700 transition hover:border-orange-300 hover:bg-orange-100 focus:outline-none focus-visible:ring-2 focus-visible:ring-orange-200">
                      Copy
                    </button>
                  </div>
                </div>
              </div>

              <div class="rounded-2xl border border-slate-200 bg-[#2b1f1b] p-4 text-white shadow-sm">
                <div class="flex items-center gap-2">
                  <span class="h-2.5 w-2.5 rounded-full bg-amber-400" aria-hidden="true"></span>
                  <h3 class="text-sm font-bold text-white">Pharmacy Demo</h3>
                </div>
                <div class="mt-3 space-y-2 text-xs">
                  <div class="flex items-center justify-between gap-2 rounded-xl border border-white/10 bg-white/10 px-2.5 py-2">
                    <div class="min-w-0">
                      <p class="text-[10px] font-semibold uppercase tracking-wider text-white/55">Email</p>
                      <p class="truncate font-mono text-white/95" title="demo.pharmacy@example.com">demo.pharmacy@example.com</p>
                    </div>
                    <button type="button" data-copy-value="demo.pharmacy@example.com" aria-label="Copy Pharmacy Demo email" class="shrink-0 rounded-lg border border-white/20 bg-white/15 px-2 py-1 text-[11px] font-semibold text-amber-200 transition hover:bg-white/25 focus:outline-none focus-visible:ring-2 focus-visible:ring-amber-300/60">
                      Copy
                    </button>
                  </div>
                  <div class="flex items-center justify-between gap-2 rounded-xl border border-white/10 bg-white/10 px-2.5 py-2">
                    <div class="min-w-0">
                      <p class="text-[10px] font-semibold uppercase tracking-wider text-white/55">Password</p>
                      <p class="truncate font-mono text-white/95">DemoPharmacy@123</p>
                    </div>
                    <button type="button" data-copy-value="DemoPharmacy@123" aria-label="Copy Pharmacy Demo password" class="shrink-0 rounded-lg border border-white/20 bg-white/15 px-2 py-1 text-[11px] font-semibold text-amber-200 transition hover:bg-white/25 focus:outline-none focus-visible:ring-2 focus-visible:ring-amber-300/60">
                      Copy
                    </button>
                  </div>
                </div>
              </div>
            </div>

            <p id="demoCopyStatus" class="sr-only" aria-live="polite"></p>
            <p class="mt-4 rounded-xl border border-amber-200/70 bg-amber-50/80 px-3.5 py-2.5 text-center text-[11px] leading-5 text-amber-900 sm:text-xs">
              These are shared demonstration accounts. Please do not enter personal information. Changes made to demo data may be visible to other visitors.
            </p>
          </section>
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
    (function () {
      const statusEl = document.getElementById("demoCopyStatus");

      function fallbackCopy(value) {
        const area = document.createElement("textarea");
        area.value = value;
        area.setAttribute("readonly", "");
        area.style.position = "fixed";
        area.style.opacity = "0";
        document.body.appendChild(area);
        area.select();
        try {
          return document.execCommand("copy");
        } catch (err) {
          return false;
        } finally {
          document.body.removeChild(area);
        }
      }

      document.querySelectorAll("[data-copy-value]").forEach(function (button) {
        button.addEventListener("click", function () {
          const value = button.getAttribute("data-copy-value") || "";
          const originalLabel = "Copy";

          function handleResult(ok) {
            button.textContent = ok ? "Copied" : "Failed";
            if (statusEl) {
              statusEl.textContent = ok ? "Copied to clipboard." : "Could not copy automatically.";
            }
            window.setTimeout(function () {
              button.textContent = originalLabel;
            }, 1400);
          }

          if (navigator.clipboard && typeof navigator.clipboard.writeText === "function") {
            navigator.clipboard.writeText(value).then(function () {
              handleResult(true);
            }).catch(function () {
              handleResult(fallbackCopy(value));
            });
          } else {
            handleResult(fallbackCopy(value));
          }
        });
      });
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
