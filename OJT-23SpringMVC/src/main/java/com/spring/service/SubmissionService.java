package com.spring.service;

import com.spring.dto.SubmissionDto;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public interface SubmissionService {
    void submitWork(SubmissionDto submissionDto);
    void updateSubmission(SubmissionDto submissionDto);
    void gradeSubmission(int submissionId, double grade, String feedback, int gradedBy);
    void gradeSubmission(int submissionId, double rawGrade, String feedback, int gradedBy, boolean applyLatePenalty);
    List<SubmissionDto> getSubmissionsByClasswork(int classworkId);
    SubmissionDto getSubmissionByStudentAndClasswork(int studentId, int classworkId);
    List<SubmissionDto> getSubmissionsByStudent(int studentId);
    void turnIn(int submissionId);
    void unsubmit(int submissionId);
    void gradeStudent(int classworkId, int studentId, double grade, String feedback, int gradedBy);
    void returnSubmission(int submissionId);
    void returnSubmission(int submissionId, String feedback, Integer returnedByUserId);
    SubmissionDto getSubmissionById(int id);
    int calculateLateDays(Date turnedInAt, Date dueDate);
    BigDecimal calculatePenaltyPoints(BigDecimal rawScore, BigDecimal maxPoints, int lateDays, Double latePenaltyPerDay);
    BigDecimal calculateAdjustedGrade(BigDecimal rawScore, BigDecimal maxPoints, int lateDays, Double latePenaltyPerDay);
}
