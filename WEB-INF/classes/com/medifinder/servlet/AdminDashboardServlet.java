package com.medifinder.servlet;

import com.medifinder.dao.MedicineDAO;
import com.medifinder.dao.PharmacyDAO;
import com.medifinder.dao.UserDAO;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.net.URLEncoder;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/** Loads Admin Dashboard data and processes its protected deletion actions. */
public class AdminDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String CSRF_SESSION_KEY = "adminDashboardCsrfToken";
    private static final String[] DELETION_PARAMETERS = {
        "deleteUserId", "deletePharmacyId", "deleteMedicineId"
    };
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setNoCacheHeaders(response);
        HttpSession session = requireAdminSession(request, response);
        if (session == null) {
            return;
        }

        if (hasDeletionParameter(request)) {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED,
                    "Deletion requires a POST request.");
            return;
        }

        List<Map<String, String>> users = new ArrayList<Map<String, String>>();
        List<Map<String, String>> pharmacies = new ArrayList<Map<String, String>>();
        Map<String, List<Map<String, String>>> pharmacyMedicines =
                new LinkedHashMap<String, List<Map<String, String>>>();
        String flashMessage = request.getParameter("message");
        String flashMessageType = request.getParameter("messageType");

        try {
            UserDAO userDAO = new UserDAO();
            PharmacyDAO pharmacyDAO = new PharmacyDAO();
            MedicineDAO medicineDAO = new MedicineDAO();
            users = userDAO.getAllUsers();
            pharmacies = pharmacyDAO.getAllPharmacies();

            // Keep pharmacy_email as the map key, matching the existing dashboard behavior.
            for (Map<String, String> pharmacy : pharmacies) {
                String email = pharmacy.get("email");
                email = email == null ? "" : email.trim();
                if (email.isEmpty()) {
                    pharmacyMedicines.put("", new ArrayList<Map<String, String>>());
                } else {
                    pharmacyMedicines.put(email, medicineDAO.getMedicinesByPharmacy(email));
                }
            }
        } catch (RuntimeException e) {
            getServletContext().log("Unable to load Admin Dashboard data.", e);
            users = new ArrayList<Map<String, String>>();
            pharmacies = new ArrayList<Map<String, String>>();
            pharmacyMedicines = new LinkedHashMap<String, List<Map<String, String>>>();
            flashMessage = "The Admin Dashboard data could not be loaded.";
            flashMessageType = "error";
        }

        request.setAttribute("users", users);
        request.setAttribute("pharmacies", pharmacies);
        request.setAttribute("pharmacyMedicines", pharmacyMedicines);
        request.setAttribute("flashMessage", flashMessage);
        request.setAttribute("flashMessageType", flashMessageType);
        request.setAttribute("adminDashboardCsrfToken", getCsrfToken(session));
        request.setAttribute("adminDashboardPrepared", Boolean.TRUE);

        RequestDispatcher dispatcher = request.getRequestDispatcher("/admin_panel.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setNoCacheHeaders(response);
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());

        HttpSession session = requireAdminSession(request, response);
        if (session == null) {
            return;
        }

        if (!hasValidCsrfToken(request, session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid security token.");
            return;
        }

        String selectedParameter = getSingleDeletionParameter(request, response);
        if (selectedParameter == null) {
            return;
        }

        int deletionId = parsePositiveId(request.getParameter(selectedParameter));
        if (deletionId <= 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "A valid positive deletion ID is required.");
            return;
        }

        String message;
        String messageType;
        try {
            if ("deleteUserId".equals(selectedParameter)) {
                boolean deleted = new UserDAO().deleteUser(deletionId);
                message = deleted ? "User deleted successfully" : "Could not delete user";
            } else if ("deletePharmacyId".equals(selectedParameter)) {
                boolean deleted = new PharmacyDAO().deletePharmacy(deletionId);
                message = deleted ? "Pharmacy deleted successfully" : "Could not delete pharmacy";
            } else {
                boolean deleted = new MedicineDAO().deleteMedicine(deletionId);
                message = deleted ? "Medicine deleted successfully" : "Could not delete medicine";
            }
            messageType = message.startsWith("Could not delete") ? "error" : "success";
        } catch (RuntimeException e) {
            getServletContext().log("Unable to complete an Admin Dashboard deletion.", e);
            if ("deleteUserId".equals(selectedParameter)) {
                message = "Failed to delete user";
            } else if ("deletePharmacyId".equals(selectedParameter)) {
                message = "Failed to delete pharmacy";
            } else {
                message = "Failed to delete medicine";
            }
            messageType = "error";
        }

        String redirectUrl = request.getContextPath() + "/admin_panel.jsp?message="
                + URLEncoder.encode(message, StandardCharsets.UTF_8.name())
                + "&messageType=" + URLEncoder.encode(messageType, StandardCharsets.UTF_8.name());
        response.sendRedirect(redirectUrl);
    }

    private HttpSession requireAdminSession(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/admin_login.jsp");
            return null;
        }
        if (!"ADMIN".equals(session.getAttribute("role"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access is required.");
            return null;
        }
        return session;
    }

    private String getCsrfToken(HttpSession session) {
        synchronized (session) {
            Object existingToken = session.getAttribute(CSRF_SESSION_KEY);
            if (existingToken instanceof String && !((String) existingToken).isEmpty()) {
                return (String) existingToken;
            }

            byte[] tokenBytes = new byte[32];
            synchronized (SECURE_RANDOM) {
                SECURE_RANDOM.nextBytes(tokenBytes);
            }
            String token = Base64.getUrlEncoder().withoutPadding().encodeToString(tokenBytes);
            session.setAttribute(CSRF_SESSION_KEY, token);
            return token;
        }
    }

    private boolean hasValidCsrfToken(HttpServletRequest request, HttpSession session) {
        Object expectedToken = session.getAttribute(CSRF_SESSION_KEY);
        String submittedToken = request.getParameter("_csrf");
        if (!(expectedToken instanceof String) || submittedToken == null) {
            return false;
        }
        return MessageDigest.isEqual(((String) expectedToken).getBytes(StandardCharsets.UTF_8),
                submittedToken.getBytes(StandardCharsets.UTF_8));
    }

    private String getSingleDeletionParameter(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        Map<String, String[]> parameters = request.getParameterMap();
        String selectedParameter = null;
        int actionCount = 0;
        for (String parameterName : DELETION_PARAMETERS) {
            if (parameters.containsKey(parameterName)) {
                selectedParameter = parameterName;
                actionCount++;
            }
        }
        if (actionCount != 1) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Submit exactly one deletion action.");
            return null;
        }
        return selectedParameter;
    }

    private int parsePositiveId(String value) {
        try {
            int id = Integer.parseInt(value == null ? "" : value.trim());
            return id > 0 ? id : -1;
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private boolean hasDeletionParameter(HttpServletRequest request) {
        Map<String, String[]> parameters = request.getParameterMap();
        for (String parameterName : DELETION_PARAMETERS) {
            if (parameters.containsKey(parameterName)) {
                return true;
            }
        }
        return false;
    }

    private void setNoCacheHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0L);
    }
}