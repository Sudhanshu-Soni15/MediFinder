package com.medifinder.servlet;

import com.medifinder.dao.UserDAO;
import java.io.IOException;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class CompleteProfileServlet extends HttpServlet {

    private static final Pattern INDIAN_PHONE_PATTERN = Pattern.compile("^[6-9]\\d{9}$");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = parseUserId(session.getAttribute("userId"));
        if (userId <= 0) {
            session.invalidate();
            response.sendRedirect("login.jsp");
            return;
        }

        String phone = request.getParameter("phone");
        phone = phone == null ? "" : phone.trim();

        if (!INDIAN_PHONE_PATTERN.matcher(phone).matches()) {
            forwardWithError(request, response,
            "Enter a valid 10-digit Indian mobile number.");
            return;
        }

        // Reject repeated-digit numbers like 9999999999
        boolean allSame = phone.chars().distinct().count() == 1;

        if (allSame) {
            forwardWithError(request, response,
            "Enter a valid mobile number.");
            return;
        }

        UserDAO userDAO = new UserDAO();
        try {
            if (userDAO.isPhoneInUseByAnotherUser(phone, userId)) {
                forwardWithError(request, response, "This phone number is already registered.");
                return;
            }

            boolean updated = userDAO.updateGoogleUserPhone(userId, phone);
            if (!updated) {
                forwardWithError(request, response, "Unable to update your profile. Please login again.");
                return;
            }

            session.setAttribute("userPhone", phone);
            if ("USER".equals(session.getAttribute("role"))) {
                String pendingRedirect = GoogleLoginServlet.consumePendingMedicineRedirect(
                        request, session, getServletContext());
                if (pendingRedirect != null) {
                    response.sendRedirect(pendingRedirect);
                    return;
                }
            } else {
                GoogleLoginServlet.clearPendingMedicineContext(session);
            }
            response.sendRedirect("home.jsp");
        } catch (IllegalStateException e) {
            forwardWithError(request, response, "Unable to update your profile right now.");
        }
    }

    private int parseUserId(Object rawUserId) {
        if (rawUserId instanceof Number) {
            return ((Number) rawUserId).intValue();
        }

        try {
            return Integer.parseInt(String.valueOf(rawUserId));
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private void forwardWithError(HttpServletRequest request, HttpServletResponse response, String error)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("phone", request.getParameter("phone"));
        request.getRequestDispatcher("complete_profile.jsp").forward(request, response);
    }
}
