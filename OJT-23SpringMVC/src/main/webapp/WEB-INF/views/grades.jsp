<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%-- Grades tab: included inside classroom-detail.jsp --%>

<style>
    .grades-toolbar { display:flex; justify-content:space-between; align-items:center; margin-bottom:1rem; flex-wrap:wrap; gap:.5rem; }
    .grades-table-wrap { overflow-x:auto; border-radius:14px; box-shadow:var(--card-shadow); border: 1px solid var(--border-color); background: var(--bg-card); }
    .grades-table { width:100%; border-collapse:collapse; font-size:.85rem; min-width:600px; }
    .grades-table th { background:#1E293B; color:#FFFFFF; padding:.85rem 1rem; text-align:left; white-space:nowrap; font-weight:700; letter-spacing:0.02em; }
    .grades-table th.student-col { min-width:160px; }
    .grades-table td { padding:.75rem 1rem; border-bottom:1px solid var(--border-color); vertical-align:middle; color:var(--text-main); }
    .grades-table tbody tr:hover { background:var(--primary-soft); }
    .grade-student-name { font-weight:600; color:var(--text-main); }
    .grade-student-email { font-size:.78rem; color:var(--text-muted); }
    .grade-cell { text-align:center; }
    .grade-pill { display:inline-block; border-radius:20px; padding:.25rem .75rem; font-weight:600; font-size:.82rem; }
    .grade-graded  { background:#E0F2FE; color:#0284C7; border: 1px solid rgba(2, 132, 199, 0.25); }
    .grade-turned  { background:#E0F2FE; color:#2563EB; border: 1px solid rgba(37, 99, 235, 0.25); }
    .grade-missing { background:#FEE2E2; color:#DC2626; border: 1px solid rgba(220, 38, 38, 0.25); font-style:italic; }
    .grade-late    { background:#FFFBEB; color:#D97706; border: 1px solid rgba(217, 119, 6, 0.25); }
    .avg-row td    { background:var(--surface-nested); font-weight:700; border-top:2px solid #2563EB; color:var(--text-main); }
    .category-badges { display:flex; flex-wrap:wrap; gap:.4rem; margin-bottom:1rem; }
    .cat-badge { background:var(--primary-soft); color:var(--text-accent); border:1px solid rgba(37, 99, 235, 0.25); border-radius:20px; padding:.3rem .8rem; font-size:.8rem; font-weight:600; }
    .cat-add-form { display:flex; gap:.5rem; flex-wrap:wrap; align-items:flex-end; margin-bottom:0.5rem; }
    .cat-add-form input, .cat-add-form .form-control { border-radius:8px; border:1.5px solid var(--input-border); background:var(--input-bg); color:var(--text-main); padding:.5rem .9rem; font-family:inherit; font-size:.88rem; }
    .cat-add-form input:focus, .cat-add-form .form-control:focus { border-color:#2563EB; outline:none; box-shadow:0 0 0 3px rgba(37, 99, 235, 0.15); }
    .btn-cat-add { background:linear-gradient(135deg, #2563EB, #3B82F6); color:#fff; border:none; border-radius:8px; padding:.5rem 1.2rem; font-weight:600; font-size:.88rem; cursor:pointer; box-shadow:0 2px 8px rgba(37, 99, 235, 0.25); }
    .saved-report-banner { background: linear-gradient(135deg, #E0F2FE, #EFF7F6); border-left: 5px solid #2563EB !important; border-radius: 14px; }
</style>

<div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
    <h6 class="fw-bold mb-0">
        <i class="fas fa-chart-bar me-2 text-primary"></i>
        <c:choose>
            <c:when test="${isTeacher}"><spring:message code="grades.title" text="Gradebook"/></c:when>
            <c:otherwise><spring:message code="classroom.myGradesTab" text="My Grades"/></c:otherwise>
        </c:choose>
    </h6>
    <div class="d-flex align-items-center gap-2 flex-wrap">
        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="classroom.backToClassroom" text="Back to Classroom"/>
        </a>
        <c:if test="${isTeacher}">
            <a href="${pageContext.request.contextPath}/classroom/${classroom.id}/report/preview" class="btn btn-sm btn-primary-gradient rounded-pill px-3 shadow-sm" style="font-weight:600;">
                <i class="fas fa-file-pdf me-1 text-danger"></i><spring:message code="grades.exportPdf" text="Export PDF Report"/>
            </a>
            <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/grades/save-report" method="post" class="m-0">
                <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3 shadow-sm" style="font-weight:600;">
                    <i class="fas fa-file-alt me-1"></i><spring:message code="grades.saveTxt" text="Save TXT Report"/>
                </button>
            </form>
        </c:if>
    </div>
</div>

<%-- Saved File Path Banner --%>
<c:if test="${not empty savedFilePath}">
    <div class="card border-0 shadow-sm mb-4 saved-report-banner">
        <div class="card-body p-3 p-md-4">
            <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-2">
                <div class="d-flex align-items-center gap-2">
                    <i class="fas fa-check-circle text-success fa-lg"></i>
                    <h6 class="fw-bold mb-0 text-success" style="font-size:1.05rem;"><spring:message code="grades.reportSaved" text="Grade Report Saved Successfully"/></h6>
                </div>
                <div class="d-flex gap-2">
                    <c:if test="${not empty reportViewUrl}">
                        <a href="${pageContext.request.contextPath}${reportViewUrl}" target="_blank" class="btn btn-sm btn-outline-success rounded-pill px-3 fw-semibold shadow-sm">
                            <i class="fas fa-external-link-alt me-1"></i><spring:message code="grades.viewFile" text="View File"/>
                        </a>
                    </c:if>
                    <c:if test="${not empty reportDownloadUrl}">
                        <a href="${pageContext.request.contextPath}${reportDownloadUrl}" class="btn btn-sm btn-success rounded-pill px-3 fw-semibold shadow-sm">
                            <i class="fas fa-download me-1"></i><spring:message code="report.downloadTxt" text="Download TXT"/>
                        </a>
                    </c:if>
                </div>
            </div>
            <p class="text-muted small mb-2">
                <spring:message code="grades.reportSavedDesc" text="The plain-text grade report has been generated and saved directly to the server disk. You can copy the exact file path or click View File to preview it in your browser:"/>
            </p>
            <div class="input-group">
                <span class="input-group-text bg-white border-end-0 text-muted" style="border-radius:10px 0 0 10px;">
                    <i class="fas fa-file-code"></i>
                </span>
                <input type="text" id="savedFilePathInput" class="form-control font-monospace bg-white border-start-0 border-end-0"
                       value="${savedFilePath}" readonly style="font-size:0.85rem;">
                <button class="btn btn-success d-flex align-items-center gap-1" type="button" id="copyPathBtn" onclick="copyReportPath()" style="border-radius:0 10px 10px 0; font-weight:600; font-size:0.85rem;">
                    <i class="fas fa-copy"></i>
                    <span id="copyPathText" data-copied-label="<spring:message code='common.copied' text='Copied!'/>"><spring:message code="common.copyPath" text="Copy Path"/></span>
                </button>
            </div>
        </div>
    </div>
</c:if>

<%-- Flash messages --%>
<c:if test="${not empty successMsg and empty savedFilePath}">
    <div class="alert alert-success py-2" style="border-radius:10px;">${successMsg}</div>
</c:if>
<c:if test="${not empty errorMsg}">
    <div class="alert alert-danger py-2" style="border-radius:10px;">${errorMsg}</div>
</c:if>

<%-- ── Grade Categories Management ── --%>
<c:if test="${not classroom.archived and isTeacher}">
<div class="card border-0 shadow-sm mb-4" style="border-radius:14px;">
    <div class="card-body p-4">
        <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
            <h6 class="fw-bold mb-0"><i class="fas fa-tags me-2 text-primary"></i><spring:message code="grades.categories" text="Grade Categories"/></h6>
            <div class="d-flex align-items-center gap-2">
                <small class="text-muted">
                    <spring:message code="grades.totalWeight" text="Total weight"/>:
                    <strong class="${totalWeight > 100 ? 'text-danger' : 'text-primary'}">${totalWeight}%</strong> / 100%
                </small>
                <c:choose>
                    <c:when test="${totalWeight < 100}">
                        <fmt:formatNumber value="${100 - totalWeight}" maxFractionDigits="2" var="remWeightFmt"/>
                        <span class="badge bg-light text-secondary border">
                            <spring:message code="grades.remainingWeightHint" arguments="${remWeightFmt}" text="Remaining weight available: ${remWeightFmt}%"/>
                        </span>
                    </c:when>
                    <c:otherwise>
                        <span class="badge bg-success-subtle text-success border border-success-subtle">
                            <spring:message code="grades.fullWeightHint" text="Total category weights equal 100%."/>
                        </span>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <%-- Existing categories --%>
        <spring:message code="grades.deleteCatConfirm" text="Delete category?" var="delCatConfirmMsg"/>
        <c:if test="${not empty gradeCategories}">
        <div class="category-badges mb-3">
            <c:forEach var="cat" items="${gradeCategories}">
                <span class="cat-badge d-inline-flex align-items-center gap-1">
                    <span>${cat.categoryName} (${cat.weightPercentage}%)</span>
                    <button type="button"
                            class="btn btn-link p-0 ms-1 text-primary"
                            style="font-size:.78rem;line-height:1;"
                            title="<spring:message code='grades.editCategory' text='Edit Category'/>"
                            data-id="${cat.id}"
                            data-name="${fn:escapeXml(cat.categoryName)}"
                            data-weight="${cat.weightPercentage}"
                            onclick="openEditCategoryModal(this)">
                        <i class="fas fa-pen"></i>
                    </button>
                    <form method="post" action="${pageContext.request.contextPath}/grade-category/${cat.id}/delete"
                          style="display:inline;" onsubmit="return confirm('${fn:escapeXml(delCatConfirmMsg)}')">
                        <button type="submit" style="background:none;border:none;color:var(--danger);cursor:pointer;padding:0 0 0 2px;font-size:.9rem;font-weight:700;line-height:1;">&times;</button>
                    </form>
                </span>
            </c:forEach>
        </div>
        </c:if>

        <%-- Add category form --%>
        <form method="post" action="${pageContext.request.contextPath}/classroom/${classroom.id}/grade-category/create"
              class="cat-add-form">
            <div>
                <label class="form-label mb-1" style="font-size:.8rem;"><spring:message code="grades.categoryName" text="Category Name"/></label>
                <input type="text" name="categoryName" placeholder="<spring:message code='grades.categoryPlaceholder' text='e.g. Assignments'/>" required maxlength="100"
                       style="display:block; width:200px;">
            </div>
            <div>
                <label class="form-label mb-1" style="font-size:.8rem;"><spring:message code="grades.weightPct" text="Weight %"/></label>
                <input type="number" name="weightPercentage" placeholder="<spring:message code='grades.weightPlaceholder' text='e.g. 30'/>" required min="0.01" max="100" step="0.01"
                       style="display:block; width:120px;">
            </div>
            <button type="submit" class="btn-cat-add"><i class="fas fa-plus me-1"></i><spring:message code="grades.add" text="Add"/></button>
        </form>
    </div>
</div>

<%-- Edit Grade Category Modal --%>
<div class="modal fade" id="editCategoryModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow" style="border-radius:16px;">
            <form id="editCategoryForm" method="post" action="">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold"><i class="fas fa-pen me-2 text-primary"></i><spring:message code="grades.editCategory" text="Edit Category"/></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold"><spring:message code="grades.categoryName" text="Category Name"/></label>
                        <input type="text" id="editCatName" name="categoryName" class="form-control" required maxlength="100">
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold"><spring:message code="grades.weightPct" text="Weight %"/></label>
                        <input type="number" id="editCatWeight" name="weightPercentage" class="form-control" required min="0.01" max="100" step="0.01">
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-outline-secondary rounded-pill px-3" data-bs-dismiss="modal"><spring:message code="grades.cancel" text="Cancel"/></button>
                    <button type="submit" class="btn btn-primary-gradient rounded-pill px-4"><spring:message code="grades.saveChanges" text="Save Changes"/></button>
                </div>
            </form>
        </div>
    </div>
</div>
</c:if>

<c:choose>
<c:when test="${isTeacher}">
<%-- ── Grade Calculation Flow Summary (Teacher & Owner) ── --%>
<div class="alert alert-info d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3 py-2 px-3" style="border-radius:12px; font-size:0.84rem;">
    <div>
        <i class="fas fa-calculator me-2 text-primary"></i>
        <strong>Grade Calculation Flow:</strong>
        <c:choose>
            <c:when test="${hasWeightedCategories}">
                <spring:message code="grades.weightedFormulaHint" arguments="${totalWeight}" text="Weighted categories active. Overall % is calculated dynamically by category weights."/>
            </c:when>
            <c:otherwise>
                Only <strong>POSTED</strong> classwork with points enters this Gradebook &rarr;
                <code>Overall % = (Total Graded Points &divide; Total Max Points) &times; 100%</code>.
                <span class="text-muted ms-1">(Assign Grade Categories to enable weighted calculation; total category weight must not exceed 100%.)</span>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%-- ── Grade Matrix ── --%>
<c:choose>
<c:when test="${not empty gradeableClassworks and not empty students}">
<div class="grades-table-wrap">
<table class="grades-table">
    <thead>
        <tr>
            <th class="student-col"><spring:message code="grades.student" text="Student"/></th>
            <c:forEach var="cw" items="${gradeableClassworks}">
                <th title="${cw.instructions}">
                    ${cw.title}<br>
                    <small style="font-weight:400;opacity:.85;">${cw.points} <spring:message code="dashboard.pts" text="pts"/></small>
                    <c:if test="${not empty cw.gradeCategory}">
                        <br><small style="font-weight:400;opacity:.75;">[${cw.gradeCategory.categoryName} &bull; ${cw.gradeCategory.weightPercentage}%]</small>
                    </c:if>
                </th>
            </c:forEach>
            <th>
                <spring:message code="grades.overallPct" text="Overall %"/>
                <c:if test="${hasWeightedCategories}">
                    <br><small style="font-weight:500;opacity:.85;">(<spring:message code="grades.weightedBadge" text="Weighted"/>)</small>
                </c:if>
            </th>
        </tr>
    </thead>
    <tbody>
        <c:forEach var="student" items="${students}">
            <tr>
                <td>
                    <div class="grade-student-name">${student.user.name}</div>
                    <div class="grade-student-email">${student.user.email}</div>
                </td>
                <c:set var="earnedTotal" value="0"/>
                <c:set var="maxTotal" value="0"/>
                <c:forEach var="cw" items="${gradeableClassworks}">
                    <c:set var="sub" value="${gradeMatrix[student.user.id][cw.id]}"/>
                    <c:if test="${not empty sub and (sub.status == 'GRADED' or sub.status == 'RETURNED') and not empty sub.grade}">
                        <c:set var="earnedTotal" value="${earnedTotal + sub.grade}"/>
                    </c:if>
                    <c:if test="${not empty cw.points}">
                        <c:set var="maxTotal" value="${maxTotal + cw.points}"/>
                    </c:if>
                    <td class="grade-cell">
                        <c:choose>
                            <c:when test="${not empty sub and (sub.status == 'GRADED' or (sub.status == 'RETURNED' and not empty sub.grade))}">
                                <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="text-decoration-none" title="View / Edit Grade">
                                    <c:if test="${sub.late}">
                                        <span class="grade-pill grade-late">
                                            <i class="fas fa-clock me-1" style="font-size:.7rem;"></i>
                                            ${sub.grade}/${cw.points}
                                        </span>
                                    </c:if>
                                    <c:if test="${!sub.late}">
                                        <span class="grade-pill grade-graded">${sub.grade}/${cw.points}</span>
                                    </c:if>
                                </a>
                            </c:when>
                            <c:when test="${not empty sub and sub.status == 'TURNED_IN'}">
                                <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="text-decoration-none" title="Grade Submission">
                                    <span class="grade-pill grade-turned">
                                        <i class="fas fa-clock me-1" style="font-size:.7rem;"></i><spring:message code="grades.turnedIn" text="Turned In"/>
                                    </span>
                                </a>
                            </c:when>
                            <c:when test="${not empty sub and sub.status == 'RETURNED'}">
                                <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="text-decoration-none">
                                    <span class="grade-pill grade-turned"><spring:message code="grades.returned" text="Returned"/></span>
                                </a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/classwork/${cw.id}/submissions" class="text-decoration-none" title="Open Submissions">
                                    <span class="grade-pill grade-missing"><spring:message code="grades.missing" text="Missing"/></span>
                                </a>
                            </c:otherwise>
                        </c:choose>
                    </td>
                </c:forEach>
                <td class="grade-cell">
                    <c:set var="computedOverallPct" value="${studentOverallPctMap[student.user.id]}"/>
                    <c:choose>
                        <c:when test="${not empty computedOverallPct}">
                            <span class="grade-pill grade-graded">
                                <fmt:formatNumber value="${computedOverallPct}" maxFractionDigits="1"/>%
                            </span>
                        </c:when>
                        <c:when test="${maxTotal > 0}">
                            <span class="grade-pill grade-graded">
                                <fmt:formatNumber value="${(earnedTotal / maxTotal) * 100}" maxFractionDigits="1"/>%
                            </span>
                        </c:when>
                        <c:otherwise>
                            <span class="grade-pill grade-graded">—</span>
                        </c:otherwise>
                    </c:choose>
                </td>
            </tr>
        </c:forEach>
    </tbody>
</table>
</div>
</c:when>
<c:when test="${empty gradeableClassworks}">
    <div class="stream-empty">
        <i class="fas fa-chart-bar d-block" style="font-size:3rem;opacity:.3;margin-bottom:1rem;"></i>
        <h6><spring:message code="grades.noGradedWork" text="No graded classwork yet"/></h6>
        <p class="text-muted" style="font-size:.9rem;"><spring:message code="grades.noGradedWorkDesc" text="Post assignments or quizzes with point values to see the gradebook."/></p>
    </div>
</c:when>
<c:otherwise>
    <div class="stream-empty">
        <i class="fas fa-users d-block" style="font-size:3rem;opacity:.3;margin-bottom:1rem;"></i>
        <h6><spring:message code="grades.noStudents" text="No students enrolled yet"/></h6>
        <p class="text-muted" style="font-size:.9rem;"><spring:message code="grades.noStudentsDesc" text="Students will appear here once they join the class."/></p>
    </div>
</c:otherwise>
</c:choose>
</c:when>
<c:otherwise>
    <%-- ── Student Personal Grades & Feedback View (Strictly Self-Only) ── --%>
    <div class="card border-0 shadow-sm mb-3" style="border-radius:14px;">
        <div class="card-body p-3 p-md-4 d-flex justify-content-between align-items-center flex-wrap gap-3">
            <div>
                <h6 class="fw-bold mb-1">
                    <i class="fas fa-award text-primary me-2"></i><spring:message code="grades.myOverallTitle" text="My Overall Grade"/>
                </h6>
                <p class="text-muted small mb-0">
                    <c:choose>
                        <c:when test="${not empty myGradeSummary and myGradeSummary.weightedApplied}">
                            <spring:message code="grades.studentWeightedNote" text="Calculated using weighted grade categories."/>
                        </c:when>
                        <c:otherwise>
                            <spring:message code="grades.studentPointsNote" text="Based on your graded assignments and quizzes."/>
                        </c:otherwise>
                    </c:choose>
                </p>
            </div>
            <div class="text-end">
                <c:choose>
                    <c:when test="${not empty myGradeSummary and myGradeSummary.hasGradeableWork and not empty myGradeSummary.finalPercentage}">
                        <span class="badge bg-primary-subtle text-primary border border-primary-subtle px-3 py-2 fs-5 rounded-pill">
                            <fmt:formatNumber value="${myGradeSummary.finalPercentage}" maxFractionDigits="1"/>%
                        </span>
                        <c:if test="${not empty myGradeSummary.totalMaxPoints and myGradeSummary.totalMaxPoints > 0}">
                            <div class="small text-muted mt-1">
                                <fmt:formatNumber value="${myGradeSummary.totalEarnedPoints}" maxFractionDigits="1"/> /
                                <fmt:formatNumber value="${myGradeSummary.totalMaxPoints}" maxFractionDigits="1"/> <spring:message code="dashboard.pts" text="pts"/>
                            </div>
                        </c:if>
                    </c:when>
                    <c:otherwise>
                        <span class="badge bg-light text-secondary border px-3 py-2 rounded-pill">&mdash;</span>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <c:choose>
        <c:when test="${not empty gradeableClassworks}">
            <div class="grades-table-wrap">
                <table class="grades-table">
                    <thead>
                        <tr>
                            <th><spring:message code="classwork.title" text="Assignment / Classwork"/></th>
                            <th><spring:message code="grades.categories" text="Category"/></th>
                            <th class="text-center"><spring:message code="grades.status" text="Status"/></th>
                            <th class="text-center"><spring:message code="grades.myScore" text="My Score"/></th>
                            <th><spring:message code="grades.studentFeedback" text="Feedback"/></th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="cw" items="${gradeableClassworks}">
                            <c:set var="mySub" value="${myGradeMatrix[cw.id]}"/>
                            <tr>
                                <td>
                                    <a href="${pageContext.request.contextPath}/classwork/${cw.id}" class="fw-semibold text-decoration-none">
                                        ${cw.title}
                                    </a>
                                    <div class="small text-muted">${cw.points} <spring:message code="dashboard.pts" text="pts"/></div>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty cw.gradeCategory}">
                                            <span class="cat-badge">${cw.gradeCategory.categoryName} (${cw.gradeCategory.weightPercentage}%)</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted small">&mdash;</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="grade-cell">
                                    <c:choose>
                                        <c:when test="${not empty mySub and mySub.status == 'GRADED'}">
                                            <span class="grade-pill ${mySub.late ? 'grade-late' : 'grade-graded'}">
                                                <spring:message code="submission.status.GRADED" text="Graded"/>
                                            </span>
                                        </c:when>
                                        <c:when test="${not empty mySub and mySub.status == 'TURNED_IN'}">
                                            <span class="grade-pill grade-turned">
                                                <spring:message code="grades.turnedIn" text="Turned In"/>
                                            </span>
                                        </c:when>
                                        <c:when test="${not empty mySub and mySub.status == 'RETURNED'}">
                                            <span class="grade-pill grade-turned">
                                                <spring:message code="grades.returned" text="Returned"/>
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="grade-pill grade-missing">
                                                <spring:message code="grades.missing" text="Missing"/>
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="grade-cell fw-semibold">
                                    <c:choose>
                                        <c:when test="${not empty mySub and not empty mySub.grade}">
                                            ${mySub.grade} / ${cw.points}
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted">&mdash;</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty mySub and not empty mySub.feedback}">
                                            <span>${mySub.feedback}</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted small"><spring:message code="grades.noFeedback" text="No feedback yet"/></span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:when>
        <c:otherwise>
            <div class="stream-empty">
                <i class="fas fa-chart-bar d-block" style="font-size:3rem;opacity:.3;margin-bottom:1rem;"></i>
                <h6><spring:message code="grades.noGradedWork" text="No graded classwork yet"/></h6>
                <p class="text-muted" style="font-size:.9rem;"><spring:message code="grades.noGradedWorkStudentDesc" text="Graded assignments and quizzes will appear here once posted."/></p>
            </div>
        </c:otherwise>
    </c:choose>
</c:otherwise>
</c:choose>

<script>
    function openEditCategoryModal(btn) {
        var id = btn.getAttribute('data-id');
        var name = btn.getAttribute('data-name') || '';
        var weight = btn.getAttribute('data-weight') || '';
        var form = document.getElementById('editCategoryForm');
        if (form) {
            form.action = '${pageContext.request.contextPath}/grade-category/' + id + '/update';
        }
        var nameInput = document.getElementById('editCatName');
        var weightInput = document.getElementById('editCatWeight');
        if (nameInput) nameInput.value = name;
        if (weightInput) weightInput.value = weight;
        var modalEl = document.getElementById('editCategoryModal');
        if (modalEl && window.bootstrap) {
            new bootstrap.Modal(modalEl).show();
        }
    }
    function copyReportPath() {
        var input = document.getElementById('savedFilePathInput');
        if (!input) return;
        if (navigator.clipboard) {
            navigator.clipboard.writeText(input.value).then(function() {
                showCopiedFeedback();
            }).catch(function() {
                fallbackCopy(input);
            });
        } else {
            fallbackCopy(input);
        }
    }
    function fallbackCopy(input) {
        input.select();
        document.execCommand('copy');
        showCopiedFeedback();
    }
    function showCopiedFeedback() {
        var btnText = document.getElementById('copyPathText');
        if (btnText) {
            var old = btnText.innerText;
            btnText.innerText = btnText.getAttribute('data-copied-label') || 'Copied!';
            setTimeout(function() { btnText.innerText = old; }, 2000);
        }
    }
</script>
