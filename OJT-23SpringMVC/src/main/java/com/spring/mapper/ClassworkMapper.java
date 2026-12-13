package com.spring.mapper;

import com.spring.dto.ClassworkDto;
import com.spring.model.Classwork;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class ClassworkMapper {

    @Autowired
    private ClassroomMapper classroomMapper;

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private TopicMapper topicMapper;

    @Autowired
    private GradeCategoryMapper gradeCategoryMapper;

    public Classwork toEntity(ClassworkDto dto) {
        if (dto == null) return null;
        Classwork entity = new Classwork();
        entity.setId(dto.getId());
        if (dto.getClassroom() != null) {
            entity.setClassroom(classroomMapper.toEntity(dto.getClassroom()));
        }
        if (dto.getTopic() != null) {
            entity.setTopic(topicMapper.toEntity(dto.getTopic()));
        }
        if (dto.getGradeCategory() != null) {
            entity.setGradeCategory(gradeCategoryMapper.toEntity(dto.getGradeCategory()));
        }
        if (dto.getTeacher() != null) {
            entity.setTeacher(userMapper.toEntity(dto.getTeacher()));
        }
        entity.setType(dto.getType());
        entity.setStatus(dto.getStatus());
        entity.setTitle(dto.getTitle());
        entity.setInstructions(dto.getInstructions());
        entity.setPoints(dto.getPoints());
        entity.setDueDate(dto.getDueDate());
        entity.setCutoffDate(dto.getCutoffDate());
        entity.setScheduledAt(dto.getScheduledAt());
        entity.setLatePenaltyPerDay(dto.getLatePenaltyPerDay() != null ? dto.getLatePenaltyPerDay() : 0.0);
        entity.setCreatedAt(dto.getCreatedAt());
        entity.setUpdatedAt(dto.getUpdatedAt());
        return entity;
    }

    public ClassworkDto toDto(Classwork entity) {
        if (entity == null) return null;
        ClassworkDto dto = new ClassworkDto();
        dto.setId(entity.getId());
        if (entity.getClassroom() != null) {
            dto.setClassroom(classroomMapper.toDto(entity.getClassroom()));
        }
        if (entity.getTopic() != null) {
            dto.setTopic(topicMapper.toDto(entity.getTopic()));
        }
        if (entity.getGradeCategory() != null) {
            dto.setGradeCategory(gradeCategoryMapper.toDto(entity.getGradeCategory()));
        }
        if (entity.getTeacher() != null) {
            dto.setTeacher(userMapper.toDto(entity.getTeacher()));
        }
        dto.setType(entity.getType());
        dto.setStatus(entity.getStatus());
        dto.setTitle(entity.getTitle());
        dto.setInstructions(entity.getInstructions());
        dto.setPoints(entity.getPoints());
        dto.setDueDate(entity.getDueDate());
        dto.setCutoffDate(entity.getCutoffDate());
        dto.setScheduledAt(entity.getScheduledAt());
        dto.setLatePenaltyPerDay(entity.getLatePenaltyPerDay() != null ? entity.getLatePenaltyPerDay() : 0.0);
        dto.setCreatedAt(entity.getCreatedAt());
        dto.setUpdatedAt(entity.getUpdatedAt());
        return dto;
    }

    public List<ClassworkDto> toDtoList(List<Classwork> entities) {
        if (entities == null) return new ArrayList<>();
        List<ClassworkDto> list = new ArrayList<>(entities.size());
        for (Classwork entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<Classwork> toEntityList(List<ClassworkDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<Classwork> list = new ArrayList<>(dtos.size());
        for (ClassworkDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
