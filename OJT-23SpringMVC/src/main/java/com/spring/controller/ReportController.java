package com.spring.controller;

import com.spring.dto.ClassroomDto;
import com.spring.dto.GradeReportResultDto;
import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.ClassworkService;
import com.spring.service.ReportService;
import com.spring.util.StorageHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Controller
public class ReportController {

    private static final Pattern PDF_REPORT_PATTERN = Pattern.compile("^classroom_report_(\\d+)_\\d{8}_\\d{6}\\.pdf$");
    private static final Pattern TXT_REPORT_PATTERN = Pattern.compile("^GradeReport_(\\d+)_[A-Za-z0-9_-]+_\\d{8}_\\d{6}\\.txt$");

    @Autowired
    private ReportService reportService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private ClassworkService classworkService;

    // ─── GENERATE PDF REPORT ─────────────────────────────────────────────

    @RequestMapping(value = {"/classroom/{classroomId}/report/pdf", "/classroom/{classroomId}/grades/pdf"}, method = {RequestMethod.POST, RequestMethod.GET})
    public String generatePdfReport(@PathVariable("classroomId") int classroomId,
                                    HttpServletRequest request,
                                    HttpSession session,
                                    RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }

        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", "Classroom not found.");
            return "redirect:/dashboard";
        }

        // Verify that user has TEACHER or OWNER permissions for this classroom
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Unauthorized access. Only teachers or the classroom owner can generate PDF grade reports.");
        }

        try {
            GradeReportResultDto result = reportService.generateClassroomGradeReportPdf(classroomId, request.getServletContext());
            ra.addFlashAttribute("report", result);
            ra.addFlashAttribute("successMsg", "PDF Grade Report successfully generated and saved to server.");
            return "redirect:/classroom/" + classroomId + "/report/preview?file=" + result.getFileName();
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Failed to generate PDF Report: " + e.getMessage());
            return "redirect:/classroom/" + classroomId + "/grades";
        }
    }

    // ─── PREVIEW PAGE ────────────────────────────────────────────────────

    @GetMapping("/classroom/{classroomId}/report/preview")
    public String showReportPreview(@PathVariable("classroomId") int classroomId,
                                    @RequestParam(value = "file", required = false) String fileName,
                                    HttpServletRequest request,
                                    HttpSession session,
                                    RedirectAttributes ra,
                                    Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }

        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", "Classroom not found.");
            return "redirect:/dashboard";
        }

        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Unauthorized access. Only teachers or the classroom owner can view PDF grade reports.");
        }

        // Check if report attribute was passed in Flash Attributes; if not, re-construct from existing file on disk
        GradeReportResultDto report = (GradeReportResultDto) model.asMap().get("report");
        if (report == null && fileName != null && !fileName.trim().isEmpty()) {
            String cleanName = fileName.trim();
            if (!isReportOwnedByClassroom(PDF_REPORT_PATTERN, cleanName, classroomId)) {
                ra.addFlashAttribute("errorMsg", "Access denied: Report does not belong to this classroom.");
                return "redirect:/classroom/" + classroomId + "/grades";
            }
            File pdfFile = reportService.getReportFile(cleanName, request.getServletContext());
            if (pdfFile != null && pdfFile.exists()) {
                String downloadUrl = "/classroom/" + classroomId + "/report/download/" + pdfFile.getName();
                String viewUrl = "/classroom/" + classroomId + "/report/view/" + pdfFile.getName();
                String dateStr = new SimpleDateFormat("MMM dd, yyyy HH:mm:ss").format(new Date(pdfFile.lastModified()));
                int studentCount = (int) classMemberService.countMembers(classroomId);
                int cwCount = classworkService.getClassworksByClassroom(classroomId).size();

                report = new GradeReportResultDto(
                        pdfFile,
                        pdfFile.getName(),
                        pdfFile.getAbsolutePath(),
                        downloadUrl,
                        viewUrl,
                        classroom,
                        studentCount,
                        cwCount,
                        dateStr,
                        pdfFile.length()
                );
            }
        }

        if (report == null) {
            // If still no report and no file specified, automatically trigger generation
            try {
                report = reportService.generateClassroomGradeReportPdf(classroomId, request.getServletContext());
                model.addAttribute("successMsg", "PDF Grade Report successfully generated and saved to server.");
            } catch (Exception e) {
                ra.addFlashAttribute("errorMsg", "Could not load report: " + e.getMessage());
                return "redirect:/classroom/" + classroomId + "/grades";
            }
        }

        model.addAttribute("report", report);
        model.addAttribute("classroom", classroom);
        model.addAttribute("classroomId", classroomId);
        model.addAttribute("loggedUser", loggedUser);
        return "report-preview";
    }

    // ─── DOWNLOAD PDF (FORCED DOWNLOAD) ──────────────────────────────────

    @GetMapping("/classroom/{classroomId}/report/download/{fileName:.+}")
    public void downloadPdf(@PathVariable("classroomId") int classroomId,
                            @PathVariable("fileName") String fileName,
                            HttpServletRequest request,
                            HttpServletResponse response,
                            HttpSession session) throws Exception {
        streamAuthorizedReport(classroomId, fileName, PDF_REPORT_PATTERN, "application/pdf", true, request, response, session);
    }

    // ─── VIEW PDF (BROWSER INLINE PDF VIEWER) ────────────────────────────

    @GetMapping("/classroom/{classroomId}/report/view/{fileName:.+}")
    public void viewPdfInline(@PathVariable("classroomId") int classroomId,
                              @PathVariable("fileName") String fileName,
                              HttpServletRequest request,
                              HttpServletResponse response,
                              HttpSession session) throws Exception {
        streamAuthorizedReport(classroomId, fileName, PDF_REPORT_PATTERN, "application/pdf", false, request, response, session);
    }

    // ─── VIEW / DOWNLOAD PLAIN-TEXT GRADE REPORT ─────────────────────────

    @GetMapping("/classroom/{classroomId}/grades/report/view/{fileName:.+}")
    public void viewTxtGradeReport(@PathVariable("classroomId") int classroomId,
                                   @PathVariable("fileName") String fileName,
                                   HttpServletRequest request,
                                   HttpServletResponse response,
                                   HttpSession session) throws Exception {
        streamAuthorizedReport(classroomId, fileName, TXT_REPORT_PATTERN, "text/plain; charset=UTF-8", false, request, response, session);
    }

    @GetMapping("/classroom/{classroomId}/grades/report/download/{fileName:.+}")
    public void downloadTxtGradeReport(@PathVariable("classroomId") int classroomId,
                                       @PathVariable("fileName") String fileName,
                                       HttpServletRequest request,
                                       HttpServletResponse response,
                                       HttpSession session) throws Exception {
        streamAuthorizedReport(classroomId, fileName, TXT_REPORT_PATTERN, "text/plain; charset=UTF-8", true, request, response, session);
    }

    private void streamAuthorizedReport(int classroomId,
                                        String fileName,
                                        Pattern pattern,
                                        String contentType,
                                        boolean attachment,
                                        HttpServletRequest request,
                                        HttpServletResponse response,
                                        HttpSession session) throws Exception {
        UserDto loggedUser = session != null ? (UserDto) session.getAttribute("loggedUser") : null;
        if (loggedUser == null && session != null) {
            loggedUser = (UserDto) session.getAttribute("loggedInUser");
        }
        if (loggedUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied: Teacher permissions required.");
            return;
        }

        if (!StorageHelper.isSafeFileName(fileName) || !isReportOwnedByClassroom(pattern, fileName.trim(), classroomId)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied: Report does not belong to this classroom.");
            return;
        }

        File file = reportService.getReportFile(fileName.trim(), request.getServletContext());
        if (file == null || !file.exists()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Report file not found.");
            return;
        }

        response.setContentType(contentType);
        response.setHeader("Content-Disposition", (attachment ? "attachment" : "inline") + "; filename=\"" + file.getName() + "\"");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Content-Length", String.valueOf(file.length()));
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        try (InputStream in = new FileInputStream(file);
             OutputStream out = response.getOutputStream()) {
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = in.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
            out.flush();
        }
    }

    private boolean isReportOwnedByClassroom(Pattern pattern, String fileName, int classroomId) {
        Matcher m = pattern.matcher(fileName);
        if (!m.matches()) {
            return false;
        }
        try {
            return Integer.parseInt(m.group(1)) == classroomId;
        } catch (NumberFormatException e) {
            return false;
        }
    }
}
