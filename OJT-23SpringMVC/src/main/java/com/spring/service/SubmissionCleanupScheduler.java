package com.spring.service;

import com.spring.repository.SubmissionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Calendar;
import java.util.Date;

/**
 * Automatically deletes unsubmitted assignments 1 month (30 days) after they were unsubmitted.
 */
@Service
public class SubmissionCleanupScheduler {

    @Autowired
    private SubmissionRepository submissionRepository;

    @Scheduled(cron = "0 0 * * * ?")
    @Transactional
    public void cleanupExpiredUnsubmittedAssignments() {
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.MONTH, -1);
        Date oneMonthAgo = cal.getTime();
        submissionRepository.deleteUnsubmittedOlderThan(oneMonthAgo);
    }
}
