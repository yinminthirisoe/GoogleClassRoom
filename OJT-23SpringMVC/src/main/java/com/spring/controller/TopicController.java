package com.spring.controller;

import com.spring.dto.ClassroomDto;
import com.spring.dto.TopicDto;
import com.spring.dto.UserDto;
import com.spring.service.ClassroomService;
import com.spring.service.TopicService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Controller
public class TopicController {

    @Autowired
    private TopicService topicService;

    @Autowired
    private ClassroomService classroomService;

    // ─── CREATE ───────────────────────────────────────────────────────────

    @PostMapping("/classroom/{classroomId}/topic/create")
    public String createTopic(@PathVariable("classroomId") int classroomId,
                              @RequestParam("topicName") String topicName,
                              HttpSession session,
                              RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", "Classroom not found.");
            return "redirect:/dashboard";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can manage topics.");
            return "redirect:/dashboard";
        }
        if (topicName == null || topicName.trim().isEmpty()) {
            ra.addFlashAttribute("errorMsg", "Topic name cannot be empty.");
            return "redirect:/classroom/" + classroomId + "?tab=classwork";
        }
        try {
            TopicDto dto = new TopicDto();
            dto.setClassroom(classroom);
            dto.setTopicName(topicName.trim());
            topicService.createTopic(dto);
            ra.addFlashAttribute("successMsg", "Topic \"" + topicName.trim() + "\" created.");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=classwork";
    }

    // ─── UPDATE ───────────────────────────────────────────────────────────

    @PostMapping("/topic/{id}/update")
    public String updateTopic(@PathVariable("id") int id,
                              @RequestParam("topicName") String topicName,
                              HttpSession session,
                              RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        TopicDto existing = topicService.getTopicById(id);
        if (existing == null) {
            ra.addFlashAttribute("errorMsg", "Topic not found.");
            return "redirect:/dashboard";
        }

        int classroomId = existing.getClassroom().getId();
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can manage topics.");
            return "redirect:/dashboard";
        }

        if (topicName == null || topicName.trim().isEmpty()) {
            ra.addFlashAttribute("errorMsg", "Topic name cannot be empty.");
            return "redirect:/classroom/" + classroomId + "?tab=classwork";
        }
        try {
            TopicDto dto = new TopicDto();
            dto.setId(id);
            dto.setTopicName(topicName.trim());
            topicService.updateTopic(dto);
            ra.addFlashAttribute("successMsg", "Topic updated.");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=classwork";
    }

    // ─── DELETE ───────────────────────────────────────────────────────────

    @PostMapping("/topic/{id}/delete")
    public String deleteTopic(@PathVariable("id") int id,
                              HttpSession session,
                              RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        TopicDto existing = topicService.getTopicById(id);
        if (existing == null) {
            ra.addFlashAttribute("errorMsg", "Topic not found.");
            return "redirect:/dashboard";
        }

        int classroomId = existing.getClassroom().getId();
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can manage topics.");
            return "redirect:/dashboard";
        }

        try {
            topicService.deleteTopic(id);
            ra.addFlashAttribute("successMsg", "Topic deleted.");
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=classwork";
    }

    // ─── REORDER ──────────────────────────────────────────────────────────

    @PostMapping("/classroom/{classroomId}/topic/reorder")
    public String reorderTopics(@PathVariable("classroomId") int classroomId,
                                @RequestParam("topicIds") String topicIds,
                                HttpSession session,
                                RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) return "redirect:/login";

        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null || !classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", "Access denied: Unauthorized access. Only teachers can manage topics.");
            return "redirect:/dashboard";
        }
        List<Integer> ids = Arrays.stream(topicIds.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .map(Integer::parseInt)
                .collect(Collectors.toList());
        for (Integer tid : ids) {
            TopicDto topic = topicService.getTopicById(tid);
            if (topic == null || topic.getClassroom() == null || !topic.getClassroom().getId().equals(classroomId)) {
                ra.addFlashAttribute("errorMsg", "Access denied: One or more topics do not belong to this classroom.");
                return "redirect:/classroom/" + classroomId + "?tab=classwork";
            }
        }
        try {
            topicService.reorderTopics(ids);
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=classwork";
    }
}
