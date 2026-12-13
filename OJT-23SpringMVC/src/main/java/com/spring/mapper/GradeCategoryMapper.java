package com.spring.mapper;

import com.spring.dto.GradeCategoryDto;
import com.spring.model.GradeCategory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class GradeCategoryMapper {

    @Autowired
    private ClassroomMapper classroomMapper;

    public GradeCategory toEntity(GradeCategoryDto dto) {
        if (dto == null) return null;
        GradeCategory entity = new GradeCategory();
        entity.setId(dto.getId());
        if (dto.getClassroom() != null) {
            entity.setClassroom(classroomMapper.toEntity(dto.getClassroom()));
        }
        entity.setCategoryName(dto.getCategoryName());
        entity.setWeightPercentage(dto.getWeightPercentage());
        return entity;
    }

    public GradeCategoryDto toDto(GradeCategory entity) {
        if (entity == null) return null;
        GradeCategoryDto dto = new GradeCategoryDto();
        dto.setId(entity.getId());
        if (entity.getClassroom() != null) {
            dto.setClassroom(classroomMapper.toDto(entity.getClassroom()));
        }
        dto.setCategoryName(entity.getCategoryName());
        dto.setWeightPercentage(entity.getWeightPercentage());
        return dto;
    }

    public List<GradeCategoryDto> toDtoList(List<GradeCategory> entities) {
        if (entities == null) return new ArrayList<>();
        List<GradeCategoryDto> list = new ArrayList<>(entities.size());
        for (GradeCategory entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }
}
