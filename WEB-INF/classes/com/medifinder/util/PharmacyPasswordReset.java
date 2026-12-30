package com.medifinder.util;

import java.io.Console;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Arrays;

/**
 * Manual administrator CLI utility for resetting a forgotten pharmacy account password.
 * Never invoked automatically during application startup and never exposes existing passwords or hashes.
 *
 * Usage (from a normal terminal with an interactive console):
 *   java -cp "WEB-INF\classes;WEB-INF\lib\*" com.medifinder.util.PharmacyPasswordReset
 */
public final class PharmacyPasswordReset {

    private static final int MIN_PASSWORD_LENGTH = 8;

    private PharmacyPasswordReset() {
    }

    public static void main(String[] args) {
        if (args.length > 0) {
            System.err.println("This utility does not accept command-line arguments.");
            System.err.println("Run interactively from a normal terminal so password input stays hidden.");
            System.exit(2);
            return;
        }

        Console console = System.console();
        if (console == null) {
            System.err.println("Secure console is unavailable. Run this utility from a normal interactive terminal so password input remains hidden.");
            System.exit(1);
            return;
        }

        System.out.println("MediFinder Manual Pharmacy Password Reset");
        System.out.println("Verify pharmacy account ownership out-of-band before resetting a password.");

        String rawEmail = console.readLine("Pharmacy email: ");
        String email = rawEmail == null ? "" : rawEmail.trim();
        if (email.isEmpty()) {
            System.err.println("Pharmacy email is required. No changes were made.");
            System.exit(1);
            return;
        }

        // Confirm the account exists before prompting for a new password.
        try (Connection conn = DBConnection.getConnection()) {
            Integer existingId = findUniquePharmacyId(conn, email, false);
            if (existingId == null) {
                System.err.println("No unique pharmacy account was found for that email. No changes were made.");
                System.exit(1);
                return;
            }
        } catch (SQLException | RuntimeException ex) {
            System.err.println("Database error while checking pharmacy account: " + ex.getClass().getSimpleName());
            System.exit(1);
            return;
        }

        char[] newPassword = null;
        char[] confirmPassword = null;
        try {
            newPassword = console.readPassword("New password: ");
            confirmPassword = console.readPassword("Confirm new password: ");

            try (Connection conn = DBConnection.getConnection()) {
                ResetResult result = resetPassword(conn, email, newPassword, confirmPassword);
                if (result.success) {
                    System.out.println(result.message);
                } else {
                    System.err.println(result.message);
                    System.exit(1);
                }
            }
        } catch (SQLException | RuntimeException ex) {
            System.err.println("Password reset failed and was rolled back: " + ex.getClass().getSimpleName());
            System.exit(1);
        } finally {
            clearChars(newPassword);
            clearChars(confirmPassword);
        }
    }

    /**
     * Validates inputs, hashes with PasswordUtil, updates exactly one pharmacy row inside a transaction,
     * and commits on success or rolls back on any error. Clears password char arrays in finally.
     */
    public static ResetResult resetPassword(
            Connection conn,
            String rawEmail,
            char[] newPassword,
            char[] confirmPassword) throws SQLException {

        try {
            String email = rawEmail == null ? "" : rawEmail.trim();
            if (email.isEmpty()) {
                return ResetResult.failure("Pharmacy email is required. No changes were made.");
            }
            if (newPassword == null || newPassword.length == 0 || confirmPassword == null || confirmPassword.length == 0) {
                return ResetResult.failure("New password and confirmation are required. No changes were made.");
            }
            if (!Arrays.equals(newPassword, confirmPassword)) {
                return ResetResult.failure("Passwords do not match. No changes were made.");
            }
            if (!isValidPassword(newPassword)) {
                return ResetResult.failure(
                        "Password must contain at least 8 characters, one uppercase letter, one lowercase letter, and one number.");
            }

            boolean previousAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                Integer pharmacyId = findUniquePharmacyId(conn, email, true);
                if (pharmacyId == null) {
                    conn.rollback();
                    return ResetResult.failure("No unique pharmacy account was found for that email. No changes were made.");
                }

                String hashedPassword = PasswordUtil.hashPassword(newPassword);
                String updateSql = "UPDATE public.pharmacies SET password = ? WHERE pharmacy_id = ?";
                int updated;
                try (PreparedStatement update = conn.prepareStatement(updateSql)) {
                    update.setString(1, hashedPassword);
                    update.setInt(2, pharmacyId.intValue());
                    updated = update.executeUpdate();
                }

                if (updated != 1) {
                    conn.rollback();
                    return ResetResult.failure("Expected exactly 1 pharmacy account to be updated. Rolled back.");
                }

                conn.commit();
                return ResetResult.ok("Password updated successfully for 1 pharmacy account.");
            } catch (SQLException | RuntimeException ex) {
                try {
                    conn.rollback();
                } catch (SQLException rollbackEx) {
                    ex.addSuppressed(rollbackEx);
                }
                throw ex;
            } finally {
                try {
                    conn.setAutoCommit(previousAutoCommit);
                } catch (SQLException ignored) {
                    // Connection cleanup must not obscure the original result or exception.
                }
            }
        } finally {
            clearChars(newPassword);
            clearChars(confirmPassword);
        }
    }

    /** Matches pharmacy_signup.jsp rule: 8+ chars with at least one lowercase, uppercase, and digit. */
    public static boolean isValidPassword(char[] password) {
        if (password == null || password.length < MIN_PASSWORD_LENGTH) {
            return false;
        }
        boolean hasLower = false;
        boolean hasUpper = false;
        boolean hasDigit = false;
        for (char ch : password) {
            if (ch >= 'a' && ch <= 'z') {
                hasLower = true;
            } else if (ch >= 'A' && ch <= 'Z') {
                hasUpper = true;
            } else if (ch >= '0' && ch <= '9') {
                hasDigit = true;
            }
        }
        return hasLower && hasUpper && hasDigit;
    }

    private static Integer findUniquePharmacyId(Connection conn, String email, boolean forUpdate) throws SQLException {
        String sql = "SELECT pharmacy_id FROM public.pharmacies "
                + "WHERE LOWER(TRIM(email)) = LOWER(TRIM(?)) "
                + (forUpdate ? "FOR UPDATE" : "LIMIT 2");
        try (PreparedStatement select = conn.prepareStatement(sql)) {
            select.setString(1, email);
            try (ResultSet rs = select.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                int id = rs.getInt("pharmacy_id");
                if (rs.next()) {
                    // Ambiguous duplicate email: refuse to modify any row.
                    return null;
                }
                return Integer.valueOf(id);
            }
        }
    }

    private static void clearChars(char[] chars) {
        if (chars != null) {
            Arrays.fill(chars, '\0');
        }
    }

    /** Non-sensitive outcome of a manual reset attempt. */
    public static final class ResetResult {
        public final boolean success;
        public final String message;

        private ResetResult(boolean success, String message) {
            this.success = success;
            this.message = message;
        }

        private static ResetResult ok(String message) {
            return new ResetResult(true, message);
        }

        private static ResetResult failure(String message) {
            return new ResetResult(false, message);
        }
    }
}
