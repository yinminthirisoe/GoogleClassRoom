package com.spring.dto;

import lombok.*;

import java.io.Serializable;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ClassworkProgressDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private long turnedIn;
    private long totalStudents;
    private long ungraded;
}
