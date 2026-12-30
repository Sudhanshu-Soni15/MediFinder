package com.medifinder.servlet;

import com.google.gson.JsonObject;
import com.medifinder.util.DBConnection;
import com.medifinder.util.PharmacyPasswordReset;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Arrays;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/** Admin-only POST endpoint that generates and applies a one-time pharmacy password reset. */
public class AdminPharmacyPasswordResetServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String CSRF_SESSION_KEY = "adminDashboardCsrfToken";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setNoStoreJsonHeaders(response);
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            writeJsonError(response, HttpServletResponse.SC_FORBIDDEN, "Admin access is required.");
            return;
        }

        if (!hasValidCsrfToken(request, session)) {
            writeJsonError(response, HttpServletResponse.SC_FORBIDDEN, "Invalid security token.");
            return;
        }

        Integer pharmacyId = parsePositiveId(request.getParameter("pharmacyId"));
        if (pharmacyId == null) {
            writeJsonError(response, HttpServletResponse.SC_BAD_REQUEST, "A valid pharmacy ID is required.");
            return;
        }

        char[] temporaryPassword = PharmacyPasswordReset.generateTemporaryPassword();
        String responsePassword = null;
        try {
            responsePassword = new String(temporaryPassword);
            try (Connection conn = DBConnection.getConnection()) {
                PharmacyPasswordReset.ResetResult result =
                        PharmacyPasswordReset.resetPasswordById(conn, pharmacyId.intValue(), temporaryPassword);
                if (!result.success) {
                    int status = result.notFound
                            ? HttpServletResponse.SC_NOT_FOUND
                            : HttpServletResponse.SC_BAD_REQUEST;
                    writeJsonError(response, status, result.message);
                    return;
                }

                JsonObject json = new JsonObject();
                json.addProperty("success", true);
                json.addProperty("pharmacyName", result.pharmacyName == null ? "Pharmacy" : result.pharmacyName);
                json.addProperty("temporaryPassword", responsePassword);
                response.setStatus(HttpServletResponse.SC_OK);
                response.getWriter().write(json.toString());
            }
        } catch (SQLException | RuntimeException ex) {
            getServletContext().log("Unable to reset pharmacy password.", ex);
            writeJsonError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to reset the pharmacy password right now. Existing password was not changed.");
        } finally {
            Arrays.fill(temporaryPassword, '\0');
            responsePassword = null;
        }
    }

    private boolean hasValidCsrfToken(HttpServletRequest request, HttpSession session) {
        Object expectedToken = session.getAttribute(CSRF_SESSION_KEY);
        String submittedToken = request.getParameter("_csrf");
        if (!(expectedToken instanceof String) || submittedToken == null) {
            return false;
        }
        return MessageDigest.isEqual(
                ((String) expectedToken).getBytes(StandardCharsets.UTF_8),
                submittedToken.getBytes(StandardCharsets.UTF_8));
    }

    private Integer parsePositiveId(String rawValue) {
        String trimmed = rawValue == null ? "" : rawValue.trim();
        if (!trimmed.matches("[1-9][0-9]*")) {
            return null;
        }
        try {
            int parsed = Integer.parseInt(trimmed);
            return parsed > 0 ? Integer.valueOf(parsed) : null;
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    private void setNoStoreJsonHeaders(HttpServletResponse response) {
        response.setContentType("application/json");
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0L);
    }

    private void writeJsonError(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        JsonObject json = new JsonObject();
        json.addProperty("success", false);
        json.addProperty("message", message);
        response.getWriter().write(json.toString());
    }
}
