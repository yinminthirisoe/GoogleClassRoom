package com.spring.service;

import com.spring.dto.GradeReportResultDto;

import javax.servlet.ServletContext;
import java.io.File;

public interface ReportService {
    /**
     * Generates a comprehensive Classroom & Student Grade Report PDF with OpenPDF.
     * Physically saves the PDF file into private /WEB-INF/storage/reports/ on disk.
     */
    GradeReportResultDto generateClassroomGradeReportPdf(int classroomId, ServletContext servletContext) throws Exception;

    /**
     * Retrieves a generated report file by its filename.
     */
    File getReportFile(String fileName, ServletContext servletContext);
}
