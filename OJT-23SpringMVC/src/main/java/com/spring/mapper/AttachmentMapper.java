package com.spring.mapper;

import com.spring.dto.AttachmentDto;
import com.spring.model.Announcement;
import com.spring.model.Attachment;
import com.spring.model.Classwork;
import com.spring.model.Submission;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class AttachmentMapper {

    @Autowired
    private UserMapper userMapper;

    public Attachment toEntity(AttachmentDto dto) {
        if (dto == null) return null;
        Attachment entity = new Attachment();
        entity.setId(dto.getId());
        if (dto.getUploadedBy() != null) {
            entity.setUploadedBy(userMapper.toEntity(dto.getUploadedBy()));
        }
        if (dto.getAnnouncementId() != null) {
            Announcement a = new Announcement();
            a.setId(dto.getAnnouncementId());
            entity.setAnnouncement(a);
        }
        if (dto.getClassworkId() != null) {
            Classwork cw = new Classwork();
            cw.setId(dto.getClassworkId());
            entity.setClasswork(cw);
        }
        if (dto.getSubmissionId() != null) {
            Submission s = new Submission();
            s.setId(dto.getSubmissionId());
            entity.setSubmission(s);
        }
        entity.setFileName(dto.getFileName());
        entity.setFileUrl(dto.getFileUrl());
        entity.setFileType(dto.getFileType());
        entity.setCreatedAt(dto.getCreatedAt());
        return entity;
    }

    public AttachmentDto toDto(Attachment entity) {
        if (entity == null) return null;
        AttachmentDto dto = new AttachmentDto();
        dto.setId(entity.getId());
        if (entity.getUploadedBy() != null) {
            dto.setUploadedBy(userMapper.toDto(entity.getUploadedBy()));
        }
        if (entity.getAnnouncement() != null) {
            dto.setAnnouncementId(entity.getAnnouncement().getId());
        }
        if (entity.getClasswork() != null) {
            dto.setClassworkId(entity.getClasswork().getId());
        }
        if (entity.getSubmission() != null) {
            dto.setSubmissionId(entity.getSubmission().getId());
        }
        dto.setFileName(entity.getFileName());
        dto.setFileUrl(entity.getFileUrl());
        dto.setFileType(entity.getFileType());
        dto.setCreatedAt(entity.getCreatedAt());
        return dto;
    }

    public List<AttachmentDto> toDtoList(List<Attachment> entities) {
        if (entities == null) return new ArrayList<>();
        List<AttachmentDto> list = new ArrayList<>(entities.size());
        for (Attachment entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<Attachment> toEntityList(List<AttachmentDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<Attachment> list = new ArrayList<>(dtos.size());
        for (AttachmentDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
