package com.medifinder.servlet;

import java.io.IOException;
import java.io.Reader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Properties;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/** Handles the single configured MediFinder administrator login. */
public class AdminLoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String CONFIG_FILE_NAME = "medifinder-admin.properties";
    private static final int ADMIN_SESSION_TIMEOUT_SECONDS = 20 * 60;
    private static final String INVALID_CREDENTIALS_MESSAGE = "Invalid admin credentials.";
    private static final String LOGIN_UNAVAILABLE_MESSAGE =
            "Admin login is currently unavailable. Please contact the application owner.";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setNoCacheHeaders(response);

        HttpSession session = request.getSession(false);
        if (session != null && "ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/admin_panel.jsp");
            return;
        }

        request.getRequestDispatcher("/admin_login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setNoCacheHeaders(response);
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());

        String submittedUsername = request.getParameter("adminId");
        submittedUsername = submittedUsername == null ? "" : submittedUsername.trim();
        String submittedPassword = request.getParameter("adminPassword");
        submittedPassword = submittedPassword == null ? "" : submittedPassword;

        final Properties credentials;
        try {
            credentials = loadAdminCredentials();
        } catch (IOException | IllegalArgumentException | SecurityException e) {
            getServletContext().log("Admin login configuration is unavailable or incomplete.", e);
            forwardToLogin(request, response, LOGIN_UNAVAILABLE_MESSAGE, submittedUsername);
            return;
        }

        String configuredUsername = credentials.getProperty("admin.username");
        String configuredPassword = credentials.getProperty("admin.password");
        if (submittedUsername.isEmpty() || submittedPassword.isEmpty()
                || !submittedUsername.equals(configuredUsername.trim())
                || !submittedPassword.equals(configuredPassword)) {
            forwardToLogin(request, response, INVALID_CREDENTIALS_MESSAGE, submittedUsername);
            return;
        }

        // Create a session only after successful verification, then rotate its identifier.
        HttpSession session = request.getSession(true);
        request.changeSessionId();
        session.removeAttribute("userEmail");
        session.removeAttribute("userName");
        session.removeAttribute("role");
        session.removeAttribute("userId");
        session.removeAttribute("userPhone");
        session.removeAttribute("loginType");
        session.setAttribute("userEmail", "admin");
        session.setAttribute("userName", "Admin");
        session.setAttribute("role", "ADMIN");
        session.setMaxInactiveInterval(ADMIN_SESSION_TIMEOUT_SECONDS);

        response.sendRedirect(request.getContextPath() + "/admin_panel.jsp");
    }

    /** Loads the owner-managed credentials from Tomcat's external configuration directory. */
    private Properties loadAdminCredentials() throws IOException {
        String catalinaBase = System.getProperty("catalina.base");
        if (catalinaBase == null || catalinaBase.trim().isEmpty()) {
            throw new IOException("Tomcat catalina.base is not configured.");
        }

        Path configPath = Paths.get(catalinaBase, "conf", CONFIG_FILE_NAME);
        Properties credentials = new Properties();
        try (Reader reader = Files.newBufferedReader(configPath, StandardCharsets.UTF_8)) {
            credentials.load(reader);
        }

        String username = credentials.getProperty("admin.username");
        String password = credentials.getProperty("admin.password");
        if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
            throw new IOException("Required admin login properties are missing.");
        }
        credentials.setProperty("admin.username", username.trim());
        return credentials;
    }

    private void forwardToLogin(HttpServletRequest request, HttpServletResponse response,
            String error, String submittedUsername) throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("adminIdValue", submittedUsername);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/admin_login.jsp");
        dispatcher.forward(request, response);
    }

    private void setNoCacheHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0L);
    }
}
