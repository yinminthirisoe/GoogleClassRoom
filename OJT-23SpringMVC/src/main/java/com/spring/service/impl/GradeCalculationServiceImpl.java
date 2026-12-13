package com.spring.service.impl;

import com.spring.dto.ClassworkDto;
import com.spring.dto.GradeCategoryDto;
import com.spring.dto.StudentGradeSummaryDto;
import com.spring.dto.SubmissionDto;
import com.spring.model.Classwork;
import com.spring.model.Submission;
import com.spring.service.ClassworkService;
import com.spring.service.GradeCalculationService;
import com.spring.service.GradeCategoryService;
import com.spring.service.SubmissionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class GradeCalculationServiceImpl implements GradeCalculationService {

    private static final BigDecimal HUNDRED = new BigDecimal("100.00");

    @Autowired
    private GradeCategoryService gradeCategoryService;

    @Autowired
    private ClassworkService classworkService;

    @Autowired
    private SubmissionService submissionService;

    @Override
    public List<ClassworkDto> getGradeableClassworks(int classroomId) {
        List<ClassworkDto> all = classworkService.getClassworksByClassroom(classroomId);
        if (all == null) {
            return new ArrayList<>();
        }
        return all.stream()
                .filter(cw -> cw.getStatus() == Classwork.Status.POSTED
                        && cw.getType() != Classwork.Type.MATERIAL
                        && cw.getPoints() != null
                        && cw.getPoints().compareTo(BigDecimal.ZERO) > 0)
                .collect(Collectors.toList());
    }

    @Override
    public StudentGradeSummaryDto calculateStudentGrade(int classroomId, int studentId) {
        List<GradeCategoryDto> categories = gradeCategoryService.getGradeCategoriesByClassroom(classroomId);
        List<ClassworkDto> gradeableClassworks = getGradeableClassworks(classroomId);

        Map<Integer, SubmissionDto> subMap = new HashMap<>();
        for (ClassworkDto cw : gradeableClassworks) {
            SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(studentId, cw.getId());
            if (sub != null) {
                subMap.put(cw.getId(), sub);
            }
        }
        return calculateStudentGrade(categories, gradeableClassworks, subMap);
    }

    @Override
    public StudentGradeSummaryDto calculateStudentGrade(List<GradeCategoryDto> categories,
                                                        List<ClassworkDto> gradeableClassworks,
                                                        Map<Integer, SubmissionDto> submissionByClassworkId) {
        if (gradeableClassworks == null || gradeableClassworks.isEmpty()) {
            return StudentGradeSummaryDto.builder()
                    .totalEarnedPoints(BigDecimal.ZERO)
                    .totalMaxPoints(BigDecimal.ZERO)
                    .finalPercentage(BigDecimal.ZERO)
                    .weightedApplied(false)
                    .hasGradeableWork(false)
                    .build();
        }

        Map<Integer, GradeCategoryDto> categoryById = new LinkedHashMap<>();
        if (categories != null) {
            for (GradeCategoryDto cat : categories) {
                if (cat != null && cat.getId() != null) {
                    categoryById.put(cat.getId(), cat);
                }
            }
        }

        BigDecimal totalEarned = BigDecimal.ZERO;
        BigDecimal totalMax = BigDecimal.ZERO;

        Map<Integer, BigDecimal> catEarned = new HashMap<>();
        Map<Integer, BigDecimal> catMax = new HashMap<>();
        BigDecimal uncatEarned = BigDecimal.ZERO;
        BigDecimal uncatMax = BigDecimal.ZERO;
        boolean hasCategorizedWork = false;

        for (ClassworkDto cw : gradeableClassworks) {
            if (cw.getPoints() == null || cw.getPoints().compareTo(BigDecimal.ZERO) <= 0) {
                continue;
            }
            BigDecimal cwPoints = cw.getPoints();
            totalMax = totalMax.add(cwPoints);

            SubmissionDto sub = submissionByClassworkId != null ? submissionByClassworkId.get(cw.getId()) : null;
            BigDecimal earned = BigDecimal.ZERO;
            if (sub != null
                    && (sub.getStatus() == Submission.Status.GRADED || sub.getStatus() == Submission.Status.RETURNED)
                    && sub.getGrade() != null) {
                earned = sub.getGrade();
                totalEarned = totalEarned.add(earned);
            }

            Integer catId = (cw.getGradeCategory() != null) ? cw.getGradeCategory().getId() : null;
            if (catId != null && categoryById.containsKey(catId)) {
                hasCategorizedWork = true;
                catEarned.merge(catId, earned, BigDecimal::add);
                catMax.merge(catId, cwPoints, BigDecimal::add);
            } else {
                uncatEarned = uncatEarned.add(earned);
                uncatMax = uncatMax.add(cwPoints);
            }
        }

        if (totalMax.compareTo(BigDecimal.ZERO) <= 0) {
            return StudentGradeSummaryDto.builder()
                    .totalEarnedPoints(BigDecimal.ZERO)
                    .totalMaxPoints(BigDecimal.ZERO)
                    .finalPercentage(BigDecimal.ZERO)
                    .weightedApplied(false)
                    .hasGradeableWork(false)
                    .build();
        }

        if (!hasCategorizedWork) {
            BigDecimal pct = totalEarned.multiply(HUNDRED).divide(totalMax, 2, RoundingMode.HALF_UP);
            return StudentGradeSummaryDto.builder()
                    .totalEarnedPoints(totalEarned)
                    .totalMaxPoints(totalMax)
                    .finalPercentage(pct)
                    .weightedApplied(false)
                    .hasGradeableWork(true)
                    .build();
        }

        // Weighted category average normalized across active weights
        BigDecimal weightedPctSum = BigDecimal.ZERO;
        BigDecimal activeWeightSum = BigDecimal.ZERO;

        for (Map.Entry<Integer, BigDecimal> entry : catMax.entrySet()) {
            Integer catId = entry.getKey();
            BigDecimal cMax = entry.getValue();
            if (cMax.compareTo(BigDecimal.ZERO) <= 0) continue;

            GradeCategoryDto cat = categoryById.get(catId);
            if (cat == null || cat.getWeightPercentage() == null || cat.getWeightPercentage().compareTo(BigDecimal.ZERO) <= 0) {
                continue;
            }
            BigDecimal cEarned = catEarned.getOrDefault(catId, BigDecimal.ZERO);
            BigDecimal catPct = cEarned.multiply(HUNDRED).divide(cMax, 6, RoundingMode.HALF_UP);
            BigDecimal weight = cat.getWeightPercentage();

            weightedPctSum = weightedPctSum.add(catPct.multiply(weight));
            activeWeightSum = activeWeightSum.add(weight);
        }

        // Allocate remaining weight (< 100%) to uncategorized classwork if any exist
        if (uncatMax.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal remainingWeight = HUNDRED.subtract(activeWeightSum);
            if (remainingWeight.compareTo(BigDecimal.ZERO) > 0) {
                BigDecimal uncatPct = uncatEarned.multiply(HUNDRED).divide(uncatMax, 6, RoundingMode.HALF_UP);
                weightedPctSum = weightedPctSum.add(uncatPct.multiply(remainingWeight));
                activeWeightSum = activeWeightSum.add(remainingWeight);
            }
        }

        BigDecimal finalPct;
        boolean weightedApplied;
        if (activeWeightSum.compareTo(BigDecimal.ZERO) > 0) {
            finalPct = weightedPctSum.divide(activeWeightSum, 2, RoundingMode.HALF_UP);
            weightedApplied = true;
        } else {
            finalPct = totalEarned.multiply(HUNDRED).divide(totalMax, 2, RoundingMode.HALF_UP);
            weightedApplied = false;
        }

        return StudentGradeSummaryDto.builder()
                .totalEarnedPoints(totalEarned)
                .totalMaxPoints(totalMax)
                .finalPercentage(finalPct)
                .weightedApplied(weightedApplied)
                .hasGradeableWork(true)
                .build();
    }
}
