package com.spring.controller;

import com.spring.dto.AnnouncementDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.ClassworkDto;
import com.spring.dto.CommentDto;
import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.model.Announcement;
import com.spring.service.AnnouncementService;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.ClassworkService;
import com.spring.service.CommentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.propertyeditors.CustomDateEditor;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.beans.PropertyEditorSupport;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Date;

@Controller
public class AnnouncementController {

    @Autowired
    private AnnouncementService announcementService;

    @Autowired
    private CommentService commentService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private ClassworkService classworkService;

    @Autowired(required = false)
    private MessageSource messageSource;

    @InitBinder
    public void initBinder(WebDataBinder binder) {
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
        dateFormat.setLenient(false);
        binder.registerCustomEditor(Date.class, new CustomDateEditor(dateFormat, true));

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

    // POST /classroom/{classroomId}/announcement/create → create announcement
    @PostMapping({"/classroom/{classroomId}/announcement/create", "/classroom/{classroomId}/announcement"})
    public String createAnnouncement(@PathVariable(name = "classroomId") int classroomId,
                                     @ModelAttribute(name = "announcement") AnnouncementDto announcement,
                                     BindingResult bindingResult,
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
        boolean isTeacher = classroomService.isTeacherOrOwner(classroomId, loggedUser.getId());
        boolean isMember = classMemberService.getMember(classroomId, loggedUser.getId()) != null;
        if (!isTeacher && !(isMember && classroom.isCanStudentsPost())) {
            throw new AccessDeniedException("Access denied: Student stream posting is disabled in this classroom.");
        }
        if (bindingResult.hasErrors()) {
            ra.addFlashAttribute("errorMsg", msg("schedule.error.invalidForm", null,
                    "Invalid announcement input or date format."));
            return "redirect:/classroom/" + classroomId + "?tab=stream";
        }
        if (!isTeacher) {
            announcement.setStatus(Announcement.Status.POSTED);
            announcement.setScheduledAt(null);
        }
        if (announcement.getStatus() == Announcement.Status.SCHEDULED) {
            if (announcement.getScheduledAt() == null) {
                ra.addFlashAttribute("errorMsg", msg("schedule.error.missingDate", null,
                        "Please select a scheduled date and time."));
                return "redirect:/classroom/" + classroomId + "?tab=stream";
            }
            if (!announcement.getScheduledAt().isAfter(LocalDateTime.now())) {
                ra.addFlashAttribute("errorMsg", msg("schedule.error.pastDate", null,
                        "Scheduled date and time must be in the future."));
                return "redirect:/classroom/" + classroomId + "?tab=stream";
            }
        } else {
            announcement.setScheduledAt(null);
        }
        try {
            announcement.setClassroom(classroom);
            announcement.setAuthor(loggedUser);
            if (announcement.getStatus() == Announcement.Status.POSTED) {
                announcement.setPostedAt(new Date());
            } else {
                announcement.setPostedAt(null);
            }
            announcement.setCreatedAt(new Date());
            announcement.setUpdatedAt(new Date());
            announcementService.createAnnouncement(announcement);
            if (announcement.getStatus() == Announcement.Status.SCHEDULED) {
                ra.addFlashAttribute("successMsg", msg("schedule.success.announcement",
                        new Object[]{announcement.getScheduledAtFormatted()},
                        "Announcement scheduled for " + announcement.getScheduledAtFormatted() + "."));
            }
        } catch (IllegalArgumentException | IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=stream";
    }

    // POST /announcement/{id}/edit → edit announcement (OWNER / TEACHER only)
    @PostMapping("/announcement/{id}/edit")
    public String editAnnouncement(@PathVariable("id") int id,
                                   @RequestParam("content") String content,
                                   HttpSession session,
                                   RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        AnnouncementDto existing = announcementService.getAnnouncementById(id);
        if (existing == null || existing.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", "Announcement not found.");
            return "redirect:/dashboard";
        }
        int cid = existing.getClassroom().getId();
        boolean isOwner = classroomService.isOwner(cid, loggedUser.getId());
        boolean isTeacher = classroomService.isTeacherOrOwner(cid, loggedUser.getId());
        boolean isAuthor = existing.getAuthor() != null && existing.getAuthor().getId().equals(loggedUser.getId());
        if (!isOwner && !(isTeacher && isAuthor)) {
            throw new AccessDeniedException("Access denied: You can only edit your own announcements.");
        }
        if (content == null || content.trim().isEmpty()) {
            ra.addFlashAttribute("errorMsg", "Announcement content cannot be empty.");
            return "redirect:/classroom/" + cid + "?tab=stream";
        }
        try {
            existing.setContent(content.trim());
            announcementService.updateAnnouncement(existing);
            ra.addFlashAttribute("successMsg", "Announcement updated.");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + cid + "?tab=stream";
    }

    // POST /announcement/{id}/delete → delete announcement
    @PostMapping("/announcement/{id}/delete")
    public String deleteAnnouncement(@PathVariable("id") int id,
                                     @RequestParam(value = "classroomId", required = false) Integer classroomId,
                                     HttpServletRequest request,
                                     HttpSession session,
                                     RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        AnnouncementDto announcement = announcementService.getAnnouncementById(id);
        if (announcement == null || announcement.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", "Announcement not found.");
            return "redirect:/dashboard";
        }
        int cid = announcement.getClassroom().getId();
        if (classroomId != null && !classroomId.equals(cid)) {
            ra.addFlashAttribute("errorMsg", "Access denied: Announcement does not belong to this classroom.");
            return "redirect:/dashboard";
        }

        boolean isOwner = classroomService.isOwner(cid, loggedUser.getId());
        boolean isTeacher = classroomService.isTeacherOrOwner(cid, loggedUser.getId());
        boolean isOwnAuthor = announcement.getAuthor() != null && announcement.getAuthor().getId().equals(loggedUser.getId());
        boolean authorIsStudent = announcement.getAuthor() != null
                && announcement.getAuthor().getDefaultRole() == com.spring.model.User.DefaultRole.STUDENT;
        boolean isOwnStudentPost = isOwnAuthor && announcement.getClassroom().isCanStudentsPost();
        if (!isOwner && !(isTeacher && (isOwnAuthor || authorIsStudent)) && !isOwnStudentPost) {
            throw new AccessDeniedException("Access denied: You cannot delete another teacher's or owner's announcement.");
        }

        try {
            announcementService.deleteAnnouncement(id);
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }

        return cid > 0 ? "redirect:/classroom/" + cid + "?tab=stream" : "redirect:/dashboard";
    }

    // POST /comment/{id}/delete → manage/delete comments (OWNER / TEACHER on any class comment, or author on own comment)
    @PostMapping("/comment/{id}/delete")
    public String deleteComment(@PathVariable("id") int id,
                                HttpSession session,
                                RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        CommentDto comment = commentService.getCommentById(id);
        if (comment == null) {
            ra.addFlashAttribute("errorMsg", "Comment not found.");
            return "redirect:/dashboard";
        }

        int cid = 0;
        String redirectUrl = "redirect:/dashboard";
        if (comment.getAnnouncementId() != null) {
            AnnouncementDto ann = announcementService.getAnnouncementById(comment.getAnnouncementId());
            if (ann != null && ann.getClassroom() != null) {
                cid = ann.getClassroom().getId();
                redirectUrl = "redirect:/classroom/" + cid + "?tab=stream";
            }
        } else if (comment.getClassworkId() != null) {
            ClassworkDto cw = classworkService.getClassworkById(comment.getClassworkId());
            if (cw != null && cw.getClassroom() != null) {
                cid = cw.getClassroom().getId();
                redirectUrl = "redirect:/classwork/" + cw.getId();
            }
        }

        boolean isTeacher = cid > 0 && classroomService.isTeacherOrOwner(cid, loggedUser.getId());
        boolean isOwnComment = comment.getUser() != null && comment.getUser().getId().equals(loggedUser.getId());
        if (!isTeacher && !isOwnComment) {
            throw new AccessDeniedException("Access denied: You cannot delete another member's comment.");
        }

        try {
            commentService.deleteComment(id);
            ra.addFlashAttribute("successMsg", "Comment deleted.");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return redirectUrl;
    }

    // POST /announcement/{id}/like → toggle like/unlike
    @PostMapping("/announcement/{id}/like")
    public String likeAnnouncement(@PathVariable("id") int id,
                                   HttpSession session,
                                   RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        AnnouncementDto announcement = announcementService.getAnnouncementById(id);
        if (announcement == null || announcement.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", "Announcement not found.");
            return "redirect:/dashboard";
        }
        int cid = announcement.getClassroom().getId();
        boolean isTeacher = classroomService.isTeacherOrOwner(cid, loggedUser.getId());
        if (classMemberService.getMember(cid, loggedUser.getId()) == null && !isTeacher) {
            throw new AccessDeniedException("Access denied: You are not an enrolled member of this classroom.");
        }
        if (!isTeacher && announcement.getStatus() != Announcement.Status.POSTED) {
            throw new AccessDeniedException("Access denied: This announcement is not published yet.");
        }
        try {
            announcementService.likeAnnouncement(id, loggedUser.getId());
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }

        return cid > 0 ? "redirect:/classroom/" + cid + "?tab=stream" : "redirect:/dashboard";
    }

    // POST /announcement/{id}/comment → add comment
    @PostMapping("/announcement/{id}/comment")
    public String addComment(@PathVariable("id") int id,
                             @RequestParam("commentText") String commentText,
                             HttpSession session,
                             RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        AnnouncementDto announcement = announcementService.getAnnouncementById(id);
        if (announcement == null || announcement.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", "Announcement not found.");
            return "redirect:/dashboard";
        }
        int cid = announcement.getClassroom().getId();
        boolean isTeacher = classroomService.isTeacherOrOwner(cid, loggedUser.getId());
        if (classMemberService.getMember(cid, loggedUser.getId()) == null && !isTeacher) {
            throw new AccessDeniedException("Access denied: You are not an enrolled member of this classroom.");
        }
        if (!isTeacher && announcement.getStatus() != Announcement.Status.POSTED) {
            throw new AccessDeniedException("Access denied: This announcement is not published yet.");
        }
        if (!isTeacher && !announcement.getClassroom().isCanStudentsComment()) {
            throw new AccessDeniedException("Access denied: Student commenting is disabled in this classroom.");
        }
        if (commentText != null && !commentText.trim().isEmpty()) {
            try {
                CommentDto comment = new CommentDto();
                comment.setAnnouncementId(id);
                comment.setUser(loggedUser);
                comment.setCommentText(commentText.trim());
                comment.setCreatedAt(new Date());
                comment.setUpdatedAt(new Date());
                commentService.addComment(comment);
            } catch (IllegalStateException e) {
                ra.addFlashAttribute("errorMsg", e.getMessage());
            }
        }

        return cid > 0 ? "redirect:/classroom/" + cid + "?tab=stream" : "redirect:/dashboard";
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}
