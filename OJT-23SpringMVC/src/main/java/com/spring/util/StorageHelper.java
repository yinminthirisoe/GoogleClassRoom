package com.spring.util;

import org.springframework.web.multipart.MultipartFile;

import javax.servlet.ServletContext;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStreamWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;

/**
 * Resolves private file storage directories under /WEB-INF/storage/ so that
 * generated reports and uploaded attachments are never exposed
 * directly as public static resources and must pass through controller RBAC checks.
 */
public final class StorageHelper {

    public static final String DIR_REPORTS = "reports";
    public static final String DIR_UPLOADS = "uploads";

    private StorageHelper() {
    }

    public static boolean isSafeFileName(String fileName) {
        if (fileName == null) return false;
        String trimmed = fileName.trim();
        return !trimmed.isEmpty()
                && !trimmed.contains("..")
                && !trimmed.contains("/")
                && !trimmed.contains("\\")
                && trimmed.indexOf('\0') < 0;
    }

    /**
     * Resolves and creates the runtime private storage directory under /WEB-INF/storage/<subDir>.
     */
    public static File resolveWriteDir(ServletContext ctx, String subDir) throws IOException {
        File dir = getRuntimeDir(ctx, subDir);
        if (!dir.exists() && !dir.mkdirs()) {
            throw new IOException("Could not create storage directory: " + dir.getAbsolutePath());
        }
        return dir;
    }

    public static File saveUploadedMultipart(MultipartFile file, ServletContext ctx, String subDir, String fileName) throws IOException {
        if (!isSafeFileName(fileName)) {
            throw new IOException("Invalid filename: " + fileName);
        }
        File dir = resolveWriteDir(ctx, subDir);
        File dest = new File(dir, fileName).getCanonicalFile();
        if (!dest.getPath().startsWith(dir.getCanonicalPath() + File.separator)) {
            throw new IOException("Invalid storage path.");
        }
        file.transferTo(dest);
        mirrorToDevStorage(dest, subDir, fileName);
        return dest;
    }

    public static File saveUtf8TextFile(String content, ServletContext ctx, String subDir, String fileName) throws IOException {
        if (!isSafeFileName(fileName)) {
            throw new IOException("Invalid filename: " + fileName);
        }
        File dir = resolveWriteDir(ctx, subDir);
        File dest = new File(dir, fileName).getCanonicalFile();
        if (!dest.getPath().startsWith(dir.getCanonicalPath() + File.separator)) {
            throw new IOException("Invalid storage path.");
        }
        try (OutputStreamWriter writer = new OutputStreamWriter(new FileOutputStream(dest), StandardCharsets.UTF_8)) {
            writer.write(content);
        }
        mirrorToDevStorage(dest, subDir, fileName);
        return dest;
    }

    /**
     * Mirrors saved files to src/main/webapp/WEB-INF/storage/<subDir> in workspace dev environments
     * (still protected under WEB-INF and never exposed under /resources/).
     */
    public static void mirrorToDevStorage(File runtimeFile, String subDir, String fileName) {
        try {
            if (runtimeFile == null || !runtimeFile.exists() || !isSafeFileName(fileName)) return;
            File devWebInf = new File("src/main/webapp/WEB-INF");
            if (devWebInf.exists() && devWebInf.isDirectory()) {
                File devDir = new File(new File(devWebInf, "storage"), subDir);
                if (!devDir.exists()) {
                    devDir.mkdirs();
                }
                File devFile = new File(devDir, fileName).getCanonicalFile();
                if (devFile.getPath().startsWith(devDir.getCanonicalPath() + File.separator)
                        && !devFile.getCanonicalPath().equals(runtimeFile.getCanonicalPath())) {
                    Files.copy(runtimeFile.toPath(), devFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
                }
            }
        } catch (Exception ignored) {
        }
    }

    /**
     * Resolves an existing file from private storage.
     * For uploads only, also allows read-only fallback to legacy /resources/uploads/ if migrated.
     */
    public static File resolveExistingFile(ServletContext ctx, String subDir, String fileName) {
        if (!isSafeFileName(fileName)) {
            return null;
        }
        String cleanName = fileName.trim();

        File runtimeDir = getRuntimeDir(ctx, subDir);
        File f = checkInsideDir(runtimeDir, cleanName);
        if (f != null) return f;

        File devDir = new File(new File("src/main/webapp/WEB-INF", "storage"), subDir);
        f = checkInsideDir(devDir, cleanName);
        if (f != null) return f;

        File tmpDir = new File(new File(System.getProperty("java.io.tmpdir"), "ojt-classroom-storage"), subDir);
        f = checkInsideDir(tmpDir, cleanName);
        if (f != null) return f;

        if (DIR_UPLOADS.equals(subDir) && ctx != null) {
            String legacyPath = ctx.getRealPath("/resources/uploads");
            if (legacyPath != null) {
                f = checkInsideDir(new File(legacyPath), cleanName);
                if (f != null) return f;
            }
            f = checkInsideDir(new File("src/main/webapp/resources/uploads"), cleanName);
            if (f != null) return f;
        }

        return null;
    }

    private static File getRuntimeDir(ServletContext ctx, String subDir) {
        if (ctx != null) {
            String webInfPath = ctx.getRealPath("/WEB-INF");
            if (webInfPath != null) {
                return new File(new File(webInfPath, "storage"), subDir).getAbsoluteFile();
            }
        }
        File devWebInf = new File("src/main/webapp/WEB-INF");
        if (devWebInf.exists() && devWebInf.isDirectory()) {
            return new File(new File(devWebInf, "storage"), subDir).getAbsoluteFile();
        }
        return new File(new File(System.getProperty("java.io.tmpdir"), "ojt-classroom-storage"), subDir).getAbsoluteFile();
    }

    private static File checkInsideDir(File dir, String cleanName) {
        try {
            if (dir == null || !dir.exists() || !dir.isDirectory()) return null;
            File candidate = new File(dir, cleanName).getCanonicalFile();
            if (!candidate.getPath().startsWith(dir.getCanonicalPath() + File.separator)) {
                return null;
            }
            if (candidate.exists() && candidate.isFile()) {
                return candidate;
            }
        } catch (IOException ignored) {
        }
        return null;
    }
}
