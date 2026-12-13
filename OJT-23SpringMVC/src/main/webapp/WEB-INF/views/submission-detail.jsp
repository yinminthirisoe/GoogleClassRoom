<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="submissions.gradePageTitle" text="Grade Submission"/>: ${submission.student.name} – <spring:message code="app.name" text="Google Classroom"/></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <script>
        (function(){
            var t = localStorage.getItem('gc_theme') || document.documentElement.getAttribute('data-theme') || 'light';
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<c:set var="isStudentOwner" value="${sessionScope.loggedUser.id == submission.student.id}"/>
<c:set var="backDest" value="${isStudentOwner ? '/classwork/'.concat(submission.classwork.id) : '/classwork/'.concat(submission.classwork.id).concat('/submissions')}"/>

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="${backDest}"/>
    <jsp:param name="backTitle" value="Back"/>
    <jsp:param name="pageTitle" value="${submission.classwork.title}"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="classes"/>
</jsp:include>

<!-- MAIN CONTAINER -->
<div class="main-content">
<div class="mx-auto" style="max-width: 950px;">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div class="breadcrumbs-bar mb-0">
            <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <a href="${pageContext.request.contextPath}/classwork/${submission.classwork.id}"><c:out value="${submission.classwork.title}"/></a>
            <c:if test="${!isStudentOwner}">
                <i class="fas fa-chevron-right crumb-sep"></i>
                <a href="${pageContext.request.contextPath}/classwork/${submission.classwork.id}/submissions"><spring:message code="submissions.title" text="Submissions"/></a>
            </c:if>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <span class="crumb-current"><c:out value="${submission.student.name}"/></span>
        </div>
        <a href="${pageContext.request.contextPath}${backDest}" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><c:choose><c:when test="${isStudentOwner}"><spring:message code="submissions.backToAssignment" text="Back to Assignment"/></c:when><c:otherwise><spring:message code="submissions.backToSubmissions" text="Back to Submissions"/></c:otherwise></c:choose>
        </a>
    </div>
    <c:if test="${not empty successMsg}">
        <div class="alert alert-success alert-dismissible fade show mb-3" style="border-radius:12px;">
            <i class="fas fa-check-circle me-2"></i>${successMsg}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger alert-dismissible fade show mb-3" style="border-radius:12px;">
            <i class="fas fa-exclamation-circle me-2"></i>${errorMsg}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <div class="card border-0 shadow-sm" style="border-radius:20px;">
        <div class="card-body p-4 p-md-5">
            <!-- Student Header -->
            <div class="d-flex align-items-center justify-content-between pb-4 border-bottom mb-4 flex-wrap gap-2">
                <div class="d-flex align-items-center gap-3">
                    <div class="user-avatar" style="width:54px; height:54px; font-size:1.25rem; background:linear-gradient(135deg, #2563EB, #3B82F6);">
                        ${submission.student.name.substring(0,1).toUpperCase()}
                    </div>
                    <div>
                        <h5 class="fw-bold mb-0 text-dark">${submission.student.name}</h5>
                        <div class="text-muted small">${submission.student.email}</div>
                        <div class="text-muted small">
                            <c:choose>
                                <c:when test="${not empty submission.turnedInAt}">
                                    <spring:message code="submissions.turnedInLabel" text="Turned in:"/> <fmt:formatDate value="${submission.turnedInAt}" pattern="MMM dd, yyyy, hh:mm a"/>
                                </c:when>
                                <c:when test="${not empty submission.lastTurnedInAt}">
                                    <spring:message code="submissions.lastTurnedInLabel" text="Last turned in:"/> <fmt:formatDate value="${submission.lastTurnedInAt}" pattern="MMM dd, yyyy, hh:mm a"/>
                                    <c:if test="${not empty submission.unsubmittedAt}">
                                        &bull; <spring:message code="submissions.unsubmittedLabel" text="Unsubmitted:"/> <fmt:formatDate value="${submission.unsubmittedAt}" pattern="MMM dd, yyyy, hh:mm a"/>
                                    </c:if>
                                </c:when>
                                <c:otherwise><spring:message code="submissions.notTurnedInYet" text="Not turned in yet"/></c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="status-badge status-${submission.status.toString().toLowerCase()} px-3 py-2" style="font-size:0.85rem;">
                        <spring:message code="classwork.status.${submission.status}" text="${submission.status}"/>
                    </span>
                    <c:if test="${submission.late}">
                        <span class="badge bg-danger-subtle text-danger rounded-pill px-3 py-2"><spring:message code="submissions.lateBadge" text="Late"/></span>
                    </c:if>
                </div>
            </div>

            <div class="row g-4">
                <!-- Left: Submission Content -->
                <div class="col-md-7">
                    <h6 class="fw-bold text-muted text-uppercase mb-3" style="font-size:0.8rem; letter-spacing:0.5px;"><spring:message code="submissions.assignmentDetails" text="Assignment Details"/></h6>
                    <div class="p-3 bg-light rounded-3 mb-4">
                        <div class="fw-semibold text-dark">${submission.classwork.title}</div>
                        <div class="text-muted small mt-1">${submission.classwork.instructions}</div>
                        <div class="d-flex flex-wrap gap-3 mt-2 pt-2 border-top small text-muted">
                            <c:if test="${not empty submission.classwork.dueDate}">
                                <span><i class="fas fa-calendar-alt me-1 text-primary"></i><spring:message code="submissions.dueDateLabel" text="Due Date:"/> <fmt:formatDate value="${submission.classwork.dueDate}" pattern="MMM dd, yyyy hh:mm a"/></span>
                            </c:if>
                            <c:if test="${not empty submission.classwork.cutoffDateAsDate}">
                                <span><i class="fas fa-ban me-1 text-danger"></i><spring:message code="submissions.cutoffDateLabel" text="Cutoff Date:"/> <fmt:formatDate value="${submission.classwork.cutoffDateAsDate}" pattern="MMM dd, yyyy hh:mm a"/></span>
                            </c:if>
                            <c:if test="${not empty penaltyPerDay and penaltyPerDay > 0}">
                                <span class="text-warning fw-semibold"><i class="fas fa-percentage me-1"></i><spring:message code="submissions.penaltyPerDayLabel" text="Penalty Rate"/>: ${penaltyPerDay}% / day</span>
                            </c:if>
                        </div>
                    </div>

                    <h6 class="fw-bold text-muted text-uppercase mb-3" style="font-size:0.8rem; letter-spacing:0.5px;"><spring:message code="submissions.studentAnswer" text="Student Answer"/></h6>
                    <c:choose>
                        <c:when test="${not empty submission.answerText}">
                            <div class="p-3 border rounded-3 bg-white mb-4" style="min-height: 100px; white-space: pre-wrap; line-height:1.6;">${submission.answerText}</div>
                        </c:when>
                        <c:otherwise>
                            <div class="p-3 border rounded-3 bg-light text-center text-muted mb-4 small">
                                <em><spring:message code="submissions.noTextAnswer" text="No text answer provided"/></em>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <!-- Student Attachments -->
                    <h6 class="fw-bold text-muted text-uppercase mb-3" style="font-size:0.8rem; letter-spacing:0.5px;"><spring:message code="submissions.studentAttachments" text="Student Attachments"/></h6>
                    <c:choose>
                        <c:when test="${not empty submissionAttachments}">
                            <div class="d-flex flex-column gap-2 mb-4">
                                <c:forEach var="att" items="${submissionAttachments}">
                                    <c:set var="attHref" value="${fn:startsWith(att.fileUrl, 'http') ? att.fileUrl : (fn:startsWith(att.fileUrl, '/') ? pageContext.request.contextPath.concat(att.fileUrl) : (fn:startsWith(att.fileUrl, 'resources/') ? pageContext.request.contextPath.concat('/').concat(att.fileUrl) : pageContext.request.contextPath.concat('/uploads/').concat(att.fileUrl)))}" />
                                    <a href="${attHref}" target="_blank"
                                       class="d-flex align-items-center gap-3 p-3 border rounded-3 bg-white text-decoration-none text-dark hover-shadow"
                                       style="transition: all 0.2s;">
                                        <div class="user-avatar" style="width:36px; height:36px; font-size:0.9rem; background:#E0F2FE; color:#2563EB; border:1px solid rgba(37, 99, 235, 0.2);">
                                            <i class="fas fa-paperclip"></i>
                                        </div>
                                        <div class="flex-grow-1 text-truncate">
                                            <div class="fw-semibold text-truncate" style="font-size:0.9rem;">${att.fileName}</div>
                                            <span class="text-muted" style="font-size:0.75rem;">${att.fileType}</span>
                                        </div>
                                        <span class="btn btn-sm btn-outline-primary" style="border-radius:8px; font-size:0.8rem;">
                                            <i class="fas fa-download me-1"></i><spring:message code="common.viewDownload" text="View / Download"/>
                                        </span>
                                    </a>
                                </c:forEach>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="p-3 border rounded-3 bg-light text-center text-muted mb-4 small">
                                <em><spring:message code="submissions.noAttachments" text="No files attached by student"/></em>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <!-- Late Penalty Breakdown Card -->
                    <c:if test="${submission.late}">
                        <div class="p-3 border border-danger border-opacity-25 rounded-3 bg-danger bg-opacity-10 mb-4">
                            <h6 class="fw-bold text-danger mb-2" style="font-size:0.85rem;">
                                <i class="fas fa-clock me-1"></i><spring:message code="submissions.latePenaltyTitle" text="Late Submission Penalty Breakdown"/>
                            </h6>
                            <div class="row g-2 small">
                                <div class="col-6">
                                    <span class="text-muted"><spring:message code="submissions.lateDaysLabel" text="Late Duration"/>:</span>
                                    <strong class="ms-1 text-danger">${lateDays} day(s)</strong>
                                </div>
                                <div class="col-6">
                                    <span class="text-muted"><spring:message code="submissions.penaltyPerDayLabel" text="Penalty Rate"/>:</span>
                                    <strong class="ms-1">${penaltyPerDay}% / day</strong>
                                </div>
                                <c:if test="${not empty effectiveRawGrade}">
                                    <div class="col-6">
                                        <span class="text-muted"><spring:message code="submissions.rawScoreLabel" text="Raw Score"/>:</span>
                                        <strong class="ms-1">${effectiveRawGrade}</strong>
                                    </div>
                                </c:if>
                                <div class="col-6">
                                    <span class="text-muted"><spring:message code="submissions.penaltyDeductedLabel" text="Penalty Deducted"/>:</span>
                                    <strong class="ms-1 text-danger">-${previewPenalty}</strong>
                                </div>
                                <c:if test="${submission.status == 'GRADED' and not empty submission.grade}">
                                    <div class="col-12 pt-1 border-top border-danger border-opacity-25">
                                        <span class="text-muted"><spring:message code="submissions.adjustedScoreLabel" text="Final Adjusted Score"/>:</span>
                                        <strong class="ms-1 text-dark">${submission.grade} / ${maxPoints}</strong>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                    </c:if>
                </div>

                <!-- Right: Grading Panel (Teacher) or Read-Only Result (Student viewing own submission) -->
                <div class="col-md-5">
                    <c:choose>
                        <c:when test="${isStudentOwner and not isTeacher}">
                            <div class="p-4 bg-light rounded-4 border">
                                <h6 class="fw-bold mb-3"><i class="fas fa-award text-warning me-2"></i><spring:message code="submissions.studentViewNotice" text="Your Submitted Work & Score"/></h6>
                                <c:choose>
                                    <c:when test="${submission.status == 'GRADED'}">
                                        <c:if test="${not empty submission.grade}">
                                            <div class="p-3 rounded-3 text-center mb-3" style="background:linear-gradient(135deg, #2563EB, #3B82F6); color:#fff;">
                                                <div style="font-size:2rem; font-weight:700;">${submission.grade}</div>
                                                <div class="small opacity-75">/ ${maxPoints} <spring:message code="classwork.pointsUnit" text="points"/></div>
                                            </div>
                                        </c:if>
                                        <c:if test="${not empty submission.feedback}">
                                            <div class="p-3 bg-white rounded-3 border small mb-3">
                                                <strong><spring:message code="classwork.feedback" text="Feedback"/>:</strong> ${submission.feedback}
                                            </div>
                                        </c:if>
                                        <div class="small text-muted">
                                            <i class="fas fa-lock me-1"></i><spring:message code="classwork.gradedLockedNotice" text="This submission has been graded and is locked from editing or unsubmitting."/>
                                        </div>
                                    </c:when>
                                    <c:when test="${submission.status == 'RETURNED'}">
                                        <div class="alert alert-warning py-2 px-3 small mb-3" style="border-radius:10px;">
                                            <i class="fas fa-undo me-1"></i><spring:message code="submissions.returnedBannerStudent" text="Returned for Resubmission: Update your answer or files on the classwork page and turn it in again."/>
                                        </div>
                                        <c:if test="${not empty submission.grade}">
                                            <div class="p-2 bg-white rounded-3 border small mb-2">
                                                <strong>Previous Score:</strong> ${submission.grade} / ${maxPoints}
                                            </div>
                                        </c:if>
                                        <c:if test="${not empty submission.feedback}">
                                            <div class="p-3 bg-white rounded-3 border small mb-3">
                                                <strong><spring:message code="classwork.feedback" text="Feedback"/>:</strong> ${submission.feedback}
                                            </div>
                                        </c:if>
                                        <a href="${pageContext.request.contextPath}/classwork/${submission.classwork.id}" class="btn btn-primary-gradient w-100 py-2">
                                            <i class="fas fa-paper-plane me-1"></i><spring:message code="submissions.goToResubmit" text="Open Assignment to Resubmit"/>
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="text-muted small">
                                            <i class="fas fa-hourglass-half me-1 text-primary"></i><spring:message code="todo.awaitingGrading" text="Awaiting grading"/>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="p-4 bg-light rounded-4 border mb-3">
                                <h6 class="fw-bold mb-3"><i class="fas fa-award text-warning me-2"></i><spring:message code="submissions.grading" text="Grading"/></h6>
                                <c:choose>
                                    <c:when test="${submission.classwork.classroom.archived}">
                                        <c:if test="${not empty submission.grade}">
                                            <div class="p-3 rounded-3 text-center mb-3" style="background:linear-gradient(135deg, #2563EB, #3B82F6); color:#fff;">
                                                <div style="font-size:2rem; font-weight:700;">${submission.grade}</div>
                                                <div class="small opacity-75">/ ${maxPoints} <spring:message code="classwork.pointsUnit" text="points"/></div>
                                            </div>
                                        </c:if>
                                        <c:if test="${not empty submission.feedback}">
                                            <div class="p-3 bg-white rounded-3 border small mb-3">
                                                <strong><spring:message code="classwork.feedback" text="Feedback"/>:</strong> ${submission.feedback}
                                            </div>
                                        </c:if>
                                        <div class="alert alert-secondary py-2 px-3 small mb-0" style="border-radius:10px;">
                                            <i class="fas fa-archive me-1"></i><spring:message code="classroom.error.archivedReadOnly" text="This classroom is archived (read-only). Changes are not permitted."/>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <form action="${pageContext.request.contextPath}/submission/${submission.id}/grade" method="post">
                                            <div class="mb-3">
                                                <label class="form-label small fw-semibold text-muted">
                                                    <c:choose>
                                                        <c:when test="${submission.late and penaltyPerDay > 0}">
                                                            <spring:message code="submissions.rawScoreLabel" text="Raw Score"/>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <spring:message code="submissions.scoreGrade" text="Score / Grade"/>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </label>
                                                <div class="input-group">
                                                    <input type="number" id="rawGradeInput" step="0.01" min="0" max="${maxPoints}" name="grade"
                                                           class="form-control form-control-lg fw-bold text-primary"
                                                           value="${effectiveRawGrade != null ? effectiveRawGrade : ''}"
                                                           placeholder="e.g. 95" required>
                                                    <span class="input-group-text fw-bold">/ ${maxPoints}</span>
                                                </div>
                                            </div>

                                            <c:if test="${submission.late and penaltyPerDay > 0}">
                                                <div class="p-3 bg-white border border-warning rounded-3 mb-3 small">
                                                    <div class="form-check mb-2">
                                                        <input class="form-check-input" type="checkbox" id="applyPenaltyCheck" name="applyLatePenalty" value="true" checked>
                                                        <label class="form-check-label fw-semibold" for="applyPenaltyCheck">
                                                            <spring:message code="submissions.applyLatePenaltyToggle" text="Automatically deduct late penalty when saving grade"/>
                                                        </label>
                                                    </div>
                                                    <div class="d-flex justify-content-between text-muted">
                                                        <span><spring:message code="submissions.penaltyDeductedLabel" text="Penalty"/> (${lateDays}d &times; ${penaltyPerDay}%):</span>
                                                        <strong class="text-danger" id="livePenaltyVal">-${previewPenalty}</strong>
                                                    </div>
                                                    <div class="d-flex justify-content-between mt-1 pt-1 border-top">
                                                        <span class="fw-semibold"><spring:message code="submissions.suggestedScoreLabel" text="Suggested Adjusted Score (min 0)"/>:</span>
                                                        <strong class="text-primary fs-6" id="liveAdjustedVal">${previewAdjusted != null ? previewAdjusted : '—'}</strong>
                                                    </div>
                                                </div>
                                            </c:if>

                                            <div class="mb-4">
                                                <label class="form-label small fw-semibold text-muted"><spring:message code="submissions.privateFeedbackLabel" text="Private Feedback"/></label>
                                                <textarea name="feedback" rows="3" class="form-control"
                                                          placeholder="<spring:message code='submissions.greatJobPlaceholder' text='Great job! Keep up the good work...'/>">${submission.feedback != null ? submission.feedback : ''}</textarea>
                                            </div>

                                            <button type="submit" class="btn btn-primary-gradient w-100 py-2">
                                                <i class="fas fa-save me-2"></i><spring:message code="submissions.saveGradeGraded" text="Save Grade (Graded)"/>
                                            </button>
                                        </form>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- Return for Resubmission Card -->
                            <c:if test="${not submission.classwork.classroom.archived and (submission.status == 'TURNED_IN' or submission.status == 'GRADED')}">
                                <div class="p-4 bg-white rounded-4 border border-warning border-opacity-50">
                                    <h6 class="fw-bold mb-2 text-warning-emphasis"><i class="fas fa-undo me-2 text-warning"></i><spring:message code="submissions.returnForResubmission" text="Return for Resubmission"/></h6>
                                    <spring:message code="submissions.returnConfirm" text="Return this submission to the student so they can revise and resubmit it?" var="returnConfirmMsg"/>
                                    <form action="${pageContext.request.contextPath}/submission/${submission.id}/return" method="post" onsubmit="return confirm('${fn:escapeXml(returnConfirmMsg)}')">
                                        <div class="mb-3">
                                            <textarea name="feedback" rows="2" class="form-control form-control-sm"
                                                      placeholder="<spring:message code='submissions.returnFeedbackPlaceholder' text='Explain what needs to be revised before resubmitting (optional)...'/>"></textarea>
                                        </div>
                                        <button type="submit" class="btn btn-outline-warning text-dark w-100 py-2 fw-semibold">
                                            <i class="fas fa-undo me-2"></i><spring:message code="submissions.returnBtn" text="Return to Student (Allow Resubmit)"/>
                                        </button>
                                    </form>
                                </div>
                            </c:if>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    (function() {
        var rawInput = document.getElementById('rawGradeInput');
        var applyCheck = document.getElementById('applyPenaltyCheck');
        var penaltyEl = document.getElementById('livePenaltyVal');
        var adjustedEl = document.getElementById('liveAdjustedVal');
        if (!rawInput || !applyCheck || !penaltyEl || !adjustedEl) return;

        var maxPts = parseFloat('${maxPoints != null ? maxPoints : 100}') || 100;
        var lateDays = parseInt('${lateDays != null ? lateDays : 0}', 10) || 0;
        var ratePerDay = parseFloat('${penaltyPerDay != null ? penaltyPerDay : 0}') || 0;

        function updatePreview() {
            var raw = parseFloat(rawInput.value);
            if (isNaN(raw)) {
                adjustedEl.textContent = '—';
                return;
            }
            var base = maxPts > 0 ? maxPts : raw;
            var penalty = applyCheck.checked ? (base * ((ratePerDay * lateDays) / 100.0)) : 0;
            var adjusted = Math.max(0, raw - penalty);
            penaltyEl.textContent = '-' + penalty.toFixed(2);
            adjustedEl.textContent = adjusted.toFixed(2) + ' / ' + maxPts.toFixed(2);
        }

        rawInput.addEventListener('input', updatePreview);
        applyCheck.addEventListener('change', updatePreview);
        updatePreview();
    })();
</script>
</body>
</html>
