package com.spring.controller;

import com.spring.dto.ClassroomDto;
import com.spring.dto.UserDto;
import com.spring.service.AttachmentService;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.util.StorageHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

/**
 * Serves uploaded files from private storage (/WEB-INF/storage/uploads/)
 * with per-resource authentication and classroom RBAC enforcement.
 */
@Controller
public class FileAccessController {

    private static final Set<String> SAFE_IMAGE_EXTS = new HashSet<>(
            Arrays.asList(".png", ".jpg", ".jpeg", ".gif", ".webp")
    );

    @Autowired
    private AttachmentService attachmentService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @GetMapping("/uploads/{fileName:.+}")
    public void serveUploadedFile(@PathVariable("fileName") String fileName,
                                  HttpServletRequest request,
                                  HttpServletResponse response,
                                  HttpSession session) throws Exception {
        if (!StorageHelper.isSafeFileName(fileName)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid file name.");
            return;
        }

        String cleanName = fileName.trim();
        String lower = cleanName.toLowerCase(Locale.ROOT);
        int dotIdx = lower.lastIndexOf('.');
        String ext = dotIdx >= 0 ? lower.substring(dotIdx) : "";

        // Public classroom cover images displayed on welcome.jsp (must be safe image extensions)
        if (cleanName.startsWith("class_img_") && SAFE_IMAGE_EXTS.contains(ext)) {
            streamFile(cleanName, request, response, true);
            return;
        }

        UserDto loggedUser = session != null ? (UserDto) session.getAttribute("loggedUser") : null;
        if (loggedUser == null && session != null) {
            loggedUser = (UserDto) session.getAttribute("loggedInUser");
        }
        if (loggedUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // User avatars (authenticated users only)
        if (cleanName.startsWith("avatar_") && SAFE_IMAGE_EXTS.contains(ext)) {
            streamFile(cleanName, request, response, true);
            return;
        }

        // Classroom syllabus / attachment files
        if (cleanName.startsWith("class_file_")) {
            ClassroomDto classroom = classroomService.getClassroomByAttachmentUrl(cleanName);
            if (classroom == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found.");
                return;
            }
            boolean isTeacher = classroomService.isTeacherOrOwner(classroom.getId(), loggedUser.getId());
            boolean isMember = isTeacher || classMemberService.getMember(classroom.getId(), loggedUser.getId()) != null;
            if (!isMember) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied: Classroom membership required.");
                return;
            }
            streamFile(cleanName, request, response, false);
            return;
        }

        // Submission, Classwork, and Announcement attachments
        AttachmentService.AccessStatus access = attachmentService.checkFileAccess(cleanName, loggedUser.getId());
        if (access == AttachmentService.AccessStatus.NOT_FOUND) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Attachment not found.");
            return;
        }
        if (access != AttachmentService.AccessStatus.ALLOWED) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied: You do not have permission to view this file.");
            return;
        }

        boolean allowInline = SAFE_IMAGE_EXTS.contains(ext) || ".pdf".equals(ext);
        streamFile(cleanName, request, response, allowInline);
    }

    private void streamFile(String cleanName,
                            HttpServletRequest request,
                            HttpServletResponse response,
                            boolean allowInline) throws Exception {
        File file = StorageHelper.resolveExistingFile(request.getServletContext(), StorageHelper.DIR_UPLOADS, cleanName);
        if (file == null || !file.exists()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found.");
            return;
        }

        String mime = request.getServletContext().getMimeType(file.getName());
        if (!allowInline || mime == null || mime.trim().isEmpty()) {
            mime = "application/octet-stream";
        }
        String disposition = allowInline ? "inline" : "attachment";

        response.setContentType(mime);
        response.setHeader("Content-Disposition", disposition + "; filename=\"" + file.getName() + "\"");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setContentLengthLong(file.length());
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        try (InputStream in = new FileInputStream(file);
             OutputStream out = response.getOutputStream()) {
            byte[] buf = new byte[8192];
            int len;
            while ((len = in.read(buf)) != -1) {
                out.write(buf, 0, len);
            }
            out.flush();
        }
    }
}
