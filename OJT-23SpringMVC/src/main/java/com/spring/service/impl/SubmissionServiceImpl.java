package com.spring.service.impl;

import com.spring.dto.SubmissionDto;
import com.spring.mapper.SubmissionMapper;
import com.spring.model.Classwork;
import com.spring.model.Submission;
import com.spring.model.User;
import com.spring.repository.ClassworkRepository;
import com.spring.repository.SubmissionRepository;
import com.spring.repository.UserRepository;
import com.spring.service.NotificationService;
import com.spring.service.SubmissionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;

@Service
@Transactional
public class SubmissionServiceImpl implements SubmissionService {

    private static final double MILLIS_PER_DAY = 86_400_000.0;
    private static final BigDecimal HUNDRED = new BigDecimal("100");

    @Autowired
    private SubmissionRepository submissionRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ClassworkRepository classworkRepository;

    @Autowired
    private SubmissionMapper submissionMapper;

    @Autowired(required = false)
    private NotificationService notificationService;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void submitWork(SubmissionDto submissionDto) {
        Classwork cw = (submissionDto.getClasswork() != null && submissionDto.getClasswork().getId() != null)
                ? classworkRepository.findById(submissionDto.getClasswork().getId())
                : null;
        assertNotArchived(cw);
        assertNotPastCutoff(cw);

        Submission submission = submissionMapper.toEntity(submissionDto);
        if (cw != null) {
            submission.setClasswork(cw);
        }
        Date now = new Date();
        submission.setCreatedAt(now);
        submission.setUpdatedAt(now);
        if (submission.getStatus() == null) {
            submission.setStatus(Submission.Status.ASSIGNED);
        }
        if (submission.getTurnedInAt() == null && submission.getStatus() == Submission.Status.TURNED_IN) {
            submission.setTurnedInAt(now);
        }
        if (submission.getTurnedInAt() != null) {
            submission.setLastTurnedInAt(submission.getTurnedInAt());
            submission.setUnsubmittedAt(null);
        }
        Date due = cw != null ? cw.getDueDate() : (submission.getClasswork() != null ? submission.getClasswork().getDueDate() : null);
        if (due != null && submission.getTurnedInAt() != null) {
            boolean late = submission.getTurnedInAt().after(due);
            submission.setLate(late);
            submission.setLateDays(late ? calculateLateDays(submission.getTurnedInAt(), due) : 0);
        } else {
            submission.setLateDays(0);
        }
        submissionRepository.save(submission);
        if (submission.getId() != null) {
            submissionDto.setId(submission.getId());
            submissionDto.setLate(submission.isLate());
            submissionDto.setLateDays(submission.getLateDays());
        }
    }

    @Override
    @Transactional
    public void updateSubmission(SubmissionDto submissionDto) {
        Submission existing = submissionRepository.findById(submissionDto.getId());
        if (existing == null) {
            return;
        }
        if (existing.getStatus() == Submission.Status.GRADED) {
            throw new IllegalStateException(msg("submissions.error.alreadyGraded", null,
                    "This submission has already been graded and cannot be modified or replaced."));
        }
        Classwork cw = existing.getClasswork();
        if (cw == null && submissionDto.getClasswork() != null && submissionDto.getClasswork().getId() != null) {
            cw = classworkRepository.findById(submissionDto.getClasswork().getId());
        }
        assertNotArchived(cw);
        assertNotPastCutoff(cw);

        existing.setAnswerText(submissionDto.getAnswerText());
        existing.setStatus(submissionDto.getStatus());
        existing.setTurnedInAt(submissionDto.getTurnedInAt());
        if (submissionDto.getTurnedInAt() != null) {
            existing.setLastTurnedInAt(submissionDto.getTurnedInAt());
            existing.setUnsubmittedAt(null);
        }
        Date due = cw != null ? cw.getDueDate() : null;
        if (due != null && existing.getTurnedInAt() != null) {
            boolean late = existing.getTurnedInAt().after(due);
            existing.setLate(late);
            existing.setLateDays(late ? calculateLateDays(existing.getTurnedInAt(), due) : 0);
        } else {
            existing.setLate(submissionDto.isLate());
            existing.setLateDays(0);
        }

        // Clear stale grade/penalty metadata when resubmitting for grading
        if (submissionDto.getStatus() == Submission.Status.TURNED_IN) {
            existing.setGrade(null);
            existing.setRawGrade(null);
            existing.setPenaltyDeducted(null);
        } else {
            existing.setGrade(submissionDto.getGrade());
            existing.setRawGrade(submissionDto.getRawGrade());
            existing.setPenaltyDeducted(submissionDto.getPenaltyDeducted());
        }
        existing.setFeedback(submissionDto.getFeedback());
        existing.setUpdatedAt(new Date());
        submissionRepository.update(existing);
    }

    @Override
    @Transactional
    public void gradeSubmission(int submissionId, double grade, String feedback, int gradedBy) {
        gradeSubmission(submissionId, grade, feedback, gradedBy, true);
    }

    @Override
    @Transactional
    public void gradeSubmission(int submissionId, double rawGradeValue, String feedback, int gradedBy, boolean applyLatePenalty) {
        Submission submission = submissionRepository.findById(submissionId);
        if (submission == null) {
            return;
        }
        Classwork cw = submission.getClasswork();
        assertNotArchived(cw);
        BigDecimal rawGrade = BigDecimal.valueOf(Math.max(0.0, rawGradeValue)).setScale(2, RoundingMode.HALF_UP);

        int lateDays = 0;
        if (submission.isLate()) {
            lateDays = calculateLateDays(submission.getTurnedInAt(), cw != null ? cw.getDueDate() : null);
            if (lateDays == 0) {
                lateDays = 1;
            }
        }

        BigDecimal penaltyDeducted = BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        BigDecimal finalGrade = rawGrade;

        Double penaltyPerDay = (cw != null && cw.getLatePenaltyPerDay() != null) ? cw.getLatePenaltyPerDay() : 0.0;
        if (applyLatePenalty && submission.isLate() && lateDays > 0 && penaltyPerDay > 0.0) {
            BigDecimal maxPts = (cw != null && cw.getPoints() != null) ? cw.getPoints() : null;
            penaltyDeducted = calculatePenaltyPoints(rawGrade, maxPts, lateDays, penaltyPerDay);
            finalGrade = calculateAdjustedGrade(rawGrade, maxPts, lateDays, penaltyPerDay);
        }

        submission.setRawGrade(rawGrade);
        submission.setLateDays(lateDays);
        submission.setPenaltyDeducted(penaltyDeducted);
        submission.setGrade(finalGrade);
        submission.setFeedback(feedback);
        User grader = userRepository.findById(gradedBy);
        submission.setGradedBy(grader);
        submission.setStatus(Submission.Status.GRADED);
        submission.setUpdatedAt(new Date());
        submissionRepository.update(submission);
    }

    @Override
    @Transactional(readOnly = true)
    public List<SubmissionDto> getSubmissionsByClasswork(int classworkId) {
        List<Submission> list = submissionRepository.findByClassworkId(classworkId);
        return submissionMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public SubmissionDto getSubmissionByStudentAndClasswork(int studentId, int classworkId) {
        Submission submission = submissionRepository.findByClassworkAndStudent(classworkId, studentId);
        return submissionMapper.toDto(submission);
    }

    @Override
    @Transactional(readOnly = true)
    public List<SubmissionDto> getSubmissionsByStudent(int studentId) {
        List<Submission> list = submissionRepository.findByStudentId(studentId);
        return submissionMapper.toDtoList(list);
    }

    @Override
    @Transactional
    public void turnIn(int submissionId) {
        Submission submission = submissionRepository.findById(submissionId);
        if (submission == null) {
            return;
        }
        assertNotArchived(submission.getClasswork());
        if (submission.getStatus() == Submission.Status.GRADED) {
            throw new IllegalStateException(msg("submissions.error.alreadyGraded", null,
                    "This submission has already been graded and cannot be modified or replaced."));
        }
        assertNotPastCutoff(submission.getClasswork());

        submission.setStatus(Submission.Status.TURNED_IN);
        Date now = new Date();
        submission.setTurnedInAt(now);
        submission.setLastTurnedInAt(now);
        submission.setUnsubmittedAt(null);
        submission.setGrade(null);
        submission.setRawGrade(null);
        submission.setPenaltyDeducted(null);
        if (submission.getClasswork() != null && submission.getClasswork().getDueDate() != null) {
            boolean late = now.after(submission.getClasswork().getDueDate());
            submission.setLate(late);
            submission.setLateDays(late ? calculateLateDays(now, submission.getClasswork().getDueDate()) : 0);
        } else {
            submission.setLate(false);
            submission.setLateDays(0);
        }
        submission.setUpdatedAt(now);
        submissionRepository.update(submission);
    }

    @Override
    @Transactional
    public void unsubmit(int submissionId) {
        Submission submission = submissionRepository.findById(submissionId);
        if (submission == null) {
            return;
        }
        assertNotArchived(submission.getClasswork());
        if (submission.getStatus() == Submission.Status.GRADED) {
            throw new IllegalStateException(msg("submissions.error.unsubmitGraded", null,
                    "You cannot unsubmit a submission that has already been graded."));
        }
        Date now = new Date();
        if (submission.getTurnedInAt() != null) {
            submission.setLastTurnedInAt(submission.getTurnedInAt());
        }
        submission.setStatus(Submission.Status.ASSIGNED);
        submission.setTurnedInAt(null);
        submission.setUnsubmittedAt(now);
        submission.setUpdatedAt(now);
        submissionRepository.update(submission);
    }

    @Override
    @Transactional
    public void gradeStudent(int classworkId, int studentId, double grade, String feedback, int gradedBy) {
        Classwork cw = classworkRepository.findById(classworkId);
        assertNotArchived(cw);
        Submission submission = submissionRepository.findByClassworkAndStudent(classworkId, studentId);
        BigDecimal finalScore = BigDecimal.valueOf(Math.max(0.0, grade)).setScale(2, RoundingMode.HALF_UP);
        if (submission == null) {
            submission = new Submission();
            submission.setClasswork(cw);
            submission.setStudent(userRepository.findById(studentId));
            submission.setStatus(Submission.Status.GRADED);
            submission.setGrade(finalScore);
            submission.setRawGrade(finalScore);
            submission.setLateDays(0);
            submission.setPenaltyDeducted(BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP));
            submission.setFeedback(feedback);
            submission.setGradedBy(userRepository.findById(gradedBy));
            submission.setCreatedAt(new Date());
            submission.setUpdatedAt(new Date());
            submissionRepository.save(submission);
        } else {
            submission.setGrade(finalScore);
            submission.setRawGrade(finalScore);
            submission.setLateDays(0);
            submission.setPenaltyDeducted(BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP));
            submission.setFeedback(feedback);
            submission.setGradedBy(userRepository.findById(gradedBy));
            submission.setStatus(Submission.Status.GRADED);
            submission.setUpdatedAt(new Date());
            submissionRepository.update(submission);
        }
    }

    @Override
    @Transactional
    public void returnSubmission(int submissionId) {
        returnSubmission(submissionId, null, null);
    }

    @Override
    @Transactional
    public void returnSubmission(int submissionId, String feedback, Integer returnedByUserId) {
        Submission submission = submissionRepository.findById(submissionId);
        if (submission == null) {
            return;
        }
        assertNotArchived(submission.getClasswork());
        submission.setStatus(Submission.Status.RETURNED);
        if (feedback != null && !feedback.trim().isEmpty()) {
            submission.setFeedback(feedback.trim());
        }
        if (returnedByUserId != null) {
            submission.setGradedBy(userRepository.findById(returnedByUserId));
        }
        submission.setUpdatedAt(new Date());
        submissionRepository.update(submission);

        if (notificationService != null && submission.getStudent() != null && submission.getClasswork() != null) {
            String cwTitle = submission.getClasswork().getTitle() != null
                    ? submission.getClasswork().getTitle() : "Assignment";
            String fbNote = (feedback != null && !feedback.trim().isEmpty())
                    ? " Note: " + feedback.trim() : "";
            notificationService.createNotification(
                    submission.getStudent().getId(),
                    msg("submissions.notif.returnedTitle", new Object[]{cwTitle},
                            "Returned for Resubmission: " + cwTitle),
                    msg("submissions.notif.returnedMsg", new Object[]{cwTitle, fbNote},
                            "Your teacher returned \"" + cwTitle + "\" for resubmission." + fbNote),
                    "/classwork/" + submission.getClasswork().getId(),
                    "fas fa-undo text-warning",
                    "WARNING"
            );
        }
    }

    @Override
    @Transactional(readOnly = true)
    public SubmissionDto getSubmissionById(int id) {
        Submission submission = submissionRepository.findById(id);
        return submissionMapper.toDto(submission);
    }

    @Override
    public int calculateLateDays(Date turnedInAt, Date dueDate) {
        if (turnedInAt == null || dueDate == null || !turnedInAt.after(dueDate)) {
            return 0;
        }
        long diffMs = turnedInAt.getTime() - dueDate.getTime();
        long days = (long) Math.ceil(diffMs / MILLIS_PER_DAY);
        return (int) Math.max(1L, days);
    }

    @Override
    public BigDecimal calculatePenaltyPoints(BigDecimal rawScore, BigDecimal maxPoints, int lateDays, Double latePenaltyPerDay) {
        if (lateDays <= 0 || latePenaltyPerDay == null || latePenaltyPerDay <= 0.0) {
            return BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        }
        BigDecimal totalPenaltyPct = BigDecimal.valueOf(latePenaltyPerDay)
                .multiply(BigDecimal.valueOf(lateDays));
        BigDecimal base = (maxPoints != null && maxPoints.compareTo(BigDecimal.ZERO) > 0)
                ? maxPoints
                : (rawScore != null ? rawScore : BigDecimal.ZERO);
        return base.multiply(totalPenaltyPct)
                .divide(HUNDRED, 2, RoundingMode.HALF_UP);
    }

    @Override
    public BigDecimal calculateAdjustedGrade(BigDecimal rawScore, BigDecimal maxPoints, int lateDays, Double latePenaltyPerDay) {
        BigDecimal safeRaw = rawScore != null ? rawScore.setScale(2, RoundingMode.HALF_UP) : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        BigDecimal penalty = calculatePenaltyPoints(safeRaw, maxPoints, lateDays, latePenaltyPerDay);
        BigDecimal adjusted = safeRaw.subtract(penalty);
        if (adjusted.compareTo(BigDecimal.ZERO) < 0) {
            return BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        }
        return adjusted.setScale(2, RoundingMode.HALF_UP);
    }

    private void assertNotArchived(Classwork cw) {
        if (cw != null && cw.getClassroom() != null && cw.getClassroom().isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
    }

    private void assertNotPastCutoff(Classwork cw) {
        if (cw != null && cw.getCutoffDate() != null && LocalDateTime.now().isAfter(cw.getCutoffDate())) {
            throw new IllegalStateException(msg("submissions.error.pastCutoff", null,
                    "Submissions are closed because the cutoff date has passed."));
        }
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}
