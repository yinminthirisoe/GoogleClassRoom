package com.spring.repository;

import com.spring.model.Attachment;
import java.util.List;

public interface AttachmentRepository {
    void save(Attachment attachment);
    Attachment findById(int id);
    List<Attachment> findByClassworkId(int classworkId);
    List<Attachment> findByAnnouncementId(int announcementId);
    List<Attachment> findBySubmissionId(int submissionId);
    List<Attachment> findByFileUrl(String fileUrl);
    void delete(int id);
}
