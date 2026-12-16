package com.medifinder.servlet;

import com.medifinder.dao.MedicineCatalogDAO;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class AdminMedicineCatalogServlet extends HttpServlet {

    private static final String CSRF_SESSION_KEY = "adminCatalogCsrfToken";
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    private static final int TEXT_FIELD_MAX_LENGTH = 10000;

    private final MedicineCatalogDAO medicineCatalogDAO = new MedicineCatalogDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setNoCacheHeaders(response);
        HttpSession session = requireAdminSession(request, response);
        if (session == null) {
            return;
        }

        try {
            request.setAttribute("csrfToken", getCsrfToken(session));
            String action = trim(request.getParameter("action"));
            if (action.isEmpty() || "list".equals(action)) {
                showMedicineList(request, response);
            } else if ("new".equals(action)) {
                request.setAttribute("formMode", "create");
                request.setAttribute("medicine", emptyMedicineForm());
                forward(request, response, "/WEB-INF/admin/admin_catalog_form.jsp");
            } else if ("edit".equals(action)) {
                showEditForm(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown catalogue action.");
            }
        } catch (RuntimeException e) {
            getServletContext().log("Unexpected error while handling a medicine catalogue GET request.", e);
            if (!response.isCommitted()) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                        "The medicine catalogue request could not be completed.");
            }
        }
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

        try {
            String action = trim(request.getParameter("action"));
            if ("create".equals(action)) {
                createMedicine(request, response, session);
            } else if ("update".equals(action)) {
                updateMedicine(request, response, session);
            } else if ("set-active".equals(action)) {
                changeMedicineStatus(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown catalogue action.");
            }
        } catch (RuntimeException e) {
            getServletContext().log("Unexpected error while handling a medicine catalogue POST request.", e);
            if (!response.isCommitted()) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                        "The medicine catalogue request could not be completed.");
            }
        }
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

    private void showMedicineList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("medicines", medicineCatalogDAO.getAllMedicinesForAdmin());
        } catch (RuntimeException e) {
            getServletContext().log("Unable to load the medicine catalogue for administration.", e);
            request.setAttribute("medicines", new ArrayList<Map<String, Object>>());
            request.setAttribute("errorMessage", "The medicine catalogue could not be loaded.");
        }
        request.setAttribute("status", request.getParameter("status"));
        forward(request, response, "/WEB-INF/admin/admin_catalog.jsp");
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer catalogId = parseCatalogId(request.getParameter("catalogId"));
        if (catalogId == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid catalogId is required.");
            return;
        }

        try {
            Map<String, Object> medicine = medicineCatalogDAO.getMedicineByCatalogId(catalogId.intValue());
            if (medicine == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Catalogue medicine not found.");
                return;
            }
            request.setAttribute("formMode", "update");
            request.setAttribute("catalogId", catalogId);
            request.setAttribute("medicine", medicine);
            forward(request, response, "/WEB-INF/admin/admin_catalog_form.jsp");
        } catch (RuntimeException e) {
            getServletContext().log("Unable to load the medicine catalogue entry for editing.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The medicine could not be loaded for editing.");
        }
    }

    private void createMedicine(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws ServletException, IOException {
        List<String> validationErrors = new ArrayList<String>();
        Map<String, Object> medicine = validatedMedicine(request, validationErrors);
        if (!validationErrors.isEmpty()) {
            forwardWithValidationErrors(request, response, session, "create", null, validationErrors);
            return;
        }

        // New catalogue entries always begin active; the form cannot override this.
        medicine.put("is_active", Boolean.TRUE);
        try {
            int catalogId = medicineCatalogDAO.addMedicine(medicine);
            redirectWithStatus(request, response, "created", catalogId);
        } catch (RuntimeException e) {
            getServletContext().log("Unable to create a medicine catalogue entry.", e);
            request.setAttribute("errorMessage", "The medicine could not be saved. Please try again.");
            forwardWithFormValues(request, response, session, "create", null);
        }
    }

    private void updateMedicine(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws ServletException, IOException {
        Integer catalogId = parseCatalogId(request.getParameter("catalogId"));
        if (catalogId == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid catalogId is required.");
            return;
        }

        List<String> validationErrors = new ArrayList<String>();
        Map<String, Object> medicine = validatedMedicine(request, validationErrors);
        if (!validationErrors.isEmpty()) {
            forwardWithValidationErrors(request, response, session, "update", catalogId, validationErrors);
            return;
        }

        // is_active is intentionally omitted so the DAO preserves the current value.
        try {
            if (!medicineCatalogDAO.updateMedicine(catalogId.intValue(), medicine)) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Catalogue medicine not found.");
                return;
            }
            redirectWithStatus(request, response, "updated", catalogId.intValue());
        } catch (RuntimeException e) {
            getServletContext().log("Unable to update a medicine catalogue entry.", e);
            request.setAttribute("errorMessage", "The medicine could not be saved. Please try again.");
            forwardWithFormValues(request, response, session, "update", catalogId);
        }
    }

    private void changeMedicineStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        Integer catalogId = parseCatalogId(request.getParameter("catalogId"));
        if (catalogId == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid catalogId is required.");
            return;
        }

        String activeValue = trim(request.getParameter("active"));
        if (!"true".equalsIgnoreCase(activeValue) && !"false".equalsIgnoreCase(activeValue)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Active must be true or false.");
            return;
        }

        boolean active = Boolean.parseBoolean(activeValue);
        try {
            if (!medicineCatalogDAO.setMedicineActive(catalogId.intValue(), active)) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Catalogue medicine not found.");
                return;
            }
            redirectWithStatus(request, response, active ? "activated" : "deactivated", catalogId.intValue());
        } catch (RuntimeException e) {
            getServletContext().log("Unable to change medicine catalogue status.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The medicine status could not be changed.");
        }
    }

    private Map<String, Object> validatedMedicine(HttpServletRequest request, List<String> errors) {
        Map<String, Object> medicine = new HashMap<String, Object>();
        addTextField(request, medicine, errors, "medicine_name", "Medicine name", 150, true);
        addTextField(request, medicine, errors, "generic_name", "Generic name", 150, false);
        addTextField(request, medicine, errors, "brand_name", "Brand name", 150, false);
        addTextField(request, medicine, errors, "manufacturer", "Manufacturer", 150, false);
        addTextField(request, medicine, errors, "category", "Category", 100, false);
        addTextField(request, medicine, errors, "composition", "Composition", TEXT_FIELD_MAX_LENGTH, false);
        addTextField(request, medicine, errors, "strength", "Strength", 100, false);
        addTextField(request, medicine, errors, "dosage_form", "Dosage form", 80, false);
        addTextField(request, medicine, errors, "package_description", "Package description", 150, false);
        addUnitsPerPack(request, medicine, errors);
        addTextField(request, medicine, errors, "unit_label", "Unit label", 40, false);
        addImagePath(request, medicine, errors);
        addTextField(request, medicine, errors, "description", "Description", TEXT_FIELD_MAX_LENGTH, false);
        addTextField(request, medicine, errors, "key_benefits", "Key benefits", TEXT_FIELD_MAX_LENGTH, false);
        addTextField(request, medicine, errors, "directions_for_use", "Directions for use", TEXT_FIELD_MAX_LENGTH, false);
        addTextField(request, medicine, errors, "safety_information", "Safety information", TEXT_FIELD_MAX_LENGTH, false);
        addPrescriptionRequired(request, medicine, errors);
        return medicine;
    }

    private void addTextField(HttpServletRequest request, Map<String, Object> medicine, List<String> errors,
            String field, String label, int maxLength, boolean required) {
        String value = trim(request.getParameter(field));
        if (required && value.isEmpty()) {
            errors.add(label + " is required.");
        }
        if (value.length() > maxLength) {
            errors.add(label + " must be no more than " + maxLength + " characters.");
        }
        medicine.put(field, value.isEmpty() ? null : value);
    }

    private void addUnitsPerPack(HttpServletRequest request, Map<String, Object> medicine, List<String> errors) {
        String value = trim(request.getParameter("units_per_pack"));
        if (value.isEmpty()) {
            medicine.put("units_per_pack", null);
            return;
        }
        try {
            int units = Integer.parseInt(value);
            if (units <= 0) {
                errors.add("Units per pack must be a positive integer.");
            } else {
                medicine.put("units_per_pack", Integer.valueOf(units));
            }
        } catch (NumberFormatException e) {
            errors.add("Units per pack must be a positive integer.");
        }
    }

    private void addImagePath(HttpServletRequest request, Map<String, Object> medicine, List<String> errors) {
        String path = trim(request.getParameter("image_path"));
        if (path.isEmpty()) {
            medicine.put("image_path", null);
            return;
        }
        if (path.length() > 500) {
            errors.add("Image path must be no more than 500 characters.");
        }
        if (!isAllowedMedicineImagePath(path)) {
            errors.add("Image path must be a project-relative path under images/medicines/.");
        }
        medicine.put("image_path", path);
    }

    private boolean isAllowedMedicineImagePath(String path) {
        if (!path.startsWith("images/medicines/") || path.startsWith("/")
                || path.indexOf('\\') >= 0 || path.indexOf(':') >= 0 || path.indexOf('?') >= 0
                || path.indexOf('#') >= 0 || path.indexOf('%') >= 0) {
            return false;
        }

        String[] segments = path.split("/", -1);
        if (segments.length < 3 || !"images".equals(segments[0]) || !"medicines".equals(segments[1])) {
            return false;
        }
        for (int i = 2; i < segments.length; i++) {
            String segment = segments[i];
            if (segment.isEmpty() || ".".equals(segment) || "..".equals(segment)) {
                return false;
            }
        }

        String fileName = segments[segments.length - 1];
        int extensionStart = fileName.lastIndexOf('.');
        if (extensionStart < 0) {
            return false;
        }
        String extension = fileName.substring(extensionStart + 1).toLowerCase(Locale.ROOT);
        return "jpg".equals(extension) || "jpeg".equals(extension)
                || "png".equals(extension) || "webp".equals(extension);
    }

    private void addPrescriptionRequired(HttpServletRequest request, Map<String, Object> medicine,
            List<String> errors) {
        String value = trim(request.getParameter("prescription_required"));
        if (value.isEmpty()) {
            medicine.put("prescription_required", null);
        } else if ("true".equalsIgnoreCase(value) || "false".equalsIgnoreCase(value)) {
            medicine.put("prescription_required", Boolean.valueOf(Boolean.parseBoolean(value)));
        } else {
            errors.add("Prescription required must be true, false, or blank.");
            medicine.put("prescription_required", null);
        }
    }

    private void forwardWithValidationErrors(HttpServletRequest request, HttpServletResponse response,
            HttpSession session, String formMode, Integer catalogId, List<String> errors)
            throws ServletException, IOException {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        request.setAttribute("validationErrors", errors);
        request.setAttribute("errorMessage", "Please correct the form fields and try again.");
        forwardWithFormValues(request, response, session, formMode, catalogId);
    }

    private void forwardWithFormValues(HttpServletRequest request, HttpServletResponse response,
            HttpSession session, String formMode, Integer catalogId) throws ServletException, IOException {
        request.setAttribute("formMode", formMode);
        request.setAttribute("catalogId", catalogId);
        request.setAttribute("medicine", submittedMedicineForm(request));
        request.setAttribute("csrfToken", getCsrfToken(session));
        forward(request, response, "/WEB-INF/admin/admin_catalog_form.jsp");
    }

    private Map<String, Object> submittedMedicineForm(HttpServletRequest request) {
        Map<String, Object> values = new HashMap<String, Object>();
        String[] fields = {
            "medicine_name", "generic_name", "brand_name", "manufacturer", "category", "composition",
            "strength", "dosage_form", "package_description", "units_per_pack", "unit_label", "image_path",
            "description", "key_benefits", "directions_for_use", "safety_information", "prescription_required"
        };
        for (String field : fields) {
            String value = request.getParameter(field);
            values.put(field, value == null ? "" : value);
        }
        return values;
    }

    private Map<String, Object> emptyMedicineForm() {
        Map<String, Object> medicine = new HashMap<String, Object>();
        String[] fields = {
            "medicine_name", "generic_name", "brand_name", "manufacturer", "category", "composition",
            "strength", "dosage_form", "package_description", "units_per_pack", "unit_label", "image_path",
            "description", "key_benefits", "directions_for_use", "safety_information", "prescription_required"
        };
        for (String field : fields) {
            medicine.put(field, "");
        }
        return medicine;
    }

    private Integer parseCatalogId(String value) {
        try {
            int catalogId = Integer.parseInt(trim(value));
            return catalogId > 0 ? Integer.valueOf(catalogId) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private String getCsrfToken(HttpSession session) {
        synchronized (session) {
            Object existing = session.getAttribute(CSRF_SESSION_KEY);
            if (existing instanceof String && !((String) existing).isEmpty()) {
                return (String) existing;
            }

            byte[] randomBytes = new byte[32];
            synchronized (SECURE_RANDOM) {
                SECURE_RANDOM.nextBytes(randomBytes);
            }
            String token = Base64.getUrlEncoder().withoutPadding().encodeToString(randomBytes);
            session.setAttribute(CSRF_SESSION_KEY, token);
            return token;
        }
    }

    private boolean hasValidCsrfToken(HttpServletRequest request, HttpSession session) {
        Object savedToken = session.getAttribute(CSRF_SESSION_KEY);
        String submittedToken = request.getParameter("_csrf");
        if (!(savedToken instanceof String) || submittedToken == null) {
            return false;
        }
        byte[] expected = ((String) savedToken).getBytes(StandardCharsets.UTF_8);
        byte[] provided = submittedToken.getBytes(StandardCharsets.UTF_8);
        return MessageDigest.isEqual(expected, provided);
    }

    private void redirectWithStatus(HttpServletRequest request, HttpServletResponse response,
            String status, int catalogId) throws IOException {
        response.sendRedirect(request.getContextPath() + "/admin/catalogue?status=" + status
                + "&catalogId=" + catalogId);
    }

    private void setNoCacheHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0L);
    }

    private void forward(HttpServletRequest request, HttpServletResponse response, String path)
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher(path);
        dispatcher.forward(request, response);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
