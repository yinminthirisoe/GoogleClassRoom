package com.spring.controller;

import com.spring.dto.AnnouncementDto;
import com.spring.dto.ClassMemberDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.ClassworkDto;
import com.spring.dto.ClassworkProgressDto;
import com.spring.dto.GradeCategoryDto;
import com.spring.dto.StudentGradeSummaryDto;
import com.spring.dto.SubmissionDto;
import com.spring.dto.TopicDto;
import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.model.Announcement;
import com.spring.model.ClassMember;
import com.spring.model.Classwork;
import com.spring.model.Submission;
import com.spring.service.AnnouncementService;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.ClassworkService;
import com.spring.service.GradeCalculationService;
import com.spring.service.GradeCategoryService;
import com.spring.service.SubmissionService;
import com.spring.service.TopicService;
import com.spring.util.StorageHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.stream.Collectors;

@Controller
public class ClassroomController {

    @Autowired private ClassroomService classroomService;
    @Autowired private AnnouncementService announcementService;
    @Autowired private ClassMemberService classMemberService;
    @Autowired private ClassworkService classworkService;
    @Autowired private TopicService topicService;
    @Autowired private GradeCategoryService gradeCategoryService;
    @Autowired private GradeCalculationService gradeCalculationService;
    @Autowired private SubmissionService submissionService;
    @Autowired private com.spring.repository.TeacherReviewRepository teacherReviewRepository;
    @Autowired(required = false) private MessageSource messageSource;

    // ─── CREATE ───────────────────────────────────────────────────────────

    @GetMapping("/classroom/create")
    public String showCreateClassroom(HttpSession session, Model model, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        model.addAttribute("classroom", new ClassroomDto());
        return "create-classroom";
    }

    @PostMapping("/classroom/create")
    public String createClassroom(@ModelAttribute("classroom") ClassroomDto classroom,
                                  BindingResult bindingResult,
                                  @RequestParam(value = "imageFile", required = false) MultipartFile imageFile,
                                  @RequestParam(value = "attachmentFile", required = false) MultipartFile attachmentFile,
                                  HttpServletRequest request,
                                  HttpSession session,
                                  Model model,
                                  RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (bindingResult.hasErrors()) {
            model.addAttribute("error", "Invalid classroom details. Please check your input.");
            return "create-classroom";
        }
        try {
            if (imageFile != null && !imageFile.isEmpty()) {
                String origName = imageFile.getOriginalFilename();
                String cleanOrig = origName != null ? new File(origName).getName() : "";
                String ext = cleanOrig.contains(".") ? cleanOrig.substring(cleanOrig.lastIndexOf(".")).toLowerCase(Locale.ROOT) : ".png";
                if (!Arrays.asList(".png", ".jpg", ".jpeg", ".gif", ".webp").contains(ext)) {
                    model.addAttribute("error", "Invalid cover image format. Allowed: PNG, JPG, GIF, WEBP.");
                    return "create-classroom";
                }
                String imgFilename = "class_img_" + UUID.randomUUID().toString().substring(0, 8) + ext;
                StorageHelper.saveUploadedMultipart(imageFile, request.getServletContext(), StorageHelper.DIR_UPLOADS, imgFilename);
                classroom.setThemeImage(imgFilename);
            }

            if (attachmentFile != null && !attachmentFile.isEmpty()) {
                String origName = attachmentFile.getOriginalFilename();
                String cleanOrig = origName != null ? new File(origName).getName() : "";
                String ext = cleanOrig.contains(".") ? cleanOrig.substring(cleanOrig.lastIndexOf(".")) : "";
                String fileFilename = "class_file_" + UUID.randomUUID().toString().substring(0, 8) + ext;
                StorageHelper.saveUploadedMultipart(attachmentFile, request.getServletContext(), StorageHelper.DIR_UPLOADS, fileFilename);
                classroom.setAttachmentName(!cleanOrig.isEmpty() ? cleanOrig : fileFilename);
                classroom.setAttachmentUrl(fileFilename);
            }

            classroom.setOwner(loggedUser);
            classroomService.createClassroom(classroom, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Classroom \"" + classroom.getClassName() + "\" created successfully!");
            return "redirect:/dashboard";
        } catch (Exception e) {
            e.printStackTrace();
            model.addAttribute("error", "Could not create classroom: " + e.getMessage());
            return "create-classroom";
        }
    }

    // ─── DETAIL TABS ──────────────────────────────────────────────────────

    @GetMapping("/classroom/{id}")
    public String classroomDetail(@PathVariable("id") int id,
                                  @RequestParam(value = "tab", required = false) String tab,
                                  HttpSession session, Model model, RedirectAttributes ra) {
        String targetTab = "stream";
        if (tab != null && Arrays.asList("stream", "classwork", "people", "grades", "reviews").contains(tab.toLowerCase(Locale.ROOT))) {
            targetTab = tab.toLowerCase(Locale.ROOT);
        }
        return loadTab(id, targetTab, session, model, ra);
    }

    @GetMapping("/classroom/{id}/stream")
    public String streamTab(@PathVariable("id") int id, HttpSession session, Model model, RedirectAttributes ra) {
        return loadTab(id, "stream", session, model, ra);
    }

    @GetMapping("/classroom/{id}/classwork")
    public String classworkTab(@PathVariable("id") int id, HttpSession session, Model model, RedirectAttributes ra) {
        return loadTab(id, "classwork", session, model, ra);
    }

    @GetMapping("/classroom/{id}/people")
    public String peopleTab(@PathVariable("id") int id, HttpSession session, Model model, RedirectAttributes ra) {
        return loadTab(id, "people", session, model, ra);
    }

    @GetMapping("/classroom/{id}/grades")
    public String gradesTab(@PathVariable("id") int id, HttpSession session, Model model, RedirectAttributes ra) {
        return loadTab(id, "grades", session, model, ra);
    }

    /** Shared helper that populates all model attributes for classroom-detail.jsp */
    private String loadTab(int id, String tab, HttpSession session, Model model, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        ClassroomDto classroom = classroomService.getClassroomById(id);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", "Classroom not found.");
            return "redirect:/dashboard";
        }
        if (classroom.isBanned() && loggedUser.getDefaultRole() != com.spring.model.User.DefaultRole.OWNER) {
            throw new AccessDeniedException("This classroom has been banned by the platform owner"
                    + (classroom.getBanReason() != null ? ": " + classroom.getBanReason() : "."));
        }

        // Verify that the logged-in user is an active member (class_members) of the requested classroom
        ClassMemberDto currentMember = classMemberService.getMember(id, loggedUser.getId());
        boolean isClassCreator = classroom.getOwner() != null && classroom.getOwner().getId().equals(loggedUser.getId());
        boolean isOwner = classroomService.isOwner(id, loggedUser.getId());
        boolean isTeacher = classroomService.isTeacherOrOwner(id, loggedUser.getId());
        boolean canManageInvites = classroomService.canManageInvites(id, loggedUser.getId());
        boolean isMember = (currentMember != null) || isOwner || isClassCreator;

        if (!isMember) {
            throw new AccessDeniedException("Access denied: You are not an enrolled member of this classroom.");
        }

        List<AnnouncementDto> announcements = announcementService.getAnnouncementsByClassroom(id);
        if (!isTeacher && announcements != null) {
            announcements = announcements.stream()
                    .filter(a -> a.getStatus() == Announcement.Status.POSTED)
                    .collect(Collectors.toList());
        }
        List<ClassMemberDto> members = classMemberService.getMembersByClassroom(id);
        List<ClassworkDto> classworks = classworkService.getClassworksByClassroom(id);
        List<TopicDto> topics = topicService.getTopicsByClassroom(id);
        List<GradeCategoryDto> gradeCategories = gradeCategoryService.getGradeCategoriesByClassroom(id);
        BigDecimal totalWeight = gradeCategoryService.getTotalWeight(id, null);

        List<ClassMemberDto> teachers = members.stream()
                .filter(m -> m.getUser() != null
                        && m.getUser().getDefaultRole() != com.spring.model.User.DefaultRole.STUDENT
                        && (m.getRole() == ClassMember.Role.TEACHER || m.getRole() == ClassMember.Role.OWNER))
                .collect(Collectors.toList());
        List<ClassMemberDto> students = members.stream()
                .filter(m -> m.getRole() == ClassMember.Role.STUDENT)
                .collect(Collectors.toList());

        // Hide DRAFT classworks from student views
        List<ClassworkDto> visibleClassworks = classworks;
        if (!isTeacher && classworks != null) {
            visibleClassworks = classworks.stream()
                    .filter(cw -> cw.getStatus() == Classwork.Status.POSTED)
                    .collect(Collectors.toList());
        }

        // Live submission progress counter strictly for teachers/owners
        Map<Integer, ClassworkProgressDto> cwProgressMap = new HashMap<>();
        long totalStudentCount = students.size();
        if (isTeacher && classworks != null) {
            for (ClassworkDto cw : classworks) {
                List<SubmissionDto> subs = submissionService.getSubmissionsByClasswork(cw.getId());
                long turnedIn = subs != null ? subs.stream().filter(s -> s.getStatus() == Submission.Status.TURNED_IN || s.getStatus() == Submission.Status.GRADED).count() : 0;
                long ungraded = subs != null ? subs.stream().filter(s -> s.getStatus() == Submission.Status.TURNED_IN).count() : 0;
                cwProgressMap.put(cw.getId(), new ClassworkProgressDto(turnedIn, totalStudentCount, ungraded));
            }
        }

        // Grade matrix & weighted calculations (role-isolated: Students see ONLY their own grades)
        List<ClassworkDto> gradeableClassworks = gradeCalculationService.getGradeableClassworks(id);
        Map<Integer, Map<Integer, SubmissionDto>> gradeMatrix = new LinkedHashMap<>();
        Map<Integer, BigDecimal> studentOverallPctMap = new LinkedHashMap<>();
        Map<Integer, SubmissionDto> myGradeMatrix = new LinkedHashMap<>();
        StudentGradeSummaryDto myGradeSummary = null;
        boolean hasWeightedCategories = false;

        if (isTeacher) {
            for (ClassMemberDto s : students) {
                Map<Integer, SubmissionDto> submMap = new LinkedHashMap<>();
                for (ClassworkDto cw : gradeableClassworks) {
                    SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(
                            s.getUser().getId(), cw.getId());
                    if (sub != null) {
                        submMap.put(cw.getId(), sub);
                    }
                }
                gradeMatrix.put(s.getUser().getId(), submMap);
                StudentGradeSummaryDto summary = gradeCalculationService.calculateStudentGrade(
                        gradeCategories, gradeableClassworks, submMap);
                if (summary.isHasGradeableWork() && summary.getFinalPercentage() != null) {
                    studentOverallPctMap.put(s.getUser().getId(), summary.getFinalPercentage());
                }
                if (summary.isWeightedApplied()) {
                    hasWeightedCategories = true;
                }
            }
        } else {
            for (ClassworkDto cw : gradeableClassworks) {
                SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(loggedUser.getId(), cw.getId());
                if (sub != null) {
                    myGradeMatrix.put(cw.getId(), sub);
                }
            }
            myGradeSummary = gradeCalculationService.calculateStudentGrade(
                    gradeCategories, gradeableClassworks, myGradeMatrix);
            if (myGradeSummary != null && myGradeSummary.isWeightedApplied()) {
                hasWeightedCategories = true;
            }
        }

        model.addAttribute("gradeableClassworks", gradeableClassworks);
        model.addAttribute("gradeMatrix", gradeMatrix);
        model.addAttribute("studentOverallPctMap", studentOverallPctMap);
        model.addAttribute("myGradeMatrix", myGradeMatrix);
        model.addAttribute("myGradeSummary", myGradeSummary);
        model.addAttribute("hasWeightedCategories", hasWeightedCategories);
        model.addAttribute("cwProgressMap", cwProgressMap);
        model.addAttribute("isOwner", isOwner);
        model.addAttribute("isTeacher", isTeacher);
        model.addAttribute("isClassCreator", isClassCreator);
        model.addAttribute("canManageInvites", canManageInvites);
        model.addAttribute("classroom", classroom);
        model.addAttribute("announcements", announcements);
        model.addAttribute("members", members);
        model.addAttribute("classworks", visibleClassworks);
        model.addAttribute("topics", topics);
        model.addAttribute("gradeCategories", gradeCategories);
        model.addAttribute("totalWeight", totalWeight);
        model.addAttribute("teachers", teachers);
        model.addAttribute("students", students);
        model.addAttribute("studentCount", students.size());
        model.addAttribute("isCapacityFull", classroom.getMaxStudents() != null && students.size() >= classroom.getMaxStudents());
        model.addAttribute("membersCount", members.size());
        model.addAttribute("loggedUser", loggedUser);
        model.addAttribute("activeTab", tab);

        // Teacher reviews for this classroom
        List<com.spring.model.TeacherReview> reviews = teacherReviewRepository.findByClassroomId(id);
        com.spring.model.TeacherReview myReview = teacherReviewRepository.findByClassroomAndStudent(id, loggedUser.getId());
        double avgRating = 0.0;
        if (reviews != null && !reviews.isEmpty()) {
            avgRating = reviews.stream().mapToInt(com.spring.model.TeacherReview::getRating).average().orElse(0.0);
        }
        model.addAttribute("reviews", reviews);
        model.addAttribute("myReview", myReview);
        model.addAttribute("avgRating", String.format("%.1f", avgRating));
        model.addAttribute("reviewCount", reviews != null ? reviews.size() : 0);

        return "classroom-detail";
    }

    // ─── JOIN ─────────────────────────────────────────────────────────────

    @GetMapping("/classroom/join")
    public String joinClassroomByInviteLink(@RequestParam(value = "code", required = false) String code,
                                            HttpSession session, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        String clean = code != null ? code.trim() : "";
        if (clean.isEmpty()) {
            ra.addFlashAttribute("errorMsg", "Invalid classroom invite link.");
            return "redirect:/dashboard";
        }
        try {
            boolean joinedAsTeacher = classroomService.joinClassroomByCode(clean, loggedUser.getId());
            ra.addFlashAttribute("successMsg", joinedAsTeacher
                    ? "Joined classroom as Co-Teacher successfully!"
                    : "Joined classroom successfully!");
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Could not join: " + e.getMessage());
        }
        return "redirect:/dashboard";
    }

    @PostMapping("/classroom/join")
    public String joinClassroom(@RequestParam("classCode") String classCode,
                                HttpSession session, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null) return "redirect:/login";
        String code = classCode != null ? classCode.trim() : "";
        if (code.isEmpty()) {
            ra.addFlashAttribute("errorMsg", "Please enter a valid class code or teacher invite code.");
            return "redirect:/dashboard";
        }
        try {
            boolean isTeacher = classroomService.joinClassroomByCode(code, loggedUser.getId());
            if (isTeacher) {
                ra.addFlashAttribute("successMsg", "Joined classroom as Co-Teacher successfully!");
            } else {
                ra.addFlashAttribute("successMsg", "Joined classroom successfully!");
            }
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Could not join: " + e.getMessage());
        }
        return "redirect:/dashboard";
    }

    // ─── DELETE / UPDATE ──────────────────────────────────────────────────

    @PostMapping("/classroom/{id}/delete")
    public String deleteClassroom(@PathVariable("id") int id,
                                  HttpSession session,
                                  RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null) return "redirect:/login";

        ClassroomDto classroom = classroomService.getClassroomById(id);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", "Classroom not found.");
            return "redirect:/dashboard";
        }

        // Verify ownership: only Teacher/Owner classroom owner can delete
        if (!classroomService.isOwner(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only a Teacher or Owner classroom owner can delete this class.");
        }

        try {
            classroomService.deleteClassroom(id);
            ra.addFlashAttribute("successMsg", "Classroom '" + classroom.getClassName() + "' was successfully deleted.");
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Failed to delete classroom: " + e.getMessage());
        }
        return "redirect:/dashboard";
    }

    @PostMapping("/classroom/{id}/update")
    public String updateClassroom(@PathVariable("id") int id,
                                  @ModelAttribute("classroom") ClassroomDto classroom,
                                  BindingResult bindingResult,
                                  @RequestParam(value = "imageFile", required = false) MultipartFile imageFile,
                                  HttpServletRequest request,
                                  HttpSession session,
                                  RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.isOwner(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only the classroom owner can update classroom settings.");
        }

        if (bindingResult.hasErrors()) {
            ra.addFlashAttribute("errorMsg", "Invalid classroom settings input.");
            return "redirect:/classroom/" + id;
        }
        try {
            if (imageFile != null && !imageFile.isEmpty()) {
                String origName = imageFile.getOriginalFilename();
                String cleanOrig = origName != null ? new File(origName).getName() : "";
                String ext = cleanOrig.contains(".") ? cleanOrig.substring(cleanOrig.lastIndexOf(".")).toLowerCase(Locale.ROOT) : ".png";
                if (!Arrays.asList(".png", ".jpg", ".jpeg", ".gif", ".webp").contains(ext)) {
                    ra.addFlashAttribute("errorMsg", "Invalid cover image format. Allowed: PNG, JPG, GIF, WEBP.");
                    return "redirect:/classroom/" + id;
                }
                String imgFilename = "class_img_" + UUID.randomUUID().toString().substring(0, 8) + ext;
                StorageHelper.saveUploadedMultipart(imageFile, request.getServletContext(), StorageHelper.DIR_UPLOADS, imgFilename);
                classroom.setThemeImage(imgFilename);
            }
            classroom.setId(id);
            classroom.setUpdatedAt(new Date());
            classroomService.updateClassroom(classroom);
            ra.addFlashAttribute("successMsg", msg("classroom.success.updated", null, "Classroom settings updated."));
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + id;
    }

    // ─── ARCHIVE / UNARCHIVE / REGENERATE CODE / TOGGLE JOIN CODE ─────────

    @PostMapping("/classroom/{id}/archive")
    public String archiveClassroom(@PathVariable("id") int id, HttpServletRequest request, HttpSession session, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.isOwner(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only the classroom owner can archive classrooms.");
        }
        classroomService.archiveClassroom(id);
        ra.addFlashAttribute("successMsg", msg("classroom.success.archived", null,
                "Classroom archived. It is now in read-only mode."));
        String referer = request.getHeader("Referer");
        if (referer != null && referer.contains("/classroom/" + id)) {
            return "redirect:/classroom/" + id;
        }
        return "redirect:/dashboard";
    }

    @PostMapping("/classroom/{id}/unarchive")
    public String unarchiveClassroom(@PathVariable("id") int id, HttpServletRequest request, HttpSession session, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.isOwner(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only the classroom owner can restore classrooms.");
        }
        classroomService.unarchiveClassroom(id);
        ra.addFlashAttribute("successMsg", msg("classroom.success.unarchived", null,
                "Classroom restored to active mode."));
        String referer = request.getHeader("Referer");
        if (referer != null && referer.contains("/classroom/" + id)) {
            return "redirect:/classroom/" + id;
        }
        return "redirect:/dashboard";
    }

    @PostMapping("/classroom/{id}/regenerate-code")
    public String regenerateClassCode(@PathVariable("id") int id,
                                      HttpServletRequest request,
                                      HttpSession session,
                                      RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.canManageInvites(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only the classroom owner or class creator can regenerate the class code.");
        }
        try {
            String newCode = classroomService.regenerateClassCode(id);
            ra.addFlashAttribute("successMsg", msg(
                    "classroom.success.codeRegenerated",
                    new Object[]{newCode},
                    "New class code generated: " + newCode + ". The previous code is now invalid."
            ));
        } catch (IllegalArgumentException | IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        String referer = request.getHeader("Referer");
        if (referer != null && referer.contains("/dashboard")) {
            return "redirect:/dashboard";
        }
        if (referer != null && referer.contains("tab=people")) {
            return "redirect:/classroom/" + id + "?tab=people";
        }
        return "redirect:/classroom/" + id;
    }

    @PostMapping("/classroom/{id}/toggle-join-code")
    public String toggleJoinCode(@PathVariable("id") int id,
                                 HttpServletRequest request,
                                 HttpSession session,
                                 RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.canManageInvites(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only the classroom owner or class creator can enable or disable joining via class code.");
        }
        try {
            boolean enabled = classroomService.toggleClassCodeEnabled(id, loggedUser.getId());
            ra.addFlashAttribute("successMsg", enabled
                    ? msg("classroom.success.joinCodeEnabled", null, "Class code joining is now enabled.")
                    : msg("classroom.success.joinCodeDisabled", null, "Class code joining has been disabled."));
        } catch (IllegalArgumentException | IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        String referer = request.getHeader("Referer");
        if (referer != null && referer.contains("/dashboard")) {
            return "redirect:/dashboard";
        }
        if (referer != null && referer.contains("tab=people")) {
            return "redirect:/classroom/" + id + "?tab=people";
        }
        return "redirect:/classroom/" + id;
    }

    @GetMapping("/classroom/{id}/users/search")
    @ResponseBody
    public ResponseEntity<List<Map<String, Object>>> searchUsersForClassroom(@PathVariable("id") int id,
                                                                             @RequestParam(value = "q", required = false) String query,
                                                                             HttpSession session) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null || (!classroomService.isTeacherOrOwner(id, loggedUser.getId()) && !classroomService.canManageInvites(id, loggedUser.getId()))) {
            throw new AccessDeniedException("Access denied: Teacher, Owner, or Class Creator access is required to search users.");
        }
        List<UserDto> matches = classroomService.searchUsersForClassroom(id, query);
        List<Map<String, Object>> result = new ArrayList<>();
        for (UserDto u : matches) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", u.getId());
            item.put("name", u.getName());
            item.put("email", u.getEmail());
            item.put("defaultRole", u.getDefaultRole() != null ? u.getDefaultRole().name() : "STUDENT");
            result.add(item);
        }
        return ResponseEntity.ok(result);
    }

    // ─── PEOPLE: ADD STUDENT (OWNER OR TEACHER) ───────────────────────────

    @PostMapping("/classroom/{id}/add-student")
    public String addStudent(@PathVariable("id") int id,
                             @RequestParam("userIdentifier") String userIdentifier,
                             HttpSession session,
                             RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.isTeacherOrOwner(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only teachers or the classroom owner can add students.");
        }
        try {
            classroomService.addStudent(id, userIdentifier, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Student invited and added to classroom successfully.");
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + id + "?tab=people";
    }

    // ─── PEOPLE: REMOVE MEMBER ────────────────────────────────────────────

    @PostMapping("/classroom/{classroomId}/member/{memberId}/remove")
    public String removeMember(@PathVariable("classroomId") int classroomId,
                               @PathVariable("memberId") int memberId,
                               HttpSession session, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null || !classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Unauthorized access.");
        }
        ClassMemberDto targetMember = classMemberService.getMemberById(memberId);
        if (targetMember == null || targetMember.getClassroom() == null || !targetMember.getClassroom().getId().equals(classroomId)) {
            throw new AccessDeniedException("Access denied: Member does not belong to this classroom.");
        }
        if (targetMember.getRole() == ClassMember.Role.OWNER
                || (targetMember.getUser() != null && classroom.getOwner() != null && targetMember.getUser().getId().equals(classroom.getOwner().getId()))) {
            ra.addFlashAttribute("errorMsg", "Classroom owner cannot be removed.");
            return "redirect:/classroom/" + classroomId + "?tab=people";
        }
        boolean isOwnerActor = classroomService.isOwner(classroomId, loggedUser.getId());
        if (targetMember.getRole() == ClassMember.Role.TEACHER && !isOwnerActor) {
            throw new AccessDeniedException("Access denied: Only the classroom owner can remove Co-Teachers.");
        }
        try {
            classMemberService.removeMember(memberId);
            ra.addFlashAttribute("successMsg", "Member removed.");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=people";
    }

    // ─── PEOPLE: CHANGE ROLE ──────────────────────────────────────────────

    @PostMapping("/classroom/{classroomId}/member/{memberId}/role")
    public String changeMemberRole(@PathVariable("classroomId") int classroomId,
                                   @PathVariable("memberId") int memberId,
                                   @RequestParam("role") String role,
                                   HttpSession session, RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null || !classroomService.isOwner(classroomId, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only Teacher or Owner classroom owners can change roles.");
        }
        ClassMemberDto targetMember = classMemberService.getMemberById(memberId);
        if (targetMember == null || targetMember.getClassroom() == null || !targetMember.getClassroom().getId().equals(classroomId)) {
            throw new AccessDeniedException("Access denied: Member does not belong to this classroom.");
        }
        if (targetMember.getRole() == ClassMember.Role.OWNER
                || (targetMember.getUser() != null && targetMember.getUser().getId().equals(loggedUser.getId()))) {
            ra.addFlashAttribute("errorMsg", "Cannot change the classroom owner's role directly. Use Transfer Ownership instead.");
            return "redirect:/classroom/" + classroomId + "?tab=people";
        }
        try {
            ClassMember.Role newRole = ClassMember.Role.valueOf(role.toUpperCase());
            if (newRole == ClassMember.Role.OWNER) {
                ra.addFlashAttribute("errorMsg", "Cannot assign OWNER role here. Use Transfer Ownership instead.");
                return "redirect:/classroom/" + classroomId + "?tab=people";
            }
            if (newRole == ClassMember.Role.TEACHER
                    && targetMember.getUser() != null
                    && targetMember.getUser().getDefaultRole() == com.spring.model.User.DefaultRole.STUDENT) {
                ra.addFlashAttribute("errorMsg", "Student accounts cannot be promoted to Co-Teacher.");
                return "redirect:/classroom/" + classroomId + "?tab=people";
            }
            classMemberService.updateMemberRole(memberId, newRole);
            ra.addFlashAttribute("successMsg", "Role updated to " + newRole + ".");
        } catch (IllegalArgumentException | IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=people";
    }

    // ─── ASSIGN CO-TEACHER (BY USER ID OR EMAIL) ──────────────────────────

    @PostMapping("/classroom/{id}/assign-teacher")
    public String assignTeacher(@PathVariable("id") int id,
                                @RequestParam("userIdentifier") String userIdentifier,
                                HttpSession session,
                                RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.isOwner(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only classroom owners can assign teachers.");
        }
        try {
            classroomService.assignTeacher(id, userIdentifier, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Co-Teacher assigned successfully.");
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + id + "?tab=people";
    }

    // ─── TRANSFER CLASS OWNERSHIP ─────────────────────────────────────────

    @PostMapping("/classroom/{id}/transfer-owner")
    public String transferOwnership(@PathVariable("id") int id,
                                    @RequestParam("newOwnerId") int newOwnerId,
                                    HttpSession session,
                                    RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.isOwner(id, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only classroom owners can transfer ownership.");
        }
        try {
            classroomService.transferOwnership(id, newOwnerId, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Classroom ownership successfully transferred.");
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Failed to transfer ownership: " + e.getMessage());
        }
        return "redirect:/classroom/" + id + "?tab=people";
    }

    // ─── SAVE GRADE REPORT (.TXT FILE ON DISK) ────────────────────────────

    @PostMapping({"/classroom/{id}/grades/save-report", "/classroom/{id}/grades/export"})
    public String saveGradeReport(@PathVariable("id") int classroomId,
                                  HttpServletRequest request,
                                  HttpSession session,
                                  RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) {
            loggedUser = (UserDto) session.getAttribute("loggedInUser");
        }
        if (loggedUser == null) {
            return "redirect:/login";
        }
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", "Classroom not found.");
            return "redirect:/dashboard";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Unauthorized access. Only teachers can save grade reports.");
        }

        List<ClassMemberDto> members = classMemberService.getMembersByClassroom(classroomId);
        List<ClassMemberDto> students = (members != null) ? members.stream()
                .filter(m -> m.getRole() == ClassMember.Role.STUDENT)
                .collect(Collectors.toList()) : new ArrayList<>();
        List<ClassworkDto> gradeableClassworks = gradeCalculationService.getGradeableClassworks(classroomId);
        List<GradeCategoryDto> gradeCategories = gradeCategoryService.getGradeCategoriesByClassroom(classroomId);

        // Generate filename: GradeReport_<ClassroomId>_<ClassCode>_<Timestamp>.txt
        String rawCode = classroom.getClassCode() != null ? classroom.getClassCode() : "CLASS";
        String safeCode = rawCode.replaceAll("[^a-zA-Z0-9-]", "");
        if (safeCode.isEmpty()) safeCode = "CLASS";
        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        String filename = "GradeReport_" + classroomId + "_" + safeCode + "_" + timestamp + ".txt";

        // Format clean aligned plain text grade report
        StringBuilder sb = new StringBuilder();
        String border = "========================================================================================================================";
        String subBorder = "------------------------------------------------------------------------------------------------------------------------";

        sb.append(border).append("\r\n");
        sb.append("                                            GOOGLE CLASSROOM - GRADE REPORT\r\n");
        sb.append(border).append("\r\n");
        sb.append(String.format("Classroom Name : %s\r\n", classroom.getClassName() != null ? classroom.getClassName() : ""));
        if (classroom.getSection() != null && !classroom.getSection().trim().isEmpty()) {
            sb.append(String.format("Section        : %s\r\n", classroom.getSection()));
        }
        if (classroom.getSubject() != null && !classroom.getSubject().trim().isEmpty()) {
            sb.append(String.format("Subject        : %s\r\n", classroom.getSubject()));
        }
        sb.append(String.format("Teacher (Owner): %s\r\n", classroom.getOwner() != null ? classroom.getOwner().getName() : "N/A"));
        sb.append(String.format("Class Code     : %s\r\n", classroom.getClassCode() != null ? classroom.getClassCode() : "N/A"));
        sb.append(String.format("Generated Date : %s\r\n", new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date())));
        sb.append(String.format("Enrolled Total : %d student(s)\r\n", students.size()));
        sb.append(String.format("Classworks     : %d graded assignment(s)\r\n", gradeableClassworks.size()));
        if (gradeCategories != null && !gradeCategories.isEmpty()) {
            StringBuilder weightsInfo = new StringBuilder();
            for (int i = 0; i < gradeCategories.size(); i++) {
                GradeCategoryDto gc = gradeCategories.get(i);
                if (i > 0) weightsInfo.append(", ");
                weightsInfo.append(gc.getCategoryName()).append(" ").append(gc.getWeightPercentage()).append("%");
            }
            sb.append(String.format("Grade Weights  : %s\r\n", weightsInfo.toString()));
        }
        sb.append(border).append("\r\n\r\n");

        sb.append("STUDENT GRADE MATRIX:\r\n");
        sb.append(subBorder).append("\r\n");

        // Compute column widths for a clean aligned table
        int nameWidth = 22;
        int emailWidth = 26;
        for (ClassMemberDto s : students) {
            if (s.getUser() != null) {
                if (s.getUser().getName() != null && s.getUser().getName().length() + 2 > nameWidth) {
                    nameWidth = s.getUser().getName().length() + 2;
                }
                if (s.getUser().getEmail() != null && s.getUser().getEmail().length() + 2 > emailWidth) {
                    emailWidth = s.getUser().getEmail().length() + 2;
                }
            }
        }
        nameWidth = Math.min(nameWidth, 35);
        emailWidth = Math.min(emailWidth, 40);

        List<Integer> cwWidths = new ArrayList<>();
        List<String> cwHeaders = new ArrayList<>();
        for (ClassworkDto cw : gradeableClassworks) {
            String title = (cw.getTitle() != null ? cw.getTitle() : "CW") + " (" + cw.getPoints() + " pts)";
            if (cw.getGradeCategory() != null) {
                title += " [" + cw.getGradeCategory().getCategoryName() + " " + cw.getGradeCategory().getWeightPercentage() + "%]";
            }
            cwHeaders.add(title);
            cwWidths.add(Math.max(20, title.length() + 2));
        }
        boolean hasCategories = gradeCategories != null && !gradeCategories.isEmpty();

        // Header Row
        sb.append(padString("Student Name", nameWidth)).append("| ");
        sb.append(padString("Email", emailWidth)).append("| ");
        for (int i = 0; i < gradeableClassworks.size(); i++) {
            sb.append(padString(cwHeaders.get(i), cwWidths.get(i))).append("| ");
        }
        sb.append(padString("Total Earned", 16)).append("| ");
        sb.append(padString(hasCategories ? "Weighted %" : "Overall %", 12)).append("\r\n");
        sb.append(subBorder).append("\r\n");

        Map<Integer, Map<Integer, SubmissionDto>> allStudentSubs = new LinkedHashMap<>();

        // Data Rows
        if (students.isEmpty()) {
            sb.append("No enrolled students in this classroom.\r\n");
        } else {
            for (ClassMemberDto student : students) {
                String studentName = student.getUser() != null && student.getUser().getName() != null ? student.getUser().getName() : "Unknown";
                String studentEmail = student.getUser() != null && student.getUser().getEmail() != null ? student.getUser().getEmail() : "N/A";

                sb.append(padString(studentName, nameWidth)).append("| ");
                sb.append(padString(studentEmail, emailWidth)).append("| ");

                Map<Integer, SubmissionDto> studentSubMap = new HashMap<>();
                int studentUserId = student.getUser() != null ? student.getUser().getId() : 0;

                for (int i = 0; i < gradeableClassworks.size(); i++) {
                    ClassworkDto cw = gradeableClassworks.get(i);
                    SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(studentUserId, cw.getId());
                    if (sub != null) {
                        studentSubMap.put(cw.getId(), sub);
                    }

                    String scoreStr = "Missing";
                    if (sub != null
                            && (sub.getStatus() == Submission.Status.GRADED || sub.getStatus() == Submission.Status.RETURNED)
                            && sub.getGrade() != null) {
                        scoreStr = sub.getGrade() + " / " + cw.getPoints();
                        if (sub.getPenaltyDeducted() != null && sub.getPenaltyDeducted().compareTo(BigDecimal.ZERO) > 0) {
                            scoreStr += " (-" + sub.getPenaltyDeducted() + ")";
                        }
                    } else if (sub != null && sub.getStatus() == Submission.Status.TURNED_IN) {
                        scoreStr = "Turned In";
                    }
                    sb.append(padString(scoreStr, cwWidths.get(i))).append("| ");
                }

                allStudentSubs.put(studentUserId, studentSubMap);
                StudentGradeSummaryDto gradeSummary = gradeCalculationService.calculateStudentGrade(
                        gradeCategories, gradeableClassworks, studentSubMap);
                double earnedPts = gradeSummary.getTotalEarnedPoints() != null ? gradeSummary.getTotalEarnedPoints().doubleValue() : 0.0;
                double maxPts = gradeSummary.getTotalMaxPoints() != null ? gradeSummary.getTotalMaxPoints().doubleValue() : 0.0;
                sb.append(padString(String.format(Locale.US, "%.1f / %.1f", earnedPts, maxPts), 16)).append("| ");

                String overallStr = "—";
                if (gradeSummary.isHasGradeableWork() && gradeSummary.getFinalPercentage() != null) {
                    overallStr = String.format(Locale.US, "%.1f%%", gradeSummary.getFinalPercentage().doubleValue());
                }
                sb.append(padString(overallStr, 12)).append("\r\n");
            }
        }

        if (hasCategories && !students.isEmpty()) {
            sb.append("\r\n").append("CATEGORY WEIGHT BREAKDOWN (%):\r\n").append(subBorder).append("\r\n");
            for (ClassMemberDto student : students) {
                int studentUserId = student.getUser() != null ? student.getUser().getId() : 0;
                String studentName = student.getUser() != null && student.getUser().getName() != null ? student.getUser().getName() : "Unknown";
                Map<Integer, SubmissionDto> studentSubMap = allStudentSubs.getOrDefault(studentUserId, Collections.emptyMap());
                StudentGradeSummaryDto summary = gradeCalculationService.calculateStudentGrade(
                        gradeCategories, gradeableClassworks, studentSubMap);

                StringBuilder line = new StringBuilder(padString(studentName, nameWidth)).append("| ");
                for (GradeCategoryDto gc : gradeCategories) {
                    BigDecimal cEarned = BigDecimal.ZERO;
                    BigDecimal cMax = BigDecimal.ZERO;
                    for (ClassworkDto cw : gradeableClassworks) {
                        if (cw.getGradeCategory() != null && gc.getId() != null && gc.getId().equals(cw.getGradeCategory().getId())) {
                            BigDecimal pts = cw.getPoints() != null ? cw.getPoints() : BigDecimal.ZERO;
                            cMax = cMax.add(pts);
                            SubmissionDto sub = studentSubMap.get(cw.getId());
                            if (sub != null && (sub.getStatus() == Submission.Status.GRADED || sub.getStatus() == Submission.Status.RETURNED)
                                    && sub.getGrade() != null) {
                                cEarned = cEarned.add(sub.getGrade());
                            }
                        }
                    }
                    String catText = cMax.compareTo(BigDecimal.ZERO) > 0
                            ? String.format(Locale.US, "%s (%s%%): %.1f%% [%s/%s]",
                                gc.getCategoryName(), gc.getWeightPercentage(),
                                cEarned.multiply(new BigDecimal("100")).divide(cMax, 1, java.math.RoundingMode.HALF_UP).doubleValue(),
                                cEarned.stripTrailingZeros().toPlainString(), cMax.stripTrailingZeros().toPlainString())
                            : gc.getCategoryName() + " (" + gc.getWeightPercentage() + "%): No work";
                    line.append(catText).append("  |  ");
                }
                line.append("Weighted Final: ").append(
                        summary.isHasGradeableWork() && summary.getFinalPercentage() != null
                                ? String.format(Locale.US, "%.1f%%", summary.getFinalPercentage().doubleValue())
                                : "—"
                );
                sb.append(line).append("\r\n");
            }
        }

        sb.append(subBorder).append("\r\n");
        sb.append("End of Grade Report\r\n");
        sb.append(border).append("\r\n");

        String reportContent = sb.toString();

        // Write to private /WEB-INF/storage/reports/ with UTF-8
        File reportFile;
        try {
            reportFile = StorageHelper.saveUtf8TextFile(reportContent, request.getServletContext(), StorageHelper.DIR_REPORTS, filename);
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Failed to save grade report file: " + e.getMessage());
            return "redirect:/classroom/" + classroomId + "?tab=grades";
        }

        String savedFilePath = reportFile.getAbsolutePath();
        String reportViewUrl = "/classroom/" + classroomId + "/grades/report/view/" + filename;
        String reportDownloadUrl = "/classroom/" + classroomId + "/grades/report/download/" + filename;

        ra.addFlashAttribute("savedFilePath", savedFilePath);
        ra.addFlashAttribute("reportViewUrl", reportViewUrl);
        ra.addFlashAttribute("reportDownloadUrl", reportDownloadUrl);
        ra.addFlashAttribute("reportFileName", filename);
        ra.addFlashAttribute("successMsg", "Grade Report saved successfully.");

        return "redirect:/classroom/" + classroomId + "?tab=grades";
    }

    private String padString(String s, int width) {
        if (s == null) s = "";
        if (s.length() >= width) {
            return s.length() > width - 1 ? s.substring(0, width - 1) + " " : s;
        }
        return String.format("%-" + width + "s", s);
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}
