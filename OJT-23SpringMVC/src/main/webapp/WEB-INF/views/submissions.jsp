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
    <title><spring:message code="submissions.pageTitle" text="Submissions for"/> ${classwork.title} – <spring:message code="app.name" text="Google Classroom"/></title>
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

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/classwork/${classwork.id}"/>
    <jsp:param name="backTitle" value="Back to Assignment"/>
    <jsp:param name="pageTitle" value="${classwork.title}"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="classes"/>
</jsp:include>

<!-- MAIN CONTENT -->
<div class="main-content">
<div class="mx-auto" style="max-width: 1050px;">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div class="breadcrumbs-bar mb-0">
            <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <a href="${pageContext.request.contextPath}/classroom/${classwork.classroom.id}?tab=classwork"><c:out value="${classwork.classroom.className}"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <a href="${pageContext.request.contextPath}/classwork/${classwork.id}"><c:out value="${classwork.title}"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <span class="crumb-current"><spring:message code="submissions.title" text="Submissions"/></span>
        </div>
        <a href="${pageContext.request.contextPath}/classwork/${classwork.id}" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="submissions.backToAssignment" text="Back to Assignment"/>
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
    <!-- Header Title & Quick Stats -->
    <div class="card border-0 shadow-sm p-4 mb-4" style="border-radius:18px;">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div>
                <h4 class="fw-bold mb-1 text-dark"><i class="fas fa-tasks text-primary me-2"></i>${classwork.title}</h4>
                <div class="text-muted small">
                    <c:if test="${not empty classwork.dueDate}">
                        <span class="me-3"><i class="fas fa-calendar-alt me-1 text-primary"></i><spring:message code="dashboard.due" text="Due"/>: <fmt:formatDate value="${classwork.dueDate}" pattern="MMM dd, yyyy, hh:mm a"/></span>
                    </c:if>
                    <c:if test="${not empty classwork.points}">
                        <span><i class="fas fa-star me-1 text-warning"></i>${classwork.points} <spring:message code="classwork.pointsUnit" text="points"/></span>
                    </c:if>
                </div>
            </div>
            <div class="d-flex gap-2">
                <div class="text-center px-3 py-2 bg-light rounded-3">
                    <div class="fw-bold text-primary fs-5">${turnedInCount}</div>
                    <div class="text-muted" style="font-size:0.75rem;"><spring:message code="submissions.turnedIn" text="Turned In"/></div>
                </div>
                <div class="text-center px-3 py-2 bg-light rounded-3">
                    <div class="fw-bold text-success fs-5">${gradedCount}</div>
                    <div class="text-muted" style="font-size:0.75rem;"><spring:message code="submissions.graded" text="Graded"/></div>
                </div>
                <div class="text-center px-3 py-2 bg-light rounded-3">
                    <div class="fw-bold text-danger fs-5">${not empty unsubmittedStudents ? unsubmittedStudents.size() : 0}</div>
                    <div class="text-muted" style="font-size:0.75rem;"><spring:message code="submissions.notTurnedIn" text="Not Turned In"/></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Filter Pills / Tabs -->
    <ul class="nav nav-pills mb-4" id="submissionTabs" role="tablist">
        <li class="nav-item">
            <button class="nav-link active px-4 py-2" id="all-tab" data-bs-toggle="pill" data-bs-target="#allSubmissions" style="border-radius:10px; font-weight:600;">
                <i class="fas fa-list me-1"></i><spring:message code="submissions.tabAll" text="Turned In & Graded"/> (${not empty submissions ? submissions.size() : 0})
            </button>
        </li>
        <li class="nav-item ms-2">
            <button class="nav-link px-4 py-2" id="unsub-tab" data-bs-toggle="pill" data-bs-target="#unsubmittedTab" style="border-radius:10px; font-weight:600;">
                <i class="fas fa-user-clock me-1"></i><spring:message code="submissions.tabUnsubmitted" text="Unsubmitted Students"/> (${not empty unsubmittedStudents ? unsubmittedStudents.size() : 0})
            </button>
        </li>
    </ul>

    <!-- Tab Contents -->
    <div class="tab-content">
        <!-- Tab 1: Turned In / Graded Submissions -->
        <div class="tab-pane fade show active" id="allSubmissions">
            <c:choose>
                <c:when test="${not empty submissions}">
                    <div class="row g-3">
                        <c:forEach var="sub" items="${submissions}">
                            <div class="col-12">
                                <div class="card border-0 shadow-sm" style="border-radius:16px;">
                                    <div class="card-body p-4">
                                        <div class="row align-items-center g-3">
                                            <!-- Student Info -->
                                            <div class="col-lg-4 d-flex align-items-center gap-3">
                                                <div class="user-avatar" style="width:48px; height:48px; font-size:1.1rem; background:linear-gradient(135deg, #2563EB, #3B82F6);">
                                                    ${sub.student.name.substring(0,1).toUpperCase()}
                                                </div>
                                                <div>
                                                    <h6 class="fw-bold mb-0 text-dark">${sub.student.name}</h6>
                                                    <div class="text-muted" style="font-size:0.78rem;">${sub.student.email}</div>
                                                    <span class="text-muted" style="font-size:0.78rem;">
                                                        <c:choose>
                                                            <c:when test="${not empty sub.turnedInAt}">
                                                                <spring:message code="submissions.turnedInLabel" text="Turned in:"/> <fmt:formatDate value="${sub.turnedInAt}" pattern="MMM dd, hh:mm a"/>
                                                            </c:when>
                                                            <c:otherwise><spring:message code="classwork.assigned" text="Assigned"/></c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                    <div class="mt-1">
                                                        <span class="status-badge status-${sub.status.toString().toLowerCase()}"><spring:message code="classwork.status.${sub.status}" text="${sub.status}"/></span>
                                                        <c:if test="${sub.late}">
                                                            <span class="badge bg-danger text-white rounded-pill px-2 py-1 ms-1 shadow-sm"><i class="fas fa-clock me-1"></i><spring:message code="submissions.turnedInLate" text="Turned in Late"/></span>
                                                        </c:if>
                                                    </div>
                                                </div>
                                            </div>

                                            <!-- Work / Attachments -->
                                            <div class="col-lg-4">
                                                <c:if test="${not empty sub.answerText}">
                                                    <p class="text-muted small mb-2 text-truncate" title="${sub.answerText}">
                                                        <strong><spring:message code="submissions.answer" text="Answer"/>:</strong> ${sub.answerText}
                                                    </p>
                                                </c:if>
                                                <!-- Attachments list -->
                                                <c:if test="${not empty subAttachmentsMap[sub.id]}">
                                                    <div class="mb-2">
                                                        <c:forEach var="att" items="${subAttachmentsMap[sub.id]}">
                                                            <c:set var="attHref" value="${fn:startsWith(att.fileUrl, 'http') ? att.fileUrl : (fn:startsWith(att.fileUrl, '/') ? pageContext.request.contextPath.concat(att.fileUrl) : (fn:startsWith(att.fileUrl, 'resources/') ? pageContext.request.contextPath.concat('/').concat(att.fileUrl) : pageContext.request.contextPath.concat('/uploads/').concat(att.fileUrl)))}" />
                                                            <a href="${attHref}" target="_blank"
                                                               class="badge bg-light text-primary border text-decoration-none p-2 mb-1 d-inline-flex align-items-center gap-1"
                                                               style="max-width: 100%;">
                                                                <i class="fas fa-paperclip"></i>
                                                                <span class="text-truncate" style="max-width: 180px;">${att.fileName}</span>
                                                                <i class="fas fa-download fa-xs ms-1"></i>
                                                            </a>
                                                        </c:forEach>
                                                    </div>
                                                </c:if>
                                                <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="btn btn-sm btn-outline-primary" style="border-radius:8px;">
                                                    <i class="fas fa-eye me-1"></i><spring:message code="submissions.viewFullDetail" text="View Full Detail"/>
                                                </a>
                                            </div>

                                            <!-- Grade / Feedback Form -->
                                            <div class="col-lg-4">
                                                <c:choose>
                                                    <c:when test="${classwork.classroom.archived}">
                                                        <div class="small text-muted p-2 bg-light rounded-3 border">
                                                            <i class="fas fa-archive me-1"></i>
                                                            <c:choose>
                                                                <c:when test="${not empty sub.grade}"><strong>${sub.grade} / ${classwork.points != null ? classwork.points : 100}</strong></c:when>
                                                                <c:otherwise><spring:message code="classroom.archivedBadge" text="Archived (Read-Only)"/></c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </c:when>
                                                    <c:otherwise>
                                                <form action="${pageContext.request.contextPath}/submission/${sub.id}/grade" method="post" class="d-flex flex-column gap-2">
                                                    <div class="input-group input-group-sm">
                                                        <span class="input-group-text bg-light fw-bold"><spring:message code="submissions.grade" text="Grade"/></span>
                                                        <input type="number" step="0.01" min="0" max="${classwork.points != null ? classwork.points : 100}" name="grade" 
                                                               class="form-control fw-bold text-primary" 
                                                               value="${sub.rawGrade != null ? sub.rawGrade : (sub.grade != null ? sub.grade : '')}" placeholder="e.g. 95" required>
                                                        <span class="input-group-text bg-light">/ ${classwork.points != null ? classwork.points : 100}</span>
                                                    </div>
                                                    <c:if test="${sub.penaltyDeducted != null and sub.penaltyDeducted > 0}">
                                                        <div class="small text-danger">
                                                            Final: <strong>${sub.grade}</strong> (-${sub.penaltyDeducted} late penalty)
                                                        </div>
                                                    </c:if>
                                                    <div class="input-group input-group-sm">
                                                        <input type="text" name="feedback" class="form-control" 
                                                               value="${sub.feedback != null ? sub.feedback : ''}" placeholder="<spring:message code='submissions.privateFeedback' text='Private feedback (optional)'/>">
                                                        <button type="submit" class="btn btn-primary-gradient px-3">
                                                            <i class="fas fa-check"></i> <spring:message code="common.save" text="Save"/>
                                                        </button>
                                                    </div>
                                                </form>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card border-0 shadow-sm text-center py-5" style="border-radius:16px;">
                        <i class="fas fa-inbox fa-3x text-secondary opacity-50 mb-3"></i>
                        <h5><spring:message code="submissions.noSubmissionsHeading" text="No Submissions Yet"/></h5>
                        <p class="text-muted small"><spring:message code="submissions.noSubmissionsBody" text="When students turn in their work for this assignment, they will appear here."/></p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Tab 2: Unsubmitted Enrolled Students -->
        <div class="tab-pane fade" id="unsubmittedTab">
            <c:choose>
                <c:when test="${not empty unsubmittedStudents}">
                    <div class="row g-3">
                        <c:forEach var="m" items="${unsubmittedStudents}">
                            <div class="col-12">
                                <div class="card border-0 shadow-sm" style="border-radius:16px;">
                                    <div class="card-body p-4">
                                        <div class="row align-items-center g-3">
                                            <!-- Student Info -->
                                            <div class="col-lg-4 d-flex align-items-center gap-3">
                                                <div class="user-avatar" style="width:48px; height:48px; font-size:1.1rem; background:var(--gradient-ocean-teal, linear-gradient(135deg, #2563EB, #3B82F6));">
                                                    ${m.user.name.substring(0,1).toUpperCase()}
                                                </div>
                                                <div>
                                                    <h6 class="fw-bold mb-0 text-dark">${m.user.name}</h6>
                                                    <div class="text-muted" style="font-size:0.78rem;">${m.user.email}</div>
                                                    <div class="mt-1">
                                                        <span class="badge bg-secondary-subtle text-secondary rounded-pill"><spring:message code="submissions.assignedNotTurnedIn" text="Assigned (Not Turned In)"/></span>
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="col-lg-4 text-muted small">
                                                <em><spring:message code="submissions.noWorkYet" text="No answer or files turned in yet"/></em>
                                            </div>

                                            <!-- Grade / Feedback Form -->
                                            <div class="col-lg-4">
                                                <form action="${pageContext.request.contextPath}/classwork/${classwork.id}/grade-student/${m.user.id}" method="post" class="d-flex flex-column gap-2">
                                                    <div class="input-group input-group-sm">
                                                        <span class="input-group-text bg-light fw-bold"><spring:message code="submissions.grade" text="Grade"/></span>
                                                        <input type="number" step="0.01" min="0" max="${classwork.points != null ? classwork.points : 100}" name="grade" 
                                                               class="form-control fw-bold text-primary" placeholder="e.g. 0" required>
                                                        <span class="input-group-text bg-light">/ ${classwork.points != null ? classwork.points : 100}</span>
                                                    </div>
                                                    <div class="input-group input-group-sm">
                                                        <input type="text" name="feedback" class="form-control" placeholder="<spring:message code='submissions.feedbackPlaceholder' text='Feedback (e.g. Missing work)'/>">
                                                        <button type="submit" class="btn btn-primary-gradient px-3">
                                                            <i class="fas fa-check"></i> <spring:message code="common.save" text="Save"/>
                                                        </button>
                                                    </div>
                                                </form>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card border-0 shadow-sm text-center py-5" style="border-radius:16px;">
                        <i class="fas fa-check-circle fa-3x text-success opacity-50 mb-3"></i>
                        <h5><spring:message code="submissions.allTurnedInHeading" text="All Enrolled Students Turned In!"/></h5>
                        <p class="text-muted small"><spring:message code="submissions.allTurnedInBody" text="Every enrolled student has submitted their work for this assignment."/></p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
