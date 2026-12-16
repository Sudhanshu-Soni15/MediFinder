package com.medifinder.dao;

import com.medifinder.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class MedicineCatalogDAO {

    private static final String CATALOG_COLUMNS =
            "catalog_id, medicine_name, generic_name, brand_name, manufacturer, category, "
                    + "composition, strength, dosage_form, package_description, units_per_pack, "
                    + "unit_label, image_path, description, key_benefits, directions_for_use, "
                    + "safety_information, prescription_required, is_active, created_at, updated_at";

    /** Returns all active catalogue entries ordered by medicine name. */
    public List<Map<String, Object>> getAllActiveMedicines() {
        List<Map<String, Object>> medicines = new ArrayList<Map<String, Object>>();
        String sql = "SELECT " + CATALOG_COLUMNS
                + " FROM public.medicine_catalog WHERE is_active = TRUE ORDER BY medicine_name";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {

            while (resultSet.next()) {
                medicines.add(readCatalogueRecord(resultSet));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load active medicine catalogue entries.", e);
        }

        return medicines;
    }

    /** Returns active and inactive catalogue entries, with active entries first. */
    public List<Map<String, Object>> getAllMedicinesForAdmin() {
        List<Map<String, Object>> medicines = new ArrayList<Map<String, Object>>();
        String sql = "SELECT " + CATALOG_COLUMNS
                + " FROM public.medicine_catalog ORDER BY is_active DESC, medicine_name ASC";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {

            while (resultSet.next()) {
                medicines.add(readCatalogueRecord(resultSet));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load medicine catalogue entries for admin.", e);
        }

        return medicines;
    }

    /** Inserts a catalogue entry and returns its generated catalog ID. */
    public int addMedicine(Map<String, Object> medicine) {
        String sql = "INSERT INTO public.medicine_catalog "
                + "(medicine_name, generic_name, brand_name, manufacturer, category, composition, "
                + "strength, dosage_form, package_description, units_per_pack, unit_label, image_path, "
                + "description, key_benefits, directions_for_use, safety_information, "
                + "prescription_required, is_active) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bindMedicineFields(statement, medicine, true);

            if (statement.executeUpdate() != 1) {
                throw new IllegalStateException("Medicine catalogue insert did not create exactly one record.");
            }

            try (ResultSet generatedKeys = statement.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    int catalogId = generatedKeys.getInt(1);
                    if (!generatedKeys.wasNull()) {
                        return catalogId;
                    }
                }
                throw new IllegalStateException("Medicine catalogue insert did not return a catalog ID.");
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to add medicine to the catalogue.", e);
        }
    }

    /** Updates editable catalogue fields and returns whether one record was updated. */
    public boolean updateMedicine(int catalogId, Map<String, Object> medicine) {
        String sql = "UPDATE public.medicine_catalog SET "
                + "medicine_name = ?, generic_name = ?, brand_name = ?, manufacturer = ?, category = ?, "
                + "composition = ?, strength = ?, dosage_form = ?, package_description = ?, "
                + "units_per_pack = ?, unit_label = ?, image_path = ?, description = ?, key_benefits = ?, "
                + "directions_for_use = ?, safety_information = ?, prescription_required = ?, "
                + "is_active = COALESCE(?, is_active), updated_at = CURRENT_TIMESTAMP "
                + "WHERE catalog_id = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            int nextIndex = bindMedicineFields(statement, medicine, false);
            statement.setInt(nextIndex, catalogId);
            return statement.executeUpdate() == 1;
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to update medicine in the catalogue.", e);
        }
    }

    /** Changes a catalogue entry's active status without deleting the record. */
    public boolean setMedicineActive(int catalogId, boolean active) {
        String sql = "UPDATE public.medicine_catalog "
                + "SET is_active = ?, updated_at = CURRENT_TIMESTAMP WHERE catalog_id = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setBoolean(1, active);
            statement.setInt(2, catalogId);
            return statement.executeUpdate() == 1;
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to change medicine catalogue active status.", e);
        }
    }

    /** Returns a complete catalogue entry, including inactive entries, or null if not found. */
    public Map<String, Object> getMedicineByCatalogId(int catalogId) {
        String sql = "SELECT " + CATALOG_COLUMNS
                + " FROM public.medicine_catalog WHERE catalog_id = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, catalogId);

            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return readCatalogueRecord(resultSet);
                }
                return null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load medicine catalogue entry.", e);
        }
    }

    /** Returns active FAQs for a catalogue entry in their configured display order. */
    public List<Map<String, Object>> getFAQsByCatalogId(int catalogId) {
        List<Map<String, Object>> faqs = new ArrayList<Map<String, Object>>();
        String sql = "SELECT faq_id, catalog_id, question, answer, display_order, created_at "
                + "FROM public.medicine_catalog_faqs "
                + "WHERE catalog_id = ? AND is_active = TRUE "
                + "ORDER BY display_order ASC, faq_id ASC";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, catalogId);

            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    Map<String, Object> faq = new LinkedHashMap<String, Object>();
                    faq.put("faq_id", resultSet.getInt("faq_id"));
                    faq.put("catalog_id", resultSet.getInt("catalog_id"));
                    faq.put("question", resultSet.getString("question"));
                    faq.put("answer", resultSet.getString("answer"));
                    faq.put("display_order", nullableInteger(resultSet, "display_order"));
                    faq.put("created_at", resultSet.getTimestamp("created_at"));
                    faqs.add(faq);
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load medicine catalogue FAQs.", e);
        }

        return faqs;
    }

    private Map<String, Object> readCatalogueRecord(ResultSet resultSet) throws SQLException {
        Map<String, Object> medicine = new LinkedHashMap<String, Object>();
        medicine.put("catalog_id", resultSet.getInt("catalog_id"));
        medicine.put("medicine_name", resultSet.getString("medicine_name"));
        medicine.put("generic_name", resultSet.getString("generic_name"));
        medicine.put("brand_name", resultSet.getString("brand_name"));
        medicine.put("manufacturer", resultSet.getString("manufacturer"));
        medicine.put("category", resultSet.getString("category"));
        medicine.put("composition", resultSet.getString("composition"));
        medicine.put("strength", resultSet.getString("strength"));
        medicine.put("dosage_form", resultSet.getString("dosage_form"));
        medicine.put("package_description", resultSet.getString("package_description"));
        medicine.put("units_per_pack", nullableInteger(resultSet, "units_per_pack"));
        medicine.put("unit_label", resultSet.getString("unit_label"));
        medicine.put("image_path", resultSet.getString("image_path"));
        medicine.put("description", resultSet.getString("description"));
        medicine.put("key_benefits", resultSet.getString("key_benefits"));
        medicine.put("directions_for_use", resultSet.getString("directions_for_use"));
        medicine.put("safety_information", resultSet.getString("safety_information"));
        medicine.put("prescription_required", nullableBoolean(resultSet, "prescription_required"));
        medicine.put("is_active", resultSet.getBoolean("is_active"));
        medicine.put("created_at", resultSet.getTimestamp("created_at"));
        medicine.put("updated_at", resultSet.getTimestamp("updated_at"));
        return medicine;
    }

    private Integer nullableInteger(ResultSet resultSet, String columnName) throws SQLException {
        int value = resultSet.getInt(columnName);
        return resultSet.wasNull() ? null : Integer.valueOf(value);
    }

    private Boolean nullableBoolean(ResultSet resultSet, String columnName) throws SQLException {
        boolean value = resultSet.getBoolean(columnName);
        return resultSet.wasNull() ? null : Boolean.valueOf(value);
    }

    /** Binds insert/update fields in the same order as the catalogue SQL statements. */
    private int bindMedicineFields(PreparedStatement statement, Map<String, Object> medicine,
            boolean defaultActive) throws SQLException {
        int index = 1;
        setNullableString(statement, index++, medicine.get("medicine_name"));
        setNullableString(statement, index++, medicine.get("generic_name"));
        setNullableString(statement, index++, medicine.get("brand_name"));
        setNullableString(statement, index++, medicine.get("manufacturer"));
        setNullableString(statement, index++, medicine.get("category"));
        setNullableString(statement, index++, medicine.get("composition"));
        setNullableString(statement, index++, medicine.get("strength"));
        setNullableString(statement, index++, medicine.get("dosage_form"));
        setNullableString(statement, index++, medicine.get("package_description"));
        setNullableInteger(statement, index++, medicine.get("units_per_pack"));
        setNullableString(statement, index++, medicine.get("unit_label"));
        setNullableString(statement, index++, medicine.get("image_path"));
        setNullableString(statement, index++, medicine.get("description"));
        setNullableString(statement, index++, medicine.get("key_benefits"));
        setNullableString(statement, index++, medicine.get("directions_for_use"));
        setNullableString(statement, index++, medicine.get("safety_information"));
        setNullableBoolean(statement, index++, medicine.get("prescription_required"));

        if (defaultActive && medicine.get("is_active") == null) {
            statement.setBoolean(index++, true);
        } else {
            setNullableBoolean(statement, index++, medicine.get("is_active"));
        }
        return index;
    }

    private void setNullableString(PreparedStatement statement, int index, Object value) throws SQLException {
        statement.setString(index, value == null ? null : String.valueOf(value));
    }

    private void setNullableInteger(PreparedStatement statement, int index, Object value) throws SQLException {
        if (value == null) {
            statement.setNull(index, Types.INTEGER);
        } else if (value instanceof Number) {
            statement.setInt(index, ((Number) value).intValue());
        } else {
            String text = String.valueOf(value).trim();
            if (text.isEmpty()) {
                statement.setNull(index, Types.INTEGER);
            } else {
                statement.setInt(index, Integer.parseInt(text));
            }
        }
    }

    private void setNullableBoolean(PreparedStatement statement, int index, Object value) throws SQLException {
        if (value == null) {
            statement.setNull(index, Types.BOOLEAN);
        } else if (value instanceof Boolean) {
            statement.setBoolean(index, ((Boolean) value).booleanValue());
        } else {
            String text = String.valueOf(value).trim();
            if (text.isEmpty()) {
                statement.setNull(index, Types.BOOLEAN);
            } else if (!"true".equalsIgnoreCase(text) && !"false".equalsIgnoreCase(text)) {
                throw new IllegalArgumentException("Boolean catalogue value must be true or false.");
            } else {
                statement.setBoolean(index, Boolean.parseBoolean(text));
            }
        }
    }
}
