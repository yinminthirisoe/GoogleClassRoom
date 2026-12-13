package com.spring.mapper;

import com.spring.dto.SubmissionDto;
import com.spring.model.Submission;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class SubmissionMapper {

    @Autowired
    private ClassworkMapper classworkMapper;

    @Autowired
    private UserMapper userMapper;

    public Submission toEntity(SubmissionDto dto) {
        if (dto == null) return null;
        Submission entity = new Submission();
        entity.setId(dto.getId());
        if (dto.getClasswork() != null) {
            entity.setClasswork(classworkMapper.toEntity(dto.getClasswork()));
        }
        if (dto.getStudent() != null) {
            entity.setStudent(userMapper.toEntity(dto.getStudent()));
        }
        entity.setAnswerText(dto.getAnswerText());
        entity.setStatus(dto.getStatus());
        entity.setLate(dto.isLate());
        entity.setTurnedInAt(dto.getTurnedInAt());
        entity.setLastTurnedInAt(dto.getLastTurnedInAt());
        entity.setUnsubmittedAt(dto.getUnsubmittedAt());
        entity.setGrade(dto.getGrade());
        entity.setRawGrade(dto.getRawGrade());
        entity.setLateDays(dto.getLateDays());
        entity.setPenaltyDeducted(dto.getPenaltyDeducted());
        entity.setFeedback(dto.getFeedback());
        if (dto.getGradedBy() != null) {
            entity.setGradedBy(userMapper.toEntity(dto.getGradedBy()));
        }
        entity.setCreatedAt(dto.getCreatedAt());
        entity.setUpdatedAt(dto.getUpdatedAt());
        return entity;
    }

    public SubmissionDto toDto(Submission entity) {
        if (entity == null) return null;
        SubmissionDto dto = new SubmissionDto();
        dto.setId(entity.getId());
        if (entity.getClasswork() != null) {
            dto.setClasswork(classworkMapper.toDto(entity.getClasswork()));
        }
        if (entity.getStudent() != null) {
            dto.setStudent(userMapper.toDto(entity.getStudent()));
        }
        dto.setAnswerText(entity.getAnswerText());
        dto.setStatus(entity.getStatus());
        dto.setLate(entity.isLate());
        dto.setTurnedInAt(entity.getTurnedInAt());
        dto.setLastTurnedInAt(entity.getLastTurnedInAt());
        dto.setUnsubmittedAt(entity.getUnsubmittedAt());
        dto.setGrade(entity.getGrade());
        dto.setRawGrade(entity.getRawGrade());
        dto.setLateDays(entity.getLateDays());
        dto.setPenaltyDeducted(entity.getPenaltyDeducted());
        dto.setFeedback(entity.getFeedback());
        if (entity.getGradedBy() != null) {
            dto.setGradedBy(userMapper.toDto(entity.getGradedBy()));
        }
        dto.setCreatedAt(entity.getCreatedAt());
        dto.setUpdatedAt(entity.getUpdatedAt());
        return dto;
    }

    public List<SubmissionDto> toDtoList(List<Submission> entities) {
        if (entities == null) return new ArrayList<>();
        List<SubmissionDto> list = new ArrayList<>(entities.size());
        for (Submission entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<Submission> toEntityList(List<SubmissionDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<Submission> list = new ArrayList<>(dtos.size());
        for (SubmissionDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
