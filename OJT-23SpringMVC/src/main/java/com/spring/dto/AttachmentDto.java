package com.spring.dto;

import com.spring.model.Attachment.FileType;
import lombok.*;

import java.io.Serializable;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AttachmentDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private UserDto uploadedBy;
    private Integer announcementId;
    private Integer classworkId;
    private Integer submissionId;
    private String fileName;
    private String fileUrl;
    private FileType fileType = FileType.PDF;
    private Date createdAt;
}
