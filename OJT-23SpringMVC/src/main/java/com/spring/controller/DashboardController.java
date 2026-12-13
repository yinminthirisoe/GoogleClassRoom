package com.spring.controller;

import com.spring.dto.ClassMemberDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.ClassworkDto;
import com.spring.dto.SubmissionDto;
import com.spring.dto.UserDto;
import com.spring.model.ClassMember;
import com.spring.model.Submission;
import com.spring.service.ClassroomService;
import com.spring.service.ClassworkService;
import com.spring.service.SubmissionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpSession;
import java.util.*;
import java.util.stream.Collectors;

@Controller
public class DashboardController {

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassworkService classworkService;

    @Autowired
    private SubmissionService submissionService;

    @Autowired
    private com.spring.service.ClassMemberService classMemberService;

    @Autowired
    private com.spring.service.UserService userService;

    @Autowired(required = false)
    private MessageSource messageSource;

    private String msg(String code, String fallback) {
        if (messageSource != null) {
            return messageSource.getMessage(code, null, fallback, LocaleContextHolder.getLocale());
        }
        return fallback;
    }

    // GET /dashboard → show dashboard with classrooms, dynamic stats, To-Do list, and search
    @GetMapping("/dashboard")
    public String showDashboard(@RequestParam(value = "search", required = false) String search,
                                @RequestParam(value = "view", required = false) String view,
                                @RequestParam(value = "error", required = false) String error,
                                HttpSession session,
                                Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) {
            loggedUser = (UserDto) session.getAttribute("loggedInUser");
        }
        if (loggedUser == null) {
            return "redirect:/login";
        }
        if (loggedUser.getId() != null) {
            UserDto freshUser = userService.getUserById(loggedUser.getId());
            if (freshUser != null) {
                if (!freshUser.isActive()) {
                    session.invalidate();
                    return "redirect:/login?banned=1";
                }
                loggedUser = freshUser;
                session.setAttribute("loggedUser", freshUser);
                session.setAttribute("loggedInUser", freshUser);
            }
        }

        if (error != null && !model.containsAttribute("errorMsg")) {
            if ("forbidden".equalsIgnoreCase(error) || "unauthorized".equalsIgnoreCase(error)) {
                model.addAttribute("errorMsg", msg("common.accessDenied", "Access denied: Unauthorized access. You do not have permission to access that resource."));
            } else {
                model.addAttribute("errorMsg", msg("common.errorPrefix", "An error occurred: ") + error);
            }
        }

        // Active (non-archived) classrooms
        List<ClassroomDto> allMemberClassrooms = classroomService.getClassroomsByMember(loggedUser.getId());
        List<ClassroomDto> allOwnedClassrooms  = classroomService.getClassroomsByOwner(loggedUser.getId());

        // De-duplicate active classrooms (excluding banned classrooms)
        Set<ClassroomDto> activeSet = new LinkedHashSet<>();
        if (allMemberClassrooms != null) {
            allMemberClassrooms.stream().filter(c -> !c.isArchived() && !c.isBanned()).forEach(activeSet::add);
        }
        if (allOwnedClassrooms != null) {
            allOwnedClassrooms.stream().filter(c -> !c.isArchived() && !c.isBanned()).forEach(activeSet::add);
        }

        // Archived classrooms (excluding banned classrooms)
        Set<ClassroomDto> archivedSet = new LinkedHashSet<>();
        if (allMemberClassrooms != null) {
            allMemberClassrooms.stream().filter(c -> c.isArchived() && !c.isBanned()).forEach(archivedSet::add);
        }
        if (allOwnedClassrooms != null) {
            allOwnedClassrooms.stream().filter(c -> c.isArchived() && !c.isBanned()).forEach(archivedSet::add);
        }

        // Discoverable All Classes created by Owners / Teachers / Students (excluding joined & banned)
        Set<Integer> myJoinedOrArchivedIds = new HashSet<>();
        for (ClassroomDto c : activeSet) myJoinedOrArchivedIds.add(c.getId());
        for (ClassroomDto c : archivedSet) myJoinedOrArchivedIds.add(c.getId());
        List<ClassroomDto> allActiveSystem = classroomService.getAllActiveClassrooms();
        List<ClassroomDto> exploreClassrooms = new ArrayList<>();
        if (allActiveSystem != null) {
            for (ClassroomDto c : allActiveSystem) {
                if (c != null && c.getId() != null && !c.isBanned() && !c.isArchived()
                        && !myJoinedOrArchivedIds.contains(c.getId())) {
                    exploreClassrooms.add(c);
                }
            }
        }

        int classesEnrolledCount = activeSet.size();

        // Collect teacher classrooms (strictly for non-STUDENT accounts) & creator classrooms
        boolean isStudentAccount = (loggedUser.getDefaultRole() == com.spring.model.User.DefaultRole.STUDENT);
        Map<Integer, ClassroomDto> teacherClassroomMap = new LinkedHashMap<>();
        Set<Integer> teacherAllClassroomIds = new HashSet<>();
        Set<Integer> creatorClassroomIds = new HashSet<>();
        if (allOwnedClassrooms != null) {
            for (ClassroomDto c : allOwnedClassrooms) {
                if (c != null && c.getId() != null) {
                    creatorClassroomIds.add(c.getId());
                    if (!isStudentAccount) {
                        teacherAllClassroomIds.add(c.getId());
                        if (!c.isArchived()) teacherClassroomMap.put(c.getId(), c);
                    }
                }
            }
        }
        List<ClassMemberDto> myMemberships = classMemberService.getMembersByUser(loggedUser.getId());
        Set<Integer> studentClassroomIds = new HashSet<>();
        if (myMemberships != null) {
            for (ClassMemberDto m : myMemberships) {
                if (m.getClassroom() != null) {
                    if (!isStudentAccount && (m.getRole() == ClassMember.Role.OWNER || m.getRole() == ClassMember.Role.TEACHER)) {
                        teacherAllClassroomIds.add(m.getClassroom().getId());
                        if (!m.getClassroom().isArchived()) {
                            teacherClassroomMap.put(m.getClassroom().getId(), m.getClassroom());
                        }
                    } else if (!m.getClassroom().isArchived()) {
                        studentClassroomIds.add(m.getClassroom().getId());
                    }
                }
            }
        }

        // Only OWNER / TEACHER accounts receive teacher dashboard role
        boolean isTeacher = !isStudentAccount;

        // ── Teacher Pending Tasks, Active Assigned Tasks & Graded Count ─────
        List<SubmissionDto> teacherPendingTasks = new ArrayList<>();
        List<Map<String, Object>> teacherAssignedTasks = new ArrayList<>();
        long teacherGradedCount = 0;

        for (ClassroomDto classroom : teacherClassroomMap.values()) {
            if (classroom.isBanned() || classroom.isArchived()) continue;
            long totalStudents = classMemberService.countStudents(classroom.getId());
            List<ClassworkDto> classworks = classworkService.getClassworksByClassroom(classroom.getId());
            if (classworks != null) {
                for (ClassworkDto cw : classworks) {
                    if (cw.getClassroom() == null) cw.setClassroom(classroom);
                    List<SubmissionDto> subs = submissionService.getSubmissionsByClasswork(cw.getId());
                    long turnedInCount = 0;
                    if (subs != null) {
                        for (SubmissionDto s : subs) {
                            if (s.getStatus() == Submission.Status.TURNED_IN) {
                                s.setClasswork(cw);
                                teacherPendingTasks.add(s);
                                turnedInCount++;
                            } else if (s.getStatus() == Submission.Status.GRADED) {
                                teacherGradedCount++;
                                turnedInCount++;
                            }
                        }
                    }
                    if (cw.getStatus() != null
                            && "POSTED".equalsIgnoreCase(cw.getStatus().name())
                            && cw.getType() != com.spring.model.Classwork.Type.MATERIAL) {
                        long notTurnedIn = Math.max(0L, totalStudents - turnedInCount);
                        if (notTurnedIn > 0 || totalStudents == 0) {
                            Map<String, Object> assignedItem = new LinkedHashMap<>();
                            assignedItem.put("classwork", cw);
                            assignedItem.put("totalStudents", totalStudents);
                            assignedItem.put("turnedInCount", turnedInCount);
                            teacherAssignedTasks.add(assignedItem);
                        }
                    }
                }
            }
        }

        // Sort teacher pending tasks (newest turned in first)
        teacherPendingTasks.sort((a, b) -> {
            if (a.getTurnedInAt() == null) return 1;
            if (b.getTurnedInAt() == null) return -1;
            return b.getTurnedInAt().compareTo(a.getTurnedInAt());
        });

        // ── Student Pending Tasks & Graded Count ───────────────────────────
        List<ClassworkDto> studentPendingTasks = new ArrayList<>();
        if (allMemberClassrooms != null) {
            for (ClassroomDto classroom : allMemberClassrooms) {
                if (classroom.isArchived() || classroom.isBanned()) continue;
                // Exclude classrooms where user is teacher or owner
                if (teacherClassroomMap.containsKey(classroom.getId())) {
                    continue;
                }
                List<ClassworkDto> classworks = classworkService.getClassworksByClassroom(classroom.getId());
                if (classworks != null) {
                    for (ClassworkDto cw : classworks) {
                        if (cw.getStatus() == null || !"POSTED".equalsIgnoreCase(cw.getStatus().name())) {
                            continue;
                        }
                        SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(loggedUser.getId(), cw.getId());
                        if (sub == null || (sub.getStatus() != Submission.Status.TURNED_IN && sub.getStatus() != Submission.Status.GRADED)) {
                            if (cw.getClassroom() == null) cw.setClassroom(classroom);
                            studentPendingTasks.add(cw);
                        }
                    }
                }
            }
        }

        // Sort student pending tasks by due date (nearest first, nulls last)
        studentPendingTasks.sort((a, b) -> {
            if (a.getDueDate() == null) return 1;
            if (b.getDueDate() == null) return -1;
            return a.getDueDate().compareTo(b.getDueDate());
        });

        // Student graded submissions
        List<SubmissionDto> studentSubmissions = submissionService.getSubmissionsByStudent(loggedUser.getId());
        long studentGradedCount = 0;
        if (studentSubmissions != null) {
            studentGradedCount = studentSubmissions.stream()
                    .filter(s -> s.getStatus() == Submission.Status.GRADED)
                    .count();
        }

        int pendingTasksCount = teacherPendingTasks.size() + teacherAssignedTasks.size() + studentPendingTasks.size();
        long gradesCount = teacherGradedCount + studentGradedCount;

        // ── Server-side Search filtering ──────────────────────────────────
        List<ClassroomDto> displayClassrooms = new ArrayList<>(activeSet);
        if (search != null && !search.trim().isEmpty()) {
            String query = search.trim().toLowerCase();
            displayClassrooms = activeSet.stream().filter(c -> {
                boolean nameMatch = c.getClassName() != null && c.getClassName().toLowerCase().contains(query);
                boolean subjectMatch = c.getSubject() != null && c.getSubject().toLowerCase().contains(query);
                boolean sectionMatch = c.getSection() != null && c.getSection().toLowerCase().contains(query);
                boolean codeMatch = c.getClassCode() != null && c.getClassCode().toLowerCase().contains(query);
                boolean teacherMatch = c.getOwner() != null && c.getOwner().getName() != null && c.getOwner().getName().toLowerCase().contains(query);
                return nameMatch || subjectMatch || sectionMatch || codeMatch || teacherMatch;
            }).collect(Collectors.toList());
            model.addAttribute("searchQuery", search.trim());
        }

        Map<Integer, Long> studentCountMap = new HashMap<>();
        for (ClassroomDto c : activeSet) {
            if (c.getMaxStudents() != null) {
                studentCountMap.put(c.getId(), classMemberService.countStudents(c.getId()));
            }
        }
        for (ClassroomDto c : archivedSet) {
            if (c.getMaxStudents() != null) {
                studentCountMap.put(c.getId(), classMemberService.countStudents(c.getId()));
            }
        }

        model.addAttribute("classrooms", displayClassrooms);
        model.addAttribute("exploreClassrooms", exploreClassrooms);
        model.addAttribute("archivedClassrooms", new ArrayList<>(archivedSet));
        model.addAttribute("teacherClassroomIds", teacherAllClassroomIds);
        model.addAttribute("creatorClassroomIds", creatorClassroomIds);
        model.addAttribute("studentCountMap", studentCountMap);
        model.addAttribute("totalActiveClassrooms", activeSet.size());
        model.addAttribute("classesEnrolledCount", classesEnrolledCount);
        model.addAttribute("pendingTasksCount", pendingTasksCount);
        model.addAttribute("gradesCount", gradesCount);
        model.addAttribute("isTeacher", isTeacher);
        model.addAttribute("studentPendingTasks", studentPendingTasks);
        model.addAttribute("teacherPendingTasks", teacherPendingTasks);
        model.addAttribute("teacherAssignedTasks", teacherAssignedTasks);
        model.addAttribute("loggedUser", loggedUser);
        model.addAttribute("viewMode", view);

        return "dashboard";
    }
}
