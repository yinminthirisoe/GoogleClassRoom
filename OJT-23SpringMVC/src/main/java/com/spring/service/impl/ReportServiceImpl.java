package com.spring.service.impl;

import com.lowagie.text.*;
import com.lowagie.text.pdf.*;
import com.spring.dto.ClassMemberDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.ClassworkDto;
import com.spring.dto.GradeCategoryDto;
import com.spring.dto.GradeReportResultDto;
import com.spring.dto.StudentGradeSummaryDto;
import com.spring.dto.SubmissionDto;
import com.spring.model.ClassMember;
import com.spring.model.Submission;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.GradeCalculationService;
import com.spring.service.GradeCategoryService;
import com.spring.service.ReportService;
import com.spring.service.SubmissionService;
import com.spring.util.StorageHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.servlet.ServletContext;
import java.awt.Color;
import java.io.File;
import java.io.FileOutputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.List;
import java.util.stream.Collectors;

@Service
@Transactional
public class ReportServiceImpl implements ReportService {

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private GradeCategoryService gradeCategoryService;

    @Autowired
    private GradeCalculationService gradeCalculationService;

    @Autowired
    private SubmissionService submissionService;

    // Palette Colors
    private static final Color PRIMARY_COLOR = new Color(108, 92, 231);      // #6c5ce7
    private static final Color PRIMARY_LIGHT = new Color(243, 240, 255);     // Light tint
    private static final Color TEXT_DARK     = new Color(45, 52, 54);        // #2d3436
    private static final Color TEXT_MUTED    = new Color(99, 110, 114);      // #636e72
    private static final Color BORDER_COLOR  = new Color(223, 230, 233);     // #dfe6e9
    private static final Color ROW_ALT_COLOR = new Color(250, 250, 253);     // Alternating row
    private static final Color SUCCESS_COLOR = new Color(0, 184, 148);       // Green
    private static final Color WARNING_COLOR = new Color(225, 112, 85);      // Red/Coral

    @Override
    @Transactional
    public GradeReportResultDto generateClassroomGradeReportPdf(int classroomId, ServletContext servletContext) throws Exception {
        ClassroomDto classroom = classroomService.getClassroomById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found for ID: " + classroomId);
        }

        List<ClassMemberDto> members = classMemberService.getMembersByClassroom(classroomId);
        List<ClassMemberDto> students = (members != null) ? members.stream()
                .filter(m -> m.getRole() == ClassMember.Role.STUDENT)
                .collect(Collectors.toList()) : new ArrayList<>();

        List<ClassworkDto> gradeableClassworks = gradeCalculationService.getGradeableClassworks(classroomId);
        List<GradeCategoryDto> gradeCategories = gradeCategoryService.getGradeCategoriesByClassroom(classroomId);
        boolean hasCategories = gradeCategories != null && !gradeCategories.isEmpty();

        // Generate clean unique filename: classroom_report_{classroomId}_{timestamp}.pdf
        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        String generatedDateStr = new SimpleDateFormat("MMM dd, yyyy HH:mm:ss").format(new Date());
        String fileName = "classroom_report_" + classroomId + "_" + timestamp + ".pdf";

        // Resolve private target directory under /WEB-INF/storage/reports/
        File runtimeDir = StorageHelper.resolveWriteDir(servletContext, StorageHelper.DIR_REPORTS);
        File targetPdfFile = new File(runtimeDir, fileName);

        BaseFont unicodeBase = resolveUnicodeBaseFont();
        Font titleFont = createFont(unicodeBase, 18, Font.BOLD, PRIMARY_COLOR, FontFactory.HELVETICA_BOLD);
        Font subTitleFont = createFont(unicodeBase, 10, Font.NORMAL, TEXT_MUTED, FontFactory.HELVETICA);
        Font boldInfoFont = createFont(unicodeBase, 9.5f, Font.BOLD, TEXT_DARK, FontFactory.HELVETICA_BOLD);
        Font weightInfoFont = createFont(unicodeBase, 8.5f, Font.BOLD, PRIMARY_COLOR, FontFactory.HELVETICA_BOLD);
        Font codeFont = FontFactory.getFont(FontFactory.COURIER_BOLD, 11, PRIMARY_COLOR);
        Font smallMutedFont = createFont(unicodeBase, 8.5f, Font.NORMAL, TEXT_MUTED, FontFactory.HELVETICA);
        Font smallBoldDarkFont = createFont(unicodeBase, 8.5f, Font.BOLD, TEXT_DARK, FontFactory.HELVETICA_BOLD);
        Font thFont = createFont(unicodeBase, 8.5f, Font.BOLD, Color.WHITE, FontFactory.HELVETICA_BOLD);
        Font tdFont = createFont(unicodeBase, 8f, Font.NORMAL, TEXT_DARK, FontFactory.HELVETICA);
        Font tdBoldFont = createFont(unicodeBase, 8f, Font.BOLD, TEXT_DARK, FontFactory.HELVETICA_BOLD);
        Font tdSuccessFont = createFont(unicodeBase, 8f, Font.BOLD, SUCCESS_COLOR, FontFactory.HELVETICA_BOLD);
        Font tdMutedFont = createFont(unicodeBase, 7.5f, Font.ITALIC, TEXT_MUTED, FontFactory.HELVETICA_OBLIQUE);

        Document document = new Document(PageSize.A4.rotate(), 28, 28, 30, 30);
        try (FileOutputStream fos = new FileOutputStream(targetPdfFile)) {
            PdfWriter.getInstance(document, fos);
            document.open();

            // 1. Header Banner Box
            PdfPTable headerTable = new PdfPTable(2);
            headerTable.setWidthPercentage(100);
            headerTable.setWidths(new float[]{65f, 35f});
            headerTable.setSpacingAfter(14f);

            PdfPCell leftHeaderCell = new PdfPCell();
            leftHeaderCell.setBorder(Rectangle.NO_BORDER);
            leftHeaderCell.setPadding(4f);

            Paragraph titlePara = new Paragraph("GOOGLE CLASSROOM - GRADE REPORT", titleFont);
            titlePara.setSpacingAfter(4f);
            leftHeaderCell.addElement(titlePara);

            String classDetails = (classroom.getClassName() != null ? classroom.getClassName() : "Classroom")
                    + (classroom.getSection() != null && !classroom.getSection().trim().isEmpty() ? "  •  Section: " + classroom.getSection() : "")
                    + (classroom.getSubject() != null && !classroom.getSubject().trim().isEmpty() ? "  •  Subject: " + classroom.getSubject() : "");
            Paragraph classPara = new Paragraph(classDetails, subTitleFont);
            classPara.setSpacingAfter(2f);
            leftHeaderCell.addElement(classPara);

            String teacherName = classroom.getOwner() != null ? classroom.getOwner().getName() : "N/A";
            Paragraph teacherPara = new Paragraph("Teacher / Instructor: " + teacherName, boldInfoFont);
            leftHeaderCell.addElement(teacherPara);

            if (hasCategories) {
                StringBuilder weightSummary = new StringBuilder("Weighted Categories: ");
                BigDecimal totalConfiguredWeight = BigDecimal.ZERO;
                for (int i = 0; i < gradeCategories.size(); i++) {
                    GradeCategoryDto gc = gradeCategories.get(i);
                    if (i > 0) weightSummary.append(" | ");
                    weightSummary.append(gc.getCategoryName()).append(" (").append(gc.getWeightPercentage()).append("%)");
                    if (gc.getWeightPercentage() != null) {
                        totalConfiguredWeight = totalConfiguredWeight.add(gc.getWeightPercentage());
                    }
                }
                weightSummary.append(" [Total: ").append(totalConfiguredWeight.stripTrailingZeros().toPlainString()).append("%]");
                Paragraph weightPara = new Paragraph(weightSummary.toString(), weightInfoFont);
                weightPara.setSpacingBefore(3f);
                leftHeaderCell.addElement(weightPara);
            }

            headerTable.addCell(leftHeaderCell);

            // Right Header: Class Code & Metadata Badge
            PdfPCell rightHeaderCell = new PdfPCell();
            rightHeaderCell.setBorder(Rectangle.BOX);
            rightHeaderCell.setBorderColor(PRIMARY_COLOR);
            rightHeaderCell.setBorderWidth(1.2f);
            rightHeaderCell.setBackgroundColor(PRIMARY_LIGHT);
            rightHeaderCell.setPadding(8f);
            rightHeaderCell.setHorizontalAlignment(Element.ALIGN_RIGHT);

            Paragraph codePara = new Paragraph("CLASS CODE: " + (classroom.getClassCode() != null ? classroom.getClassCode() : "N/A"), codeFont);
            codePara.setAlignment(Element.ALIGN_RIGHT);
            codePara.setSpacingAfter(3f);
            rightHeaderCell.addElement(codePara);

            Paragraph datePara = new Paragraph("Generated: " + generatedDateStr, smallMutedFont);
            datePara.setAlignment(Element.ALIGN_RIGHT);
            rightHeaderCell.addElement(datePara);

            Paragraph countPara = new Paragraph(String.format("Students: %d  |  Graded Assignments: %d", students.size(), gradeableClassworks.size()), smallBoldDarkFont);
            countPara.setAlignment(Element.ALIGN_RIGHT);
            rightHeaderCell.addElement(countPara);

            headerTable.addCell(rightHeaderCell);
            document.add(headerTable);

            // 2. Student Grade Matrix Table
            int baseCols = 4; // Student Name, Email, Total Earned, Overall / Weighted %
            int cwCols = gradeableClassworks.size();
            int totalCols = baseCols + cwCols;

            PdfPTable matrixTable = new PdfPTable(totalCols);
            matrixTable.setWidthPercentage(100);
            matrixTable.setSpacingBefore(4f);
            matrixTable.setSpacingAfter(14f);

            float[] colWidths = new float[totalCols];
            colWidths[0] = 18f;
            colWidths[1] = 18f;
            float remainingWidth = 44f;
            float cwWidth = cwCols > 0 ? (remainingWidth / cwCols) : 0f;
            for (int i = 0; i < cwCols; i++) {
                colWidths[2 + i] = Math.max(9f, cwWidth);
            }
            colWidths[totalCols - 2] = 10f;
            colWidths[totalCols - 1] = 10f;
            matrixTable.setWidths(colWidths);

            addHeaderCell(matrixTable, "Student Name", thFont, Element.ALIGN_LEFT);
            addHeaderCell(matrixTable, "Email Address", thFont, Element.ALIGN_LEFT);
            for (ClassworkDto cw : gradeableClassworks) {
                String cwHeader = (cw.getTitle() != null ? cw.getTitle() : "Classwork") + "\n(" + cw.getPoints() + " pts)";
                if (cw.getGradeCategory() != null) {
                    cwHeader += "\n[" + cw.getGradeCategory().getCategoryName() + " " + cw.getGradeCategory().getWeightPercentage() + "%]";
                }
                addHeaderCell(matrixTable, cwHeader, thFont, Element.ALIGN_CENTER);
            }
            addHeaderCell(matrixTable, "Total Earned", thFont, Element.ALIGN_CENTER);
            addHeaderCell(matrixTable, hasCategories ? "Weighted %" : "Overall %", thFont, Element.ALIGN_CENTER);

            double classTotalPercentSum = 0.0;
            int studentsEvaluated = 0;
            Map<Integer, Map<Integer, SubmissionDto>> allStudentSubs = new LinkedHashMap<>();

            if (students.isEmpty()) {
                PdfPCell emptyCell = new PdfPCell(new Phrase("No enrolled students in this classroom.", tdFont));
                emptyCell.setColspan(totalCols);
                emptyCell.setPadding(10f);
                emptyCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                emptyCell.setBorderColor(BORDER_COLOR);
                matrixTable.addCell(emptyCell);
            } else {
                int rowIndex = 0;
                for (ClassMemberDto student : students) {
                    Color rowBg = (rowIndex % 2 == 0) ? Color.WHITE : ROW_ALT_COLOR;
                    rowIndex++;

                    String sName = (student.getUser() != null && student.getUser().getName() != null)
                            ? student.getUser().getName() : "Unknown";
                    String sEmail = (student.getUser() != null && student.getUser().getEmail() != null)
                            ? student.getUser().getEmail() : "N/A";

                    addDataCell(matrixTable, sName, tdBoldFont, Element.ALIGN_LEFT, rowBg);
                    addDataCell(matrixTable, sEmail, tdFont, Element.ALIGN_LEFT, rowBg);

                    Map<Integer, SubmissionDto> studentSubMap = new HashMap<>();
                    int studentUserId = student.getUser() != null ? student.getUser().getId() : 0;

                    for (ClassworkDto cw : gradeableClassworks) {
                        double pts = (cw.getPoints() != null) ? cw.getPoints().doubleValue() : 0.0;

                        SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(studentUserId, cw.getId());
                        if (sub != null) {
                            studentSubMap.put(cw.getId(), sub);
                        }

                        if (sub != null
                                && (sub.getStatus() == Submission.Status.GRADED || sub.getStatus() == Submission.Status.RETURNED)
                                && sub.getGrade() != null) {
                            String scoreText = sub.getGrade() + " / " + (int) pts;
                            if (sub.getPenaltyDeducted() != null && sub.getPenaltyDeducted().compareTo(BigDecimal.ZERO) > 0) {
                                scoreText += "\n(-" + sub.getPenaltyDeducted() + " late)";
                            }
                            addDataCell(matrixTable, scoreText, tdSuccessFont, Element.ALIGN_CENTER, rowBg);
                        } else if (sub != null && sub.getStatus() == Submission.Status.TURNED_IN) {
                            addDataCell(matrixTable, "Turned In", tdFont, Element.ALIGN_CENTER, rowBg);
                        } else {
                            addDataCell(matrixTable, "Missing", tdMutedFont, Element.ALIGN_CENTER, rowBg);
                        }
                    }

                    allStudentSubs.put(studentUserId, studentSubMap);

                    StudentGradeSummaryDto gradeSummary = gradeCalculationService.calculateStudentGrade(
                            gradeCategories, gradeableClassworks, studentSubMap);
                    double studentEarned = gradeSummary.getTotalEarnedPoints() != null
                            ? gradeSummary.getTotalEarnedPoints().doubleValue() : 0.0;
                    double studentMax = gradeSummary.getTotalMaxPoints() != null
                            ? gradeSummary.getTotalMaxPoints().doubleValue() : 0.0;

                    String totalPointsStr = String.format(Locale.US, "%.1f / %.1f", studentEarned, studentMax);
                    addDataCell(matrixTable, totalPointsStr, tdBoldFont, Element.ALIGN_CENTER, rowBg);

                    String percentStr = "—";
                    if (gradeSummary.isHasGradeableWork() && gradeSummary.getFinalPercentage() != null) {
                        double pct = gradeSummary.getFinalPercentage().doubleValue();
                        percentStr = String.format(Locale.US, "%.1f%%", pct);
                        classTotalPercentSum += pct;
                        studentsEvaluated++;
                    }
                    addDataCell(matrixTable, percentStr, tdBoldFont, Element.ALIGN_CENTER, rowBg);
                }
            }

            document.add(matrixTable);

            // 2b. Per-Category Weight Breakdown Table (when Grade Categories are configured)
            if (hasCategories && !students.isEmpty()) {
                Paragraph catHeading = new Paragraph("GRADE CATEGORY BREAKDOWN (%)", boldInfoFont);
                catHeading.setSpacingAfter(6f);
                document.add(catHeading);

                int catCols = 2 + gradeCategories.size();
                PdfPTable catTable = new PdfPTable(catCols);
                catTable.setWidthPercentage(100);
                catTable.setSpacingAfter(14f);

                float[] catWidths = new float[catCols];
                catWidths[0] = 22f;
                float eachCatW = 64f / gradeCategories.size();
                for (int i = 0; i < gradeCategories.size(); i++) {
                    catWidths[1 + i] = Math.max(12f, eachCatW);
                }
                catWidths[catCols - 1] = 14f;
                catTable.setWidths(catWidths);

                addHeaderCell(catTable, "Student Name", thFont, Element.ALIGN_LEFT);
                for (GradeCategoryDto gc : gradeCategories) {
                    addHeaderCell(catTable, gc.getCategoryName() + "\n(" + gc.getWeightPercentage() + "% Weight)", thFont, Element.ALIGN_CENTER);
                }
                addHeaderCell(catTable, "Final Weighted %", thFont, Element.ALIGN_CENTER);

                int rIdx = 0;
                for (ClassMemberDto student : students) {
                    Color rowBg = (rIdx % 2 == 0) ? Color.WHITE : ROW_ALT_COLOR;
                    rIdx++;
                    int studentUserId = student.getUser() != null ? student.getUser().getId() : 0;
                    String sName = (student.getUser() != null && student.getUser().getName() != null)
                            ? student.getUser().getName() : "Unknown";
                    Map<Integer, SubmissionDto> studentSubMap = allStudentSubs.getOrDefault(studentUserId, Collections.emptyMap());

                    addDataCell(catTable, sName, tdBoldFont, Element.ALIGN_LEFT, rowBg);
                    for (GradeCategoryDto gc : gradeCategories) {
                        BigDecimal cEarned = BigDecimal.ZERO;
                        BigDecimal cMax = BigDecimal.ZERO;
                        for (ClassworkDto cw : gradeableClassworks) {
                            if (cw.getGradeCategory() != null && gc.getId() != null && gc.getId().equals(cw.getGradeCategory().getId())) {
                                BigDecimal pts = cw.getPoints() != null ? cw.getPoints() : BigDecimal.ZERO;
                                cMax = cMax.add(pts);
                                SubmissionDto sub = studentSubMap.get(cw.getId());
                                if (sub != null
                                        && (sub.getStatus() == Submission.Status.GRADED || sub.getStatus() == Submission.Status.RETURNED)
                                        && sub.getGrade() != null) {
                                    cEarned = cEarned.add(sub.getGrade());
                                }
                            }
                        }
                        if (cMax.compareTo(BigDecimal.ZERO) > 0) {
                            BigDecimal catPct = cEarned.multiply(new BigDecimal("100"))
                                    .divide(cMax, 1, RoundingMode.HALF_UP);
                            String cellText = String.format(Locale.US, "%.1f%% (%s/%s)",
                                    catPct.doubleValue(),
                                    cEarned.stripTrailingZeros().toPlainString(),
                                    cMax.stripTrailingZeros().toPlainString());
                            addDataCell(catTable, cellText, tdFont, Element.ALIGN_CENTER, rowBg);
                        } else {
                            addDataCell(catTable, "No work", tdMutedFont, Element.ALIGN_CENTER, rowBg);
                        }
                    }
                    StudentGradeSummaryDto summary = gradeCalculationService.calculateStudentGrade(
                            gradeCategories, gradeableClassworks, studentSubMap);
                    String finalStr = (summary.isHasGradeableWork() && summary.getFinalPercentage() != null)
                            ? String.format(Locale.US, "%.1f%%", summary.getFinalPercentage().doubleValue())
                            : "—";
                    addDataCell(catTable, finalStr, tdSuccessFont, Element.ALIGN_CENTER, rowBg);
                }
                document.add(catTable);
            }

            // 3. Summary & Footer Statistics
            double classAvg = studentsEvaluated > 0 ? (classTotalPercentSum / studentsEvaluated) : 0.0;
            PdfPTable summaryTable = new PdfPTable(3);
            summaryTable.setWidthPercentage(100);
            summaryTable.setWidths(new float[]{35f, 35f, 30f});
            summaryTable.setSpacingBefore(6f);

            PdfPCell statsCell1 = new PdfPCell(new Paragraph("Class Average: " + String.format(Locale.US, "%.1f%%", classAvg),
                    createFont(unicodeBase, 10, Font.BOLD, PRIMARY_COLOR, FontFactory.HELVETICA_BOLD)));
            statsCell1.setPadding(8f);
            statsCell1.setBorderColor(BORDER_COLOR);
            statsCell1.setBackgroundColor(PRIMARY_LIGHT);
            summaryTable.addCell(statsCell1);

            PdfPCell statsCell2 = new PdfPCell(new Paragraph("Total Graded Students: " + studentsEvaluated + " / " + students.size(),
                    smallBoldDarkFont));
            statsCell2.setPadding(8f);
            statsCell2.setBorderColor(BORDER_COLOR);
            statsCell2.setBackgroundColor(PRIMARY_LIGHT);
            summaryTable.addCell(statsCell2);

            PdfPCell statsCell3 = new PdfPCell(new Paragraph("Instructor Verification: ____________________", smallMutedFont));
            statsCell3.setPadding(8f);
            statsCell3.setBorderColor(BORDER_COLOR);
            statsCell3.setBackgroundColor(PRIMARY_LIGHT);
            statsCell3.setHorizontalAlignment(Element.ALIGN_RIGHT);
            summaryTable.addCell(statsCell3);

            document.add(summaryTable);

            Paragraph footerPara = new Paragraph("Generated by Google Classroom Management System  •  Confidential Academic Record  •  " + generatedDateStr,
                    createFont(unicodeBase, 7.5f, Font.NORMAL, TEXT_MUTED, FontFactory.HELVETICA));
            footerPara.setAlignment(Element.ALIGN_CENTER);
            footerPara.setSpacingBefore(12f);
            document.add(footerPara);

            document.close();
        } finally {
            if (document.isOpen()) {
                try {
                    document.close();
                } catch (Exception ignored) {
                }
            }
        }

        // Mirror into workspace WEB-INF/storage/reports (still non-web-exposed)
        StorageHelper.mirrorToDevStorage(targetPdfFile, StorageHelper.DIR_REPORTS, fileName);

        long fileSizeBytes = targetPdfFile.length();
        String serverFilePath = targetPdfFile.getAbsolutePath();
        String downloadUrl = "/classroom/" + classroomId + "/report/download/" + fileName;
        String viewUrl = "/classroom/" + classroomId + "/report/view/" + fileName;

        return new GradeReportResultDto(
                targetPdfFile,
                fileName,
                serverFilePath,
                downloadUrl,
                viewUrl,
                classroom,
                students.size(),
                gradeableClassworks.size(),
                generatedDateStr,
                fileSizeBytes
        );
    }

    private BaseFont resolveUnicodeBaseFont() {
        String[] candidates = new String[]{
                "C:\\Windows\\Fonts\\mmrtext.ttf",
                "C:\\Windows\\Fonts\\segoeui.ttf",
                "C:\\Windows\\Fonts\\arialuni.ttf",
                "C:\\Windows\\Fonts\\tahoma.ttf",
                "C:\\Windows\\Fonts\\arial.ttf",
                "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
        };
        for (String path : candidates) {
            try {
                File f = new File(path);
                if (f.exists() && f.isFile()) {
                    return BaseFont.createFont(f.getAbsolutePath(), BaseFont.IDENTITY_H, BaseFont.EMBEDDED);
                }
            } catch (Exception ignored) {
            }
        }
        return null;
    }

    private Font createFont(BaseFont unicodeBase, float size, int style, Color color, String fallbackName) {
        if (unicodeBase != null) {
            return new Font(unicodeBase, size, style, color);
        }
        return FontFactory.getFont(fallbackName, size, color);
    }

    @Override
    public File getReportFile(String fileName, ServletContext servletContext) {
        return StorageHelper.resolveExistingFile(servletContext, StorageHelper.DIR_REPORTS, fileName);
    }

    private void addHeaderCell(PdfPTable table, String text, Font font, int alignment) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBackgroundColor(PRIMARY_COLOR);
        cell.setHorizontalAlignment(alignment);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        cell.setPadding(6f);
        cell.setBorderColor(new Color(90, 75, 200));
        table.addCell(cell);
    }

    private void addDataCell(PdfPTable table, String text, Font font, int alignment, Color bgColor) {
        PdfPCell cell = new PdfPCell(new Phrase(text != null ? text : "", font));
        cell.setBackgroundColor(bgColor);
        cell.setHorizontalAlignment(alignment);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        cell.setPadding(5f);
        cell.setBorderColor(BORDER_COLOR);
        table.addCell(cell);
    }
}
