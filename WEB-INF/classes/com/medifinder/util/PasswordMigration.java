package com.medifinder.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Manual, idempotent one-time migration CLI for legacy plaintext passwords.
 * Never invoked automatically during application startup.
 *
 * Usage:
 *   java ... com.medifinder.util.PasswordMigration --dry-run
 *   java ... com.medifinder.util.PasswordMigration --apply
 */
public final class PasswordMigration {

    private PasswordMigration() {
    }

    public static void main(String[] args) {
        final boolean apply;
        if (args.length == 0 || (args.length == 1 && "--dry-run".equals(args[0]))) {
            apply = false;
        } else if (args.length == 1 && "--apply".equals(args[0])) {
            apply = true;
        } else {
            System.err.println("Usage: PasswordMigration [--dry-run | --apply]");
            System.exit(2);
            return;
        }

        System.out.println("MediFinder password migration mode: " + (apply ? "APPLY" : "DRY-RUN"));

        try (Connection conn = DBConnection.getConnection()) {
            MigrationReport report = migrate(conn, apply);
            System.out.println(report.formatSummary(apply));
            if (report.users.malformed > 0 || report.pharmacies.malformed > 0) {
                System.out.println("WARNING: Some records had malformed encoded hashes and were left untouched.");
            }
        } catch (Exception ex) {
            System.err.println("Password migration failed and was rolled back (if applying): "
                    + ex.getClass().getSimpleName());
            System.exit(1);
        }
    }

    /** Executes dry-run inspection or transactional hashing of legacy plaintext passwords. */
    public static MigrationReport migrate(Connection conn, boolean apply) throws SQLException {
        boolean previousAutoCommit = conn.getAutoCommit();
        boolean previousReadOnly = conn.isReadOnly();
        MigrationReport report = new MigrationReport();

        try {
            if (apply) {
                conn.setReadOnly(false);
                conn.setAutoCommit(false);
            } else {
                conn.setReadOnly(true);
            }

            report.users = processUsers(conn, apply);
            report.pharmacies = processPharmacies(conn, apply);

            if (apply) {
                conn.commit();
            }
            return report;
        } catch (SQLException | RuntimeException ex) {
            if (apply) {
                try {
                    conn.rollback();
                } catch (SQLException rollbackEx) {
                    ex.addSuppressed(rollbackEx);
                }
            }
            throw ex;
        } finally {
            try {
                conn.setAutoCommit(previousAutoCommit);
            } catch (SQLException ignored) {
                // Connection cleanup must not obscure the original result or exception.
            }
            try {
                conn.setReadOnly(previousReadOnly);
            } catch (SQLException ignored) {
                // Connection cleanup must not obscure the original result or exception.
            }
        }
    }

    private static TableStats processUsers(Connection conn, boolean apply) throws SQLException {
        TableStats stats = new TableStats("users");
        String selectSql = apply
                ? "SELECT user_id, password, auth_provider FROM public.users ORDER BY user_id ASC FOR UPDATE"
                : "SELECT user_id, password, auth_provider FROM public.users ORDER BY user_id ASC";
        String updateSql = "UPDATE public.users SET password = ? WHERE user_id = ? AND password = ? "
                + "AND LOWER(TRIM(COALESCE(auth_provider, ''))) <> 'google'";

        List<PendingUpdate> pending = new ArrayList<PendingUpdate>();
        try (PreparedStatement select = conn.prepareStatement(selectSql);
             ResultSet rs = select.executeQuery()) {
            while (rs.next()) {
                stats.total++;
                int id = rs.getInt("user_id");
                String password = rs.getString("password");
                String authProvider = rs.getString("auth_provider");
                if (authProvider != null && "google".equalsIgnoreCase(authProvider.trim())) {
                    stats.skippedOAuth++;
                } else if (password == null || password.isEmpty()) {
                    stats.skippedEmpty++;
                } else if (PasswordUtil.isEncodedHash(password)) {
                    stats.alreadyHashed++;
                } else if (PasswordUtil.hasEncodedPrefix(password)) {
                    stats.malformed++;
                } else {
                    stats.toMigrate++;
                    if (apply) {
                        pending.add(new PendingUpdate(id, password));
                    }
                }
            }
        }

        if (apply && !pending.isEmpty()) {
            try (PreparedStatement update = conn.prepareStatement(updateSql)) {
                for (PendingUpdate row : pending) {
                    String hashed = PasswordUtil.hashPassword(row.oldPlaintext);
                    update.setString(1, hashed);
                    update.setInt(2, row.id);
                    update.setString(3, row.oldPlaintext);
                    stats.migrated += update.executeUpdate();
                }
            }
        }

        return stats;
    }

    private static TableStats processPharmacies(Connection conn, boolean apply) throws SQLException {
        TableStats stats = new TableStats("pharmacies");
        String selectSql = apply
                ? "SELECT pharmacy_id, password FROM public.pharmacies ORDER BY pharmacy_id ASC FOR UPDATE"
                : "SELECT pharmacy_id, password FROM public.pharmacies ORDER BY pharmacy_id ASC";
        String updateSql = "UPDATE public.pharmacies SET password = ? WHERE pharmacy_id = ? AND password = ?";

        List<PendingUpdate> pending = new ArrayList<PendingUpdate>();
        try (PreparedStatement select = conn.prepareStatement(selectSql);
             ResultSet rs = select.executeQuery()) {
            while (rs.next()) {
                stats.total++;
                int id = rs.getInt("pharmacy_id");
                String password = rs.getString("password");
                if (password == null || password.isEmpty()) {
                    stats.skippedEmpty++;
                } else if (PasswordUtil.isEncodedHash(password)) {
                    stats.alreadyHashed++;
                } else if (PasswordUtil.hasEncodedPrefix(password)) {
                    stats.malformed++;
                } else {
                    stats.toMigrate++;
                    if (apply) {
                        pending.add(new PendingUpdate(id, password));
                    }
                }
            }
        }

        if (apply && !pending.isEmpty()) {
            try (PreparedStatement update = conn.prepareStatement(updateSql)) {
                for (PendingUpdate row : pending) {
                    String hashed = PasswordUtil.hashPassword(row.oldPlaintext);
                    update.setString(1, hashed);
                    update.setInt(2, row.id);
                    update.setString(3, row.oldPlaintext);
                    stats.migrated += update.executeUpdate();
                }
            }
        }

        return stats;
    }

    private static final class PendingUpdate {
        private final int id;
        private final String oldPlaintext;

        private PendingUpdate(int id, String oldPlaintext) {
            this.id = id;
            this.oldPlaintext = oldPlaintext;
        }
    }

    /** Non-sensitive aggregate migration counts. */
    public static final class MigrationReport {
        public TableStats users = new TableStats("users");
        public TableStats pharmacies = new TableStats("pharmacies");

        public String formatSummary(boolean applied) {
            return users.formatLine(applied) + System.lineSeparator() + pharmacies.formatLine(applied);
        }
    }

    /** Non-sensitive per-table migration counts. */
    public static final class TableStats {
        public final String tableName;
        public int total;
        public int alreadyHashed;
        public int skippedOAuth;
        public int skippedEmpty;
        public int malformed;
        public int toMigrate;
        public int migrated;

        public TableStats(String tableName) {
            this.tableName = tableName;
        }

        public String formatLine(boolean applied) {
            return "Table " + tableName
                    + ": total=" + total
                    + ", alreadyHashed=" + alreadyHashed
                    + ", skippedOAuth=" + skippedOAuth
                    + ", skippedEmpty=" + skippedEmpty
                    + ", malformed=" + malformed
                    + ", toMigrate=" + toMigrate
                    + (applied ? ", migrated=" + migrated : ", migrated=0 (dry-run)");
        }
    }
}
