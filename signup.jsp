<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="com.medifinder.dao.UserDAO,com.medifinder.servlet.GoogleLoginServlet"%>
<%!
private boolean isRepeatedDigitPhone(String phone) {
    return phone != null && phone.matches("^(\\d)\\1{9}$");
}

private boolean isValidPassword(String password) {
    return password != null && password.matches("^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d).{8,}$");
}
%>
<%
if (session.getAttribute("userEmail") != null) {
    response.sendRedirect("home.jsp");
    return;
}

String fullName       = request.getParameter("fullName");
String email          = request.getParameter("email");
String phoneNumber    = request.getParameter("phoneNumber");
String password       = request.getParameter("password");
String confirmPassword = request.getParameter("confirmPassword");
String error = null;
boolean isPost = "POST".equalsIgnoreCase(request.getMethod());
String fullNamePattern = "^[A-Za-z ]+$";
String indianMobilePattern = "^[6-9][0-9]{9}$";

fullName       = fullName == null ? "" : fullName.trim();
email          = email == null ? "" : email.trim();
phoneNumber    = phoneNumber == null ? "" : phoneNumber.replaceAll("\\D", "");
password       = password == null ? "" : password;
confirmPassword = confirmPassword == null ? "" : confirmPassword;

if (isPost) {
    if (fullName.isEmpty() || email.isEmpty() || phoneNumber.isEmpty()
            || password.isEmpty() || confirmPassword.isEmpty()) {
        error = "All fields are required.";
    } else if (!fullName.matches(fullNamePattern)) {
        error = "Enter valid full name";
    } else if (isRepeatedDigitPhone(phoneNumber)) {
        error = "Invalid phone number";
    } else if (!phoneNumber.matches(indianMobilePattern)) {
        error = "Enter valid Indian mobile number";
    } else if (!isValidPassword(password)) {
        error = "Password must contain at least 8 characters, one uppercase letter, one lowercase letter, and one number.";
    } else if (!password.equals(confirmPassword)) {
        error = "Passwords do not match.";
    } else {
        UserDAO userDAO = new UserDAO();
        String registeredName = userDAO.registerUser(fullName, email, phoneNumber, password);

        if (registeredName == null) {
            error = "An account with this email already exists.";
        } else {
            request.getSession(true);
            request.changeSessionId();
            session.setAttribute("userEmail", email);
            session.setAttribute("userName", registeredName);
            session.setAttribute("role", "USER");
            String pendingRedirect = GoogleLoginServlet.consumePendingMedicineRedirect(
                    request, session, application);
            response.sendRedirect(pendingRedirect != null ? pendingRedirect : "home.jsp");
            return;
        }
    }
}

request.setAttribute("error", error);
request.setAttribute("signupFullName", fullName);
request.setAttribute("signupEmail", email);
request.setAttribute("signupPhoneNumber", phoneNumber);
%>
<!doctype html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MediFinder | Sign Up</title>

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
          <div class="glass w-full max-w-lg rounded-3xl p-6 shadow-soft sm:p-8">
            <div class="text-center">
              <div class="mx-auto grid h-14 w-14 place-items-center rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 text-base font-bold text-white shadow-md">
                MF
              </div>
              <h1 class="mt-5 text-3xl font-bold text-ink sm:text-4xl">Create Account</h1>
              <p class="mt-3 text-sm text-slate-600 sm:text-base">Join MediFinder</p>
            </div>

            <div class="mt-8">
              <button type="button" onclick="alert('Google login coming soon!')" class="flex w-full items-center justify-center gap-3 rounded-xl border border-slate-300 bg-white px-4 py-3 text-sm font-medium text-slate-700 transition hover:bg-slate-50">
                <svg class="h-5 w-5" viewBox="0 0 24 24" aria-hidden="true">
                  <path fill="#4285F4" d="M21.805 10.023h-9.18v3.955h5.268c-.227 1.272-.954 2.35-2.04 3.073v2.555h3.3c1.933-1.78 3.052-4.404 3.052-7.53 0-.67-.06-1.313-.17-1.953z" />
                  <path fill="#34A853" d="M12.625 22c2.767 0 5.088-.916 6.784-2.394l-3.3-2.555c-.916.614-2.087.98-3.484.98-2.678 0-4.948-1.808-5.758-4.24H3.457v2.636A10.243 10.243 0 0 0 12.625 22z" />
                  <path fill="#FBBC05" d="M6.867 13.79a6.141 6.141 0 0 1 0-3.58V7.573H3.457a10.243 10.243 0 0 0 0 8.855z" />
                  <path fill="#EA4335" d="M12.625 5.97c1.5 0 2.848.516 3.907 1.53l2.93-2.93C17.708 2.94 15.388 2 12.625 2A10.243 10.243 0 0 0 3.457 7.573l3.41 2.636c.81-2.432 3.08-4.24 5.758-4.24z" />
                </svg>
                Continue with Google
              </button>
            </div>

            <div class="my-6 flex items-center gap-4">
              <div class="h-px flex-1 bg-slate-200"></div>
              <span class="text-xs font-semibold uppercase tracking-[0.2em] text-slate-400">or</span>
              <div class="h-px flex-1 bg-slate-200"></div>
            </div>

            <form id="signupForm" method="post" action="signup.jsp" class="space-y-5">
              <c:if test="${not empty error}">
                <p class="rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-500">
                  <c:out value="${error}" />
                </p>
              </c:if>

              <div>
                <label for="fullName" class="mb-2 block text-sm font-semibold text-ink">Full Name</label>
                <input id="fullName" name="fullName" type="text" value="<c:out value='${signupFullName}' />" placeholder="Enter your full name" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                <p id="fullNameError" class="mt-2 hidden text-xs text-red-500"></p>
              </div>

              <div class="grid gap-5 sm:grid-cols-2">
                <div>
                  <label for="email" class="mb-2 block text-sm font-semibold text-ink">Email</label>
                  <input id="email" name="email" type="email" value="<c:out value='${signupEmail}' />" placeholder="Enter your email" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                </div>

                <div>
                  <label for="phoneNumber" class="mb-2 block text-sm font-semibold text-ink">Phone Number</label>
                  <input id="phoneNumber" name="phoneNumber" type="tel" value="<c:out value='${signupPhoneNumber}' />" placeholder="10-digit mobile number" pattern="[6-9][0-9]{9}" maxlength="10" inputmode="numeric" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                  <p id="phoneNumberError" class="mt-2 hidden text-xs text-red-500"></p>
                </div>
              </div>

              <div class="grid gap-5 sm:grid-cols-2">
                <div>
                  <label for="password" class="mb-2 block text-sm font-semibold text-ink">Password</label>
                  <div class="relative">
                    <input id="password" name="password" type="password" placeholder="Use 8+ chars with Aa1" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 pr-12 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                    <button id="passwordToggle" type="button" aria-label="Show password" class="absolute inset-y-0 right-3 inline-flex items-center justify-center text-slate-400 transition hover:text-orange-500 focus:outline-none focus:ring-2 focus:ring-orange-200 rounded-xl">
                      <svg data-icon="show" class="h-5 w-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                        <path d="M2 12s3.6-6 10-6 10 6 10 6-3.6 6-10 6S2 12 2 12Z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                        <circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="1.8" />
                      </svg>
                      <svg data-icon="hide" class="hidden h-5 w-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                        <path d="M3 3 21 21" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                        <path d="M10.6 10.7A3 3 0 0 0 14 14" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                        <path d="M9.9 5.1A11 11 0 0 1 12 5c6.4 0 10 7 10 7a17.4 17.4 0 0 1-4 4.8" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                        <path d="M6.2 6.2A17.2 17.2 0 0 0 2 12s3.6 7 10 7c1.8 0 3.4-.5 4.8-1.2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                      </svg>
                    </button>
                  </div>
                  <div class="mt-2">
                    <div class="h-2 overflow-hidden rounded-full bg-slate-200">
                      <div id="passwordStrengthBar" class="h-full w-0 rounded-full bg-red-400 transition-all duration-300 ease-out"></div>
                    </div>
                    <p id="passwordStrengthText" class="mt-2 text-xs text-slate-500">Use at least 8 characters with uppercase, lowercase, and a number.</p>
                  </div>
                  <p id="passwordError" class="mt-2 hidden text-xs text-red-500"></p>
                </div>

                <div>
                  <label for="confirmPassword" class="mb-2 block text-sm font-semibold text-ink">Confirm Password</label>
                  <div class="relative">
                    <input id="confirmPassword" name="confirmPassword" type="password" placeholder="Re-enter your password" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 pr-12 text-sm text-slate-700 outline-none transition focus:border-orange-300 focus:bg-white focus:ring-4 focus:ring-orange-100" required />
                    <button id="confirmPasswordToggle" type="button" aria-label="Show confirm password" class="absolute inset-y-0 right-3 inline-flex items-center justify-center text-slate-400 transition hover:text-orange-500 focus:outline-none focus:ring-2 focus:ring-orange-200 rounded-xl">
                      <svg data-icon="show" class="h-5 w-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                        <path d="M2 12s3.6-6 10-6 10 6 10 6-3.6 6-10 6S2 12 2 12Z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                        <circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="1.8" />
                      </svg>
                      <svg data-icon="hide" class="hidden h-5 w-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                        <path d="M3 3 21 21" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" />
                        <path d="M10.6 10.7A3 3 0 0 0 14 14" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                        <path d="M9.9 5.1A11 11 0 0 1 12 5c6.4 0 10 7 10 7a17.4 17.4 0 0 1-4 4.8" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                        <path d="M6.2 6.2A17.2 17.2 0 0 0 2 12s3.6 7 10 7c1.8 0 3.4-.5 4.8-1.2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                      </svg>
                    </button>
                  </div>
                  <p id="confirmPasswordError" class="mt-2 hidden text-xs text-red-500"></p>
                </div>
              </div>

              <button id="signupSubmitBtn" type="submit" class="w-full rounded-2xl bg-gradient-to-r from-orange-500 to-pink-500 px-6 py-3 text-sm font-semibold text-white shadow-lg transition hover:scale-[1.01] hover:shadow-xl disabled:cursor-not-allowed disabled:opacity-60">
                Create Account
              </button>
            </form>

            <p class="mt-6 text-center text-sm text-slate-600">
              Already have an account?
              <a href="login.jsp" class="font-semibold text-orange-600 transition hover:text-orange-700">Login</a>
            </p>
          </div>
        </div>
      </section>
    </main>

    <jsp:include page="/includes/footer.jsp" />
  </div>

  <script>
    (function () {
      const form = document.getElementById("signupForm");
      const fullNameInput = document.getElementById("fullName");
      const emailInput = document.getElementById("email");
      const phoneNumberInput = document.getElementById("phoneNumber");
      const passwordInput = document.getElementById("password");
      const confirmPasswordInput = document.getElementById("confirmPassword");
      const passwordToggle = document.getElementById("passwordToggle");
      const confirmPasswordToggle = document.getElementById("confirmPasswordToggle");
      const passwordStrengthBar = document.getElementById("passwordStrengthBar");
      const passwordStrengthText = document.getElementById("passwordStrengthText");
      const submitButton = document.getElementById("signupSubmitBtn");
      const fullNameError = document.getElementById("fullNameError");
      const phoneNumberError = document.getElementById("phoneNumberError");
      const passwordError = document.getElementById("passwordError");
      const confirmPasswordError = document.getElementById("confirmPasswordError");
      const touchedFields = {
        fullName: false,
        phoneNumber: false,
        password: false,
        confirmPassword: false
      };
      let submitAttempted = false;
      const repeatedDigitPattern = /^(\d)\1{9}$/;
      const fullNamePattern = /^[A-Za-z ]+$/;
      const indianMobilePattern = /^[6-9][0-9]{9}$/;
      const passwordRulePattern = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/;
      const defaultInputClasses = ["border-slate-200", "bg-slate-50", "focus:border-orange-300", "focus:ring-orange-100"];
      const invalidInputClasses = ["border-red-300", "bg-red-50", "focus:border-red-300", "focus:ring-red-100"];

      function sanitizePhoneNumber() {
        phoneNumberInput.value = phoneNumberInput.value.replace(/\D/g, "").slice(0, 10);
      }

      function setFieldError(input, errorElement, message) {
        errorElement.textContent = message || "";
        errorElement.classList.toggle("hidden", !message);

        defaultInputClasses.forEach(function (className) {
          input.classList.toggle(className, !message);
        });
        invalidInputClasses.forEach(function (className) {
          input.classList.toggle(className, !!message);
        });
      }

      function validateFullName() {
        const value = fullNameInput.value.trim();

        if (value === "") {
          return (submitAttempted || touchedFields.fullName) ? "Full name is required." : "";
        }

        if (!fullNamePattern.test(value)) {
          return "Enter valid full name";
        }

        return "";
      }

      function validatePhoneNumber() {
        sanitizePhoneNumber();
        const value = phoneNumberInput.value.trim();

        if (value === "") {
          return (submitAttempted || touchedFields.phoneNumber) ? "Phone number is required." : "";
        }

        if (repeatedDigitPattern.test(value)) {
          return "Invalid phone number";
        }

        if (!indianMobilePattern.test(value)) {
          return "Enter valid Indian mobile number";
        }

        return "";
      }

      function validatePassword() {
        const value = passwordInput.value;

        if (value === "") {
          return (submitAttempted || touchedFields.password) ? "Password is required." : "";
        }

        if (!passwordRulePattern.test(value)) {
          return "Password must contain at least 8 characters, one uppercase letter, one lowercase letter, and one number.";
        }

        return "";
      }

      function validateConfirmPassword() {
        const value = confirmPasswordInput.value;

        if (value === "") {
          return (submitAttempted || touchedFields.confirmPassword) ? "Confirm password is required." : "";
        }

        if (passwordInput.value !== "" && value !== passwordInput.value) {
          return "Passwords do not match.";
        }

        return "";
      }

      // Evaluates password quality for the realtime strength UI.
      function getPasswordStrength(value) {
        let score = 0;
        if (value.length >= 8) score += 1;
        if (/[a-z]/.test(value) && /[A-Z]/.test(value)) score += 1;
        if (/\d/.test(value)) score += 1;
        if (value.length >= 12) score += 1;

        if (!value) {
          return { width: "0%", label: "Use at least 8 characters with uppercase, lowercase, and a number.", barClass: "bg-slate-300", textClass: "text-slate-500" };
        }

        if (!passwordRulePattern.test(value) || score <= 2) {
          return { width: "33%", label: "Weak", barClass: "bg-red-400", textClass: "text-red-500" };
        }

        if (value.length >= 12 && score === 4) {
          return { width: "100%", label: "Strong", barClass: "bg-emerald-500", textClass: "text-emerald-600" };
        }

        return { width: "66%", label: "Medium", barClass: "bg-amber-400", textClass: "text-amber-600" };
      }

      // Updates the strength bar and label as the user types.
      function updatePasswordStrength() {
        const strength = getPasswordStrength(passwordInput.value);
        passwordStrengthBar.className = "h-full rounded-full transition-all duration-300 ease-out " + strength.barClass;
        passwordStrengthBar.style.width = strength.width;
        passwordStrengthText.textContent = strength.label;
        passwordStrengthText.className = "mt-2 text-xs " + strength.textClass;
      }

      // Toggles visibility for password inputs and swaps eye icons.
      function bindPasswordToggle(button, input, hiddenLabel, visibleLabel) {
        button.addEventListener("click", function () {
          const showing = input.type === "text";
          input.type = showing ? "password" : "text";
          button.setAttribute("aria-label", showing ? hiddenLabel : visibleLabel);
          button.querySelector('[data-icon="show"]').classList.toggle("hidden", !showing);
          button.querySelector('[data-icon="hide"]').classList.toggle("hidden", showing);
        });
      }

      function updateSubmitState() {
        const nameMessage = validateFullName();
        const phoneMessage = validatePhoneNumber();
        const passwordMessage = validatePassword();
        const confirmPasswordMessage = validateConfirmPassword();

        setFieldError(fullNameInput, fullNameError, nameMessage);
        setFieldError(phoneNumberInput, phoneNumberError, phoneMessage);
        setFieldError(passwordInput, passwordError, passwordMessage);
        setFieldError(confirmPasswordInput, confirmPasswordError, confirmPasswordMessage);
        updatePasswordStrength();

        submitButton.disabled =
          fullNameInput.value.trim() === "" ||
          emailInput.value.trim() === "" ||
          phoneNumberInput.value.trim() === "" ||
          passwordInput.value === "" ||
          confirmPasswordInput.value === "" ||
          !!nameMessage ||
          !!phoneMessage ||
          !!passwordMessage ||
          !!confirmPasswordMessage;
      }

      function bindValidation(input, fieldKey) {
        input.addEventListener("input", function () {
          touchedFields[fieldKey] = true;
          updateSubmitState();
        });

        input.addEventListener("blur", function () {
          touchedFields[fieldKey] = true;
          updateSubmitState();
        });
      }

      bindValidation(fullNameInput, "fullName");
      bindValidation(phoneNumberInput, "phoneNumber");
      bindValidation(passwordInput, "password");
      bindValidation(confirmPasswordInput, "confirmPassword");
      bindPasswordToggle(passwordToggle, passwordInput, "Show password", "Hide password");
      bindPasswordToggle(confirmPasswordToggle, confirmPasswordInput, "Show confirm password", "Hide confirm password");
      emailInput.addEventListener("input", updateSubmitState);
      emailInput.addEventListener("blur", updateSubmitState);
      form.addEventListener("submit", function (event) {
        submitAttempted = true;
        updateSubmitState();

        if (submitButton.disabled) {
          event.preventDefault();
        }
      });
      updateSubmitState();
    })();
  </script>
</body>

</html>
