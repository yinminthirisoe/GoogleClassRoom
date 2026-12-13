package com.spring.service.impl;

import com.spring.dto.ClassworkDto;
import com.spring.mapper.ClassworkMapper;
import com.spring.model.Classroom;
import com.spring.model.Classwork;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.ClassworkRepository;
import com.spring.repository.GradeCategoryRepository;
import com.spring.repository.TopicRepository;
import com.spring.service.ClassworkService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service
@Transactional
public class ClassworkServiceImpl implements ClassworkService {

    @Autowired
    private ClassworkRepository classworkRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private TopicRepository topicRepository;

    @Autowired
    private GradeCategoryRepository gradeCategoryRepository;

    @Autowired
    private ClassworkMapper classworkMapper;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void createClasswork(ClassworkDto classworkDto) {
        if (classworkDto != null && classworkDto.getClassroom() != null && classworkDto.getClassroom().getId() != null) {
            assertNotArchived(classroomRepository.findById(classworkDto.getClassroom().getId()));
        }
        Classwork classwork = classworkMapper.toEntity(classworkDto);
        if (classwork.getStatus() == null) {
            classwork.setStatus(Classwork.Status.POSTED);
        }
        if (classwork.getStatus() == Classwork.Status.SCHEDULED) {
            if (classwork.getScheduledAt() == null) {
                throw new IllegalArgumentException(msg("schedule.error.missingDate", null,
                        "Please select a scheduled date and time."));
            }
        } else {
            classwork.setScheduledAt(null);
        }
        classwork.setCreatedAt(new Date());
        classwork.setUpdatedAt(new Date());
        classworkRepository.save(classwork);
        if (classwork.getId() != null && classworkDto != null) {
            classworkDto.setId(classwork.getId());
        }
    }

    @Override
    @Transactional
    public void updateClasswork(ClassworkDto classworkDto) {
        Classwork existing = classworkRepository.findById(classworkDto.getId());
        if (existing != null) {
            assertNotArchived(existing.getClassroom());
            existing.setTitle(classworkDto.getTitle());
            existing.setInstructions(classworkDto.getInstructions());
            existing.setPoints(classworkDto.getPoints());
            existing.setDueDate(classworkDto.getDueDate());
            existing.setCutoffDate(classworkDto.getCutoffDate());
            if (classworkDto.getStatus() == Classwork.Status.SCHEDULED) {
                if (classworkDto.getScheduledAt() == null) {
                    throw new IllegalArgumentException(msg("schedule.error.missingDate", null,
                            "Please select a scheduled date and time."));
                }
                existing.setScheduledAt(classworkDto.getScheduledAt());
            } else {
                existing.setScheduledAt(null);
            }
            existing.setLatePenaltyPerDay(classworkDto.getLatePenaltyPerDay() != null ? classworkDto.getLatePenaltyPerDay() : 0.0);
            existing.setStatus(classworkDto.getStatus());
            existing.setType(classworkDto.getType());
            if (classworkDto.getTopic() != null && classworkDto.getTopic().getId() != null) {
                existing.setTopic(topicRepository.findById(classworkDto.getTopic().getId()));
            } else {
                existing.setTopic(null);
            }
            if (classworkDto.getGradeCategory() != null && classworkDto.getGradeCategory().getId() != null) {
                existing.setGradeCategory(gradeCategoryRepository.findById(classworkDto.getGradeCategory().getId()));
            } else {
                existing.setGradeCategory(null);
            }
            existing.setUpdatedAt(new Date());
            classworkRepository.update(existing);
        }
    }

    @Override
    @Transactional
    public void deleteClasswork(int id) {
        Classwork existing = classworkRepository.findById(id);
        if (existing != null) {
            assertNotArchived(existing.getClassroom());
        }
        classworkRepository.delete(id);
    }

    private void assertNotArchived(Classroom classroom) {
        if (classroom != null && classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }

    @Override
    @Transactional(readOnly = true)
    public ClassworkDto getClassworkById(int id) {
        Classwork classwork = classworkRepository.findById(id);
        return classworkMapper.toDto(classwork);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassworkDto> getClassworksByClassroom(int classroomId) {
        List<Classwork> list = classworkRepository.findByClassroomId(classroomId);
        return classworkMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassworkDto> getClassworksByType(int classroomId, String type) {
        List<Classwork> list = classworkRepository.findByClassroomAndType(classroomId, type);
        return classworkMapper.toDtoList(list);
    }
}
