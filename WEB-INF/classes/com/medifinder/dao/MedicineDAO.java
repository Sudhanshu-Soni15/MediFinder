package com.medifinder.dao;

import com.medifinder.util.DBConnection;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class MedicineDAO {

    private static final Pattern DOSAGE_PATTERN =
            Pattern.compile("(\\d+(?:\\.\\d+)?\\s*(?:mg|ml|mcg|g))", Pattern.CASE_INSENSITIVE);

public List<Map<String, String>> searchMedicines(
        String query,
        String sort,
        String distance,
        String rating,
        boolean availability) {
    return searchMedicines(query, sort, distance, rating, availability, 0, 0);
}

public List<Map<String, String>> searchMedicines(
        String query,
        String sort,
        String distance,
        String rating,
        boolean availability,
        double userLat,
        double userLng) {
    return searchMedicines(query, sort, distance, rating, availability, userLat, userLng, null);
}

public List<Map<String, String>> searchMedicines(
        String query,
        String sort,
        String distance,
        String rating,
        boolean availability,
        double userLat,
        double userLng,
        Integer pharmacyId) {

        List<Map<String, String>> medicines = new ArrayList<Map<String, String>>();

        String safeQuery = query == null ? "" : query.trim();
        String safeSort = sort == null ? "" : sort.trim().toLowerCase();
        String safeDistance = distance == null ? "" : distance.trim().toLowerCase();
        String safeRating = rating == null ? "" : rating.trim();

      boolean hasLocation = userLat != 0 && userLng != 0;
String distanceExpr = hasLocation
    ? "(6371 * acos(cos(radians(" + userLat + ")) * cos(radians(p.latitude)) "
      + "* cos(radians(p.longitude) - radians(" + userLng + ")) "
      + "+ sin(radians(" + userLat + ")) * sin(radians(p.latitude))))"
    : "m.distance";
String latitudeExpr = hasLocation ? "p.latitude" : "NULL";
String longitudeExpr = hasLocation ? "p.longitude" : "NULL";
String pharmacyJoin = pharmacyId != null
        ? "INNER JOIN public.pharmacies p ON LOWER(TRIM(m.pharmacy_email)) = LOWER(TRIM(p.email)) "
        : (hasLocation ? "LEFT JOIN public.pharmacies p ON m.pharmacy_email = p.email " : "");

StringBuilder sql = new StringBuilder(
        "SELECT m.medicine_id, m.medicine_name, m.price, m.stock, " 
                + distanceExpr + " AS distance, " + latitudeExpr + " AS latitude, "
                + longitudeExpr + " AS longitude, m.rating, "
                + "m.pharmacy_email, m.pharmacy_name, m.tablets_per_strip, m.strip_info "
                + "FROM public.medicines m "
                + "LEFT JOIN public.medicine_catalog c ON m.catalog_id = c.catalog_id "
                + pharmacyJoin
                + "WHERE (m.medicine_name ILIKE ? OR c.medicine_name ILIKE ? "
                + "OR c.brand_name ILIKE ? OR c.generic_name ILIKE ? OR c.composition ILIKE ? "
                + "OR m.manufacturer ILIKE ? OR m.category ILIKE ? "
                + "OR c.manufacturer ILIKE ? OR c.category ILIKE ?)");

        if (pharmacyId != null) {
            sql.append(" AND p.pharmacy_id = ? AND (m.catalog_id IS NULL OR c.is_active = TRUE)");
        }

if (availability) {
            sql.append(" AND COALESCE(m.stock, 0) > 0");
        }

        boolean filterByRating = !safeRating.isEmpty();
        if (filterByRating) {
            sql.append(" AND COALESCE(m.rating, 0) >= ?");
        }

        if ("low".equals(safeSort)) {
            sql.append(" ORDER BY COALESCE(price, 0) ASC");
        } else if ("high".equals(safeSort)) {
            sql.append(" ORDER BY COALESCE(price, 0) DESC");
        } else if ("near".equals(safeDistance)) {
            sql.append(" ORDER BY distance ASC NULLS LAST");
        } else if ("far".equals(safeDistance)) {
            sql.append(" ORDER BY distance DESC NULLS LAST");
        }

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {

            int index = 1;
            String searchPattern = "%" + safeQuery + "%";
            for (int searchField = 0; searchField < 9; searchField++) {
                statement.setString(index++, searchPattern);
            }

            if (pharmacyId != null) {
                statement.setInt(index++, pharmacyId.intValue());
            }

            if (filterByRating) {
                statement.setDouble(index++, Double.parseDouble(safeRating));
            }

            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    Map<String, String> row = new LinkedHashMap<String, String>();
                    row.put("id", value(resultSet, "medicine_id"));
                    row.put("name", value(resultSet, "medicine_name"));
                    row.put("price", safeValue(resultSet, "price", "0"));
                    row.put("stock", safeValue(resultSet, "stock", "0"));
                    row.put("distance", safeValue(resultSet, "distance", "N/A"));
                    row.put("latitude", value(resultSet, "latitude"));
                    row.put("longitude", value(resultSet, "longitude"));
                    row.put("rating", safeValue(resultSet, "rating", "N/A"));
                    row.put("pharmacyEmail", value(resultSet, "pharmacy_email"));
                    row.put("pharmacyName", value(resultSet, "pharmacy_name"));
                    row.put("tabletsPerStrip", value(resultSet, "tablets_per_strip"));
                    row.put("stripInfo", value(resultSet, "strip_info"));
                    medicines.add(row);
                }
            }

        } catch (NumberFormatException e) {
            throw new IllegalStateException("Invalid rating filter value: " + safeRating, e);
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to search medicines from database.", e);
        }

        return medicines;
    }

    public Map<String, Object> getMedicineById(int id) {
        return getMedicineById(id, null, null);
    }

    public Map<String, Object> getMedicineById(int id, Double userLat, Double userLng) {
        String sql = "SELECT m.medicine_id, m.catalog_id, m.medicine_name AS listing_name, "
                + "m.description AS listing_description, m.manufacturer AS listing_manufacturer, "
                + "m.category AS listing_category, m.pharmacy_name, m.tablets_per_strip, m.strip_info, "
                + "c.medicine_name AS catalog_name, c.generic_name, c.brand_name, "
                + "c.manufacturer AS catalog_manufacturer, c.category AS catalog_category, "
                + "c.composition, c.strength, c.dosage_form, c.package_description, "
                + "c.units_per_pack AS catalog_units_per_pack, c.unit_label, c.image_path, "
                + "c.description AS catalog_description, c.key_benefits, c.directions_for_use, "
                + "c.safety_information, c.prescription_required "
                + "FROM public.medicines m "
                + "LEFT JOIN public.medicine_catalog c ON m.catalog_id = c.catalog_id "
                + "WHERE m.medicine_id = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, id);

            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return null;
                }

                int catalogIdValue = resultSet.getInt("catalog_id");
                Integer catalogId = resultSet.wasNull() ? null : Integer.valueOf(catalogIdValue);
                String listingName = blankToNull(value(resultSet, "listing_name"));
                String medicineName = firstNonBlank(value(resultSet, "catalog_name"), listingName);
                Summary summary = getSummaryForProduct(connection, catalogId, medicineName, userLat, userLng);

                int catalogUnits = resultSet.getInt("catalog_units_per_pack");
                boolean hasCatalogUnits = !resultSet.wasNull() && catalogUnits > 0;
                int unitsPerPack = hasCatalogUnits ? catalogUnits : parseInt(value(resultSet, "tablets_per_strip"), 0);
                if (unitsPerPack <= 0 && summary.tabletsPerStrip != null) {
                    unitsPerPack = summary.tabletsPerStrip.intValue();
                }
                if (unitsPerPack <= 0) {
                    unitsPerPack = 10;
                }

                String unitLabel = firstNonBlank(
                        value(resultSet, "unit_label"),
                        catalogId == null || !hasCatalogUnits ? "tablets" : "units");
                String packageDescription = firstNonBlank(
                        value(resultSet, "package_description"),
                        value(resultSet, "strip_info"),
                        summary.stripInfo,
                        catalogId == null
                                ? defaultStripInfo(unitsPerPack)
                                : defaultPackageDescription(unitsPerPack, unitLabel));
                String strength = firstNonBlank(value(resultSet, "strength"), deriveDosage(listingName));
                Boolean prescriptionRequired = null;
                boolean prescriptionValue = resultSet.getBoolean("prescription_required");
                if (!resultSet.wasNull()) {
                    prescriptionRequired = Boolean.valueOf(prescriptionValue);
                }

                String description = firstNonBlank(
                        value(resultSet, "catalog_description"), value(resultSet, "listing_description"));
                String manufacturer = firstNonBlank(
                        value(resultSet, "catalog_manufacturer"), value(resultSet, "listing_manufacturer"));
                String category = firstNonBlank(
                        value(resultSet, "catalog_category"), value(resultSet, "listing_category"));
                String directionsForUse = blankToNull(value(resultSet, "directions_for_use"));

                Map<String, Object> medicine = new LinkedHashMap<String, Object>();
                medicine.put("id", String.valueOf(resultSet.getInt("medicine_id")));
                medicine.put("catalogId", catalogId);
                medicine.put("name", firstNonBlank(medicineName, "Medicine"));
                medicine.put("genericName", blankToNull(value(resultSet, "generic_name")));
                medicine.put("brandName", blankToNull(value(resultSet, "brand_name")));
                medicine.put("manufacturer", firstNonBlank(manufacturer, summary.manufacturer));
                medicine.put("category", category);
                medicine.put("composition", blankToNull(value(resultSet, "composition")));
                medicine.put("strength", strength);
                medicine.put("dosageForm", blankToNull(value(resultSet, "dosage_form")));
                medicine.put("packageDescription", packageDescription);
                medicine.put("unitsPerPack", Integer.valueOf(unitsPerPack));
                medicine.put("unitLabel", unitLabel);
                medicine.put("imagePath", blankToNull(value(resultSet, "image_path")));
                medicine.put("description", description);
                medicine.put("keyBenefits", blankToNull(value(resultSet, "key_benefits")));
                medicine.put("directionsForUse", directionsForUse);
                medicine.put("safetyInformation", blankToNull(value(resultSet, "safety_information")));
                medicine.put("prescriptionRequired", prescriptionRequired);

                // Retain the legacy keys used by the cart and older detail-page callers.
                medicine.put("dosage", strength);
                medicine.put("stripInfo", packageDescription);
                medicine.put("tabletsPerStrip", String.valueOf(unitsPerPack));
                medicine.put("prescription", prescriptionStatus(prescriptionRequired));
                medicine.put("sideEffects", "");
                medicine.put("usage", directionsForUse == null ? "" : directionsForUse);
                medicine.put("totalListings", Integer.valueOf(summary.totalListings));
                medicine.put("inStockListings", Integer.valueOf(summary.inStockListings));
                medicine.put("availableCount", formatCount(summary.totalListings));
                medicine.put("lowestPrice", formatDecimal(summary.lowestPrice));
                medicine.put("highestPrice", formatDecimal(summary.highestPrice));
                medicine.put("avgDistance", formatDistance(summary.avgDistance));
                return medicine;
            }

        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load medicine details.", e);
        }
    }

    public List<Map<String, Object>> getPharmaciesByMedicineId(int id) {
        return getPharmaciesByMedicineId(id, null, null);
    }

    public List<Map<String, Object>> getPharmaciesByMedicineId(int id, Double userLat, Double userLng) {
        List<Map<String, Object>> pharmacies = new ArrayList<Map<String, Object>>();
        try (Connection connection = DBConnection.getConnection()) {
            Integer catalogId = null;
            String medicineName;
            String identitySql = "SELECT catalog_id, medicine_name FROM public.medicines WHERE medicine_id = ?";
            try (PreparedStatement identityStatement = connection.prepareStatement(identitySql)) {
                identityStatement.setInt(1, id);
                try (ResultSet resultSet = identityStatement.executeQuery()) {
                    if (!resultSet.next()) {
                        return pharmacies;
                    }
                    int catalogIdValue = resultSet.getInt("catalog_id");
                    if (!resultSet.wasNull()) {
                        catalogId = Integer.valueOf(catalogIdValue);
                    }
                    medicineName = blankToNull(value(resultSet, "medicine_name"));
                }
            }

            if (catalogId == null && medicineName == null) {
                return pharmacies;
            }

            String distanceExpr = distanceExpression(userLat, userLng, "p.latitude", "p.longitude");
            String productMatch = catalogId == null
                    ? "m.catalog_id IS NULL AND m.medicine_name = ?"
                    : "m.catalog_id = ?";
            String sql = "SELECT m.medicine_id, m.pharmacy_name, m.pharmacy_email, "
                    + "p.name AS registered_pharmacy_name, p.address, p.phone, m.price, "
                    + distanceExpr + " AS distance, m.rating, COALESCE(m.stock, 0) AS stock "
                    + "FROM public.medicines m "
                    + "LEFT JOIN public.pharmacies p ON m.pharmacy_email = p.email "
                    + "WHERE " + productMatch + " "
                    + "AND (NULLIF(TRIM(COALESCE(m.pharmacy_name, '')), '') IS NOT NULL "
                    + "OR NULLIF(TRIM(COALESCE(m.pharmacy_email, '')), '') IS NOT NULL) "
                    + "ORDER BY distance ASC NULLS LAST, COALESCE(m.price, 999999), m.pharmacy_name";

            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                if (catalogId == null) {
                    statement.setString(1, medicineName);
                } else {
                    statement.setInt(1, catalogId.intValue());
                }

                BigDecimal bestPrice = null;
                List<RowSnapshot> rows = new ArrayList<RowSnapshot>();

                try (ResultSet resultSet = statement.executeQuery()) {
                    while (resultSet.next()) {
                        String pharmacyName = blankToNull(value(resultSet, "pharmacy_name"));
                        String pharmacyEmail = blankToNull(value(resultSet, "pharmacy_email"));
                        BigDecimal price = decimal(resultSet, "price");
                        int medicineId = resultSet.getInt("medicine_id");
                        int stock = resultSet.getInt("stock");

                        if (stock > 0 && price != null && (bestPrice == null || price.compareTo(bestPrice) < 0)) {
                            bestPrice = price;
                        }

                        rows.add(new RowSnapshot(
                                medicineId,
                                firstNonBlank(pharmacyName, value(resultSet, "registered_pharmacy_name"), pharmacyEmail),
                                firstNonBlank(pharmacyEmail, ""),
                                blankToNull(value(resultSet, "address")),
                                blankToNull(value(resultSet, "phone")),
                                price,
                                decimal(resultSet, "distance"),
                                decimal(resultSet, "rating"),
                                stock));
                    }
                }

                for (RowSnapshot row : rows) {
                    Map<String, Object> pharmacy = new LinkedHashMap<String, Object>();
                    pharmacy.put("medicineId", Integer.valueOf(row.medicineId));
                    pharmacy.put("name", row.name);
                    pharmacy.put("email", row.email);
                    pharmacy.put("address", row.address);
                    pharmacy.put("phone", row.phone);
                    pharmacy.put("price", row.price == null ? "0" : formatDecimal(row.price));
                    pharmacy.put("stock", Integer.valueOf(row.stock));
                    pharmacy.put("distance", formatDistance(row.distance));
                    pharmacy.put("rating", row.rating == null ? "N/A" : formatDecimal(row.rating));
                    pharmacy.put("available", Boolean.valueOf(row.stock > 0));
                    pharmacy.put(
                            "bestPrice",
                            Boolean.valueOf(row.stock > 0 && row.price != null && bestPrice != null
                                    && row.price.compareTo(bestPrice) == 0));
                    pharmacies.add(pharmacy);
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load pharmacies for medicine.", e);
        }

        return pharmacies;
    }

    public List<Map<String, String>> getMedicinesByPharmacy(String pharmacyEmail) {
    List<Map<String, String>> medicines = new ArrayList<Map<String, String>>();
    String sql = "SELECT medicine_id, medicine_name, price, stock, distance, rating, "
            + "pharmacy_email, pharmacy_name, tablets_per_strip, strip_info, catalog_id "
            + "FROM public.medicines WHERE pharmacy_email = ? ORDER BY medicine_name ASC";

    try (Connection connection = DBConnection.getConnection();
         PreparedStatement statement = connection.prepareStatement(sql)) {
        statement.setString(1, pharmacyEmail);
        try (ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                Map<String, String> row = new LinkedHashMap<String, String>();
                row.put("id", value(resultSet, "medicine_id"));
                row.put("name", value(resultSet, "medicine_name"));
                row.put("price", safeValue(resultSet, "price", "0"));
                row.put("stock", safeValue(resultSet, "stock", "0"));
                row.put("distance", safeValue(resultSet, "distance", "N/A"));
                row.put("rating", safeValue(resultSet, "rating", "N/A"));
                row.put("pharmacyEmail", value(resultSet, "pharmacy_email"));
                row.put("pharmacyName", value(resultSet, "pharmacy_name"));
                row.put("tabletsPerStrip", value(resultSet, "tablets_per_strip"));
                row.put("stripInfo", value(resultSet, "strip_info"));
                row.put("catalogId", value(resultSet, "catalog_id"));
                medicines.add(row);
            }
        }
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to load pharmacy medicines from database.", e);
    }
    return medicines;
}

public boolean addMedicine(String pharmacyEmail, String pharmacyName, String medicineName,
        double price, int stock, int tabletsPerStrip, String stripInfo) {
    String sql = "INSERT INTO public.medicines "
            + "(medicine_name, price, stock, pharmacy_email, pharmacy_name, tablets_per_strip, strip_info) "
            + "VALUES (?, ?, ?, ?, ?, ?, ?)";
    try (Connection connection = DBConnection.getConnection();
         PreparedStatement statement = connection.prepareStatement(sql)) {
        statement.setString(1, medicineName);
        statement.setDouble(2, price);
        statement.setInt(3, stock);
        statement.setString(4, pharmacyEmail);
        statement.setString(5, pharmacyName);
        statement.setInt(6, tabletsPerStrip);
        statement.setString(7, stripInfo);
        return statement.executeUpdate() > 0;
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to add medicine to database.", e);
    }
}

/** Adds a pharmacy listing using shared product details from an active catalogue record. */
public boolean addCatalogueMedicineListing(int catalogId, String pharmacyEmail, String pharmacyName,
        BigDecimal price, int stock) {
    String catalogueSql = "SELECT medicine_name, category, manufacturer, description, "
            + "package_description, units_per_pack, is_active "
            + "FROM public.medicine_catalog WHERE catalog_id = ? FOR UPDATE";
    String duplicateSql = "SELECT 1 FROM public.medicines WHERE catalog_id = ? AND pharmacy_email = ?";
    String insertSql = "INSERT INTO public.medicines "
            + "(catalog_id, medicine_name, description, manufacturer, category, price, stock, "
            + "pharmacy_email, pharmacy_name, tablets_per_strip, strip_info) "
            + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

    try (Connection connection = DBConnection.getConnection()) {
        boolean previousAutoCommit = connection.getAutoCommit();
        connection.setAutoCommit(false);
        try {
            String medicineName;
            String manufacturer;
            String category;
            String description;
            String packageDescription;
            int unitsPerPack;
            try (PreparedStatement catalogueStatement = connection.prepareStatement(catalogueSql)) {
                catalogueStatement.setInt(1, catalogId);
                try (ResultSet resultSet = catalogueStatement.executeQuery()) {
                    if (!resultSet.next() || !resultSet.getBoolean("is_active")) {
                        connection.rollback();
                        return false;
                    }
                    medicineName = resultSet.getString("medicine_name");
                    manufacturer = resultSet.getString("manufacturer");
                    category = resultSet.getString("category");
                    description = resultSet.getString("description");
                    packageDescription = resultSet.getString("package_description");
                    int units = resultSet.getInt("units_per_pack");
                    unitsPerPack = resultSet.wasNull() || units <= 0 ? 10 : units;
                }
            }

            try (PreparedStatement duplicateStatement = connection.prepareStatement(duplicateSql)) {
                duplicateStatement.setInt(1, catalogId);
                duplicateStatement.setString(2, pharmacyEmail);
                try (ResultSet resultSet = duplicateStatement.executeQuery()) {
                    if (resultSet.next()) {
                        connection.rollback();
                        return false;
                    }
                }
            }

            try (PreparedStatement insertStatement = connection.prepareStatement(insertSql)) {
                insertStatement.setInt(1, catalogId);
                insertStatement.setString(2, medicineName);
                insertStatement.setString(3, description);
                insertStatement.setString(4, manufacturer);
                insertStatement.setString(5, category);
                insertStatement.setBigDecimal(6, price);
                insertStatement.setInt(7, stock);
                insertStatement.setString(8, pharmacyEmail);
                insertStatement.setString(9, pharmacyName);
                insertStatement.setInt(10, unitsPerPack);
                insertStatement.setString(11, packageDescription);
                boolean inserted = insertStatement.executeUpdate() == 1;
                if (inserted) {
                    connection.commit();
                } else {
                    connection.rollback();
                }
                return inserted;
            }
        } catch (SQLException e) {
            try {
                connection.rollback();
            } catch (SQLException rollbackError) {
                e.addSuppressed(rollbackError);
            }
            throw e;
        } finally {
            try {
                connection.setAutoCommit(previousAutoCommit);
            } catch (SQLException ignored) {
                // The connection is closing; do not hide the original operation result.
            }
        }
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to add catalogue medicine listing.", e);
    }
}

/** Updates only price and stock for a pharmacy-owned catalogue listing. */
public boolean updateCatalogueMedicineListing(int medicineId, String pharmacyEmail,
        BigDecimal price, int stock) {
    String sql = "UPDATE public.medicines SET price = ?, stock = ? "
            + "WHERE medicine_id = ? AND pharmacy_email = ? AND catalog_id IS NOT NULL";
    try (Connection connection = DBConnection.getConnection();
         PreparedStatement statement = connection.prepareStatement(sql)) {
        statement.setBigDecimal(1, price);
        statement.setInt(2, stock);
        statement.setInt(3, medicineId);
        statement.setString(4, pharmacyEmail);
        return statement.executeUpdate() == 1;
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to update catalogue medicine listing.", e);
    }
}

public boolean updateMedicine(String medicineId, String pharmacyEmail, String medicineName,
        double price, int stock, int tabletsPerStrip, String stripInfo) {
    String sql = "UPDATE public.medicines SET medicine_name = ?, price = ?, stock = ?, "
            + "tablets_per_strip = ?, strip_info = ? "
            + "WHERE medicine_id = ? AND pharmacy_email = ?";
    try (Connection connection = DBConnection.getConnection();
         PreparedStatement statement = connection.prepareStatement(sql)) {
        statement.setString(1, medicineName);
        statement.setDouble(2, price);
        statement.setInt(3, stock);
        statement.setInt(4, tabletsPerStrip);
        statement.setString(5, stripInfo);
        statement.setInt(6, Integer.parseInt(medicineId));
        statement.setString(7, pharmacyEmail);
        return statement.executeUpdate() > 0;
    } catch (NumberFormatException e) {
        return false;
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to update medicine in database.", e);
    }
}

public boolean deleteMedicine(String medicineId, String pharmacyEmail) {
    String sql = "DELETE FROM public.medicines WHERE medicine_id = ? AND pharmacy_email = ?";
    try (Connection connection = DBConnection.getConnection();
         PreparedStatement statement = connection.prepareStatement(sql)) {
        statement.setInt(1, Integer.parseInt(medicineId));
        statement.setString(2, pharmacyEmail);
        return statement.executeUpdate() > 0;
    } catch (NumberFormatException e) {
        return false;
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to delete medicine from database.", e);
    }
}

/** Deletes one pharmacy-owned listing and its cart rows, preserving order history. */
public boolean deletePharmacyMedicine(int medicineId, String pharmacyEmail) {
    if (medicineId <= 0) {
        return false;
    }
    String ownedMedicineSql = "SELECT 1 FROM public.medicines "
            + "WHERE medicine_id = ? AND pharmacy_email = ? FOR UPDATE";
    String deleteCartSql = "DELETE FROM public.mf_cart_items WHERE medicine_id = ?";
    String deleteMedicineSql = "DELETE FROM public.medicines "
            + "WHERE medicine_id = ? AND pharmacy_email = ?";

    try (Connection connection = DBConnection.getConnection()) {
        connection.setAutoCommit(false);
        try {
            try (PreparedStatement ownershipStatement = connection.prepareStatement(ownedMedicineSql)) {
                ownershipStatement.setInt(1, medicineId);
                ownershipStatement.setString(2, pharmacyEmail);
                try (ResultSet resultSet = ownershipStatement.executeQuery()) {
                    if (!resultSet.next()) {
                        connection.rollback();
                        return false;
                    }
                }
            }

            try (PreparedStatement cartStatement = connection.prepareStatement(deleteCartSql)) {
                cartStatement.setString(1, String.valueOf(medicineId));
                cartStatement.executeUpdate();
            }

            try (PreparedStatement medicineStatement = connection.prepareStatement(deleteMedicineSql)) {
                medicineStatement.setInt(1, medicineId);
                medicineStatement.setString(2, pharmacyEmail);
                boolean deleted = medicineStatement.executeUpdate() == 1;
                if (deleted) {
                    connection.commit();
                } else {
                    connection.rollback();
                }
                return deleted;
            }
        } catch (SQLException e) {
            try {
                connection.rollback();
            } catch (SQLException rollbackError) {
                e.addSuppressed(rollbackError);
            }
            throw e;
        }
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to delete pharmacy medicine listing.", e);
    }
}

public boolean deleteMedicine(int medicineId) {
    String deleteCartSql = "DELETE FROM public.mf_cart_items WHERE medicine_id = ?";
    String deleteMedicineSql = "DELETE FROM public.medicines "
            + "WHERE medicine_id = ? "
            + "AND NULLIF(TRIM(COALESCE(pharmacy_email, '')), '') IS NOT NULL";

    try (Connection connection = DBConnection.getConnection()) {
        connection.setAutoCommit(false);
        try {
            try (PreparedStatement deleteCart = connection.prepareStatement(deleteCartSql)) {
                deleteCart.setString(1, String.valueOf(medicineId));
                deleteCart.executeUpdate();
            }

            try (PreparedStatement deleteMedicine = connection.prepareStatement(deleteMedicineSql)) {
                deleteMedicine.setInt(1, medicineId);
                boolean deleted = deleteMedicine.executeUpdate() > 0;
                connection.commit();
                return deleted;
            }
        } catch (SQLException e) {
            connection.rollback();
            throw e;
        } finally {
            connection.setAutoCommit(true);
        }
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to delete medicine.", e);
    }
}

public void reduceStock(List<Map<String, String>> orderItems) {
    String sql = "UPDATE public.medicines SET stock = GREATEST(0, stock - ?) "
            + "WHERE medicine_id = ? AND pharmacy_email = ?";
    try (Connection connection = DBConnection.getConnection();
         PreparedStatement statement = connection.prepareStatement(sql)) {
        for (Map<String, String> item : orderItems) {
            try {
                int qty = Integer.parseInt(item.get("quantity") == null ? "1" : item.get("quantity"));
                int id = Integer.parseInt(item.get("id") == null ? "" : item.get("id"));
                String pEmail = item.get("pharmacyEmail") == null ? "" : item.get("pharmacyEmail");
                statement.setInt(1, qty);
                statement.setInt(2, id);
                statement.setString(3, pEmail);
                statement.addBatch();
            } catch (NumberFormatException ignored) {
            }
        }
        statement.executeBatch();
    } catch (SQLException e) {
        throw new IllegalStateException("Failed to reduce medicine stock.", e);
    }
}

    private Summary getSummaryForProduct(
            Connection connection,
            Integer catalogId,
            String medicineName,
            Double userLat,
            Double userLng) throws SQLException {
        Summary summary = new Summary();
        if (catalogId == null && medicineName == null) {
            return summary;
        }

        String productMatch = catalogId == null
                ? "m.catalog_id IS NULL AND m.medicine_name = ?"
                : "m.catalog_id = ?";
        String pharmacyListingCondition = "(NULLIF(TRIM(COALESCE(m.pharmacy_name, '')), '') IS NOT NULL "
                + "OR NULLIF(TRIM(COALESCE(m.pharmacy_email, '')), '') IS NOT NULL)";

        String avgDistanceExpr = hasLocation(userLat, userLng)
                ? "AVG(" + distanceExpression(userLat, userLng, "p.latitude", "p.longitude") + ") "
                + "FILTER (WHERE p.latitude IS NOT NULL AND p.longitude IS NOT NULL "
                + "AND " + pharmacyListingCondition + ") AS avg_distance, "
                : "NULL AS avg_distance, ";

        String sql = "SELECT "
                + "COUNT(*) FILTER (WHERE " + pharmacyListingCondition + ") AS total_listings, "
                + "COUNT(*) FILTER (WHERE " + pharmacyListingCondition + " AND COALESCE(m.stock, 0) > 0) "
                + "AS in_stock_listings, "
                + "MIN(m.price) FILTER (WHERE m.price IS NOT NULL AND COALESCE(m.stock, 0) > 0 AND "
                + pharmacyListingCondition + ") AS lowest_price, "
                + "MAX(m.price) FILTER (WHERE m.price IS NOT NULL AND " + pharmacyListingCondition + ") AS highest_price, "
                + avgDistanceExpr
                + "MAX(NULLIF(TRIM(m.manufacturer), '')) AS manufacturer, "
                + "MAX(NULLIF(TRIM(m.strip_info), '')) AS strip_info, "
                + "MAX(m.tablets_per_strip) AS tablets_per_strip "
                + "FROM public.medicines m "
                + "LEFT JOIN public.pharmacies p ON m.pharmacy_email = p.email "
                + "WHERE " + productMatch;

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            if (catalogId == null) {
                statement.setString(1, medicineName);
            } else {
                statement.setInt(1, catalogId.intValue());
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    summary.totalListings = resultSet.getInt("total_listings");
                    summary.inStockListings = resultSet.getInt("in_stock_listings");
                    summary.lowestPrice = decimal(resultSet, "lowest_price");
                    summary.highestPrice = decimal(resultSet, "highest_price");
                    summary.avgDistance = decimal(resultSet, "avg_distance");
                    summary.manufacturer = blankToNull(value(resultSet, "manufacturer"));
                    summary.stripInfo = blankToNull(value(resultSet, "strip_info"));
                    int tabletsPerStrip = resultSet.getInt("tablets_per_strip");
                    summary.tabletsPerStrip = resultSet.wasNull() ? null : Integer.valueOf(tabletsPerStrip);
                }
            }
        }

        return summary;
    }

    private BigDecimal decimal(ResultSet resultSet, String column) throws SQLException {
        BigDecimal value = resultSet.getBigDecimal(column);
        return value == null ? null : value.stripTrailingZeros();
    }

    private boolean hasLocation(Double userLat, Double userLng) {
        return userLat != null && userLng != null;
    }

    private String distanceExpression(Double userLat, Double userLng, String latColumn, String lngColumn) {
        if (!hasLocation(userLat, userLng)) {
            return "NULL";
        }

        return "(6371 * acos(cos(radians(" + userLat + ")) * cos(radians(" + latColumn + ")) "
                + "* cos(radians(" + lngColumn + ") - radians(" + userLng + ")) "
                + "+ sin(radians(" + userLat + ")) * sin(radians(" + latColumn + "))))";
    }

    private String value(ResultSet resultSet, String column) throws SQLException {
        String value = resultSet.getString(column);
        return value == null ? "" : value.trim();
    }

    private String safeValue(ResultSet resultSet, String column, String fallback) throws SQLException {
        String value = value(resultSet, column);
        return value.isEmpty() ? fallback : value;
    }

    private String blankToNull(String value) {
        return value == null || value.trim().isEmpty() ? null : value.trim();
    }

    private String firstNonBlank(String... values) {
        for (String value : values) {
            if (value != null && !value.trim().isEmpty()) {
                return value.trim();
            }
        }
        return "";
    }

    private String deriveDosage(String medicineName) {
        if (medicineName != null) {
            Matcher matcher = DOSAGE_PATTERN.matcher(medicineName);
            if (matcher.find()) {
                return matcher.group(1).replaceAll("\\s+", " ").trim();
            }
        }
        return "";
    }

    private String defaultStripInfo(int tabletsPerStrip) {
        return tabletsPerStrip + " tablets/strip";
    }

    private String defaultPackageDescription(int unitsPerPack, String unitLabel) {
        return unitsPerPack + " " + firstNonBlank(unitLabel, "units") + "/pack";
    }

    private String prescriptionStatus(Boolean prescriptionRequired) {
        if (prescriptionRequired == null) {
            return "Not specified";
        }
        return prescriptionRequired.booleanValue() ? "Prescription required" : "Not required";
    }

    private String formatCount(int count) {
        if (count <= 0) {
            return "0 pharmacies";
        }
        return count == 1 ? "1 pharmacy" : count + " pharmacies";
    }

    private String formatDistance(BigDecimal distance) {
        if (distance == null) {
            return "N/A";
        }
        return formatDecimal(distance) + " km";
    }

    private String formatDecimal(BigDecimal value) {
        if (value == null) {
            return "";
        }

        BigDecimal normalized = value.stripTrailingZeros();
        if (normalized.scale() < 0) {
            normalized = normalized.setScale(0, RoundingMode.HALF_UP);
        }
        return normalized.toPlainString();
    }

    /** Returns up to 8 active categories, generic names, and brand names that have pharmacy listings. */
    public Map<String, List<Map<String, Object>>> getHomepageBrowseData() {
        final int groupLimit = 8;
        Map<String, List<Map<String, Object>>> data = new LinkedHashMap<String, List<Map<String, Object>>>();
        List<Map<String, Object>> categories = new ArrayList<Map<String, Object>>();
        List<Map<String, Object>> genericNames = new ArrayList<Map<String, Object>>();
        List<Map<String, Object>> brands = new ArrayList<Map<String, Object>>();
        data.put("categories", categories);
        data.put("genericNames", genericNames);
        data.put("brands", brands);

        String categorySql = buildHomepageBrowseSql(
                "COALESCE(NULLIF(TRIM(c.category), ''), NULLIF(TRIM(m.category), ''))");
        String genericSql = buildHomepageBrowseSql("NULLIF(TRIM(c.generic_name), '')");
        String brandSql = buildHomepageBrowseSql("NULLIF(TRIM(c.brand_name), '')");

        try (Connection connection = DBConnection.getConnection()) {
            categories.addAll(loadBrowseGroup(connection, categorySql, groupLimit));
            genericNames.addAll(loadBrowseGroup(connection, genericSql, groupLimit));
            brands.addAll(loadBrowseGroup(connection, brandSql, groupLimit));
        } catch (SQLException e) {
            return data;
        }

        return data;
    }

    /** Returns the public display name for a registered pharmacy ID, or null if not found. */
    public String getPharmacyNameById(int pharmacyId) {
        if (pharmacyId <= 0) {
            return null;
        }
        String sql = "SELECT name FROM public.pharmacies WHERE pharmacy_id = ? LIMIT 1";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, pharmacyId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    String name = value(resultSet, "name");
                    return name.isEmpty() ? null : name;
                }
            }
        } catch (SQLException e) {
            return null;
        }
        return null;
    }

    /** Returns up to 4 registered pharmacies with eligible published medicine listings (read-only, no PII). */
    public List<Map<String, Object>> getFeaturedPharmacies(Double userLat, Double userLng, int limit) {
        List<Map<String, Object>> pharmacies = new ArrayList<Map<String, Object>>();
        int safeLimit = limit <= 0 ? 4 : Math.min(limit, 4);
        boolean validLocation = isValidCoordinatePair(userLat, userLng);

        String sql = validLocation
                ? "SELECT pharmacy_id, pharmacy_name, pharmacy_address, listing_count, distance_km "
                        + "FROM ("
                        + "SELECT p.pharmacy_id AS pharmacy_id, p.name AS pharmacy_name, p.address AS pharmacy_address, "
                        + "COUNT(m.medicine_id) AS listing_count, "
                        + "CASE WHEN p.latitude IS NOT NULL AND p.longitude IS NOT NULL "
                        + "AND p.latitude BETWEEN -90 AND 90 AND p.longitude BETWEEN -180 AND 180 "
                        + "THEN (6371.0 * acos(LEAST(1.0, GREATEST(-1.0, "
                        + "cos(radians(?)) * cos(radians(p.latitude)) "
                        + "* cos(radians(p.longitude) - radians(?)) "
                        + "+ sin(radians(?)) * sin(radians(p.latitude)))))) "
                        + "ELSE NULL END AS distance_km "
                        + "FROM public.pharmacies p "
                        + "INNER JOIN public.medicines m "
                        + "ON LOWER(TRIM(m.pharmacy_email)) = LOWER(TRIM(p.email)) "
                        + "LEFT JOIN public.medicine_catalog c ON m.catalog_id = c.catalog_id "
                        + "WHERE NULLIF(TRIM(COALESCE(p.name, '')), '') IS NOT NULL "
                        + "AND NULLIF(TRIM(COALESCE(p.email, '')), '') IS NOT NULL "
                        + "AND (m.catalog_id IS NULL OR c.is_active = TRUE) "
                        + "GROUP BY p.pharmacy_id, p.name, p.address, p.latitude, p.longitude "
                        + "HAVING COUNT(m.medicine_id) > 0"
                        + ") featured "
                        + "ORDER BY distance_km ASC NULLS LAST, listing_count DESC, LOWER(TRIM(pharmacy_name)) ASC "
                        + "LIMIT ?"
                : "SELECT p.pharmacy_id AS pharmacy_id, p.name AS pharmacy_name, p.address AS pharmacy_address, "
                        + "COUNT(m.medicine_id) AS listing_count, "
                        + "NULL::DOUBLE PRECISION AS distance_km "
                        + "FROM public.pharmacies p "
                        + "INNER JOIN public.medicines m "
                        + "ON LOWER(TRIM(m.pharmacy_email)) = LOWER(TRIM(p.email)) "
                        + "LEFT JOIN public.medicine_catalog c ON m.catalog_id = c.catalog_id "
                        + "WHERE NULLIF(TRIM(COALESCE(p.name, '')), '') IS NOT NULL "
                        + "AND NULLIF(TRIM(COALESCE(p.email, '')), '') IS NOT NULL "
                        + "AND (m.catalog_id IS NULL OR c.is_active = TRUE) "
                        + "GROUP BY p.pharmacy_id, p.name, p.address "
                        + "HAVING COUNT(m.medicine_id) > 0 "
                        + "ORDER BY listing_count DESC, LOWER(TRIM(p.name)) ASC "
                        + "LIMIT ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            int index = 1;
            if (validLocation) {
                statement.setDouble(index++, userLat.doubleValue());
                statement.setDouble(index++, userLng.doubleValue());
                statement.setDouble(index++, userLat.doubleValue());
            }
            statement.setInt(index, safeLimit);

            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    Map<String, Object> pharmacy = new LinkedHashMap<String, Object>();
                    pharmacy.put("pharmacyId", Integer.valueOf(resultSet.getInt("pharmacy_id")));
                    pharmacy.put("name", value(resultSet, "pharmacy_name"));
                    pharmacy.put("address", value(resultSet, "pharmacy_address"));
                    pharmacy.put("listingCount", Integer.valueOf(resultSet.getInt("listing_count")));
                    double distanceVal = resultSet.getDouble("distance_km");
                    if (resultSet.wasNull() || !Double.isFinite(distanceVal)) {
                        pharmacy.put("distanceKm", null);
                    } else {
                        pharmacy.put("distanceKm", Double.valueOf(Math.max(0.0, distanceVal)));
                    }
                    pharmacies.add(pharmacy);
                }
            }
        } catch (SQLException e) {
            return new ArrayList<Map<String, Object>>();
        }

        return pharmacies;
    }

    private String buildHomepageBrowseSql(String valueExpression) {
        return "SELECT MIN(raw_name) AS display_name, COUNT(*) AS listing_count "
                + "FROM ("
                + "SELECT " + valueExpression + " AS raw_name "
                + "FROM public.medicines m "
                + "LEFT JOIN public.medicine_catalog c ON m.catalog_id = c.catalog_id "
                + "WHERE (m.catalog_id IS NULL OR c.is_active = TRUE) "
                + "AND (NULLIF(TRIM(COALESCE(m.pharmacy_name, '')), '') IS NOT NULL "
                + "OR NULLIF(TRIM(COALESCE(m.pharmacy_email, '')), '') IS NOT NULL)"
                + ") browse_source "
                + "WHERE raw_name IS NOT NULL "
                + "GROUP BY LOWER(raw_name) "
                + "ORDER BY COUNT(*) DESC, MIN(LOWER(raw_name)) ASC "
                + "LIMIT ?";
    }

    private List<Map<String, Object>> loadBrowseGroup(Connection connection, String sql, int limit) {
        List<Map<String, Object>> items = new ArrayList<Map<String, Object>>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    String displayName = value(resultSet, "display_name");
                    if (!displayName.isEmpty()) {
                        Map<String, Object> item = new LinkedHashMap<String, Object>();
                        item.put("name", displayName);
                        item.put("listingCount", Integer.valueOf(resultSet.getInt("listing_count")));
                        items.add(item);
                    }
                }
            }
        } catch (SQLException e) {
            return new ArrayList<Map<String, Object>>();
        }
        return items;
    }

    private boolean isValidCoordinatePair(Double lat, Double lng) {
        if (lat == null || lng == null) {
            return false;
        }
        double latValue = lat.doubleValue();
        double lngValue = lng.doubleValue();
        return Double.isFinite(latValue) && Double.isFinite(lngValue)
                && latValue >= -90.0 && latValue <= 90.0
                && lngValue >= -180.0 && lngValue <= 180.0;
    }

    private int parseInt(String value, int fallback) {
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return fallback;
        }
    }

    private static final class Summary {
        private int totalListings;
        private int inStockListings;
        private BigDecimal lowestPrice;
        private BigDecimal highestPrice;
        private BigDecimal avgDistance;
        private String manufacturer;
        private String stripInfo;
        private Integer tabletsPerStrip;
    }

    private static final class RowSnapshot {
        private final int medicineId;
        private final String name;
        private final String email;
        private final String address;
        private final String phone;
        private final BigDecimal price;
        private final BigDecimal distance;
        private final BigDecimal rating;
        private final int stock;

        private RowSnapshot(
                int medicineId,
                String name,
                String email,
                String address,
                String phone,
                BigDecimal price,
                BigDecimal distance,
                BigDecimal rating,
                int stock) {
            this.medicineId = medicineId;
            this.name = name;
            this.email = email;
            this.address = address;
            this.phone = phone;
            this.price = price;
            this.distance = distance;
            this.rating = rating;
            this.stock = stock;
        }
    }
}
