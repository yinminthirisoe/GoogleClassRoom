package com.spring.service.impl;

import com.spring.dto.AttachmentDto;
import com.spring.mapper.AttachmentMapper;
import com.spring.model.Announcement;
import com.spring.model.Attachment;
import com.spring.model.Classwork;
import com.spring.model.Submission;
import com.spring.repository.AttachmentRepository;
import com.spring.service.AttachmentService;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service
@Transactional
public class AttachmentServiceImpl implements AttachmentService {

    @Autowired
    private AttachmentRepository attachmentRepository;

    @Autowired
    private AttachmentMapper attachmentMapper;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Override
    @Transactional
    public void addAttachment(AttachmentDto attachmentDto) {
        Attachment attachment = attachmentMapper.toEntity(attachmentDto);
        attachment.setCreatedAt(new Date());
        attachmentRepository.save(attachment);
    }

    @Override
    @Transactional(readOnly = true)
    public List<AttachmentDto> getAttachmentsByClasswork(int classworkId) {
        List<Attachment> list = attachmentRepository.findByClassworkId(classworkId);
        return attachmentMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public List<AttachmentDto> getAttachmentsByAnnouncement(int announcementId) {
        List<Attachment> list = attachmentRepository.findByAnnouncementId(announcementId);
        return attachmentMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public List<AttachmentDto> getAttachmentsBySubmission(int submissionId) {
        List<Attachment> list = attachmentRepository.findBySubmissionId(submissionId);
        return attachmentMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public AccessStatus checkFileAccess(String fileName, int userId) {
        if (fileName == null || fileName.trim().isEmpty()) {
            return AccessStatus.NOT_FOUND;
        }
        List<Attachment> matches = attachmentRepository.findByFileUrl(fileName.trim());
        if (matches == null || matches.isEmpty()) {
            return AccessStatus.NOT_FOUND;
        }
        for (Attachment att : matches) {
            if (att.getSubmission() != null) {
                Submission sub = att.getSubmission();
                if (sub.getClasswork() != null && sub.getClasswork().getClassroom() != null) {
                    int classroomId = sub.getClasswork().getClassroom().getId();
                    boolean isTeacher = classroomService.isTeacherOrOwner(classroomId, userId);
                    boolean isSubmitter = sub.getStudent() != null && sub.getStudent().getId().equals(userId);
                    if (isTeacher || isSubmitter) {
                        return AccessStatus.ALLOWED;
                    }
                }
            } else if (att.getClasswork() != null) {
                Classwork cw = att.getClasswork();
                if (cw.getClassroom() != null) {
                    int classroomId = cw.getClassroom().getId();
                    boolean isTeacher = classroomService.isTeacherOrOwner(classroomId, userId);
                    boolean isMember = isTeacher || classMemberService.getMember(classroomId, userId) != null;
                    if (isTeacher || (isMember && cw.getStatus() == Classwork.Status.POSTED)) {
                        return AccessStatus.ALLOWED;
                    }
                }
            } else if (att.getAnnouncement() != null) {
                Announcement ann = att.getAnnouncement();
                if (ann.getClassroom() != null) {
                    int classroomId = ann.getClassroom().getId();
                    boolean isTeacher = classroomService.isTeacherOrOwner(classroomId, userId);
                    boolean isMember = isTeacher || classMemberService.getMember(classroomId, userId) != null;
                    if (isTeacher || (isMember && ann.getStatus() == Announcement.Status.POSTED)) {
                        return AccessStatus.ALLOWED;
                    }
                }
            }
        }
        return AccessStatus.FORBIDDEN;
    }

    @Override
    @Transactional
    public void deleteAttachment(int id) {
        attachmentRepository.delete(id);
    }
}
