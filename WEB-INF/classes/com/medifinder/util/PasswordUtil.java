package com.medifinder.util;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/** Shared PBKDF2-HMAC-SHA256 password hashing and constant-time verification utility. */
public final class PasswordUtil {

    public static final String ALGORITHM_ID = "pbkdf2_sha256";
    public static final String ENCODED_PREFIX = ALGORITHM_ID + "$";
    public static final int ITERATIONS = 600_000;

    private static final String JCA_ALGORITHM = "PBKDF2WithHmacSHA256";
    private static final int SALT_BYTES = 16;
    private static final int KEY_BYTES = 32;
    private static final int KEY_BITS = KEY_BYTES * 8;
    private static final int MIN_ACCEPTED_ITERATIONS = 100_000;
    private static final int MAX_ACCEPTED_ITERATIONS = 5_000_000;
    private static final int MIN_SALT_BYTES = 16;
    private static final int MAX_SALT_BYTES = 64;
    private static final int MIN_HASH_BYTES = 32;
    private static final int MAX_HASH_BYTES = 64;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private PasswordUtil() {
    }

    /** Hashes a non-empty password into pbkdf2_sha256$iterations$base64Salt$base64Hash. */
    public static String hashPassword(String plainPassword) {
        if (plainPassword == null || plainPassword.isEmpty()) {
            throw new IllegalArgumentException("Password must not be empty.");
        }
        char[] passwordChars = plainPassword.toCharArray();
        try {
            return hashPassword(passwordChars);
        } finally {
            Arrays.fill(passwordChars, '\0');
        }
    }

    /** Hashes a password char array using a fresh 16-byte SecureRandom salt and clears buffers. */
    public static String hashPassword(char[] passwordChars) {
        if (passwordChars == null || passwordChars.length == 0) {
            throw new IllegalArgumentException("Password must not be empty.");
        }

        byte[] salt = new byte[SALT_BYTES];
        byte[] derived = null;
        try {
            synchronized (SECURE_RANDOM) {
                SECURE_RANDOM.nextBytes(salt);
            }
            derived = deriveKey(passwordChars, salt, ITERATIONS, KEY_BITS);
            Base64.Encoder encoder = Base64.getEncoder();
            return ALGORITHM_ID
                    + "$" + ITERATIONS
                    + "$" + encoder.encodeToString(salt)
                    + "$" + encoder.encodeToString(derived);
        } finally {
            Arrays.fill(salt, (byte) 0);
            if (derived != null) {
                Arrays.fill(derived, (byte) 0);
            }
        }
    }

    /** Verifies a candidate password against a versioned encoded hash, failing closed if malformed. */
    public static boolean verifyPassword(String plainPassword, String encodedHash) {
        if (plainPassword == null || plainPassword.isEmpty() || encodedHash == null || encodedHash.isEmpty()) {
            return false;
        }
        char[] passwordChars = plainPassword.toCharArray();
        try {
            return verifyPassword(passwordChars, encodedHash);
        } finally {
            Arrays.fill(passwordChars, '\0');
        }
    }

    /** Verifies a candidate password char array against a versioned encoded hash in constant time. */
    public static boolean verifyPassword(char[] passwordChars, String encodedHash) {
        if (passwordChars == null || passwordChars.length == 0) {
            return false;
        }

        ParsedHash parsed = parseEncodedHash(encodedHash);
        if (parsed == null) {
            return false;
        }

        byte[] candidateHash = null;
        try {
            candidateHash = deriveKey(passwordChars, parsed.salt, parsed.iterations, parsed.hash.length * 8);
            return MessageDigest.isEqual(parsed.hash, candidateHash);
        } catch (RuntimeException ex) {
            return false;
        } finally {
            parsed.clear();
            if (candidateHash != null) {
                Arrays.fill(candidateHash, (byte) 0);
            }
        }
    }

    /** Constant-time equality check for legacy plaintext passwords during transition only. */
    public static boolean verifyLegacyPlaintext(String plainPassword, String storedPlaintext) {
        if (plainPassword == null || plainPassword.isEmpty()
                || storedPlaintext == null || storedPlaintext.isEmpty()
                || hasEncodedPrefix(storedPlaintext)) {
            return false;
        }

        byte[] suppliedBytes = plainPassword.getBytes(StandardCharsets.UTF_8);
        byte[] storedBytes = storedPlaintext.getBytes(StandardCharsets.UTF_8);
        try {
            return MessageDigest.isEqual(storedBytes, suppliedBytes);
        } finally {
            Arrays.fill(suppliedBytes, (byte) 0);
            Arrays.fill(storedBytes, (byte) 0);
        }
    }

    /** Returns true when a stored value starts with the encoded password algorithm prefix. */
    public static boolean hasEncodedPrefix(String storedPassword) {
        return storedPassword != null && storedPassword.startsWith(ENCODED_PREFIX);
    }

    /** Returns true only when a stored value is a valid, complete encoded PBKDF2 hash. */
    public static boolean isEncodedHash(String storedPassword) {
        ParsedHash parsed = parseEncodedHash(storedPassword);
        if (parsed == null) {
            return false;
        }
        parsed.clear();
        return true;
    }

    /** Returns true when a valid encoded hash uses fewer iterations than the current default. */
    public static boolean needsRehash(String storedPassword) {
        ParsedHash parsed = parseEncodedHash(storedPassword);
        if (parsed == null) {
            return false;
        }
        try {
            return parsed.iterations < ITERATIONS;
        } finally {
            parsed.clear();
        }
    }

    private static byte[] deriveKey(char[] passwordChars, byte[] salt, int iterations, int keyBits) {
        PBEKeySpec spec = new PBEKeySpec(passwordChars, salt, iterations, keyBits);
        try {
            SecretKeyFactory factory = SecretKeyFactory.getInstance(JCA_ALGORITHM);
            return factory.generateSecret(spec).getEncoded();
        } catch (GeneralSecurityException ex) {
            throw new IllegalStateException("Password hashing algorithm is unavailable.", ex);
        } finally {
            spec.clearPassword();
        }
    }

    private static ParsedHash parseEncodedHash(String encodedHash) {
        if (encodedHash == null || !encodedHash.startsWith(ENCODED_PREFIX)) {
            return null;
        }

        String[] parts = encodedHash.split("\\$", -1);
        if (parts.length != 4 || !ALGORITHM_ID.equals(parts[0])) {
            return null;
        }

        if (!parts[1].matches("[1-9][0-9]*") || parts[2].isEmpty() || parts[3].isEmpty()) {
            return null;
        }

        final int iterations;
        try {
            iterations = Integer.parseInt(parts[1]);
        } catch (NumberFormatException ex) {
            return null;
        }

        if (iterations < MIN_ACCEPTED_ITERATIONS || iterations > MAX_ACCEPTED_ITERATIONS) {
            return null;
        }

        final byte[] salt;
        final byte[] hash;
        try {
            Base64.Decoder decoder = Base64.getDecoder();
            salt = decoder.decode(parts[2]);
            hash = decoder.decode(parts[3]);
        } catch (IllegalArgumentException ex) {
            return null;
        }

        if (salt.length < MIN_SALT_BYTES || salt.length > MAX_SALT_BYTES
                || hash.length < MIN_HASH_BYTES || hash.length > MAX_HASH_BYTES) {
            Arrays.fill(salt, (byte) 0);
            Arrays.fill(hash, (byte) 0);
            return null;
        }

        return new ParsedHash(iterations, salt, hash);
    }

    private static final class ParsedHash {
        private final int iterations;
        private final byte[] salt;
        private final byte[] hash;

        private ParsedHash(int iterations, byte[] salt, byte[] hash) {
            this.iterations = iterations;
            this.salt = salt;
            this.hash = hash;
        }

        private void clear() {
            Arrays.fill(salt, (byte) 0);
            Arrays.fill(hash, (byte) 0);
        }
    }
}
