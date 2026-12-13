package com.spring.mapper;

import com.spring.dto.TopicDto;
import com.spring.model.Topic;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class TopicMapper {

    @Autowired
    private ClassroomMapper classroomMapper;

    public Topic toEntity(TopicDto dto) {
        if (dto == null) return null;
        Topic entity = new Topic();
        entity.setId(dto.getId());
        if (dto.getClassroom() != null) {
            entity.setClassroom(classroomMapper.toEntity(dto.getClassroom()));
        }
        entity.setTopicName(dto.getTopicName());
        entity.setDisplayOrder(dto.getDisplayOrder());
        entity.setCreatedAt(dto.getCreatedAt());
        entity.setUpdatedAt(dto.getUpdatedAt());
        return entity;
    }

    public TopicDto toDto(Topic entity) {
        if (entity == null) return null;
        TopicDto dto = new TopicDto();
        dto.setId(entity.getId());
        if (entity.getClassroom() != null) {
            dto.setClassroom(classroomMapper.toDto(entity.getClassroom()));
        }
        dto.setTopicName(entity.getTopicName());
        dto.setDisplayOrder(entity.getDisplayOrder());
        dto.setCreatedAt(entity.getCreatedAt());
        dto.setUpdatedAt(entity.getUpdatedAt());
        return dto;
    }

    public List<TopicDto> toDtoList(List<Topic> entities) {
        if (entities == null) return new ArrayList<>();
        List<TopicDto> list = new ArrayList<>(entities.size());
        for (Topic entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }
}
