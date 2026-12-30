package com.medifinder.servlet;

import com.google.api.client.googleapis.auth.oauth2.GoogleIdToken;
import com.google.api.client.googleapis.auth.oauth2.GoogleIdToken.Payload;
import com.google.api.client.googleapis.auth.oauth2.GoogleIdTokenVerifier;
import com.google.api.client.http.javanet.NetHttpTransport;
import com.google.api.client.json.gson.GsonFactory;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.medifinder.dao.MedicineDAO;
import com.medifinder.util.DBConnection;
import java.io.BufferedReader;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;
import javax.servlet.ServletContext;
import javax.servlet.ServletException;
import javax.servlet.http.HttpSession;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class GoogleLoginServlet extends HttpServlet {

    private static final String GOOGLE_CLIENT_ID =
            "831999247930-a79mpg2nupoa829ckfvi0t3vfhsio9bl.apps.googleusercontent.com";
    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[^\\s@<>\"'\\r\\n]+@[^\\s@<>\"'\\r\\n]+\\.[^\\s@<>\"'\\r\\n]+$");

    private static final GoogleIdTokenVerifier GOOGLE_ID_TOKEN_VERIFIER =
            new GoogleIdTokenVerifier.Builder(
                    new NetHttpTransport(),
                    GsonFactory.getDefaultInstance())
                    .setAudience(Collections.singletonList(GOOGLE_CLIENT_ID))
                    .build();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String requestBody = readRequestBody(request);

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String token = extractToken(requestBody);
        if (token.isEmpty()) {
            writeJsonError(response, HttpServletResponse.SC_BAD_REQUEST, "Google token is missing");
            return;
        }

        try {
            GoogleIdToken googleIdToken = GOOGLE_ID_TOKEN_VERIFIER.verify(token);

            if (googleIdToken == null) {
                handleInvalidGoogleToken(response);
                return;
            }

            Payload payload = googleIdToken.getPayload();
            String name = safeValue(payload.get("name"));
            String email = safeValue(payload.getEmail());
            String googleUserId = safeValue(payload.getSubject());
            String profilePicture = safeValue(payload.get("picture"));

            if (email.isEmpty() || googleUserId.isEmpty()) {
                writeJsonError(response, HttpServletResponse.SC_BAD_REQUEST, "Google account details are incomplete");
                return;
            }

            GoogleUser user = findOrCreateGoogleUser(name, email, googleUserId, profilePicture);
            HttpSession session = createLoginSession(request, user);

            String redirect;
            if ("USER".equals(user.role)) {
                if (user.hasPhone()) {
                    String pendingRedirect = consumePendingMedicineRedirect(request, session, getServletContext());
                    redirect = pendingRedirect != null ? pendingRedirect : "home.jsp";
                } else {
                    redirect = "complete_profile.jsp";
                }
            } else {
                clearPendingMedicineContext(session);
                redirect = "PHARMACY".equals(user.role) ? "pharmacy_dashboard.jsp" : "home.jsp";
            }

            JsonObject json = new JsonObject();
            json.addProperty("success", true);
            json.addProperty("redirect", redirect);
            response.getWriter().write(json.toString());
        } catch (GeneralSecurityException e) {
            handleInvalidGoogleToken(response);
        } catch (IllegalArgumentException e) {
            handleInvalidGoogleToken(response);
        } catch (SQLException e) {
            System.out.println("Google login database error: " + e.getMessage());
            writeJsonError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Unable to complete Google login");
        } catch (IllegalStateException e) {
            System.out.println("Google login configuration error: " + e.getMessage());
            writeJsonError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Unable to complete Google login");
        } catch (IOException e) {
            System.out.println("Google token verification failed: " + e.getMessage());
            writeJsonError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Google token verification failed");
        }
    }

    private String readRequestBody(HttpServletRequest request) throws IOException {
        BufferedReader reader = request.getReader();
        StringBuilder requestBody = new StringBuilder();
        String line;

        while ((line = reader.readLine()) != null) {
            requestBody.append(line);
        }

        return requestBody.toString();
    }

    private String extractToken(String requestBody) {
        try {
            JsonObject jsonObject = JsonParser.parseString(requestBody).getAsJsonObject();
            if (!jsonObject.has("token") || jsonObject.get("token").isJsonNull()) {
                return "";
            }
            return jsonObject.get("token").getAsString().trim();
        } catch (Exception e) {
            return "";
        }
    }

    private String safeValue(Object value) {
        return value == null ? "" : String.valueOf(value).trim();
    }

    private void handleInvalidGoogleToken(HttpServletResponse response) throws IOException {
        System.out.println("Invalid Google token");
        writeJsonError(response, HttpServletResponse.SC_UNAUTHORIZED, "Invalid Google token");
    }

    private GoogleUser findOrCreateGoogleUser(String name, String email, String googleUserId, String profilePicture)
            throws SQLException {
        String findSql = "SELECT user_id, name, email, role, phone FROM users WHERE email = ?";
        String insertSql = "INSERT INTO users (name, email, phone, password, role, google_id, profile_picture, auth_provider) "
                + "VALUES (?, ?, NULL, NULL, 'USER', ?, ?, 'google') "
                + "RETURNING user_id, name, email, role, phone";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement find = conn.prepareStatement(findSql)) {
                find.setString(1, email);
                try (ResultSet rs = find.executeQuery()) {
                    if (rs.next()) {
                        return new GoogleUser(
                                rs.getInt("user_id"),
                                safeValue(rs.getString("name")),
                                safeValue(rs.getString("email")),
                                safeRole(rs.getString("role")),
                                safeValue(rs.getString("phone")));
                    }
                }
            }

            try (PreparedStatement insert = conn.prepareStatement(insertSql)) {
                insert.setString(1, name);
                insert.setString(2, email);
                insert.setString(3, googleUserId);
                insert.setString(4, profilePicture);

                try (ResultSet rs = insert.executeQuery()) {
                    if (rs.next()) {
                        return new GoogleUser(
                                rs.getInt("user_id"),
                                safeValue(rs.getString("name")),
                                safeValue(rs.getString("email")),
                                safeRole(rs.getString("role")),
                                safeValue(rs.getString("phone")));
                    }
                }
            }
        }

        throw new SQLException("Google user insert did not return a row");
    }

    private HttpSession createLoginSession(HttpServletRequest request, GoogleUser user) {
        HttpSession existingSession = request.getSession(false);
        PreservedGuestContext guestContext = captureGuestContext(existingSession);
        if (existingSession != null) {
            existingSession.invalidate();
        }

        HttpSession session = request.getSession(true);
        session.setAttribute("userId", user.userId);
        session.setAttribute("userName", user.name);
        session.setAttribute("userEmail", user.email);
        session.setAttribute("role", user.role);
        session.setAttribute("loginType", "google");

        if ("USER".equals(user.role) && guestContext != null) {
            if (guestContext.hasCoordinates()) {
                session.setAttribute("userLat", guestContext.userLat);
                session.setAttribute("userLon", guestContext.userLon);
                session.setAttribute("userLng", guestContext.userLon);
            }
            if (guestContext.hasPendingMedicine()) {
                session.setAttribute(MedicineDetailsServlet.SESSION_PENDING_MEDICINE_ID,
                        guestContext.pendingMedicineId);
                session.setAttribute(MedicineDetailsServlet.SESSION_PENDING_PHARMACY_EMAIL,
                        guestContext.pendingPharmacyEmail);
            }
        }
        return session;
    }

    /** Validates and clears pending medicine context, returning an internal redirect path or null. */
    public static String consumePendingMedicineRedirect(
            HttpServletRequest request,
            HttpSession session,
            ServletContext servletContext) {
        return consumePendingMedicineRedirect(request, session, servletContext, new MedicineDAO());
    }

    static String consumePendingMedicineRedirect(
            HttpServletRequest request,
            HttpSession session,
            ServletContext servletContext,
            MedicineDAO medicineDAO) {
        if (session == null) {
            return null;
        }

        Integer medicineId = parsePositiveInteger(
                session.getAttribute(MedicineDetailsServlet.SESSION_PENDING_MEDICINE_ID));
        String pharmacyEmail = parseValidEmail(
                session.getAttribute(MedicineDetailsServlet.SESSION_PENDING_PHARMACY_EMAIL));
        clearPendingMedicineContext(session);

        if (medicineId == null || pharmacyEmail == null) {
            return null;
        }

        final List<Map<String, Object>> pharmacyListings;
        try {
            pharmacyListings = medicineDAO.getPharmaciesByMedicineId(medicineId.intValue(), null, null);
        } catch (RuntimeException ex) {
            if (servletContext != null) {
                servletContext.log("Failed to revalidate pending medicine listing after login.", ex);
            }
            return null;
        }

        String verifiedPharmacyEmail = findVerifiedPharmacyEmail(
                pharmacyListings, medicineId.intValue(), pharmacyEmail);
        if (verifiedPharmacyEmail == null) {
            return null;
        }

        String contextPath = request.getContextPath();
        if (contextPath == null || "/".equals(contextPath)) {
            contextPath = "";
        }

        return contextPath
                + "/MedicineDetailsServlet?id=" + medicineId.intValue()
                + "&pharmacyEmail=" + URLEncoder.encode(verifiedPharmacyEmail, StandardCharsets.UTF_8);
    }

    /** Removes pending customer medicine selection attributes from the session. */
    public static void clearPendingMedicineContext(HttpSession session) {
        if (session != null) {
            session.removeAttribute(MedicineDetailsServlet.SESSION_PENDING_MEDICINE_ID);
            session.removeAttribute(MedicineDetailsServlet.SESSION_PENDING_PHARMACY_EMAIL);
        }
    }

    private PreservedGuestContext captureGuestContext(HttpSession session) {
        if (session == null) {
            return null;
        }

        Integer pendingMedicineId = parsePositiveInteger(
                session.getAttribute(MedicineDetailsServlet.SESSION_PENDING_MEDICINE_ID));
        String pendingPharmacyEmail = parseValidEmail(
                session.getAttribute(MedicineDetailsServlet.SESSION_PENDING_PHARMACY_EMAIL));
        if (pendingMedicineId == null || pendingPharmacyEmail == null) {
            pendingMedicineId = null;
            pendingPharmacyEmail = null;
        }

        Double userLat = parseCoordinate(session.getAttribute("userLat"), -90.0, 90.0);
        Double userLon = parseCoordinate(session.getAttribute("userLon"), -180.0, 180.0);
        if (userLon == null) {
            userLon = parseCoordinate(session.getAttribute("userLng"), -180.0, 180.0);
        }
        if (userLat == null || userLon == null) {
            userLat = null;
            userLon = null;
        }

        return new PreservedGuestContext(pendingMedicineId, pendingPharmacyEmail, userLat, userLon);
    }

    private static String findVerifiedPharmacyEmail(
            List<Map<String, Object>> pharmacyListings,
            int medicineId,
            String expectedEmail) {
        if (pharmacyListings == null) {
            return null;
        }

        for (Map<String, Object> listing : pharmacyListings) {
            Object rawId = listing.get("medicineId");
            boolean matchesId = (rawId instanceof Number && ((Number) rawId).intValue() == medicineId)
                    || (rawId != null && String.valueOf(medicineId).equals(String.valueOf(rawId).trim()));
            if (!matchesId) {
                continue;
            }

            String actualEmail = parseValidEmail(listing.get("email"));
            if (actualEmail != null && actualEmail.equalsIgnoreCase(expectedEmail)) {
                return actualEmail;
            }
            return null;
        }
        return null;
    }

    private static Integer parsePositiveInteger(Object rawValue) {
        if (rawValue instanceof Integer) {
            int value = ((Integer) rawValue).intValue();
            return value > 0 ? Integer.valueOf(value) : null;
        }
        if (rawValue instanceof Number) {
            long value = ((Number) rawValue).longValue();
            if (value > 0 && value <= Integer.MAX_VALUE && ((Number) rawValue).doubleValue() == (double) value) {
                return Integer.valueOf((int) value);
            }
            return null;
        }
        if (!(rawValue instanceof String)) {
            return null;
        }

        String trimmed = ((String) rawValue).trim();
        if (!trimmed.matches("[1-9][0-9]*")) {
            return null;
        }
        try {
            int value = Integer.parseInt(trimmed);
            return value > 0 ? Integer.valueOf(value) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static String parseValidEmail(Object rawValue) {
        if (!(rawValue instanceof String)) {
            return null;
        }
        String trimmed = ((String) rawValue).trim();
        if (trimmed.isEmpty() || trimmed.length() > 254 || !EMAIL_PATTERN.matcher(trimmed).matches()) {
            return null;
        }
        return trimmed;
    }

    private static Double parseCoordinate(Object rawValue, double min, double max) {
        if (rawValue == null) {
            return null;
        }

        final double parsed;
        if (rawValue instanceof Number) {
            parsed = ((Number) rawValue).doubleValue();
        } else if (rawValue instanceof String) {
            String trimmed = ((String) rawValue).trim();
            if (trimmed.isEmpty()) {
                return null;
            }
            try {
                parsed = Double.parseDouble(trimmed);
            } catch (NumberFormatException e) {
                return null;
            }
        } else {
            return null;
        }

        if (!Double.isFinite(parsed) || parsed < min || parsed > max) {
            return null;
        }
        return Double.valueOf(parsed);
    }

    private static final class PreservedGuestContext {
        private final Integer pendingMedicineId;
        private final String pendingPharmacyEmail;
        private final Double userLat;
        private final Double userLon;

        private PreservedGuestContext(
                Integer pendingMedicineId,
                String pendingPharmacyEmail,
                Double userLat,
                Double userLon) {
            this.pendingMedicineId = pendingMedicineId;
            this.pendingPharmacyEmail = pendingPharmacyEmail;
            this.userLat = userLat;
            this.userLon = userLon;
        }

        private boolean hasPendingMedicine() {
            return pendingMedicineId != null && pendingPharmacyEmail != null;
        }

        private boolean hasCoordinates() {
            return userLat != null && userLon != null;
        }
    }

    private String safeRole(String role) {
        String cleanRole = safeValue(role);
        return cleanRole.isEmpty() ? "USER" : cleanRole;
    }

    private void writeJsonError(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        JsonObject json = new JsonObject();
        json.addProperty("success", false);
        json.addProperty("message", message);
        response.getWriter().write(json.toString());
    }

    private static final class GoogleUser {
        private final int userId;
        private final String name;
        private final String email;
        private final String role;
        private final String phone;

        private GoogleUser(int userId, String name, String email, String role, String phone) {
            this.userId = userId;
            this.name = name;
            this.email = email;
            this.role = role;
            this.phone = phone;
        }

        private boolean hasPhone() {
            return phone != null && !phone.trim().isEmpty();
        }
    }
}
