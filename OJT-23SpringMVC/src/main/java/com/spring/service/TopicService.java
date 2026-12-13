package com.spring.service;

import com.spring.dto.TopicDto;
import java.util.List;

public interface TopicService {
    void createTopic(TopicDto topicDto);
    void updateTopic(TopicDto topicDto);
    TopicDto getTopicById(int id);
    List<TopicDto> getTopicsByClassroom(int classroomId);
    void deleteTopic(int id);
    void reorderTopics(List<Integer> orderedIds);
}
