package com.spring.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.File;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class GradeReportResultDto {
    private File reportFile;
    private String fileName;
    private String serverFilePath;
    private String downloadUrl;
    private String viewUrl;
    private ClassroomDto classroom;
    private int totalStudents;
    private int totalAssignments;
    private String generatedDateStr;
    private long fileSizeBytes;
}
