package com.spring.mapper;

import com.spring.dto.CommentDto;
import com.spring.model.Announcement;
import com.spring.model.Classwork;
import com.spring.model.Comment;
import com.spring.model.Submission;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class CommentMapper {

    @Autowired
    private UserMapper userMapper;

    public Comment toEntity(CommentDto dto) {
        if (dto == null) return null;
        Comment entity = new Comment();
        entity.setId(dto.getId());
        if (dto.getUser() != null) {
            entity.setUser(userMapper.toEntity(dto.getUser()));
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
        entity.setCommentText(dto.getCommentText());
        entity.setCreatedAt(dto.getCreatedAt());
        entity.setUpdatedAt(dto.getUpdatedAt());
        return entity;
    }

    public CommentDto toDto(Comment entity) {
        if (entity == null) return null;
        CommentDto dto = new CommentDto();
        dto.setId(entity.getId());
        if (entity.getUser() != null) {
            dto.setUser(userMapper.toDto(entity.getUser()));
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
        dto.setCommentText(entity.getCommentText());
        dto.setCreatedAt(entity.getCreatedAt());
        dto.setUpdatedAt(entity.getUpdatedAt());
        return dto;
    }

    public List<CommentDto> toDtoList(List<Comment> entities) {
        if (entities == null) return new ArrayList<>();
        List<CommentDto> list = new ArrayList<>(entities.size());
        for (Comment entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<Comment> toEntityList(List<CommentDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<Comment> list = new ArrayList<>(dtos.size());
        for (CommentDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
