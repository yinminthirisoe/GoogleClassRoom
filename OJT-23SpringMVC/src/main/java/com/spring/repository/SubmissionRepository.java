package com.spring.repository;

import com.spring.model.Submission;
import java.util.Date;
import java.util.List;

public interface SubmissionRepository {
    void save(Submission submission);
    void update(Submission submission);
    Submission findById(int id);
    List<Submission> findByClassworkId(int classworkId);
    List<Submission> findByStudentId(int studentId);
    Submission findByClassworkAndStudent(int classworkId, int studentId);
    void delete(int id);
    int deleteUnsubmittedOlderThan(Date cutoffDate);
}
