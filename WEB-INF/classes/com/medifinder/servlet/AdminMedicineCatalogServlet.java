package com.medifinder.servlet;

import com.medifinder.dao.MedicineCatalogDAO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import java.util.UUID;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

public class AdminMedicineCatalogServlet extends HttpServlet {

    private static final String CSRF_SESSION_KEY = "adminCatalogCsrfToken";
    private static final String MEDICINE_IMAGE_PART = "medicineImage";
    private static final long MAX_IMAGE_SIZE = 5L * 1024L * 1024L;
    private static final int MAX_IMAGE_DIMENSION = 8000;
    private static final long MAX_IMAGE_PIXELS = 20000000L;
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
        try {
            if (!hasValidCsrfToken(request, session)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid security token.");
                return;
            }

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
        } catch (IllegalStateException e) {
            getServletContext().log("A medicine catalogue multipart request exceeded its configured size limit.", e);
            if (!response.isCommitted()) {
                response.sendError(HttpServletResponse.SC_REQUEST_ENTITY_TOO_LARGE,
                        "The image must be 5 MB or smaller and the complete request must be under 6 MB.");
            }
        } catch (ServletException e) {
            getServletContext().log("Unable to parse a medicine catalogue multipart request.", e);
            if (!response.isCommitted()) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                        "The upload request could not be processed. Please try again.");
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
        List<Map<String, Object>> medicines;
        List<String> categories = new ArrayList<String>();
        try {
            medicines = medicineCatalogDAO.getAllMedicinesForAdmin();
            Map<String, String> distinctCategories = new TreeMap<String, String>(String.CASE_INSENSITIVE_ORDER);
            String contextPath = request.getContextPath();

            for (Map<String, Object> medicine : medicines) {
                Object storedImagePath = medicine.get("image_path");
                String imagePath = storedImagePath instanceof String ? (String) storedImagePath : null;
                String imageUrl = isSafeExistingImagePath(imagePath)
                        ? contextPath + "/" + imagePath
                        : null;
                medicine.put("image_url", imageUrl);

                Object categoryValue = medicine.get("category");
                if (categoryValue instanceof String) {
                    String category = ((String) categoryValue).trim();
                    if (!category.isEmpty() && !distinctCategories.containsKey(category)) {
                        distinctCategories.put(category, category);
                    }
                }
            }
            categories.addAll(distinctCategories.values());
        } catch (RuntimeException e) {
            getServletContext().log("Unable to load the medicine catalogue for administration.", e);
            medicines = new ArrayList<Map<String, Object>>();
            categories = new ArrayList<String>();
            request.setAttribute("errorMessage", "The medicine catalogue could not be loaded.");
        }
        request.setAttribute("medicines", medicines);
        request.setAttribute("categories", categories);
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
        medicine.put("image_path", null);

        UploadedImage uploadedImage;
        try {
            uploadedImage = readUploadedImage(request);
        } catch (ImageUploadException e) {
            validationErrors.add(e.getMessage());
            forwardWithValidationErrors(request, response, session, "create", null, validationErrors, null);
            return;
        } catch (IOException | ServletException e) {
            getServletContext().log("Unable to receive the medicine image upload.", e);
            request.setAttribute("errorMessage", "The image upload could not be processed. Please try again.");
            forwardWithFormValues(request, response, session, "create", null, null);
            return;
        }

        if (!validationErrors.isEmpty()) {
            forwardWithValidationErrors(request, response, session, "create", null, validationErrors, null);
            return;
        }

        // New catalogue entries always begin active; the form cannot override this.
        medicine.put("is_active", Boolean.TRUE);
        Path savedImage = null;
        try {
            if (uploadedImage != null) {
                savedImage = saveUploadedImage(uploadedImage);
                medicine.put("image_path", relativeImagePath(savedImage));
            }
        } catch (IOException e) {
            deleteNewImage(savedImage);
            getServletContext().log("Unable to store the medicine image.", e);
            request.setAttribute("errorMessage", "Image storage is unavailable. Please try again later.");
            forwardWithFormValues(request, response, session, "create", null, null);
            return;
        }

        int catalogId;
        try {
            catalogId = medicineCatalogDAO.addMedicine(medicine);
        } catch (RuntimeException e) {
            deleteNewImage(savedImage);
            getServletContext().log("Unable to create a medicine catalogue entry.", e);
            request.setAttribute("errorMessage", "The medicine could not be saved. Please try again.");
            forwardWithFormValues(request, response, session, "create", null, null);
            return;
        }
        redirectWithStatus(request, response, "created", catalogId);
    }

    private void updateMedicine(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws ServletException, IOException {
        Integer catalogId = parseCatalogId(request.getParameter("catalogId"));
        if (catalogId == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid catalogId is required.");
            return;
        }

        Map<String, Object> existingMedicine;
        try {
            existingMedicine = medicineCatalogDAO.getMedicineByCatalogId(catalogId.intValue());
        } catch (RuntimeException e) {
            getServletContext().log("Unable to load the medicine catalogue entry before updating it.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "The medicine could not be loaded for editing.");
            return;
        }
        if (existingMedicine == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Catalogue medicine not found.");
            return;
        }
        String existingImagePath = (String) existingMedicine.get("image_path");

        List<String> validationErrors = new ArrayList<String>();
        Map<String, Object> medicine = validatedMedicine(request, validationErrors);
        medicine.put("image_path", existingImagePath);

        UploadedImage uploadedImage;
        try {
            uploadedImage = readUploadedImage(request);
        } catch (ImageUploadException e) {
            validationErrors.add(e.getMessage());
            forwardWithValidationErrors(request, response, session, "update", catalogId, validationErrors,
                    existingImagePath);
            return;
        } catch (IOException | ServletException e) {
            getServletContext().log("Unable to receive the replacement medicine image.", e);
            request.setAttribute("errorMessage", "The image upload could not be processed. Please try again.");
            forwardWithFormValues(request, response, session, "update", catalogId, existingImagePath);
            return;
        }

        if (!validationErrors.isEmpty()) {
            forwardWithValidationErrors(request, response, session, "update", catalogId, validationErrors,
                    existingImagePath);
            return;
        }

        // is_active is intentionally omitted so the DAO preserves the current value.
        Path savedImage = null;
        try {
            if (uploadedImage != null) {
                savedImage = saveUploadedImage(uploadedImage);
                medicine.put("image_path", relativeImagePath(savedImage));
            }
        } catch (IOException e) {
            deleteNewImage(savedImage);
            getServletContext().log("Unable to store the replacement medicine image.", e);
            request.setAttribute("errorMessage", "Image storage is unavailable. Please try again later.");
            forwardWithFormValues(request, response, session, "update", catalogId, existingImagePath);
            return;
        }

        boolean updated;
        try {
            updated = medicineCatalogDAO.updateMedicine(catalogId.intValue(), medicine);
        } catch (RuntimeException e) {
            deleteNewImage(savedImage);
            getServletContext().log("Unable to update a medicine catalogue entry.", e);
            request.setAttribute("errorMessage", "The medicine could not be saved. Please try again.");
            forwardWithFormValues(request, response, session, "update", catalogId, existingImagePath);
            return;
        }
        if (!updated) {
            deleteNewImage(savedImage);
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Catalogue medicine not found.");
            return;
        }
        redirectWithStatus(request, response, "updated", catalogId.intValue());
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
        // Image paths are assigned only from the database or a validated upload.
        medicine.put("image_path", null);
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

    /** Reads and validates the optional multipart image without using its submitted name or MIME type. */
    private UploadedImage readUploadedImage(HttpServletRequest request)
            throws IOException, ServletException, ImageUploadException {
        String contentType = request.getContentType();
        if (contentType == null || !contentType.toLowerCase(Locale.ROOT).startsWith("multipart/form-data")) {
            return null;
        }

        Part imagePart = request.getPart(MEDICINE_IMAGE_PART);
        if (imagePart == null) {
            return null;
        }

        try {
            long reportedSize = imagePart.getSize();
            if (reportedSize == 0L) {
                String submittedFileName = imagePart.getSubmittedFileName();
                if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
                    return null;
                }
                throw new ImageUploadException("The selected image file is empty.");
            }
            if (reportedSize > MAX_IMAGE_SIZE) {
                throw new ImageUploadException("The image must be 5 MB or smaller.");
            }

            byte[] imageBytes = readPartBytes(imagePart.getInputStream());
            if (imageBytes.length == 0) {
                throw new ImageUploadException("The selected image file is empty.");
            }
            if (imageBytes.length > MAX_IMAGE_SIZE) {
                throw new ImageUploadException("The image must be 5 MB or smaller.");
            }
            UploadedImage validatedImage = validateImageContent(imageBytes);
            validateSubmittedExtension(imagePart.getSubmittedFileName(), validatedImage.extension);
            return validatedImage;
        } finally {
            try {
                imagePart.delete();
            } catch (IOException e) {
                getServletContext().log("Unable to remove the temporary multipart image part.", e);
            } catch (SecurityException e) {
                getServletContext().log("Unable to remove the temporary multipart image part.", e);
            }
        }
    }

    private byte[] readPartBytes(InputStream input) throws IOException, ImageUploadException {
        try (InputStream source = input; ByteArrayOutputStream target = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[8192];
            int total = 0;
            int count;
            while ((count = source.read(buffer)) != -1) {
                total += count;
                if (total > MAX_IMAGE_SIZE) {
                    throw new ImageUploadException("The image must be 5 MB or smaller.");
                }
                target.write(buffer, 0, count);
            }
            return target.toByteArray();
        }
    }

    private UploadedImage validateImageContent(byte[] bytes) throws ImageUploadException {
        if (hasBytes(bytes, new int[] {0xFF, 0xD8, 0xFF})) {
            validateDecodedImage(bytes, "JPEG");
            return new UploadedImage(bytes, ".jpg");
        }
        if (hasBytes(bytes, new int[] {0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A})) {
            validateDecodedImage(bytes, "PNG");
            return new UploadedImage(bytes, ".png");
        }
        if (isValidWebpContainer(bytes)) {
            return new UploadedImage(bytes, ".webp");
        }
        throw new ImageUploadException("Choose a valid JPEG, PNG, or WEBP image.");
    }

    /** Checks the claimed suffix against the verified format; it is never used to name the stored file. */
    private void validateSubmittedExtension(String submittedFileName, String detectedExtension)
            throws ImageUploadException {
        if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
            throw new ImageUploadException("Choose a file with a .jpg, .jpeg, .png, or .webp extension.");
        }

        int lastSeparator = Math.max(submittedFileName.lastIndexOf('/'), submittedFileName.lastIndexOf('\\'));
        int extensionSeparator = submittedFileName.lastIndexOf('.');
        if (extensionSeparator <= lastSeparator || extensionSeparator == submittedFileName.length() - 1) {
            throw new ImageUploadException("Choose a file with a .jpg, .jpeg, .png, or .webp extension.");
        }

        String submittedExtension = submittedFileName.substring(extensionSeparator + 1).toLowerCase(Locale.ROOT);
        boolean matchesDetectedType = (".jpg".equals(detectedExtension)
                && ("jpg".equals(submittedExtension) || "jpeg".equals(submittedExtension)))
                || (".png".equals(detectedExtension) && "png".equals(submittedExtension))
                || (".webp".equals(detectedExtension) && "webp".equals(submittedExtension));
        if (!matchesDetectedType) {
            throw new ImageUploadException("File extension must match a valid JPEG, PNG, or WEBP image.");
        }
    }

    /** Uses the JDK image reader to validate JPEG/PNG data and checks dimensions before decoding. */
    private void validateDecodedImage(byte[] bytes, String expectedFormat) throws ImageUploadException {
        ImageReader imageReader = null;
        try (ImageInputStream imageInput = ImageIO.createImageInputStream(new ByteArrayInputStream(bytes))) {
            if (imageInput == null) {
                throw new ImageUploadException("The selected image content is invalid.");
            }
            Iterator<ImageReader> readers = ImageIO.getImageReaders(imageInput);
            if (!readers.hasNext()) {
                throw new ImageUploadException("The selected image content is invalid.");
            }

            imageReader = readers.next();
            imageReader.setInput(imageInput, true, true);
            if (!expectedFormat.equalsIgnoreCase(imageReader.getFormatName())) {
                throw new ImageUploadException("The selected image content is invalid.");
            }

            int width = imageReader.getWidth(0);
            int height = imageReader.getHeight(0);
            validateImageDimensions(width, height);
            BufferedImage decodedImage = imageReader.read(0);
            if (decodedImage == null) {
                throw new ImageUploadException("The selected image content is invalid.");
            }
            decodedImage.flush();
        } catch (ImageUploadException e) {
            throw e;
        } catch (IOException | RuntimeException e) {
            throw new ImageUploadException("The selected image content is invalid.", e);
        } finally {
            if (imageReader != null) {
                imageReader.dispose();
            }
        }
    }

    /** Validates the WEBP RIFF container and dimensions; it does not decode WEBP pixels. */
    private boolean isValidWebpContainer(byte[] bytes) throws ImageUploadException {
        if (bytes.length < 20 || !hasAscii(bytes, 0, "RIFF") || !hasAscii(bytes, 8, "WEBP")) {
            return false;
        }
        long riffSize = readLittleEndianUnsigned(bytes, 4, 4);
        if (riffSize != bytes.length - 8L) {
            return false;
        }

        String chunkType = asciiAt(bytes, 12, 4);
        long chunkSize = readLittleEndianUnsigned(bytes, 16, 4);
        if (chunkSize > bytes.length - 20L) {
            return false;
        }

        int width;
        int height;
        if ("VP8X".equals(chunkType)) {
            if (chunkSize < 10L) {
                return false;
            }
            width = 1 + (int) readLittleEndianUnsigned(bytes, 24, 3);
            height = 1 + (int) readLittleEndianUnsigned(bytes, 27, 3);
        } else if ("VP8L".equals(chunkType)) {
            if (chunkSize < 5L || (bytes[20] & 0xFF) != 0x2F) {
                return false;
            }
            width = 1 + (bytes[21] & 0xFF) + ((bytes[22] & 0x3F) << 8);
            height = 1 + ((bytes[22] & 0xC0) >>> 6) + ((bytes[23] & 0xFF) << 2)
                    + ((bytes[24] & 0x0F) << 10);
        } else if ("VP8 ".equals(chunkType)) {
            if (chunkSize < 10L || (bytes[23] & 0xFF) != 0x9D
                    || (bytes[24] & 0xFF) != 0x01 || (bytes[25] & 0xFF) != 0x2A) {
                return false;
            }
            width = ((bytes[26] & 0xFF) | ((bytes[27] & 0x3F) << 8));
            height = ((bytes[28] & 0xFF) | ((bytes[29] & 0x3F) << 8));
        } else {
            return false;
        }
        validateImageDimensions(width, height);
        return true;
    }

    private void validateImageDimensions(int width, int height) throws ImageUploadException {
        if (width <= 0 || height <= 0 || width > MAX_IMAGE_DIMENSION || height > MAX_IMAGE_DIMENSION
                || (long) width * (long) height > MAX_IMAGE_PIXELS) {
            throw new ImageUploadException("Image dimensions must not exceed 8,000 pixels per side or 20 megapixels.");
        }
    }

    private boolean hasBytes(byte[] bytes, int[] prefix) {
        if (bytes.length < prefix.length) {
            return false;
        }
        for (int i = 0; i < prefix.length; i++) {
            if ((bytes[i] & 0xFF) != prefix[i]) {
                return false;
            }
        }
        return true;
    }

    private boolean hasAscii(byte[] bytes, int offset, String expected) {
        return asciiAt(bytes, offset, expected.length()).equals(expected);
    }

    private String asciiAt(byte[] bytes, int offset, int length) {
        return new String(bytes, offset, length, StandardCharsets.US_ASCII);
    }

    private long readLittleEndianUnsigned(byte[] bytes, int offset, int length) {
        long value = 0L;
        for (int i = 0; i < length; i++) {
            value |= ((long) bytes[offset + i] & 0xFFL) << (8 * i);
        }
        return value;
    }

    /** Writes validated bytes under a generated name without replacing an existing file. */
    private Path saveUploadedImage(UploadedImage image) throws IOException {
        Path directory = getMedicineImageDirectory();
        String fileName = UUID.randomUUID().toString() + image.extension;
        Path destination = directory.resolve(fileName).normalize();
        if (!destination.startsWith(directory)) {
            throw new IOException("The image destination is outside the medicine image directory.");
        }

        boolean created = false;
        try (OutputStream output = Files.newOutputStream(destination,
                StandardOpenOption.CREATE_NEW, StandardOpenOption.WRITE)) {
            created = true;
            output.write(image.bytes);
            return destination;
        } catch (IOException e) {
            if (created) {
                try {
                    Files.deleteIfExists(destination);
                } catch (IOException cleanupError) {
                    getServletContext().log("Unable to remove a partially written medicine image.", cleanupError);
                } catch (SecurityException cleanupError) {
                    getServletContext().log("Unable to remove a partially written medicine image.", cleanupError);
                }
            }
            throw e;
        } catch (SecurityException e) {
            throw new IOException("The medicine image directory is not writable.", e);
        }
    }

    private Path getMedicineImageDirectory() throws IOException {
        try {
            String imageDirectoryPath = getServletContext().getRealPath("/images/medicines");
            String applicationPath = getServletContext().getRealPath("/");
            if (imageDirectoryPath == null || applicationPath == null) {
                throw new IOException("The expanded application image directory is unavailable.");
            }

            Path applicationRoot = Paths.get(applicationPath).toAbsolutePath().normalize().toRealPath();
            Path expectedDirectory = applicationRoot.resolve("images").resolve("medicines").normalize();
            Path resolvedDirectory = Paths.get(imageDirectoryPath).toAbsolutePath().normalize();
            if (!resolvedDirectory.equals(expectedDirectory)) {
                throw new IOException("The resolved image directory does not match the application image directory.");
            }

            Files.createDirectories(expectedDirectory);
            Path realDirectory = expectedDirectory.toRealPath();
            if (!realDirectory.equals(expectedDirectory) || !Files.isDirectory(realDirectory)
                    || !Files.isWritable(realDirectory)) {
                throw new IOException("The medicine image directory is not writable.");
            }
            return realDirectory;
        } catch (SecurityException e) {
            throw new IOException("The medicine image directory is not accessible to the application.", e);
        }
    }

    private String relativeImagePath(Path savedImage) {
        return "images/medicines/" + savedImage.getFileName().toString();
    }

    private void deleteNewImage(Path savedImage) {
        if (savedImage == null) {
            return;
        }
        try {
            Files.deleteIfExists(savedImage);
        } catch (IOException e) {
            getServletContext().log("Unable to clean up a newly uploaded medicine image.", e);
        } catch (SecurityException e) {
            getServletContext().log("Unable to clean up a newly uploaded medicine image.", e);
        }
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
            HttpSession session, String formMode, Integer catalogId, List<String> errors, String imagePath)
            throws ServletException, IOException {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        request.setAttribute("validationErrors", errors);
        request.setAttribute("errorMessage", "Please correct the form fields and try again.");
        forwardWithFormValues(request, response, session, formMode, catalogId, imagePath);
    }

    private void forwardWithFormValues(HttpServletRequest request, HttpServletResponse response,
            HttpSession session, String formMode, Integer catalogId, String imagePath)
            throws ServletException, IOException {
        request.setAttribute("formMode", formMode);
        request.setAttribute("catalogId", catalogId);
        Map<String, Object> submittedValues = submittedMedicineForm(request);
        submittedValues.put("image_path", imagePath == null ? "" : imagePath);
        request.setAttribute("medicine", submittedValues);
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
        if ("/WEB-INF/admin/admin_catalog_form.jsp".equals(path)) {
            setExistingImageAttributes(request);
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher(path);
        dispatcher.forward(request, response);
    }

    /** Supplies only a validated database image path and a context-aware URL to the form JSP. */
    private void setExistingImageAttributes(HttpServletRequest request) {
        String imagePath = null;
        Object medicineAttribute = request.getAttribute("medicine");
        if (medicineAttribute instanceof Map<?, ?>) {
            Object storedPath = ((Map<?, ?>) medicineAttribute).get("image_path");
            if (storedPath instanceof String) {
                imagePath = (String) storedPath;
            }
        }

        boolean safe = isSafeExistingImagePath(imagePath);
        request.setAttribute("existingImagePathSafe", Boolean.valueOf(safe));
        request.setAttribute("existingImageUrl",
                safe ? request.getContextPath() + "/" + imagePath : null);
    }

    /** Allows only relative paths beneath images/medicines with a supported image extension. */
    private boolean isSafeExistingImagePath(String imagePath) {
        if (imagePath == null || imagePath.isEmpty() || imagePath.length() > 500
                || !imagePath.startsWith("images/medicines/") || imagePath.indexOf('\\') >= 0
                || imagePath.indexOf(':') >= 0 || imagePath.indexOf('?') >= 0
                || imagePath.indexOf('#') >= 0 || imagePath.indexOf('%') >= 0) {
            return false;
        }

        String[] segments = imagePath.split("/", -1);
        if (segments.length < 3 || !"images".equals(segments[0]) || !"medicines".equals(segments[1])) {
            return false;
        }
        for (int i = 2; i < segments.length; i++) {
            String segment = segments[i];
            if (segment.isEmpty() || ".".equals(segment) || "..".equals(segment)
                    || segment.contains("..") || !segment.matches("[A-Za-z0-9._-]+")) {
                return false;
            }
        }

        String fileName = segments[segments.length - 1];
        int extensionStart = fileName.lastIndexOf('.');
        if (extensionStart <= 0) {
            return false;
        }
        String extension = fileName.substring(extensionStart + 1).toLowerCase(Locale.ROOT);
        return "jpg".equals(extension) || "jpeg".equals(extension)
                || "png".equals(extension) || "webp".equals(extension);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private static final class UploadedImage {
        private final byte[] bytes;
        private final String extension;

        private UploadedImage(byte[] bytes, String extension) {
            this.bytes = bytes;
            this.extension = extension;
        }
    }

    private static final class ImageUploadException extends Exception {
        private ImageUploadException(String message) {
            super(message);
        }

        private ImageUploadException(String message, Throwable cause) {
            super(message, cause);
        }
    }
}
