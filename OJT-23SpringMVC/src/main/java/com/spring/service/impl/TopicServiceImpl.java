package com.spring.service.impl;

import com.spring.dto.TopicDto;
import com.spring.mapper.TopicMapper;
import com.spring.model.Classroom;
import com.spring.model.Topic;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.TopicRepository;
import com.spring.service.TopicService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service
@Transactional
public class TopicServiceImpl implements TopicService {

    @Autowired
    private TopicRepository topicRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private TopicMapper topicMapper;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void createTopic(TopicDto topicDto) {
        Classroom classroom = classroomRepository.findById(topicDto.getClassroom().getId());
        assertNotArchived(classroom);
        Topic topic = new Topic();
        topic.setClassroom(classroom);
        topic.setTopicName(topicDto.getTopicName());
        // Auto-assign display_order = max + 1
        List<Topic> existing = topicRepository.findByClassroomId(classroom.getId());
        int nextOrder = existing.isEmpty() ? 1
                : existing.stream().mapToInt(t -> t.getDisplayOrder() == null ? 0 : t.getDisplayOrder()).max().orElse(0) + 1;
        topic.setDisplayOrder(topicDto.getDisplayOrder() != null ? topicDto.getDisplayOrder() : nextOrder);
        topicRepository.save(topic);
    }

    @Override
    @Transactional
    public void updateTopic(TopicDto topicDto) {
        Topic existing = topicRepository.findById(topicDto.getId());
        if (existing != null) {
            assertNotArchived(existing.getClassroom());
            if (topicDto.getTopicName() != null) {
                existing.setTopicName(topicDto.getTopicName());
            }
            if (topicDto.getDisplayOrder() != null) {
                existing.setDisplayOrder(topicDto.getDisplayOrder());
            }
            topicRepository.update(existing);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public TopicDto getTopicById(int id) {
        return topicMapper.toDto(topicRepository.findById(id));
    }

    @Override
    @Transactional(readOnly = true)
    public List<TopicDto> getTopicsByClassroom(int classroomId) {
        return topicMapper.toDtoList(topicRepository.findByClassroomId(classroomId));
    }

    @Override
    @Transactional
    public void deleteTopic(int id) {
        Topic existing = topicRepository.findById(id);
        if (existing != null) {
            assertNotArchived(existing.getClassroom());
        }
        topicRepository.delete(id);
    }

    @Override
    @Transactional
    public void reorderTopics(List<Integer> orderedIds) {
        for (int i = 0; i < orderedIds.size(); i++) {
            Topic topic = topicRepository.findById(orderedIds.get(i));
            if (topic != null) {
                assertNotArchived(topic.getClassroom());
                topic.setDisplayOrder(i + 1);
                topicRepository.update(topic);
            }
        }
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
}
