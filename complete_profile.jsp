<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%
if (session == null || session.getAttribute("userId") == null) {
    response.sendRedirect("login.jsp");
    return;
}

request.setAttribute("displayName", session.getAttribute("userName"));
request.setAttribute("displayEmail", session.getAttribute("userEmail"));
%>
<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Complete Profile</title>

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
              <h1 class="mt-5 text-3xl font-bold text-ink sm:text-4xl">Complete Profile</h1>
              <p class="mt-3 text-sm text-slate-600 sm:text-base">Add your phone number to continue</p>
            </div>

            <div class="mt-8 rounded-2xl border border-orange-100 bg-orange-50/80 px-4 py-4">
              <p class="text-xs font-semibold uppercase tracking-[0.2em] text-orange-500">Google account</p>
              <p class="mt-2 truncate text-base font-semibold text-ink">
                <c:out value="${displayName}" />
              </p>
              <p class="mt-1 truncate text-sm text-slate-600">
                <c:out value="${displayEmail}" />
              </p>
            </div>

            <form id="completeProfileForm" method="post" action="complete-profile" class="mt-6 space-y-5" novalidate>
              <c:if test="${not empty error}">
                <p class="rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-500">
                  <c:out value="${error}" />
                </p>
              </c:if>

              <div>
                <label for="phone" class="mb-2 block text-sm font-semibold text-ink">Phone number</label>
                <input id="phone" name="phone" type="tel" inputmode="numeric" maxlength="10"
                  value="<c:out value='${phone}' />"
                  placeholder="9876543210"
                  class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100"
                  required />
                <p id="phoneError" class="mt-2 hidden text-sm text-red-500">Enter a valid 10-digit Indian mobile number.</p>
              </div>

              <button id="profileSubmitBtn" type="submit"
                class="w-full rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl disabled:cursor-not-allowed disabled:opacity-60">
                Continue
              </button>
            </form>
          </div>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <script>
    (function () {
      const phoneInput = document.getElementById("phone");
      const phoneError = document.getElementById("phoneError");
      const submitButton = document.getElementById("profileSubmitBtn");
      const phonePattern = /^[6-9]\d{9}$/;

      function validatePhone(showError = false) {
        // Allow only digits and max 10 chars
        phoneInput.value = phoneInput.value.replace(/\D/g, "").slice(0, 10);
        const phone = phoneInput.value.trim();
        const isEmpty = phone === "";

        // Validate Indian number
        const patternValid = phonePattern.test(phone);

        // Reject repeated digits
        const allSame = /^(\d)\1{9}$/.test(phone);
        const isValid = patternValid && !allSame;

        // UX improvement:
        // Do not show warning while user is typing less than 10 digits
        if (!showError && phone.length < 10) {
            phoneError.classList.add("hidden");
        } else {
            phoneError.classList.toggle("hidden", isEmpty || isValid);
        }
        submitButton.disabled = !isValid;
      }

      phoneInput.addEventListener("input", function () {
        validatePhone(false);
      });
        
      phoneInput.addEventListener("blur", function () {
        validatePhone(true);
      });
      
      document.getElementById("completeProfileForm").addEventListener("submit", function (event) {
        validatePhone();
        if (submitButton.disabled) {
          event.preventDefault();
        }
      });
      validatePhone();
    })();
  </script>
</body>

</html>
