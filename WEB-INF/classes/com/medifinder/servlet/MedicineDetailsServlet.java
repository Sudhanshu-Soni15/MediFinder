package com.medifinder.servlet;

import com.medifinder.dao.CartDAO;
import com.medifinder.dao.MedicineDAO;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class MedicineDetailsServlet extends HttpServlet {

    public static final String SESSION_PENDING_MEDICINE_ID = "pendingMedicineId";
    public static final String SESSION_PENDING_PHARMACY_EMAIL = "pendingPharmacyEmail";

    private final MedicineDAO medicineDAO = new MedicineDAO();
    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        loadMedicineDetails(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getParameter("addToCart") == null) {
            loadMedicineDetails(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        if (isUserLoggedIn(session)) {
            handleAddToCart(request, response, session);
            return;
        }

        if (isAuthenticatedSession(session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Only customer accounts can add items to the cart.");
            return;
        }

        handleGuestAddToCart(request, response);
    }

    private void loadMedicineDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Integer medicineId = parseId(request.getParameter("id"));
        Map<String, Object> medicine = null;
        List<Map<String, Object>> pharmacyResults = new ArrayList<Map<String, Object>>();
        Double userLat = resolveCoordinate(request, "userLat", "userLat");
        Double userLon = resolveCoordinate(request, "userLon", "userLon");

        if (userLon == null) {
            userLon = resolveCoordinate(request, "userLon", "userLng");
        }

        if (isValidCoordinatePair(userLat, userLon)) {
            HttpSession session = request.getSession(true);
            session.setAttribute("userLat", userLat);
            session.setAttribute("userLon", userLon);
            session.setAttribute("userLng", userLon);
        } else {
            userLat = null;
            userLon = null;
        }

        if (medicineId != null) {
            medicine = medicineDAO.getMedicineById(medicineId.intValue(), userLat, userLon);
            if (medicine != null) {
                medicine.put("imageUrl", buildSafeImageUrl(request, medicine.get("imagePath")));
                medicine.remove("imagePath");
                pharmacyResults = medicineDAO.getPharmaciesByMedicineId(medicineId.intValue(), userLat, userLon);
                prioritizeSelectedPharmacy(pharmacyResults, request.getParameter("pharmacyEmail"));
            }
        }

        if (medicine == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
        }

        request.setAttribute("medicine", medicine);
        request.setAttribute("pharmacyResults", pharmacyResults);
        request.setAttribute("relatedMedicines", new ArrayList<Object>());

        RequestDispatcher dispatcher = request.getRequestDispatcher("/medicine_details.jsp");
        dispatcher.forward(request, response);
    }

    /** Builds a browser URL only for supported relative paths in the medicine image directory. */
    private String buildSafeImageUrl(HttpServletRequest request, Object storedPath) {
        if (!(storedPath instanceof String)) {
            return null;
        }

        String imagePath = (String) storedPath;
        if (imagePath.isEmpty() || imagePath.length() > 500
                || !imagePath.startsWith("images/medicines/")
                || imagePath.indexOf('\\') >= 0 || imagePath.indexOf(':') >= 0
                || imagePath.indexOf('?') >= 0 || imagePath.indexOf('#') >= 0
                || imagePath.indexOf('%') >= 0) {
            return null;
        }

        String[] segments = imagePath.split("/", -1);
        if (segments.length < 3 || !"images".equals(segments[0]) || !"medicines".equals(segments[1])) {
            return null;
        }
        for (int index = 2; index < segments.length; index++) {
            String segment = segments[index];
            if (segment.isEmpty() || ".".equals(segment) || "..".equals(segment)
                    || segment.contains("..") || !segment.matches("[A-Za-z0-9._-]+")) {
                return null;
            }
        }

        String fileName = segments[segments.length - 1];
        int extensionStart = fileName.lastIndexOf('.');
        if (extensionStart <= 0) {
            return null;
        }
        String extension = fileName.substring(extensionStart + 1).toLowerCase(Locale.ROOT);
        if (!"jpg".equals(extension) && !"jpeg".equals(extension)
                && !"png".equals(extension) && !"webp".equals(extension)) {
            return null;
        }

        return request.getContextPath() + "/" + imagePath;
    }

    private void handleAddToCart(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session) throws IOException {

        String cartMedicineId = defaultIfBlank(request.getParameter("id"), "0");
        String cartMedicineName = defaultIfBlank(request.getParameter("name"), "Medicine");
        String cartPrice = sanitizePrice(request.getParameter("price"));
        String cartPharmacyName = defaultIfBlank(request.getParameter("pharmacyName"), "Partner Pharmacy");
        String cartPharmacyEmail = normalize(request.getParameter("pharmacyEmail"));
        String cartStripInfo = normalize(request.getParameter("stripInfo"));
        String cartTabletsPerStrip = sanitizePositiveInteger(request.getParameter("tabletsPerStrip"), "10");
        String cartAvailable = normalize(request.getParameter("available"));
        Object userEmail = session.getAttribute("userEmail");
        String currentUserEmail = userEmail == null ? "" : normalize(String.valueOf(userEmail));
        int cartQuantity = parseQuantity(request.getParameter("quantity"));

        if (cartStripInfo.isEmpty()) {
            cartStripInfo = "1 strip = 10 tablets";
        }
        if (cartTabletsPerStrip.isEmpty()) {
            cartTabletsPerStrip = "10";
        }

        String redirectUrl = buildRedirectUrl(cartMedicineId, cartPharmacyEmail);
        String cartMessage;
        String cartMessageKey;

        if (!"true".equalsIgnoreCase(cartAvailable)) {
            cartMessage = "This medicine is currently out of stock at the selected pharmacy.";
            cartMessageKey = "cartError";
            response.sendRedirect(redirectUrl + "&" + cartMessageKey + "=" + encode(cartMessage));
            return;
        }

        List<Map<String, String>> cart = new ArrayList<Map<String, String>>();
        try {
            cart = cartDAO.getCartByUser(currentUserEmail);
        } catch (Exception ignore) {
            Object existingCart = session.getAttribute("cart");
            if (existingCart instanceof List<?>) {
                cart = (List<Map<String, String>>) existingCart;
            }
        }

        if (!cart.isEmpty()) {
            String existingPharmacyKey = normalize(cart.get(0).get("pharmacyEmail"));
            if (existingPharmacyKey.isEmpty()) {
                existingPharmacyKey = normalize(cart.get(0).get("pharmacyName"));
            }

            String currentPharmacyKey = cartPharmacyEmail.isEmpty() ? cartPharmacyName : cartPharmacyEmail;
            if (!existingPharmacyKey.isEmpty()
                    && !currentPharmacyKey.isEmpty()
                    && !existingPharmacyKey.equalsIgnoreCase(currentPharmacyKey)) {
                cartMessage = "Cart contains items from another pharmacy. Clear cart to continue.";
                cartMessageKey = "cartError";
                response.sendRedirect(redirectUrl + "&" + cartMessageKey + "=" + encode(cartMessage));
                return;
            }
        }

        boolean updated = false;
        for (Map<String, String> cartItem : cart) {
            String existingItemPharmacyKey = normalize(cartItem.get("pharmacyEmail"));
            if (existingItemPharmacyKey.isEmpty()) {
                existingItemPharmacyKey = normalize(cartItem.get("pharmacyName"));
            }

            String currentItemPharmacyKey = cartPharmacyEmail.isEmpty() ? cartPharmacyName : cartPharmacyEmail;
            if (cartMedicineId.equalsIgnoreCase(normalize(cartItem.get("id")))
                    && currentItemPharmacyKey.equalsIgnoreCase(existingItemPharmacyKey)) {
                int existingQuantity = parseQuantity(cartItem.get("quantity"));
                cartItem.put("quantity", String.valueOf(existingQuantity + cartQuantity));
                cartItem.put("price", cartPrice);
                cartItem.put("stripInfo", cartStripInfo);
                cartItem.put("tabletsPerStrip", cartTabletsPerStrip);
                cartItem.put("pharmacyEmail", cartPharmacyEmail);
                updated = true;
                break;
            }
        }

        if (!updated) {
            Map<String, String> cartItem = new LinkedHashMap<String, String>();
            cartItem.put("id", cartMedicineId);
            cartItem.put("name", cartMedicineName);
            cartItem.put("price", cartPrice);
            cartItem.put("quantity", String.valueOf(cartQuantity));
            cartItem.put("pharmacyName", cartPharmacyName);
            cartItem.put("pharmacyEmail", cartPharmacyEmail);
            cartItem.put("stripInfo", cartStripInfo);
            cartItem.put("tabletsPerStrip", cartTabletsPerStrip);
            cart.add(cartItem);
        }

        try {
            cartDAO.saveCart(currentUserEmail, cart);
            session.setAttribute("cart", cart);
            cartMessage = updated ? "Cart quantity updated successfully." : "Medicine added to cart.";
            cartMessageKey = "cartMessage";
        } catch (Exception ex) {
            cartMessage = "Failed to save cart in database: " + ex.getMessage();
            cartMessageKey = "cartError";
        }

        response.sendRedirect(redirectUrl + "&" + cartMessageKey + "=" + encode(cartMessage));
    }

    /** Validates a guest's selected listing and stores pending context before login. */
    private void handleGuestAddToCart(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        Integer medicineId = parsePositiveId(request.getParameter("id"));
        if (medicineId == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "A valid positive medicine ID is required.");
            return;
        }

        List<Map<String, Object>> pharmacyListings;
        try {
            pharmacyListings = medicineDAO.getPharmaciesByMedicineId(medicineId.intValue(), null, null);
        } catch (RuntimeException ex) {
            getServletContext().log("Failed to verify guest medicine listing.", ex);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to verify the selected medicine listing right now.");
            return;
        }

        Map<String, Object> matchedListing = findListingByMedicineId(pharmacyListings, medicineId.intValue());
        if (matchedListing == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Medicine listing not found.");
            return;
        }

        Object storedEmail = matchedListing.get("email");
        String actualPharmacyEmail = storedEmail == null ? "" : normalize(String.valueOf(storedEmail));
        if (actualPharmacyEmail.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Selected medicine listing does not have a verified pharmacy owner.");
            return;
        }

        String submittedPharmacyEmail = normalize(request.getParameter("pharmacyEmail"));
        if (!submittedPharmacyEmail.isEmpty() && !actualPharmacyEmail.equalsIgnoreCase(submittedPharmacyEmail)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Pharmacy ownership could not be verified for this medicine listing.");
            return;
        }

        HttpSession guestSession = request.getSession(true);
        guestSession.setAttribute(SESSION_PENDING_MEDICINE_ID, medicineId);
        guestSession.setAttribute(SESSION_PENDING_PHARMACY_EMAIL, actualPharmacyEmail);
        response.sendRedirect("login.jsp");
    }

    private Map<String, Object> findListingByMedicineId(
            List<Map<String, Object>> pharmacyListings,
            int medicineId) {

        if (pharmacyListings == null) {
            return null;
        }

        for (Map<String, Object> listing : pharmacyListings) {
            Object rawId = listing.get("medicineId");
            if (rawId instanceof Number && ((Number) rawId).intValue() == medicineId) {
                return listing;
            }
            if (rawId != null && String.valueOf(medicineId).equals(normalize(String.valueOf(rawId)))) {
                return listing;
            }
        }
        return null;
    }

    private boolean isUserLoggedIn(HttpSession session) {
        return session != null && "USER".equals(session.getAttribute("role"));
    }

    private boolean isAuthenticatedSession(HttpSession session) {
        return session != null
                && (session.getAttribute("role") != null || session.getAttribute("userEmail") != null);
    }

    private void prioritizeSelectedPharmacy(
            List<Map<String, Object>> pharmacyResults,
            String selectedPharmacyEmail) {

        String safeEmail = normalize(selectedPharmacyEmail);
        if (safeEmail.isEmpty()) {
            return;
        }

        for (int index = 0; index < pharmacyResults.size(); index++) {
            Map<String, Object> pharmacy = pharmacyResults.get(index);
            Object email = pharmacy.get("email");
            if (email != null && safeEmail.equalsIgnoreCase(String.valueOf(email).trim())) {
                if (index > 0) {
                    pharmacyResults.remove(index);
                    pharmacyResults.add(0, pharmacy);
                }
                return;
            }
        }
    }

    private String buildRedirectUrl(String medicineId, String pharmacyEmail) {
        StringBuilder redirectUrl = new StringBuilder("MedicineDetailsServlet?id=");
        redirectUrl.append(encode(medicineId));

        if (!normalize(pharmacyEmail).isEmpty()) {
            redirectUrl.append("&pharmacyEmail=").append(encode(pharmacyEmail));
        }

        return redirectUrl.toString();
    }

    private String encode(String value) {
        return URLEncoder.encode(normalize(value), StandardCharsets.UTF_8);
    }

    private String defaultIfBlank(String value, String fallback) {
        String normalized = normalize(value);
        return normalized.isEmpty() ? fallback : normalized;
    }

    private String sanitizePrice(String value) {
        String normalized = normalize(value);
        if (normalized.isEmpty()) {
            return "0";
        }

        try {
            double parsed = Double.parseDouble(normalized);
            return parsed < 0 ? "0" : normalized;
        } catch (Exception e) {
            return "0";
        }
    }

    private String sanitizePositiveInteger(String value, String fallback) {
        String normalized = normalize(value);
        if (normalized.isEmpty()) {
            return fallback;
        }

        try {
            return Integer.parseInt(normalized) > 0 ? normalized : fallback;
        } catch (Exception e) {
            return fallback;
        }
    }

    private Integer parseId(String value) {
        try {
            return Integer.valueOf(normalize(value));
        } catch (Exception e) {
            return null;
        }
    }

    private Integer parsePositiveId(String value) {
        String normalized = normalize(value);
        if (!normalized.matches("[1-9][0-9]*")) {
            return null;
        }

        try {
            int parsed = Integer.parseInt(normalized);
            return parsed > 0 ? Integer.valueOf(parsed) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private Double resolveCoordinate(HttpServletRequest request, String parameterName, String sessionAttribute) {
        String value = normalize(request.getParameter(parameterName));
        if (value.isEmpty()) {
            HttpSession session = request.getSession(false);
            Object sessionValue = session == null ? null : session.getAttribute(sessionAttribute);
            if (sessionValue != null) {
                value = normalize(String.valueOf(sessionValue));
            }
        }

        if (value.isEmpty()) {
            return null;
        }

        try {
            Double parsed = Double.valueOf(value);
            return Double.isFinite(parsed.doubleValue()) ? parsed : null;
        } catch (Exception e) {
            return null;
        }
    }

    private boolean isValidCoordinatePair(Double lat, Double lon) {
        if (lat == null || lon == null) {
            return false;
        }
        double latValue = lat.doubleValue();
        double lonValue = lon.doubleValue();
        return Double.isFinite(latValue) && Double.isFinite(lonValue)
                && latValue >= -90.0 && latValue <= 90.0
                && lonValue >= -180.0 && lonValue <= 180.0;
    }

    private int parseQuantity(String value) {
        try {
            int quantity = Integer.parseInt(normalize(value));
            return quantity < 1 ? 1 : quantity;
        } catch (Exception e) {
            return 1;
        }
    }

    private String normalize(String value) {
        return value == null ? "" : value.trim();
    }
}
