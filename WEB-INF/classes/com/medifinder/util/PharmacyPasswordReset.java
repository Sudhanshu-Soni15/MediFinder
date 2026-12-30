package com.medifinder.util;

import java.io.Console;
import java.security.SecureRandom;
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
    private static final int TEMP_PASSWORD_LENGTH = 16;
    private static final char[] UPPER_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ".toCharArray();
    private static final char[] LOWER_CHARS = "abcdefghijkmnopqrstuvwxyz".toCharArray();
    private static final char[] DIGIT_CHARS = "23456789".toCharArray();
    private static final char[] SYMBOL_CHARS = "@#$%&*!?".toCharArray();
    private static final char[] ALL_CHARS = (
            new String(UPPER_CHARS) + new String(LOWER_CHARS)
                    + new String(DIGIT_CHARS) + new String(SYMBOL_CHARS)).toCharArray();
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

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

    /** Generates a cryptographically random 16-character password meeting pharmacy password rules. */
    public static char[] generateTemporaryPassword() {
        char[] password = new char[TEMP_PASSWORD_LENGTH];
        synchronized (SECURE_RANDOM) {
            password[0] = UPPER_CHARS[SECURE_RANDOM.nextInt(UPPER_CHARS.length)];
            password[1] = LOWER_CHARS[SECURE_RANDOM.nextInt(LOWER_CHARS.length)];
            password[2] = DIGIT_CHARS[SECURE_RANDOM.nextInt(DIGIT_CHARS.length)];
            password[3] = SYMBOL_CHARS[SECURE_RANDOM.nextInt(SYMBOL_CHARS.length)];
            for (int i = 4; i < password.length; i++) {
                password[i] = ALL_CHARS[SECURE_RANDOM.nextInt(ALL_CHARS.length)];
            }
            // Fisher-Yates shuffle so required character classes are not fixed in positions 0..3.
            for (int i = password.length - 1; i > 0; i--) {
                int j = SECURE_RANDOM.nextInt(i + 1);
                char swap = password[i];
                password[i] = password[j];
                password[j] = swap;
            }
        }
        return password;
    }

    /** Resets a single pharmacy password by ID inside a transaction and clears the password char array. */
    public static ResetResult resetPasswordById(Connection conn, int pharmacyId, char[] newPassword)
            throws SQLException {
        try {
            if (pharmacyId <= 0) {
                return ResetResult.failure("A valid pharmacy ID is required.");
            }
            if (!isValidPassword(newPassword)) {
                return ResetResult.failure(
                        "Password must contain at least 8 characters, one uppercase letter, one lowercase letter, and one number.");
            }

            boolean previousAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                String pharmacyName;
                String selectSql = "SELECT name FROM public.pharmacies WHERE pharmacy_id = ? FOR UPDATE";
                try (PreparedStatement select = conn.prepareStatement(selectSql)) {
                    select.setInt(1, pharmacyId);
                    try (ResultSet rs = select.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return ResetResult.notFound("Pharmacy account not found.");
                        }
                        String rawName = rs.getString("name");
                        pharmacyName = rawName == null ? "Pharmacy" : rawName.trim();
                    }
                }

                String hashedPassword = PasswordUtil.hashPassword(newPassword);
                int updated;
                String updateSql = "UPDATE public.pharmacies SET password = ? WHERE pharmacy_id = ?";
                try (PreparedStatement update = conn.prepareStatement(updateSql)) {
                    update.setString(1, hashedPassword);
                    update.setInt(2, pharmacyId);
                    updated = update.executeUpdate();
                }

                if (updated != 1) {
                    conn.rollback();
                    return ResetResult.failure("Expected exactly 1 pharmacy account to be updated. Rolled back.");
                }

                conn.commit();
                return ResetResult.ok("Password updated successfully for 1 pharmacy account.", pharmacyName);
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
        public final boolean notFound;
        public final String message;
        public final String pharmacyName;

        private ResetResult(boolean success, boolean notFound, String message, String pharmacyName) {
            this.success = success;
            this.notFound = notFound;
            this.message = message;
            this.pharmacyName = pharmacyName;
        }

        private static ResetResult ok(String message) {
            return new ResetResult(true, false, message, null);
        }

        private static ResetResult ok(String message, String pharmacyName) {
            return new ResetResult(true, false, message, pharmacyName);
        }

        private static ResetResult failure(String message) {
            return new ResetResult(false, false, message, null);
        }

        private static ResetResult notFound(String message) {
            return new ResetResult(false, true, message, null);
        }
    }
}
