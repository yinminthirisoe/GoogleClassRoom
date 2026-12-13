package com.spring.controller;

import com.spring.dto.ClassroomDto;
import com.spring.dto.GradeCategoryDto;
import com.spring.dto.UserDto;
import com.spring.service.ClassroomService;
import com.spring.service.GradeCategoryService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.math.BigDecimal;
import java.util.List;

@Controller
public class GradeCategoryController {

    @Autowired
    private GradeCategoryService gradeCategoryService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired(required = false)
    private MessageSource messageSource;

    // ─── LIST (embedded in classwork tab / grades tab) ────────────────────

    @GetMapping("/classroom/{classroomId}/grade-categories")
    public String listGradeCategories(@PathVariable("classroomId") int classroomId,
                                      HttpSession session,
                                      RedirectAttributes ra,
                                      Model model) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.classroomNotFound", null, "Classroom not found."));
            return "redirect:/dashboard";
        }

        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.unauthorized", null,
                    "Access denied: Only teachers can manage grade categories."));
            return "redirect:/dashboard";
        }

        List<GradeCategoryDto> categories = gradeCategoryService.getGradeCategoriesByClassroom(classroomId);
        BigDecimal totalWeight = gradeCategoryService.getTotalWeight(classroomId, null);

        model.addAttribute("classroom", classroom);
        model.addAttribute("categories", categories);
        model.addAttribute("totalWeight", totalWeight);
        model.addAttribute("loggedUser", loggedUser);
        return "redirect:/classroom/" + classroomId + "?tab=grades";
    }

    // ─── CREATE ───────────────────────────────────────────────────────────

    @PostMapping("/classroom/{classroomId}/grade-category/create")
    public String createGradeCategory(@PathVariable("classroomId") int classroomId,
                                      @RequestParam(value = "categoryName", required = false) String categoryName,
                                      @RequestParam(value = "weightPercentage", required = false) String weightStr,
                                      HttpSession session,
                                      RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.classroomNotFound", null, "Classroom not found."));
            return "redirect:/dashboard";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.unauthorized", null,
                    "Access denied: Only teachers can manage grade categories."));
            return "redirect:/dashboard";
        }

        try {
            BigDecimal weightPercentage = parseWeight(weightStr);
            String normalizedName = categoryName == null ? "" : categoryName.trim();

            GradeCategoryDto dto = new GradeCategoryDto();
            dto.setClassroom(classroom);
            dto.setCategoryName(normalizedName);
            dto.setWeightPercentage(weightPercentage);
            gradeCategoryService.createGradeCategory(dto);

            ra.addFlashAttribute("successMsg", msg(
                    "grades.success.created",
                    new Object[]{normalizedName, fmt(weightPercentage)},
                    "Grade category \"" + normalizedName + "\" created (" + fmt(weightPercentage) + "%)."
            ));
        } catch (IllegalArgumentException | IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=grades";
    }

    // ─── UPDATE ───────────────────────────────────────────────────────────

    @PostMapping("/grade-category/{id}/update")
    public String updateGradeCategory(@PathVariable("id") int id,
                                      @RequestParam(value = "categoryName", required = false) String categoryName,
                                      @RequestParam(value = "weightPercentage", required = false) String weightStr,
                                      HttpSession session,
                                      RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        GradeCategoryDto existing = gradeCategoryService.getGradeCategoryById(id);
        if (existing == null || existing.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.notFound", null, "Grade category not found."));
            return "redirect:/dashboard";
        }

        int classroomId = existing.getClassroom().getId();
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.classroomNotFound", null, "Classroom not found."));
            return "redirect:/dashboard";
        }
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.unauthorized", null,
                    "Access denied: Only teachers can manage grade categories."));
            return "redirect:/dashboard";
        }

        try {
            BigDecimal weightPercentage = parseWeight(weightStr);
            String normalizedName = categoryName == null ? "" : categoryName.trim();

            GradeCategoryDto dto = new GradeCategoryDto();
            dto.setId(id);
            dto.setClassroom(classroom);
            dto.setCategoryName(normalizedName);
            dto.setWeightPercentage(weightPercentage);
            gradeCategoryService.updateGradeCategory(dto);

            ra.addFlashAttribute("successMsg", msg(
                    "grades.success.updated",
                    new Object[]{normalizedName, fmt(weightPercentage)},
                    "Grade category \"" + normalizedName + "\" updated (" + fmt(weightPercentage) + "%)."
            ));
        } catch (IllegalArgumentException | IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=grades";
    }

    // ─── DELETE ───────────────────────────────────────────────────────────

    @PostMapping("/grade-category/{id}/delete")
    public String deleteGradeCategory(@PathVariable("id") int id,
                                      HttpSession session,
                                      RedirectAttributes ra) {
        UserDto loggedUser = resolveLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        GradeCategoryDto existing = gradeCategoryService.getGradeCategoryById(id);
        if (existing == null || existing.getClassroom() == null) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.notFound", null, "Grade category not found."));
            return "redirect:/dashboard";
        }

        int classroomId = existing.getClassroom().getId();
        if (!classroomService.isTeacherOrOwner(classroomId, loggedUser.getId())) {
            ra.addFlashAttribute("errorMsg", msg("grades.error.unauthorized", null,
                    "Access denied: Only teachers can manage grade categories."));
            return "redirect:/dashboard";
        }

        try {
            gradeCategoryService.deleteGradeCategory(id);
            ra.addFlashAttribute("successMsg", msg("grades.success.deleted", null, "Grade category deleted."));
        } catch (IllegalStateException e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=grades";
    }

    private UserDto resolveLoggedUser(HttpSession session) {
        if (session == null) return null;
        UserDto u = (UserDto) session.getAttribute("loggedUser");
        if (u == null) u = (UserDto) session.getAttribute("loggedInUser");
        return u;
    }

    private BigDecimal parseWeight(String weightStr) {
        if (weightStr == null || weightStr.trim().isEmpty()) {
            throw new IllegalArgumentException(msg(
                    "grades.error.invalidWeight",
                    null,
                    "Weight percentage must be greater than 0 and at most 100%."
            ));
        }
        try {
            return new BigDecimal(weightStr.trim());
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException(msg(
                    "grades.error.invalidWeight",
                    null,
                    "Weight percentage must be greater than 0 and at most 100%."
            ));
        }
    }

    private String fmt(BigDecimal value) {
        if (value == null) return "0";
        BigDecimal normalized = value.stripTrailingZeros();
        return normalized.scale() < 0 ? value.toPlainString() : normalized.toPlainString();
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}
