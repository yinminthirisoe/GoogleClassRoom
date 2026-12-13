package com.spring.dto;

import lombok.*;

import java.io.Serializable;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TopicDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private ClassroomDto classroom;
    private String topicName;
    private Integer displayOrder = 0;
    private Date createdAt;
    private Date updatedAt;
}
