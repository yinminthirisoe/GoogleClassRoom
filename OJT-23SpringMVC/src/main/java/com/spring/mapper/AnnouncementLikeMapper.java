package com.spring.mapper;

import com.spring.dto.AnnouncementLikeDto;
import com.spring.model.Announcement;
import com.spring.model.AnnouncementLike;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class AnnouncementLikeMapper {

    @Autowired
    private UserMapper userMapper;

    public AnnouncementLike toEntity(AnnouncementLikeDto dto) {
        if (dto == null) return null;
        AnnouncementLike entity = new AnnouncementLike();
        entity.setId(dto.getId());
        if (dto.getAnnouncementId() != null) {
            Announcement a = new Announcement();
            a.setId(dto.getAnnouncementId());
            entity.setAnnouncement(a);
        }
        if (dto.getUser() != null) {
            entity.setUser(userMapper.toEntity(dto.getUser()));
        }
        return entity;
    }

    public AnnouncementLikeDto toDto(AnnouncementLike entity) {
        if (entity == null) return null;
        AnnouncementLikeDto dto = new AnnouncementLikeDto();
        dto.setId(entity.getId());
        if (entity.getAnnouncement() != null) {
            dto.setAnnouncementId(entity.getAnnouncement().getId());
        }
        if (entity.getUser() != null) {
            dto.setUser(userMapper.toDto(entity.getUser()));
        }
        return dto;
    }

    public List<AnnouncementLikeDto> toDtoList(List<AnnouncementLike> entities) {
        if (entities == null) return new ArrayList<>();
        List<AnnouncementLikeDto> list = new ArrayList<>(entities.size());
        for (AnnouncementLike entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }
}
