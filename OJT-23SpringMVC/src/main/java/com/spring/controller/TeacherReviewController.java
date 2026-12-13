package com.spring.controller;

import com.spring.dto.ClassMemberDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.model.ClassMember;
import com.spring.model.Classroom;
import com.spring.model.TeacherReview;
import com.spring.model.User;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.TeacherReviewRepository;
import com.spring.repository.UserRepository;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.util.Date;

@Controller
public class TeacherReviewController {

    @Autowired
    private TeacherReviewRepository teacherReviewRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private NotificationService notificationService;

    @PostMapping("/classroom/{classroomId}/complete")
    @Transactional
    public String toggleClassCompleted(@PathVariable("classroomId") int classroomId,
                                       HttpSession session,
                                       RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        if (!classroomService.isOwner(classroomId, loggedUser.getId())) {
            throw new AccessDeniedException("Access denied: Only the classroom owner can mark a class as completed.");
        }

        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom != null) {
            if (classroom.isArchived()) {
                ra.addFlashAttribute("errorMsg", "This classroom is archived (read-only). Changes are not permitted.");
                return "redirect:/classroom/" + classroomId;
            }
            boolean newState = !classroom.isCompleted();
            classroom.setCompleted(newState);
            classroom.setUpdatedAt(new Date());
            classroomRepository.update(classroom);
            ra.addFlashAttribute("successMsg", newState
                    ? "Class marked as Completed! Students can now review the teacher."
                    : "Class reopened as active.");
        }
        return "redirect:/classroom/" + classroomId;
    }

    @PostMapping("/classroom/{classroomId}/review")
    @Transactional
    public String submitTeacherReview(@PathVariable("classroomId") int classroomId,
                                      @RequestParam("rating") int rating,
                                      @RequestParam(value = "comment", required = false) String comment,
                                      HttpSession session,
                                      RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        ClassMemberDto member = classMemberService.getMember(classroomId, loggedUser.getId());
        if (member == null || member.getRole() != ClassMember.Role.STUDENT) {
            ra.addFlashAttribute("errorMsg", "Only enrolled students can review the teacher.");
            return "redirect:/classroom/" + classroomId;
        }

        if (rating < 1) rating = 1;
        if (rating > 5) rating = 5;

        Classroom classroom = classroomRepository.findById(classroomId);
        User student = userRepository.findById(loggedUser.getId());
        if (classroom == null || student == null) {
            ra.addFlashAttribute("errorMsg", "Classroom not found.");
            return "redirect:/dashboard";
        }
        if (classroom.isArchived()) {
            ra.addFlashAttribute("errorMsg", "This classroom is archived (read-only). Submitting new reviews is disabled.");
            return "redirect:/classroom/" + classroomId;
        }

        TeacherReview review = teacherReviewRepository.findByClassroomAndStudent(classroomId, loggedUser.getId());
        if (review == null) {
            review = TeacherReview.builder()
                    .classroom(classroom)
                    .student(student)
                    .teacher(classroom.getOwner())
                    .rating(rating)
                    .comment(comment != null ? comment.trim() : "")
                    .createdAt(new Date())
                    .build();
        } else {
            review.setRating(rating);
            review.setComment(comment != null ? comment.trim() : "");
        }
        teacherReviewRepository.saveOrUpdate(review);

        if (classroom.getOwner() != null) {
            notificationService.createNotification(
                    classroom.getOwner().getId(),
                    student.getName() + " reviewed you (" + rating + "/5 ★)",
                    classroom.getClassName() + (comment != null && !comment.trim().isEmpty() ? ": " + comment.trim() : ""),
                    "/classroom/" + classroomId,
                    "fas fa-star text-warning",
                    "INFO"
            );
        }

        ra.addFlashAttribute("successMsg", "Thank you! Your review for the teacher has been submitted.");
        return "redirect:/classroom/" + classroomId;
    }
}
