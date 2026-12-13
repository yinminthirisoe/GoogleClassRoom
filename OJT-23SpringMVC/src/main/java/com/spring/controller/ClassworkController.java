package com.spring.controller;

import com.spring.dto.AttachmentDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.ClassworkDto;
import com.spring.dto.CommentDto;
import com.spring.dto.GradeCategoryDto;
import com.spring.dto.SubmissionDto;
import com.spring.dto.TopicDto;
import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.model.Classwork;
import com.spring.model.Submission;
import com.spring.service.AttachmentService;
import com.spring.service.ClassroomService;
import com.spring.service.ClassworkService;
import com.spring.service.CommentService;
import com.spring.service.SubmissionService;
import com.spring.util.StorageHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.propertyeditors.CustomDateEditor;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.beans.PropertyEditorSupport;
import java.io.File;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Date;
import java.util.List;
import java.util.UUID;

@Controller
public class ClassworkController {

    @Autowired
    private ClassworkService classworkService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private SubmissionService submissionService;

    @Autowired
    private CommentService commentService;

    @Autowired
    private AttachmentService attachmentService;

    @Autowired
    private com.spring.service.TopicService topicService;

    @Autowired
    private com.spring.service.GradeCategoryService gradeCategoryService;

    @Autowired
    private com.spring.service.ClassMemberService classMemberService;

    @Autowired(required = false)
    private MessageSource messageSource;

    @InitBinder
    public void initBinder(WebDataBinder binder) {
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
        dateFormat.setLenient(false);
        binder.registerCustomEditor(Date.class, new CustomDateEditor(dateFormat, true) {
            @Override
            public void setAsText(String text) throws IllegalArgumentException {
                if (text == null || text.trim().isEmpty()) {
                    setValue(null);
                    return;
                }
                try {
                    super.setAsText(text.trim());
                } catch (IllegalArgumentException e) {
                    try {
                        setValue(new SimpleDateFormat("yyyy-MM-dd").parse(text.trim()));
                    } catch (Exception ex) {
                        try {
                            setValue(new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss").parse(text.trim()));
                        } catch (Exception ex2) {
                            throw e;
                        }
                    }
                }
            }
        });

        binder.registerCustomEditor(LocalDateTime.class, new PropertyEditorSupport() {
            @Override
            public void setAsText(String text) throws IllegalArgumentException {
                if (text == null || text.trim().isEmpty()) {
                    setValue(null);
                    return;
                }
                String trimmed = text.trim();
                try {
                    setValue(LocalDateTime.parse(trimmed, DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm")));
                } catch (Exception e1) {
                    try {
                        setValue(LocalDateTime.parse(trimmed, DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss")));
                    } catch (Exception e2) {
                        setValue(LocalDate.parse(trimmed, DateTimeFormatter.ofPattern("yyyy-MM-dd")).atTime(23, 59));
                    }
                }
            }
        });
    }

    // ─────────────────────── CREATE ───────────────────────

    // GET /classroom/{classroomId}/classwork/create → show create form
    @GetMapping("/classroom/{classroomId}/classwork/create")
    public String showCreateClasswork(@PathVariable("classroomId") int classroomId,
                                      HttpSession session,
                                      RedirectAttributes ra,
                                      Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can create classwork.");
            return "redirect:/dashboard";
        }
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom != null && classroom.isArchived()) {
            ra.addFlashAttribute("errorMsg", "This classroom is archived (read-only). Creating classwork is disabled.");
            return "redirect:/classroom/" + classroomId + "/classwork";
        }
        model.addAttribute("classwork", new ClassworkDto());
        model.addAttribute("classroom", classroom);
        model.addAttribute("classroomId", classroomId);
        model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
        model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
        model.addAttribute("loggedUser", loggedUser);
        return "create-classwork";
    }

    // POST /classroom/{classroomId}/classwork/create → save classwork
    @PostMapping("/classroom/{classroomId}/classwork/create")
    public String createClasswork(@PathVariable(name = "classroomId") int classroomId,
                                  @ModelAttribute(name = "classwork") ClassworkDto classwork,
                                  BindingResult bindingResult,
                                  @RequestParam(value = "topicId", required = false) Integer topicId,
                                  @RequestParam(value = "gradeCategoryId", required = false) Integer gradeCategoryId,
                                  @RequestParam(value = "file", required = false) org.springframework.web.multipart.MultipartFile[] files,
                                  HttpServletRequest request,
                                  HttpSession session,
                                  RedirectAttributes ra,
                                  Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can create classwork.");
            return "redirect:/dashboard";
        }
        if (bindingResult.hasErrors()) {
            model.addAttribute("error", "Invalid classwork form input: " + bindingResult.getAllErrors().get(0).getDefaultMessage());
            model.addAttribute("classroom", classroomService.getClassroomById(classroomId));
            model.addAttribute("classroomId", classroomId);
            model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
            model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
            model.addAttribute("loggedUser", loggedUser);
            return "create-classwork";
        }
        ClassroomDto targetClassroom = classroomService.getClassroomById(classroomId);
        if (targetClassroom != null && targetClassroom.isArchived()) {
            ra.addFlashAttribute("errorMsg", "This classroom is archived (read-only). Creating classwork is disabled.");
            return "redirect:/classroom/" + classroomId + "/classwork";
        }
        classwork.setTeacher(loggedUser);
        classwork.setClassroom(targetClassroom);
        classwork.setCreatedAt(new Date());
        classwork.setUpdatedAt(new Date());
        if (classwork.getStatus() == null) {
            classwork.setStatus(Classwork.Status.POSTED);
        }
        if (classwork.getStatus() == Classwork.Status.SCHEDULED) {
            if (classwork.getScheduledAt() == null) {
                model.addAttribute("error", msg("schedule.error.missingDate", null,
                        "Please select a scheduled date and time."));
                model.addAttribute("classroom", targetClassroom);
                model.addAttribute("classroomId", classroomId);
                model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
                model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
                model.addAttribute("loggedUser", loggedUser);
                return "create-classwork";
            }
            if (!classwork.getScheduledAt().isAfter(LocalDateTime.now())) {
                model.addAttribute("error", msg("schedule.error.pastDate", null,
                        "Scheduled date and time must be in the future."));
                model.addAttribute("classroom", targetClassroom);
                model.addAttribute("classroomId", classroomId);
                model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
                model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
                model.addAttribute("loggedUser", loggedUser);
                return "create-classwork";
            }
        } else {
            classwork.setScheduledAt(null);
        }
        classwork.setLatePenaltyPerDay(normalizeLatePenalty(classwork.getLatePenaltyPerDay()));
        // Resolve optional topic (must belong to this classroom)
        if (topicId != null) {
            TopicDto topic = topicService.getTopicById(topicId);
            if (topic == null || topic.getClassroom() == null || !topic.getClassroom().getId().equals(classroomId)) {
                ra.addFlashAttribute("errorMsg", "Access denied: Topic does not belong to this classroom.");
                return "redirect:/classroom/" + classroomId + "/classwork";
            }
            classwork.setTopic(topic);
        }
        // Resolve optional grade category (must belong to this classroom)
        if (gradeCategoryId != null) {
            GradeCategoryDto gc = gradeCategoryService.getGradeCategoryById(gradeCategoryId);
            if (gc == null || gc.getClassroom() == null || !gc.getClassroom().getId().equals(classroomId)) {
                ra.addFlashAttribute("errorMsg", "Access denied: Grade category does not belong to this classroom.");
                return "redirect:/classroom/" + classroomId + "/classwork";
            }
            classwork.setGradeCategory(gc);
        }
        try {
            classworkService.createClasswork(classwork);
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
            return "redirect:/classroom/" + classroomId + "/classwork";
        }

        // Save uploaded files/images as Attachment records into private /WEB-INF/storage/uploads/
        if (files != null && files.length > 0) {
            try {
                for (org.springframework.web.multipart.MultipartFile file : files) {
                    if (file != null && !file.isEmpty()) {
                        String origName = file.getOriginalFilename();
                        String cleanOrigName = origName != null ? new File(origName).getName() : "";
                        int dotIdx = cleanOrigName.lastIndexOf('.');
                        String ext = (dotIdx >= 0 && dotIdx < cleanOrigName.length() - 1) ? cleanOrigName.substring(dotIdx) : "";
                        String filename = "cw_" + classwork.getId() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;
                        StorageHelper.saveUploadedMultipart(file, request.getServletContext(), StorageHelper.DIR_UPLOADS, filename);

                        com.spring.model.Attachment.FileType fileType = com.spring.model.Attachment.FileType.OTHER;
                        String lowerExt = ext.toLowerCase();
                        if (lowerExt.equals(".pdf")) fileType = com.spring.model.Attachment.FileType.PDF;
                        else if (lowerExt.equals(".jpg") || lowerExt.equals(".jpeg") || lowerExt.equals(".png") || lowerExt.equals(".gif") || lowerExt.equals(".webp")) fileType = com.spring.model.Attachment.FileType.IMAGE;
                        else if (lowerExt.equals(".doc") || lowerExt.equals(".docx") || lowerExt.equals(".txt")) fileType = com.spring.model.Attachment.FileType.DOC;

                        AttachmentDto att = new AttachmentDto();
                        att.setClassworkId(classwork.getId());
                        att.setUploadedBy(loggedUser);
                        att.setFileName(!cleanOrigName.isEmpty() ? cleanOrigName : filename);
                        att.setFileUrl(filename);
                        att.setFileType(fileType);
                        att.setCreatedAt(new Date());
                        attachmentService.addAttachment(att);
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        // Non-blocking warning notification when dueDate is not set
        if (classwork.getStatus() == Classwork.Status.SCHEDULED) {
            ra.addFlashAttribute("successMsg", msg("schedule.success.classwork",
                    new Object[]{classwork.getScheduledAtFormatted()},
                    "Classwork scheduled for " + classwork.getScheduledAtFormatted() + "."));
        } else if (classwork.getDueDate() == null) {
            ra.addFlashAttribute("notiWarning", "Notice: Due date has not been set for this classwork yet.");
            ra.addFlashAttribute("noDueDateClassworkId", classwork.getId());
        } else {
            ra.addFlashAttribute("successMsg", "Classwork created successfully.");
        }

        return "redirect:/classroom/" + classroomId + "?tab=classwork";
    }

    // ─────────────────────── DETAIL ───────────────────────

    // GET /classwork/{id} → classwork detail (student view)
    @GetMapping("/classwork/{id}")
    public String classworkDetail(@PathVariable("id") int id,
                                  HttpSession session,
                                  RedirectAttributes ra,
                                  Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        ClassworkDto classwork = classworkService.getClassworkById(id);
        if (classwork == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }

        int classroomId = classwork.getClassroom() != null ? classwork.getClassroom().getId() : 0;
        boolean isOwner = classroomService.isOwner(classroomId, loggedUser.getId());
        boolean isTeacher = classroomService.isTeacherOrOwner(classroomId, loggedUser.getId());
        com.spring.dto.ClassMemberDto membership = classMemberService.getMember(classroomId, loggedUser.getId());
        boolean isMember = (membership != null) || isOwner;

        // Verify active membership in classroom
        if (!isMember) {
            ra.addFlashAttribute("errorMsg", "Access denied: You are not an enrolled member of this classroom.");
            return "redirect:/dashboard";
        }

        boolean isEnrolled = membership != null && membership.getRole() == com.spring.model.ClassMember.Role.STUDENT;

        // Hide DRAFT and SCHEDULED classwork from student views (only POSTED is visible)
        if (classwork.getStatus() != Classwork.Status.POSTED && !isTeacher) {
            ra.addFlashAttribute("errorMsg", "Access denied: This classwork is not published yet.");
            return "redirect:/dashboard";
        }

        // Fetch student's existing submission if any
        SubmissionDto existingSubmission = submissionService
                .getSubmissionByStudentAndClasswork(loggedUser.getId(), id);
        if (existingSubmission != null) {
            model.addAttribute("submissionAttachments", attachmentService.getAttachmentsBySubmission(existingSubmission.getId()));
        }

        List<SubmissionDto> allSubmissions = submissionService.getSubmissionsByClasswork(id);
        List<com.spring.dto.ClassMemberDto> members = classMemberService.getMembersByClassroom(classroomId);
        long totalStudents = members.stream().filter(m -> m.getRole() == com.spring.model.ClassMember.Role.STUDENT).count();
        long turnedInCount = allSubmissions.stream().filter(s -> s.getStatus() == com.spring.model.Submission.Status.TURNED_IN).count();
        long gradedCount = allSubmissions.stream().filter(s -> s.getStatus() == com.spring.model.Submission.Status.GRADED).count();
        long notSubmittedCount = Math.max(0, totalStudents - allSubmissions.stream().filter(s -> s.getStatus() == com.spring.model.Submission.Status.TURNED_IN || s.getStatus() == com.spring.model.Submission.Status.GRADED).count());

        model.addAttribute("classwork", classwork);
        model.addAttribute("submission", existingSubmission);
        model.addAttribute("attachments", attachmentService.getAttachmentsByClasswork(id));
        model.addAttribute("classworkComments", commentService.getCommentsByClasswork(id));
        model.addAttribute("isOwner", isOwner);
        model.addAttribute("isTeacher", isTeacher);
        model.addAttribute("isEnrolled", isEnrolled);
        model.addAttribute("totalStudents", totalStudents);
        model.addAttribute("submittedCount", turnedInCount);
        model.addAttribute("gradedCount", gradedCount);
        model.addAttribute("notSubmittedCount", notSubmittedCount);
        model.addAttribute("loggedUser", loggedUser);
        return "classwork-detail";
    }

    // ─────────────────────── EDIT ───────────────────────

    // GET /classroom/{classroomId}/classwork/{id}/edit → show edit form
    @GetMapping("/classroom/{classroomId}/classwork/{id}/edit")
    public String showEditClasswork(@PathVariable("classroomId") int classroomId,
                                    @PathVariable("id") int id,
                                    HttpSession session,
                                    RedirectAttributes ra,
                                    Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can edit classwork.");
            return "redirect:/dashboard";
        }
        ClassworkDto classwork = classworkService.getClassworkById(id);
        if (classwork == null || classwork.getClassroom() == null || !classwork.getClassroom().getId().equals(classroomId)) {
            ra.addFlashAttribute("errorMsg", "Access denied: Classwork not found in this classroom.");
            return "redirect:/dashboard";
        }
        boolean isClassOwner = classroomService.isOwner(classroomId, loggedUser.getId());
        boolean isCwCreator = classwork.getTeacher() != null && classwork.getTeacher().getId().equals(loggedUser.getId());
        if (!isClassOwner && !isCwCreator) {
            throw new AccessDeniedException("Access denied: You can only edit classwork that you created.");
        }
        if (classwork.getClassroom().isArchived()) {
            ra.addFlashAttribute("errorMsg", "This classroom is archived (read-only). Editing classwork is disabled.");
            return "redirect:/classroom/" + classroomId + "/classwork";
        }
        model.addAttribute("classwork", classwork);
        model.addAttribute("classroom", classroomService.getClassroomById(classroomId));
        model.addAttribute("classroomId", classroomId);
        model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
        model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
        model.addAttribute("loggedUser", loggedUser);
        return "edit-classwork";
    }

    // POST /classroom/{classroomId}/classwork/{id}/edit → update classwork
    @PostMapping("/classroom/{classroomId}/classwork/{id}/edit")
    public String updateClasswork(@PathVariable(name = "classroomId") int classroomId,
                                  @PathVariable(name = "id") int id,
                                  @ModelAttribute(name = "classwork") ClassworkDto classwork,
                                  BindingResult bindingResult,
                                  @RequestParam(value = "topicId", required = false) Integer topicId,
                                  @RequestParam(value = "gradeCategoryId", required = false) Integer gradeCategoryId,
                                  HttpSession session,
                                  RedirectAttributes ra,
                                  Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can edit classwork.");
            return "redirect:/dashboard";
        }
        ClassworkDto existing = classworkService.getClassworkById(id);
        if (existing == null || existing.getClassroom() == null || !existing.getClassroom().getId().equals(classroomId)) {
            ra.addFlashAttribute("errorMsg", "Access denied: Classwork does not belong to this classroom.");
            return "redirect:/dashboard";
        }
        boolean isClassOwner = classroomService.isOwner(classroomId, loggedUser.getId());
        boolean isCwCreator = existing.getTeacher() != null && existing.getTeacher().getId().equals(loggedUser.getId());
        if (!isClassOwner && !isCwCreator) {
            throw new AccessDeniedException("Access denied: You can only edit classwork that you created.");
        }
        if (bindingResult.hasErrors()) {
            model.addAttribute("error", "Invalid classwork form input: " + bindingResult.getAllErrors().get(0).getDefaultMessage());
            model.addAttribute("classroom", classroomService.getClassroomById(classroomId));
            model.addAttribute("classroomId", classroomId);
            model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
            model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
            model.addAttribute("loggedUser", loggedUser);
            return "edit-classwork";
        }
        if (classwork.getStatus() == Classwork.Status.SCHEDULED) {
            if (classwork.getScheduledAt() == null) {
                model.addAttribute("error", msg("schedule.error.missingDate", null,
                        "Please select a scheduled date and time."));
                model.addAttribute("classroom", classroomService.getClassroomById(classroomId));
                model.addAttribute("classroomId", classroomId);
                model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
                model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
                model.addAttribute("loggedUser", loggedUser);
                return "edit-classwork";
            }
            if (!classwork.getScheduledAt().isAfter(LocalDateTime.now())) {
                model.addAttribute("error", msg("schedule.error.pastDate", null,
                        "Scheduled date and time must be in the future."));
                model.addAttribute("classroom", classroomService.getClassroomById(classroomId));
                model.addAttribute("classroomId", classroomId);
                model.addAttribute("topics", topicService.getTopicsByClassroom(classroomId));
                model.addAttribute("gradeCategories", gradeCategoryService.getGradeCategoriesByClassroom(classroomId));
                model.addAttribute("loggedUser", loggedUser);
                return "edit-classwork";
            }
        } else {
            classwork.setScheduledAt(null);
        }
        if (topicId != null) {
            TopicDto topic = topicService.getTopicById(topicId);
            if (topic == null || topic.getClassroom() == null || !topic.getClassroom().getId().equals(classroomId)) {
                ra.addFlashAttribute("errorMsg", "Access denied: Topic does not belong to this classroom.");
                return "redirect:/classroom/" + classroomId + "/classwork";
            }
            classwork.setTopic(topic);
        } else {
            classwork.setTopic(null);
        }
        if (gradeCategoryId != null) {
            GradeCategoryDto gc = gradeCategoryService.getGradeCategoryById(gradeCategoryId);
            if (gc == null || gc.getClassroom() == null || !gc.getClassroom().getId().equals(classroomId)) {
                ra.addFlashAttribute("errorMsg", "Access denied: Grade category does not belong to this classroom.");
                return "redirect:/classroom/" + classroomId + "/classwork";
            }
            classwork.setGradeCategory(gc);
        } else {
            classwork.setGradeCategory(null);
        }
        try {
            classwork.setId(id);
            classwork.setLatePenaltyPerDay(normalizeLatePenalty(classwork.getLatePenaltyPerDay()));
            classwork.setUpdatedAt(new Date());
            classworkService.updateClasswork(classwork);
        } catch (IllegalArgumentException | IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
            return "redirect:/classroom/" + classroomId + "/classwork";
        }

        // Non-blocking warning notification when dueDate is not set
        if (classwork.getDueDate() == null) {
            ra.addFlashAttribute("notiWarning", "Notice: Due date has not been set for this classwork yet.");
            ra.addFlashAttribute("noDueDateClassworkId", id);
        } else {
            ra.addFlashAttribute("successMsg", "Classwork updated successfully.");
        }

        return "redirect:/classroom/" + classroomId + "?tab=classwork";
    }

    // ─────────────────────── PUBLISH ───────────────────────

    // POST /classwork/{id}/publish → one-click publish for draft classwork
    @PostMapping("/classwork/{id}/publish")
    public String publishClasswork(@PathVariable("id") int id,
                                   HttpSession session,
                                   RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        ClassworkDto classwork = classworkService.getClassworkById(id);
        if (classwork == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }
        int cid = classwork.getClassroom() != null ? classwork.getClassroom().getId() : 0;
        if (!classroomService.isTeacherOrOwner(cid, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can publish classwork.");
            return "redirect:/dashboard";
        }
        boolean isClassOwner = classroomService.isOwner(cid, loggedUser.getId());
        boolean isCwCreator = classwork.getTeacher() != null && classwork.getTeacher().getId().equals(loggedUser.getId());
        if (!isClassOwner && !isCwCreator) {
            throw new AccessDeniedException("Access denied: You can only publish classwork that you created.");
        }
        try {
            classwork.setStatus(Classwork.Status.POSTED);
            classwork.setScheduledAt(null);
            classwork.setUpdatedAt(new Date());
            classworkService.updateClasswork(classwork);
            ra.addFlashAttribute("successMsg", "Classwork \"" + classwork.getTitle() + "\" published successfully!");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }

        return cid > 0 ? "redirect:/classroom/" + cid + "?tab=classwork" : "redirect:/dashboard";
    }

    // ─────────────────────── DELETE ───────────────────────

    // POST /classwork/{id}/delete → delete classwork
    @PostMapping("/classwork/{id}/delete")
    public String deleteClasswork(@PathVariable("id") int id,
                                  @RequestParam(value = "classroomId", required = false) Integer classroomId,
                                  HttpSession session,
                                  RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        ClassworkDto classwork = classworkService.getClassworkById(id);
        if (classwork == null || classwork.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }
        int cid = classwork.getClassroom().getId();
        if (classroomId != null && !classroomId.equals(cid)) {
            ra.addFlashAttribute("errorMsg", "Access denied: Classwork does not belong to this classroom.");
            return "redirect:/dashboard";
        }

        if (!classroomService.isTeacherOrOwner(cid, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can delete classwork.");
            return "redirect:/dashboard";
        }
        boolean isClassOwner = classroomService.isOwner(cid, loggedUser.getId());
        boolean isCwCreator = classwork.getTeacher() != null && classwork.getTeacher().getId().equals(loggedUser.getId());
        if (!isClassOwner && !isCwCreator) {
            throw new AccessDeniedException("Access denied: You can only delete classwork that you created.");
        }

        try {
            classworkService.deleteClasswork(id);
            ra.addFlashAttribute("successMsg", "Classwork deleted successfully.");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }

        return cid > 0 ? "redirect:/classroom/" + cid + "?tab=classwork" : "redirect:/dashboard";
    }

    // POST /classwork/{id}/comment → add comment on classwork
    @PostMapping("/classwork/{id}/comment")
    public String addClassworkComment(@PathVariable("id") int id,
                                      @RequestParam("commentText") String commentText,
                                      HttpSession session,
                                      RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        ClassworkDto classwork = classworkService.getClassworkById(id);
        if (classwork == null) {
            ra.addFlashAttribute("errorMsg", "Classwork not found.");
            return "redirect:/dashboard";
        }
        int cid = classwork.getClassroom() != null ? classwork.getClassroom().getId() : 0;
        boolean isTeacher = classroomService.isTeacherOrOwner(cid, loggedUser.getId());
        if (classMemberService.getMember(cid, loggedUser.getId()) == null && !isTeacher) {
            throw new AccessDeniedException("Access denied: You are not an enrolled member of this classroom.");
        }
        if (!isTeacher && classwork.getStatus() != Classwork.Status.POSTED) {
            throw new AccessDeniedException("Access denied: This classwork is not published yet.");
        }
        if (!isTeacher && classwork.getClassroom() != null && !classwork.getClassroom().isCanStudentsComment()) {
            throw new AccessDeniedException("Access denied: Student commenting is disabled in this classroom.");
        }
        if (commentText != null && !commentText.trim().isEmpty()) {
            try {
                CommentDto comment = new CommentDto();
                comment.setClassworkId(id);
                comment.setUser(loggedUser);
                comment.setCommentText(commentText.trim());
                comment.setCreatedAt(new Date());
                comment.setUpdatedAt(new Date());
                commentService.addComment(comment);
            } catch (IllegalStateException e) {
                ra.addFlashAttribute("errorMsg", e.getMessage());
            }
        }
        return "redirect:/classwork/" + id;
    }

    private Double normalizeLatePenalty(Double raw) {
        if (raw == null || raw < 0.0) return 0.0;
        if (raw > 100.0) return 100.0;
        return raw;
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}
