package com.spring.dto;

import com.spring.model.Submission.Status;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SubmissionDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private ClassworkDto classwork;
    private UserDto student;
    private String answerText;
    private Status status = Status.ASSIGNED;
    private Boolean isLate = false;
    private Date turnedInAt;
    private Date lastTurnedInAt;
    private Date unsubmittedAt;
    private BigDecimal grade;
    private BigDecimal rawGrade;
    private Integer lateDays;
    private BigDecimal penaltyDeducted;
    private String feedback;
    private UserDto gradedBy;
    private Date createdAt;
    private Date updatedAt;

    public boolean isLate() {
        return Boolean.TRUE.equals(isLate);
    }

    public boolean getIsLate() {
        return Boolean.TRUE.equals(isLate);
    }

    public void setLate(boolean late) {
        this.isLate = late;
    }
}
