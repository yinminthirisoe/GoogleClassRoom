package com.spring.service.impl;

import com.spring.dto.GradeCategoryDto;
import com.spring.mapper.GradeCategoryMapper;
import com.spring.model.Classroom;
import com.spring.model.GradeCategory;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.GradeCategoryRepository;
import com.spring.service.GradeCategoryService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
@Transactional
public class GradeCategoryServiceImpl implements GradeCategoryService {

    private static final BigDecimal MAX_TOTAL_WEIGHT = new BigDecimal("100");

    @Autowired
    private GradeCategoryRepository gradeCategoryRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private GradeCategoryMapper gradeCategoryMapper;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void createGradeCategory(GradeCategoryDto dto) {
        if (dto == null || dto.getClassroom() == null || dto.getClassroom().getId() == null) {
            throw new IllegalArgumentException(msg("grades.error.classroomNotFound", null, "Classroom not found."));
        }
        String name = validateAndNormalizeName(dto.getCategoryName());
        BigDecimal weight = validateWeightValue(dto.getWeightPercentage());

        int classroomId = dto.getClassroom().getId();
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException(msg("grades.error.classroomNotFound", null, "Classroom not found."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }

        BigDecimal currentTotal = getTotalWeight(classroomId, null);
        BigDecimal newTotal = currentTotal.add(weight);
        if (newTotal.compareTo(MAX_TOTAL_WEIGHT) > 0) {
            throw new IllegalArgumentException(msg(
                "grades.error.weightExceeded",
                new Object[]{fmt(weight), fmt(currentTotal), fmt(newTotal)},
                "Total grade weight cannot exceed 100%. Adding " + fmt(weight) + "% to existing "
                    + fmt(currentTotal) + "% would make " + fmt(newTotal) + "%."
            ));
        }

        GradeCategory gc = new GradeCategory();
        gc.setClassroom(classroom);
        gc.setCategoryName(name);
        gc.setWeightPercentage(weight);
        gradeCategoryRepository.save(gc);
    }

    @Override
    @Transactional
    public void updateGradeCategory(GradeCategoryDto dto) {
        if (dto == null || dto.getId() == null) {
            throw new IllegalArgumentException(msg("grades.error.notFound", null, "Grade category not found."));
        }
        GradeCategory existing = gradeCategoryRepository.findById(dto.getId());
        if (existing == null || existing.getClassroom() == null) {
            throw new IllegalArgumentException(msg("grades.error.notFound", null, "Grade category not found."));
        }
        if (existing.getClassroom().isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }

        String name = validateAndNormalizeName(dto.getCategoryName());
        BigDecimal weight = validateWeightValue(dto.getWeightPercentage());

        BigDecimal currentTotal = getTotalWeight(existing.getClassroom().getId(), dto.getId());
        BigDecimal newTotal = currentTotal.add(weight);
        if (newTotal.compareTo(MAX_TOTAL_WEIGHT) > 0) {
            throw new IllegalArgumentException(msg(
                "grades.error.weightExceeded",
                new Object[]{fmt(weight), fmt(currentTotal), fmt(newTotal)},
                "Total grade weight cannot exceed 100%. Adding " + fmt(weight) + "% to existing "
                    + fmt(currentTotal) + "% would make " + fmt(newTotal) + "%."
            ));
        }

        existing.setCategoryName(name);
        existing.setWeightPercentage(weight);
        gradeCategoryRepository.update(existing);
    }

    @Override
    @Transactional(readOnly = true)
    public GradeCategoryDto getGradeCategoryById(int id) {
        return gradeCategoryMapper.toDto(gradeCategoryRepository.findById(id));
    }

    @Override
    @Transactional(readOnly = true)
    public List<GradeCategoryDto> getGradeCategoriesByClassroom(int classroomId) {
        return gradeCategoryMapper.toDtoList(gradeCategoryRepository.findByClassroomId(classroomId));
    }

    @Override
    @Transactional
    public void deleteGradeCategory(int id) {
        GradeCategory existing = gradeCategoryRepository.findById(id);
        if (existing != null && existing.getClassroom() != null && existing.getClassroom().isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
        gradeCategoryRepository.delete(id);
    }

    @Override
    @Transactional(readOnly = true)
    public BigDecimal getTotalWeight(int classroomId, Integer excludeId) {
        List<GradeCategory> cats = gradeCategoryRepository.findByClassroomId(classroomId);
        BigDecimal total = BigDecimal.ZERO;
        if (cats != null) {
            for (GradeCategory gc : cats) {
                if (excludeId != null && gc.getId() != null && gc.getId().equals(excludeId)) continue;
                if (gc.getWeightPercentage() != null) {
                    total = total.add(gc.getWeightPercentage());
                }
            }
        }
        return total;
    }

    private String validateAndNormalizeName(String rawName) {
        if (rawName == null || rawName.trim().isEmpty()) {
            throw new IllegalArgumentException(msg("grades.error.emptyName", null, "Category name is required."));
        }
        return rawName.trim();
    }

    private BigDecimal validateWeightValue(BigDecimal weight) {
        if (weight == null || weight.compareTo(BigDecimal.ZERO) <= 0 || weight.compareTo(MAX_TOTAL_WEIGHT) > 0) {
            throw new IllegalArgumentException(msg(
                "grades.error.invalidWeight",
                null,
                "Weight percentage must be greater than 0 and at most 100%."
            ));
        }
        return weight;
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
