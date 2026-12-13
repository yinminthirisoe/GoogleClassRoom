package com.spring.controller;

import com.spring.dto.AttachmentDto;
import com.spring.dto.ClassMemberDto;
import com.spring.dto.ClassworkDto;
import com.spring.dto.SubmissionDto;
import com.spring.dto.UserDto;
import com.spring.model.Attachment;
import com.spring.model.ClassMember;
import com.spring.model.Classwork;
import com.spring.model.Submission;
import com.spring.service.AttachmentService;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.ClassworkService;
import com.spring.service.SubmissionService;
import com.spring.util.StorageHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

@Controller
public class SubmissionController {

    @Autowired
    private SubmissionService submissionService;

    @Autowired
    private ClassworkService classworkService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private AttachmentService attachmentService;

    @Autowired(required = false)
    private MessageSource messageSource;

    // POST /classwork/{id}/submit → student submit answer text and/or file
    @PostMapping("/classwork/{id}/submit")
    public String submitWork(@PathVariable("id") int id,
                             @RequestParam(value = "answerText", required = false) String answerText,
                             @RequestParam(value = "file", required = false) MultipartFile file,
                             HttpServletRequest request,
                             HttpSession session,
                             RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) {
            return "redirect:/login";
        }

        ClassworkDto classwork = classworkService.getClassworkById(id);
        if (classwork == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }

        int cid = classwork.getClassroom() != null ? classwork.getClassroom().getId() : 0;
        ClassMemberDto member = classMemberService.getMember(cid, loggedUser.getId());
        if (member == null || member.getRole() != ClassMember.Role.STUDENT) {
            ra.addFlashAttribute("errorMsg", "Access denied: Only enrolled students can submit work.");
            return "redirect:/dashboard";
        }
        if (classwork.getStatus() != Classwork.Status.POSTED || classwork.getType() == Classwork.Type.MATERIAL) {
            ra.addFlashAttribute("errorMsg", "Access denied: Submissions are only allowed for posted assignments, quizzes, or questions.");
            return "redirect:/dashboard";
        }
        if (classwork.getClassroom() != null && classwork.getClassroom().isArchived()) {
            ra.addFlashAttribute("errorMsg", msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
            return "redirect:/classwork/" + id;
        }

        // Strict Cutoff Date enforcement
        if (classwork.isPastCutoff()) {
            ra.addFlashAttribute("errorMsg", msg("submissions.error.pastCutoff", null,
                    "Submissions are closed because the cutoff date has passed."));
            return "redirect:/classwork/" + id;
        }

        SubmissionDto submission = submissionService.getSubmissionByStudentAndClasswork(loggedUser.getId(), id);

        // Strict GRADED guardrail: block overwriting answers or replacing files once graded
        if (submission != null && submission.getStatus() == Submission.Status.GRADED) {
            ra.addFlashAttribute("errorMsg", msg("submissions.error.alreadyGraded", null,
                    "This submission has already been graded and cannot be modified or replaced."));
            return "redirect:/classwork/" + id;
        }
        if (submission != null && submission.getStatus() == Submission.Status.TURNED_IN) {
            ra.addFlashAttribute("errorMsg", msg("submissions.error.mustUnsubmitFirst", null,
                    "Please unsubmit your work first before making changes or replacing files."));
            return "redirect:/classwork/" + id;
        }

        Date now = new Date();
        boolean isLate = classwork.getDueDate() != null && now.after(classwork.getDueDate());

        try {
            if (submission != null) {
                submission.setAnswerText(answerText);
                submission.setStatus(Submission.Status.TURNED_IN);
                submission.setTurnedInAt(now);
                submission.setLate(isLate);
                submission.setUpdatedAt(now);
                submissionService.updateSubmission(submission);
            } else {
                submission = new SubmissionDto();
                submission.setStudent(loggedUser);
                submission.setClasswork(classwork);
                submission.setAnswerText(answerText);
                submission.setStatus(Submission.Status.TURNED_IN);
                submission.setTurnedInAt(now);
                submission.setLate(isLate);
                submission.setCreatedAt(now);
                submission.setUpdatedAt(now);
                submissionService.submitWork(submission);
            }
        } catch (IllegalStateException ex) {
            ra.addFlashAttribute("errorMsg", ex.getMessage());
            return "redirect:/classwork/" + id;
        }

        // If file attachment provided, save to disk and create attachment record
        if (file != null && !file.isEmpty()) {
            try {
                String origName = file.getOriginalFilename();
                String cleanOrigName = origName != null ? new File(origName).getName() : "";
                int dotIdx = cleanOrigName.lastIndexOf('.');
                String ext = (dotIdx >= 0 && dotIdx < cleanOrigName.length() - 1) ? cleanOrigName.substring(dotIdx) : "";
                String filename = "sub_" + id + "_" + loggedUser.getId() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;

                saveUploadedFile(file, request, filename);

                Attachment.FileType fileType = Attachment.FileType.OTHER;
                String lowerExt = ext.toLowerCase();
                if (lowerExt.equals(".pdf")) fileType = Attachment.FileType.PDF;
                else if (lowerExt.equals(".jpg") || lowerExt.equals(".jpeg") || lowerExt.equals(".png") || lowerExt.equals(".gif") || lowerExt.equals(".webp")) fileType = Attachment.FileType.IMAGE;
                else if (lowerExt.equals(".doc") || lowerExt.equals(".docx") || lowerExt.equals(".txt")) fileType = Attachment.FileType.DOC;

                AttachmentDto att = new AttachmentDto();
                att.setSubmissionId(submission.getId());
                att.setClassworkId(id);
                att.setUploadedBy(loggedUser);
                att.setFileName(!cleanOrigName.isEmpty() ? cleanOrigName : filename);
                att.setFileUrl(filename);
                att.setFileType(fileType);
                att.setCreatedAt(new Date());
                attachmentService.addAttachment(att);
            } catch (Exception e) {
                e.printStackTrace();
                ra.addFlashAttribute("errorMsg", "Work submitted, but failed to save uploaded file: " + e.getMessage());
            }
        }

        return "redirect:/classwork/" + id;
    }

    /**
     * Saves an uploaded submission attachment into private /WEB-INF/storage/uploads directory.
     */
    private void saveUploadedFile(MultipartFile file, HttpServletRequest request, String filename) throws IOException {
        StorageHelper.saveUploadedMultipart(file, request.getServletContext(), StorageHelper.DIR_UPLOADS, filename);
    }

    // POST /classwork/{classworkId}/unsubmit → student unsubmit work before grading
    @PostMapping({"/classwork/{classworkId}/unsubmit", "/submission/{classworkId}/unsubmit"})
    public String unsubmitWork(@PathVariable("classworkId") int classworkId,
                               HttpServletRequest request,
                               HttpSession session,
                               RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) {
            return "redirect:/login";
        }
        ClassworkDto classwork = classworkService.getClassworkById(classworkId);
        if (classwork == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }
        int cid = classwork.getClassroom() != null ? classwork.getClassroom().getId() : 0;
        ClassMemberDto member = classMemberService.getMember(cid, loggedUser.getId());
        if (member == null || member.getRole() != ClassMember.Role.STUDENT) {
            ra.addFlashAttribute("errorMsg", "Access denied: Only enrolled students can unsubmit work.");
            return "redirect:/dashboard";
        }
        if (classwork.getStatus() != Classwork.Status.POSTED) {
            ra.addFlashAttribute("errorMsg", "Access denied: This classwork is not published.");
            return "redirect:/dashboard";
        }
        SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(loggedUser.getId(), classworkId);
        if (sub != null) {
            if (sub.getStatus() == Submission.Status.GRADED) {
                ra.addFlashAttribute("errorMsg", msg("submissions.error.unsubmitGraded", null,
                        "You cannot unsubmit a submission that has already been graded."));
            } else {
                try {
                    submissionService.unsubmit(sub.getId());
                } catch (IllegalStateException ex) {
                    ra.addFlashAttribute("errorMsg", ex.getMessage());
                }
            }
        }
        return "redirect:/classwork/" + classworkId;
    }

    // POST /submission/{submissionId}/attachment/{attachmentId}/delete → allow student to remove attachment only before GRADED and before cutoff
    @PostMapping("/submission/{submissionId}/attachment/{attachmentId}/delete")
    public String deleteSubmissionAttachment(@PathVariable("submissionId") int submissionId,
                                             @PathVariable("attachmentId") int attachmentId,
                                             HttpServletRequest request,
                                             HttpSession session,
                                             RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) {
            return "redirect:/login";
        }
        SubmissionDto sub = submissionService.getSubmissionById(submissionId);
        if (sub == null || sub.getClasswork() == null) {
            ra.addFlashAttribute("errorMsg", "Submission not found.");
            return "redirect:/dashboard";
        }
        if (sub.getStudent() == null || !sub.getStudent().getId().equals(loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: You can only manage your own submission files.");
            return "redirect:/dashboard";
        }
        if (sub.getClasswork().getClassroom() != null && sub.getClasswork().getClassroom().isArchived()) {
            ra.addFlashAttribute("errorMsg", msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
            return "redirect:/classwork/" + sub.getClasswork().getId();
        }
        if (sub.getStatus() == Submission.Status.GRADED) {
            ra.addFlashAttribute("errorMsg", msg("submissions.error.alreadyGraded", null,
                    "This submission has already been graded and cannot be modified or replaced."));
            return "redirect:/classwork/" + sub.getClasswork().getId();
        }
        if (sub.getClasswork().isPastCutoff()) {
            ra.addFlashAttribute("errorMsg", msg("submissions.error.pastCutoff", null,
                    "Submissions are closed because the cutoff date has passed."));
            return "redirect:/classwork/" + sub.getClasswork().getId();
        }
        if (sub.getStatus() == Submission.Status.TURNED_IN) {
            ra.addFlashAttribute("errorMsg", msg("submissions.error.mustUnsubmitFirst", null,
                    "Please unsubmit your work first before removing attached files."));
            return "redirect:/classwork/" + sub.getClasswork().getId();
        }

        List<AttachmentDto> attachments = attachmentService.getAttachmentsBySubmission(submissionId);
        boolean belongsToSubmission = attachments != null && attachments.stream()
                .anyMatch(att -> att.getId() != null && att.getId().equals(attachmentId));
        if (!belongsToSubmission) {
            ra.addFlashAttribute("errorMsg", "Access denied: Attachment does not belong to this submission.");
            return "redirect:/classwork/" + sub.getClasswork().getId();
        }

        attachmentService.deleteAttachment(attachmentId);
        ra.addFlashAttribute("successMsg", msg("submissions.success.attachmentRemoved", null, "Attachment removed."));
        return "redirect:/classwork/" + sub.getClasswork().getId();
    }

    // GET /classwork/{classworkId}/submissions → all submissions for a classwork (teacher view)
    @GetMapping("/classwork/{classworkId}/submissions")
    public String showSubmissions(@PathVariable("classworkId") int classworkId,
                                  HttpSession session,
                                  RedirectAttributes ra,
                                  Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }

        ClassworkDto classwork = classworkService.getClassworkById(classworkId);
        if (classwork == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }

        int classroomId = classwork.getClassroom() != null ? classwork.getClassroom().getId() : 0;
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can view all student submissions.");
            return "redirect:/dashboard";
        }

        List<SubmissionDto> submissions = submissionService.getSubmissionsByClasswork(classworkId);

        // Fetch enrolled student members in this classroom
        List<ClassMemberDto> members = classMemberService.getMembersByClassroom(classroomId);
        List<ClassMemberDto> studentMembers = members.stream()
                .filter(m -> m.getRole() == ClassMember.Role.STUDENT)
                .collect(Collectors.toList());

        // Find which students have already submitted
        Set<Integer> submittedStudentIds = submissions.stream()
                .filter(s -> s.getStudent() != null)
                .map(s -> s.getStudent().getId())
                .collect(Collectors.toSet());

        // Unsubmitted enrolled students
        List<ClassMemberDto> unsubmittedStudents = studentMembers.stream()
                .filter(m -> !submittedStudentIds.contains(m.getUser().getId()))
                .collect(Collectors.toList());

        // Fetch attachments for each submission
        Map<Integer, List<AttachmentDto>> subAttachmentsMap = new HashMap<>();
        for (SubmissionDto sub : submissions) {
            subAttachmentsMap.put(sub.getId(), attachmentService.getAttachmentsBySubmission(sub.getId()));
        }

        long turnedInCount = submissions.stream().filter(s -> s.getStatus() == Submission.Status.TURNED_IN).count();
        long gradedCount = submissions.stream().filter(s -> s.getStatus() == Submission.Status.GRADED).count();

        model.addAttribute("classwork", classwork);
        model.addAttribute("classworkId", classworkId);
        model.addAttribute("submissions", submissions);
        model.addAttribute("unsubmittedStudents", unsubmittedStudents);
        model.addAttribute("subAttachmentsMap", subAttachmentsMap);
        model.addAttribute("totalEnrolled", studentMembers.size());
        model.addAttribute("turnedInCount", turnedInCount);
        model.addAttribute("gradedCount", gradedCount);
        model.addAttribute("loggedUser", loggedUser);
        return "submissions";
    }

    // POST /submission/{id}/grade → grade a submission (with automatic late penalty calculation when late)
    @PostMapping("/submission/{id}/grade")
    public String gradeSubmission(@PathVariable("id") int id,
                                  @RequestParam("grade") double grade,
                                  @RequestParam(value = "feedback", required = false) String feedback,
                                  @RequestParam(value = "applyLatePenalty", required = false, defaultValue = "true") boolean applyLatePenalty,
                                  HttpServletRequest request,
                                  HttpSession session,
                                  RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) {
            return "redirect:/login";
        }
        SubmissionDto sub = submissionService.getSubmissionById(id);
        if (sub == null) {
            ra.addFlashAttribute("errorMsg", "Submission not found.");
            return "redirect:/dashboard";
        }
        int cid = (sub.getClasswork() != null && sub.getClasswork().getClassroom() != null) ? sub.getClasswork().getClassroom().getId() : 0;
        if (cid <= 0 || !classroomService.isTeacherOrOwner(cid, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can grade submissions.");
            return "redirect:/dashboard";
        }
        try {
            submissionService.gradeSubmission(id, grade, feedback, loggedUser.getId(), applyLatePenalty);
            SubmissionDto updated = submissionService.getSubmissionById(id);
            if (updated != null && updated.getPenaltyDeducted() != null && updated.getPenaltyDeducted().compareTo(BigDecimal.ZERO) > 0) {
                ra.addFlashAttribute("successMsg", msg(
                        "submissions.success.gradedWithPenalty",
                        new Object[]{updated.getRawGrade(), updated.getPenaltyDeducted(), updated.getGrade()},
                        "Grade saved. Raw score " + updated.getRawGrade() + " adjusted by -"
                                + updated.getPenaltyDeducted() + " late penalty -> Final Score: " + updated.getGrade() + "."
                ));
            } else {
                ra.addFlashAttribute("successMsg", msg("submissions.success.graded", null, "Grade saved successfully."));
            }
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Failed to save grade: " + e.getMessage());
        }

        int cwId = sub.getClasswork() != null ? sub.getClasswork().getId() : 0;
        return cwId > 0 ? "redirect:/classwork/" + cwId + "/submissions" : "redirect:/submission/" + id;
    }

    // POST /submission/{id}/return → return submission to student for resubmission + send notification
    @PostMapping("/submission/{id}/return")
    public String returnForResubmission(@PathVariable("id") int id,
                                        @RequestParam(value = "feedback", required = false) String feedback,
                                        HttpSession session,
                                        RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) {
            return "redirect:/login";
        }
        SubmissionDto sub = submissionService.getSubmissionById(id);
        if (sub == null) {
            ra.addFlashAttribute("errorMsg", "Submission not found.");
            return "redirect:/dashboard";
        }
        int cid = (sub.getClasswork() != null && sub.getClasswork().getClassroom() != null) ? sub.getClasswork().getClassroom().getId() : 0;
        if (cid <= 0 || !classroomService.isTeacherOrOwner(cid, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can return submissions.");
            return "redirect:/dashboard";
        }
        try {
            submissionService.returnSubmission(id, feedback, loggedUser.getId());
            ra.addFlashAttribute("successMsg", msg("submissions.success.returned", null,
                    "Submission returned for resubmission and student notified."));
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Failed to return submission: " + e.getMessage());
        }
        return "redirect:/submission/" + id;
    }

    // POST /classwork/{classworkId}/grade-student/{studentId} → grade unsubmitted enrolled student
    @PostMapping("/classwork/{classworkId}/grade-student/{studentId}")
    public String gradeUnsubmittedStudent(@PathVariable("classworkId") int classworkId,
                                          @PathVariable("studentId") int studentId,
                                          @RequestParam("grade") double grade,
                                          @RequestParam(value = "feedback", required = false) String feedback,
                                          HttpServletRequest request,
                                          HttpSession session,
                                          RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        ClassworkDto cw = classworkService.getClassworkById(classworkId);
        if (cw == null || cw.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }
        int cid = cw.getClassroom().getId();
        if (!classroomService.isTeacherOrOwner(cid, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can grade submissions.");
            return "redirect:/dashboard";
        }
        ClassMemberDto targetMember = classMemberService.getMember(cid, studentId);
        if (targetMember == null || targetMember.getRole() != ClassMember.Role.STUDENT) {
            ra.addFlashAttribute("errorMsg", "Access denied: Target user is not an enrolled student in this classroom.");
            return "redirect:/classwork/" + classworkId + "/submissions";
        }
        try {
            submissionService.gradeStudent(classworkId, studentId, grade, feedback, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Grade saved successfully.");
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Failed to save grade: " + e.getMessage());
        }
        return "redirect:/classwork/" + classworkId + "/submissions";
    }

    // GET /submission/{id} → view single submission detail
    @GetMapping("/submission/{id}")
    public String viewSubmission(@PathVariable("id") int id,
                                 HttpSession session,
                                 RedirectAttributes ra,
                                 Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        SubmissionDto submission = submissionService.getSubmissionById(id);
        if (submission == null) {
            ra.addFlashAttribute("errorMsg", "Submission not found.");
            return "redirect:/dashboard";
        }
        int cid = (submission.getClasswork() != null && submission.getClasswork().getClassroom() != null) ? submission.getClasswork().getClassroom().getId() : 0;
        boolean isTeacher = classroomService.isTeacherOrOwner(cid, loggedUser.getId());
        boolean isSubmitter = submission.getStudent() != null && submission.getStudent().getId().equals(loggedUser.getId());

        if (!isTeacher && !isSubmitter) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. You cannot view another student's submission.");
            return "redirect:/dashboard";
        }

        List<AttachmentDto> attachments = attachmentService.getAttachmentsBySubmission(id);

        ClassworkDto cw = submission.getClasswork();
        int lateDays = 0;
        if (submission.isLate()) {
            lateDays = (submission.getLateDays() != null && submission.getLateDays() > 0)
                    ? submission.getLateDays()
                    : submissionService.calculateLateDays(submission.getTurnedInAt(), cw != null ? cw.getDueDate() : null);
            if (lateDays <= 0) lateDays = 1;
        }
        Double penaltyPerDay = (cw != null && cw.getLatePenaltyPerDay() != null) ? cw.getLatePenaltyPerDay() : 0.0;
        BigDecimal maxPoints = (cw != null && cw.getPoints() != null) ? cw.getPoints() : new BigDecimal("100.00");
        BigDecimal effectiveRawGrade = submission.getRawGrade() != null ? submission.getRawGrade() : submission.getGrade();

        BigDecimal previewPenalty = BigDecimal.ZERO;
        BigDecimal previewAdjusted = effectiveRawGrade;
        if (submission.getPenaltyDeducted() != null) {
            previewPenalty = submission.getPenaltyDeducted();
        } else if (submission.isLate() && lateDays > 0 && penaltyPerDay > 0.0) {
            previewPenalty = submissionService.calculatePenaltyPoints(effectiveRawGrade, maxPoints, lateDays, penaltyPerDay);
            if (effectiveRawGrade != null) {
                previewAdjusted = submissionService.calculateAdjustedGrade(effectiveRawGrade, maxPoints, lateDays, penaltyPerDay);
            }
        }

        model.addAttribute("submission", submission);
        model.addAttribute("submissionAttachments", attachments);
        model.addAttribute("isTeacher", isTeacher);
        model.addAttribute("lateDays", lateDays);
        model.addAttribute("penaltyPerDay", penaltyPerDay);
        model.addAttribute("maxPoints", maxPoints);
        model.addAttribute("effectiveRawGrade", effectiveRawGrade);
        model.addAttribute("previewPenalty", previewPenalty);
        model.addAttribute("previewAdjusted", previewAdjusted);
        model.addAttribute("loggedUser", loggedUser);
        return "submission-detail";
    }

    private UserDto resolveLoggedUser(HttpSession session) {
        if (session == null) return null;
        UserDto u = (UserDto) session.getAttribute("loggedUser");
        if (u == null) u = (UserDto) session.getAttribute("loggedInUser");
        return u;
    }

    private String redirectBackOrClasswork(HttpServletRequest request, int classworkId) {
        String referer = request.getHeader("Referer");
        if (referer != null && !referer.isEmpty()) {
            return "redirect:" + referer;
        }
        return "redirect:/classwork/" + classworkId;
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}
