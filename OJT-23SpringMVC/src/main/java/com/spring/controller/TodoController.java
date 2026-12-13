package com.spring.controller;

import com.spring.dto.ClassMemberDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.ClassworkDto;
import com.spring.dto.SubmissionDto;
import com.spring.dto.UserDto;
import com.spring.model.ClassMember;
import com.spring.model.Submission;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.ClassworkService;
import com.spring.service.SubmissionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpSession;
import java.util.*;

@Controller
public class TodoController {

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassworkService classworkService;

    @Autowired
    private SubmissionService submissionService;

    @Autowired
    private ClassMemberService classMemberService;

    @GetMapping("/todo")
    public String showTodoList(@RequestParam(value = "tab", required = false) String tab,
                               @RequestParam(value = "classroomId", required = false) Integer classroomId,
                               HttpSession session,
                               Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) {
            loggedUser = (UserDto) session.getAttribute("loggedInUser");
        }
        if (loggedUser == null) {
            return "redirect:/login";
        }

        Date now = new Date();
        boolean isStudentAccount = (loggedUser.getDefaultRole() == com.spring.model.User.DefaultRole.STUDENT);

        // 1. Fetch classrooms
        List<ClassroomDto> allMemberClassrooms = classroomService.getClassroomsByMember(loggedUser.getId());
        List<ClassroomDto> allOwnedClassrooms = classroomService.getClassroomsByOwner(loggedUser.getId());
        List<ClassMemberDto> myMemberships = classMemberService.getMembersByUser(loggedUser.getId());

        // Separate teaching classrooms (non-STUDENT accounts only) vs enrolled/created student classrooms
        Map<Integer, ClassroomDto> teacherClassroomMap = new LinkedHashMap<>();
        if (!isStudentAccount && allOwnedClassrooms != null) {
            for (ClassroomDto c : allOwnedClassrooms) {
                if (c != null && c.getId() != null && !c.isArchived() && !c.isBanned()) {
                    teacherClassroomMap.put(c.getId(), c);
                }
            }
        }

        Map<Integer, ClassroomDto> studentClassroomMap = new LinkedHashMap<>();
        if (myMemberships != null) {
            for (ClassMemberDto m : myMemberships) {
                ClassroomDto c = m != null ? m.getClassroom() : null;
                if (c != null && c.getId() != null && !c.isArchived() && !c.isBanned()) {
                    if (!isStudentAccount && (m.getRole() == ClassMember.Role.OWNER || m.getRole() == ClassMember.Role.TEACHER)) {
                        teacherClassroomMap.put(c.getId(), c);
                    } else {
                        studentClassroomMap.put(c.getId(), c);
                    }
                }
            }
        }

        // Also check any owned/member classroom not in teacher map
        if (allOwnedClassrooms != null) {
            for (ClassroomDto c : allOwnedClassrooms) {
                if (c != null && c.getId() != null && !c.isArchived() && !c.isBanned()
                        && !teacherClassroomMap.containsKey(c.getId())) {
                    studentClassroomMap.put(c.getId(), c);
                }
            }
        }
        if (allMemberClassrooms != null) {
            for (ClassroomDto c : allMemberClassrooms) {
                if (c != null && c.getId() != null && !c.isArchived() && !c.isBanned()
                        && !teacherClassroomMap.containsKey(c.getId())) {
                    studentClassroomMap.put(c.getId(), c);
                }
            }
        }

        boolean isTeacher = !isStudentAccount;
        boolean hasTeacherClasses = !teacherClassroomMap.isEmpty();
        boolean hasStudentClasses = !studentClassroomMap.isEmpty() || isStudentAccount;

        // ── STUDENT TASKS: Assigned, Missing, Done ─────────────────────────────
        List<ClassworkDto> assignedTasks = new ArrayList<>();
        List<ClassworkDto> missingTasks = new ArrayList<>();
        List<SubmissionDto> doneSubmissions = new ArrayList<>();

        // Collect student submissions
        List<SubmissionDto> allStudentSubs = submissionService.getSubmissionsByStudent(loggedUser.getId());
        Map<Integer, SubmissionDto> subByClassworkId = new HashMap<>();
        if (allStudentSubs != null) {
            for (SubmissionDto s : allStudentSubs) {
                if (s.getClasswork() != null) {
                    subByClassworkId.put(s.getClasswork().getId(), s);
                }
            }
        }

        for (ClassroomDto classroom : studentClassroomMap.values()) {
            if (classroomId != null && classroomId > 0 && !classroom.getId().equals(classroomId)) {
                continue;
            }

            List<ClassworkDto> classworks = classworkService.getClassworksByClassroom(classroom.getId());
            if (classworks != null) {
                for (ClassworkDto cw : classworks) {
                    if (cw.getStatus() == null || !"POSTED".equalsIgnoreCase(cw.getStatus().name())) {
                        continue;
                    }
                    if (cw.getClassroom() == null) {
                        cw.setClassroom(classroom);
                    }

                    SubmissionDto sub = subByClassworkId.get(cw.getId());
                    if (sub == null) {
                        sub = submissionService.getSubmissionByStudentAndClasswork(loggedUser.getId(), cw.getId());
                        if (sub != null) {
                            subByClassworkId.put(cw.getId(), sub);
                        }
                    }

                    boolean isDone = sub != null && (sub.getStatus() == Submission.Status.TURNED_IN
                            || sub.getStatus() == Submission.Status.GRADED);

                    if (isDone) {
                        if (sub.getClasswork() == null) {
                            sub.setClasswork(cw);
                        } else if (sub.getClasswork().getClassroom() == null) {
                            sub.getClasswork().setClassroom(classroom);
                        }
                        doneSubmissions.add(sub);
                    } else {
                        // Check if missing or assigned
                        if (cw.getDueDate() != null && cw.getDueDate().before(now)) {
                            missingTasks.add(cw);
                        } else {
                            assignedTasks.add(cw);
                        }
                    }
                }
            }
        }

        // Sort Assigned: due date nearest first (nulls last)
        assignedTasks.sort((a, b) -> {
            if (a.getDueDate() == null && b.getDueDate() == null) return 0;
            if (a.getDueDate() == null) return 1;
            if (b.getDueDate() == null) return -1;
            return a.getDueDate().compareTo(b.getDueDate());
        });

        // Sort Missing: most recently overdue first
        missingTasks.sort((a, b) -> {
            if (a.getDueDate() == null && b.getDueDate() == null) return 0;
            if (a.getDueDate() == null) return 1;
            if (b.getDueDate() == null) return -1;
            return b.getDueDate().compareTo(a.getDueDate());
        });

        // Sort Done: newest turned-in or updated first
        doneSubmissions.sort((a, b) -> {
            Date da = a.getTurnedInAt() != null ? a.getTurnedInAt() : a.getUpdatedAt();
            Date db = b.getTurnedInAt() != null ? b.getTurnedInAt() : b.getUpdatedAt();
            if (da == null && db == null) return 0;
            if (da == null) return 1;
            if (db == null) return -1;
            return db.compareTo(da);
        });

        // ── TEACHER TASKS: To Review, Reviewed, Assigned Classworks ────────────
        List<SubmissionDto> toReviewSubmissions = new ArrayList<>();
        List<SubmissionDto> reviewedSubmissions = new ArrayList<>();
        List<Map<String, Object>> teacherAssignedTasks = new ArrayList<>();

        if (hasTeacherClasses) {
            for (ClassroomDto classroom : teacherClassroomMap.values()) {
                if (classroomId != null && classroomId > 0 && !classroom.getId().equals(classroomId)) {
                    continue;
                }

                long totalStudents = classMemberService.countStudents(classroom.getId());
                List<ClassworkDto> classworks = classworkService.getClassworksByClassroom(classroom.getId());
                if (classworks != null) {
                    for (ClassworkDto cw : classworks) {
                        if (cw.getClassroom() == null) {
                            cw.setClassroom(classroom);
                        }
                        List<SubmissionDto> subs = submissionService.getSubmissionsByClasswork(cw.getId());
                        long turnedInCount = 0;
                        long ungradedCount = 0;
                        if (subs != null) {
                            for (SubmissionDto s : subs) {
                                s.setClasswork(cw);
                                if (s.getStatus() == Submission.Status.TURNED_IN) {
                                    toReviewSubmissions.add(s);
                                    turnedInCount++;
                                    ungradedCount++;
                                } else if (s.getStatus() == Submission.Status.GRADED) {
                                    reviewedSubmissions.add(s);
                                    turnedInCount++;
                                }
                            }
                        }
                        if (cw.getStatus() != null
                                && "POSTED".equalsIgnoreCase(cw.getStatus().name())
                                && cw.getType() != com.spring.model.Classwork.Type.MATERIAL) {
                            Map<String, Object> item = new LinkedHashMap<>();
                            item.put("classwork", cw);
                            item.put("totalStudents", totalStudents);
                            item.put("turnedInCount", turnedInCount);
                            item.put("ungradedCount", ungradedCount);
                            item.put("notTurnedInCount", Math.max(0L, totalStudents - turnedInCount));
                            item.put("overdue", cw.getDueDate() != null && cw.getDueDate().before(now));
                            teacherAssignedTasks.add(item);
                        }
                    }
                }
            }

            // Sort To Review: newest turned in first
            toReviewSubmissions.sort((a, b) -> {
                if (a.getTurnedInAt() == null && b.getTurnedInAt() == null) return 0;
                if (a.getTurnedInAt() == null) return 1;
                if (b.getTurnedInAt() == null) return -1;
                return b.getTurnedInAt().compareTo(a.getTurnedInAt());
            });

            // Sort Reviewed: newest graded/updated first
            reviewedSubmissions.sort((a, b) -> {
                Date da = a.getUpdatedAt() != null ? a.getUpdatedAt() : a.getCreatedAt();
                Date db = b.getUpdatedAt() != null ? b.getUpdatedAt() : b.getCreatedAt();
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return db.compareTo(da);
            });
        }

        // Determine default active tab if not specified
        if (tab == null || tab.trim().isEmpty()) {
            if (hasTeacherClasses && !toReviewSubmissions.isEmpty()) {
                tab = "to_review";
            } else if (hasTeacherClasses && !teacherAssignedTasks.isEmpty() && assignedTasks.isEmpty()) {
                tab = "assigned";
            } else if (hasTeacherClasses && !hasStudentClasses) {
                tab = "to_review";
            } else {
                tab = "assigned";
            }
        }

        model.addAttribute("assignedTasks", assignedTasks);
        model.addAttribute("teacherAssignedTasks", teacherAssignedTasks);
        model.addAttribute("missingTasks", missingTasks);
        model.addAttribute("doneSubmissions", doneSubmissions);
        model.addAttribute("toReviewSubmissions", toReviewSubmissions);
        model.addAttribute("reviewedSubmissions", reviewedSubmissions);

        model.addAttribute("assignedCount", assignedTasks.size());
        model.addAttribute("teacherAssignedCount", teacherAssignedTasks.size());
        model.addAttribute("missingCount", missingTasks.size());
        model.addAttribute("doneCount", doneSubmissions.size());
        model.addAttribute("toReviewCount", toReviewSubmissions.size());
        model.addAttribute("reviewedCount", reviewedSubmissions.size());

        model.addAttribute("activeTab", tab);
        model.addAttribute("filterClassroomId", classroomId);
        model.addAttribute("isTeacher", isTeacher);
        model.addAttribute("hasTeacherClasses", hasTeacherClasses);
        model.addAttribute("hasStudentClasses", hasStudentClasses);
        model.addAttribute("studentClassrooms", new ArrayList<>(studentClassroomMap.values()));
        model.addAttribute("teacherClassrooms", new ArrayList<>(teacherClassroomMap.values()));
        model.addAttribute("loggedUser", loggedUser);

        return "todo";
    }
}
