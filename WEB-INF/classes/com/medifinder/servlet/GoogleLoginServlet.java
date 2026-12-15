package com.medifinder.servlet;

import com.google.api.client.googleapis.auth.oauth2.GoogleIdToken;
import com.google.api.client.googleapis.auth.oauth2.GoogleIdToken.Payload;
import com.google.api.client.googleapis.auth.oauth2.GoogleIdTokenVerifier;
import com.google.api.client.http.javanet.NetHttpTransport;
import com.google.api.client.json.gson.GsonFactory;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.medifinder.util.DBConnection;
import java.io.BufferedReader;
import java.io.IOException;
import java.security.GeneralSecurityException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Collections;
import javax.servlet.ServletException;
import javax.servlet.http.HttpSession;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class GoogleLoginServlet extends HttpServlet {

    private static final String GOOGLE_CLIENT_ID =
            "831999247930-a79mpg2nupoa829ckfvi0t3vfhsio9bl.apps.googleusercontent.com";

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

        System.out.println("Google Login Request Body:");
        System.out.println(requestBody);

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

            System.out.println("Google User Verified Successfully");
            System.out.println("Name: " + name);
            System.out.println("Email: " + email);
            System.out.println("Google ID: " + googleUserId);

            if (email.isEmpty() || googleUserId.isEmpty()) {
                writeJsonError(response, HttpServletResponse.SC_BAD_REQUEST, "Google account details are incomplete");
                return;
            }

            GoogleUser user = findOrCreateGoogleUser(name, email, googleUserId, profilePicture);
            createLoginSession(request, user);

            JsonObject json = new JsonObject();
            json.addProperty("success", true);
            json.addProperty("redirect", user.hasPhone() ? "home.jsp" : "complete_profile.jsp");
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

    private void createLoginSession(HttpServletRequest request, GoogleUser user) {
        HttpSession existingSession = request.getSession(false);
        if (existingSession != null) {
            existingSession.invalidate();
        }

        HttpSession session = request.getSession(true);
        session.setAttribute("userId", user.userId);
        session.setAttribute("userName", user.name);
        session.setAttribute("userEmail", user.email);
        session.setAttribute("role", user.role);
        session.setAttribute("loginType", "google");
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
