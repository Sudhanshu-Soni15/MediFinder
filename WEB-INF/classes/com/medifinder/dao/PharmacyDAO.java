package com.medifinder.dao;

import com.medifinder.util.DBConnection;
import com.medifinder.util.PasswordUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

public class PharmacyDAO {

    // Returns null if email already exists, else returns pharmacy name
    public String registerPharmacy(String name, String address, String phone,
                                    String email, String password, double latitude, double longitude) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("Password must not be empty.");
        }
        String checkSql = "SELECT pharmacy_id FROM pharmacies WHERE email = ?";
        String insertSql = "INSERT INTO pharmacies (name, address, phone, email, password, latitude, longitude) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {

            try (PreparedStatement check = conn.prepareStatement(checkSql)) {
                check.setString(1, email);
                try (ResultSet rs = check.executeQuery()) {
                    if (rs.next()) return null; // already registered
                }
            }

            String hashedPassword = PasswordUtil.hashPassword(password);

            try (PreparedStatement insert = conn.prepareStatement(insertSql)) {
                insert.setString(1, name);
                insert.setString(2, address);
                insert.setString(3, phone);
                insert.setString(4, email);
                insert.setString(5, hashedPassword);
                insert.setDouble(6, latitude);
                insert.setDouble(7, longitude);
                insert.executeUpdate();
            }

            return name;

        } catch (SQLException e) {
            throw new IllegalStateException("Failed to register pharmacy.", e);
        }
    }

    // Returns pharmacy name if credentials match, null if not found
    public String[] loginPharmacy(String email, String password) {
        if (email == null || email.isEmpty() || password == null || password.isEmpty()) {
            return null;
        }

        String sql = "SELECT pharmacy_id, name, password FROM pharmacies WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int pharmacyId = rs.getInt("pharmacy_id");
                    String storedPassword = rs.getString("password");
                    if (storedPassword == null || storedPassword.isEmpty()) {
                        return null;
                    }

                    final boolean authenticated;
                    final boolean shouldUpgradeHash;
                    if (PasswordUtil.hasEncodedPrefix(storedPassword)) {
                        authenticated = PasswordUtil.verifyPassword(password, storedPassword);
                        shouldUpgradeHash = authenticated && PasswordUtil.needsRehash(storedPassword);
                    } else {
                        authenticated = PasswordUtil.verifyLegacyPlaintext(password, storedPassword);
                        shouldUpgradeHash = authenticated;
                    }

                    if (!authenticated) {
                        return null;
                    }

                    if (shouldUpgradeHash) {
                        upgradePharmacyPasswordHash(conn, pharmacyId, storedPassword, PasswordUtil.hashPassword(password));
                    }

                    return new String[]{ rs.getString("name"), "PHARMACY" };
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to login pharmacy.", e);
        }
        return null;
    }

    private void upgradePharmacyPasswordHash(Connection conn, int pharmacyId, String oldStoredPassword, String newHash) {
        String updateSql = "UPDATE pharmacies SET password = ? WHERE pharmacy_id = ? AND password = ?";
        try (PreparedStatement update = conn.prepareStatement(updateSql)) {
            update.setString(1, newHash);
            update.setInt(2, pharmacyId);
            update.setString(3, oldStoredPassword);
            update.executeUpdate();
        } catch (SQLException ignored) {
            // Do not block a verified login; the one-time migration CLI can retry safely.
        }
    }

    public List<Map<String, String>> getAllPharmacies() {
        List<Map<String, String>> pharmacies = new ArrayList<Map<String, String>>();
        String sql = "SELECT pharmacy_id, name, address, phone, email, latitude, longitude "
                + "FROM pharmacies ORDER BY pharmacy_id ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<String, String>();
                row.put("pharmacy_id", String.valueOf(rs.getInt("pharmacy_id")));
                row.put("name", safe(rs, "name"));
                row.put("address", safe(rs, "address"));
                row.put("phone", safe(rs, "phone"));
                row.put("email", safe(rs, "email"));
                row.put("latitude", safe(rs, "latitude"));
                row.put("longitude", safe(rs, "longitude"));
                pharmacies.add(row);
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load pharmacies.", e);
        }

        return pharmacies;
    }

    public Map<String, String> getPharmacyDetails(String pharmacyName) {
        Map<String, String> details = new LinkedHashMap<String, String>();
        if (pharmacyName == null || pharmacyName.trim().isEmpty()) {
            return details;
        }

        String sql = "SELECT address, phone, latitude, longitude FROM pharmacies WHERE name = ? LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, pharmacyName.trim());

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    details.put("address", safe(rs, "address"));
                    details.put("phone", safe(rs, "phone"));
                    details.put("latitude", safe(rs, "latitude"));
                    details.put("longitude", safe(rs, "longitude"));
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to load pharmacy details.", e);
        }

        return details;
    }

    public boolean deletePharmacy(int pharmacyId) {
        String selectSql = "SELECT email FROM pharmacies WHERE pharmacy_id = ?";
        String deleteMedicinesSql = "DELETE FROM public.medicines WHERE pharmacy_email = ?";
        String deleteCartSql = "DELETE FROM public.mf_cart_items WHERE pharmacy_email = ?";
        String deletePharmacySql = "DELETE FROM pharmacies WHERE pharmacy_id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String pharmacyEmail = null;

                try (PreparedStatement select = conn.prepareStatement(selectSql)) {
                    select.setInt(1, pharmacyId);
                    try (ResultSet rs = select.executeQuery()) {
                        if (rs.next()) {
                            pharmacyEmail = safe(rs, "email");
                        } else {
                            conn.rollback();
                            return false;
                        }
                    }
                }

                try (PreparedStatement deleteMedicines = conn.prepareStatement(deleteMedicinesSql)) {
                    deleteMedicines.setString(1, pharmacyEmail);
                    deleteMedicines.executeUpdate();
                }

                try (PreparedStatement deleteCart = conn.prepareStatement(deleteCartSql)) {
                    deleteCart.setString(1, pharmacyEmail);
                    deleteCart.executeUpdate();
                }

                try (PreparedStatement deletePharmacy = conn.prepareStatement(deletePharmacySql)) {
                    deletePharmacy.setInt(1, pharmacyId);
                    boolean deleted = deletePharmacy.executeUpdate() > 0;
                    conn.commit();
                    return deleted;
                }
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Failed to delete pharmacy.", e);
        }
    }

    private String safe(ResultSet rs, String col) throws SQLException {
        String v = rs.getString(col);
        return v == null ? "" : v.trim();
    }
}
