package com.spring.mapper;

import com.spring.dto.AnnouncementDto;
import com.spring.model.Announcement;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class AnnouncementMapper {

    @Autowired
    private ClassroomMapper classroomMapper;

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private CommentMapper commentMapper;

    @Autowired
    private AnnouncementLikeMapper announcementLikeMapper;

    public Announcement toEntity(AnnouncementDto dto) {
        if (dto == null) return null;
        Announcement entity = new Announcement();
        entity.setId(dto.getId());
        if (dto.getClassroom() != null) {
            entity.setClassroom(classroomMapper.toEntity(dto.getClassroom()));
        }
        if (dto.getAuthor() != null) {
            entity.setAuthor(userMapper.toEntity(dto.getAuthor()));
        }
        entity.setContent(dto.getContent());
        entity.setStatus(dto.getStatus());
        entity.setPostedAt(dto.getPostedAt());
        entity.setScheduledAt(dto.getScheduledAt());
        entity.setCreatedAt(dto.getCreatedAt());
        entity.setUpdatedAt(dto.getUpdatedAt());
        return entity;
    }

    public AnnouncementDto toDto(Announcement entity) {
        if (entity == null) return null;
        AnnouncementDto dto = new AnnouncementDto();
        dto.setId(entity.getId());
        if (entity.getClassroom() != null) {
            dto.setClassroom(classroomMapper.toDto(entity.getClassroom()));
        }
        if (entity.getAuthor() != null) {
            dto.setAuthor(userMapper.toDto(entity.getAuthor()));
        }
        dto.setContent(entity.getContent());
        dto.setStatus(entity.getStatus());
        dto.setPostedAt(entity.getPostedAt());
        dto.setScheduledAt(entity.getScheduledAt());
        dto.setCreatedAt(entity.getCreatedAt());
        dto.setUpdatedAt(entity.getUpdatedAt());
        if (entity.getComments() != null) {
            dto.setComments(commentMapper.toDtoList(entity.getComments()));
        }
        if (entity.getLikes() != null) {
            dto.setLikes(announcementLikeMapper.toDtoList(entity.getLikes()));
            dto.setLikeCount(entity.getLikes().size());
        }
        return dto;
    }

    public List<AnnouncementDto> toDtoList(List<Announcement> entities) {
        if (entities == null) return new ArrayList<>();
        List<AnnouncementDto> list = new ArrayList<>(entities.size());
        for (Announcement entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<Announcement> toEntityList(List<AnnouncementDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<Announcement> list = new ArrayList<>(dtos.size());
        for (AnnouncementDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
