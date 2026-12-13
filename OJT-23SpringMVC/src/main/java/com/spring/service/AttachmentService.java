package com.spring.service;

import com.spring.dto.AttachmentDto;
import java.util.List;

public interface AttachmentService {
    enum AccessStatus { ALLOWED, FORBIDDEN, NOT_FOUND }

    void addAttachment(AttachmentDto attachmentDto);
    List<AttachmentDto> getAttachmentsByClasswork(int classworkId);
    List<AttachmentDto> getAttachmentsByAnnouncement(int announcementId);
    List<AttachmentDto> getAttachmentsBySubmission(int submissionId);
    AccessStatus checkFileAccess(String fileName, int userId);
    void deleteAttachment(int id);
}
