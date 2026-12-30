package com.medifinder.servlet;

import com.medifinder.dao.UserDAO;
import java.io.IOException;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/set-location")
public class SetLocationServlet extends HttpServlet {

    private static final Pattern DECIMAL_PATTERN =
            Pattern.compile("^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        HttpSession existingSession = request.getSession(false);
        Object roleAttr = existingSession == null ? null : existingSession.getAttribute("role");
        Object emailAttr = existingSession == null ? null : existingSession.getAttribute("userEmail");
        String email = emailAttr == null ? "" : String.valueOf(emailAttr).trim();
        boolean isAuthenticated = roleAttr != null || emailAttr != null;
        boolean isCustomer = "USER".equals(roleAttr) && !email.isEmpty();

        if (isAuthenticated && !isCustomer) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"error\":\"Customer location is not allowed for this account\"}");
            return;
        }

        Double lat = parseCoordinate(request.getParameter("lat"), -90.0, 90.0);
        Double lng = parseCoordinate(request.getParameter("lng"), -180.0, 180.0);

        if (lat == null || lng == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"Invalid coordinates\"}");
            return;
        }

        if (isCustomer) {
            new UserDAO().updateLocation(email, lat.doubleValue(), lng.doubleValue());
            existingSession.setAttribute("userLat", lat);
            existingSession.setAttribute("userLon", lng);
            existingSession.setAttribute("userLng", lng);
        } else {
            HttpSession guestSession = request.getSession(true);
            guestSession.setAttribute("userLat", lat);
            guestSession.setAttribute("userLon", lng);
            guestSession.setAttribute("userLng", lng);
        }

        response.setStatus(HttpServletResponse.SC_OK);
        response.getWriter().write("{\"status\":\"ok\"}");
    }

    private Double parseCoordinate(String rawValue, double min, double max) {
        if (rawValue == null) {
            return null;
        }

        String trimmed = rawValue.trim();
        if (trimmed.isEmpty() || !DECIMAL_PATTERN.matcher(trimmed).matches()) {
            return null;
        }

        final double parsed;
        try {
            parsed = Double.parseDouble(trimmed);
        } catch (NumberFormatException e) {
            return null;
        }

        if (!Double.isFinite(parsed) || parsed < min || parsed > max) {
            return null;
        }

        return Double.valueOf(parsed);
    }
}
