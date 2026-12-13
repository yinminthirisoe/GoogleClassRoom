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
    <title>${classwork.title} – <spring:message code="app.name" text="Google Classroom"/></title>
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
    <style>
        .detail-header { background: var(--bg-card); border-radius: 16px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); padding: 2rem; margin-bottom: 1.5rem; }
        .cw-type-pill { display: inline-flex; align-items: center; gap: 0.4rem; padding: 0.3rem 0.9rem; border-radius: 20px; font-size: 0.8rem; font-weight: 600; }
        .pill-assignment { background: #E0F2FE; color: #2563EB; border: 1px solid rgba(37, 99, 235, 0.25); }
        .pill-quiz { background: #FFFBEB; color: #D97706; border: 1px solid rgba(217, 119, 6, 0.25); }
        .pill-material { background: #E0F2FE; color: #0284C7; border: 1px solid rgba(2, 132, 199, 0.25); }
        .pill-question { background: #F0F9FF; color: #0284C7; border: 1px solid rgba(2, 132, 199, 0.25); }
        .detail-title { font-size: 1.75rem; font-weight: 700; color: var(--text-main); margin-bottom: 0.5rem; }
        .detail-meta { display: flex; gap: 1.5rem; flex-wrap: wrap; color: var(--text-secondary); font-size: 0.875rem; }
        .detail-meta-item { display: flex; align-items: center; gap: 0.4rem; }
        .detail-instructions { background: var(--bg-card); border-radius: 16px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); padding: 2rem; margin-bottom: 1.5rem; }
        .detail-instructions h6 { font-weight: 700; color: var(--text-main); margin-bottom: 1rem; }
        .instructions-text { color: var(--text-secondary); line-height: 1.7; word-break: break-word; }
        .instructions-text ul, .instructions-text ol { padding-left: 1.5rem; margin: 0.5rem 0 1rem; }
        .instructions-text ul { list-style-type: disc; }
        .instructions-text ol { list-style-type: decimal; }
        .instructions-text li { margin-bottom: 0.3rem; }
        .instructions-text a { color: var(--text-accent); text-decoration: underline; }
        .instructions-text p { margin-bottom: 0.75rem; }
        .instructions-text p:last-child { margin-bottom: 0; }
        .instructions-text b, .instructions-text strong { font-weight: 600; }
        .attachment-list { display: flex; flex-direction: column; gap: 0.75rem; margin-top: 1rem; }
        .attachment-item { display: flex; align-items: center; gap: 0.75rem; padding: 0.75rem 1rem; border: 1.5px solid var(--border-color); border-radius: 10px; text-decoration: none; color: var(--text-secondary); transition: all 0.2s; background: var(--surface-nested); }
        .attachment-item:hover { border-color: #2563EB; background: var(--primary-soft); color: var(--text-accent); transform: translateY(-1px); }
        .attachment-icon { width: 36px; height: 36px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 1rem; flex-shrink: 0; }
        .icon-pdf { background: #FEE2E2; color: #DC2626; }
        .icon-doc { background: #F0F9FF; color: #0284C7; }
        .icon-image { background: #E0F2FE; color: #0284C7; }
        .icon-link { background: #FFFBEB; color: #D97706; }
        .submission-panel { background: var(--bg-card); border-radius: 16px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); padding: 1.75rem; }
        .submission-panel h6 { font-weight: 700; color: var(--text-main); margin-bottom: 1rem; }
        .submission-status { display: inline-flex; align-items: center; gap: 0.5rem; padding: 0.4rem 1rem; border-radius: 20px; font-size: 0.85rem; font-weight: 600; margin-bottom: 1rem; }
        .grade-display { background: linear-gradient(135deg, #2563EB, #3B82F6); color: white; border-radius: 12px; padding: 1rem; text-align: center; margin-bottom: 1rem; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.25); }
        .grade-score { font-size: 2rem; font-weight: 700; color: #ffffff; }
        .grade-max { font-size: 1rem; opacity: 0.9; color: #ffffff; }
        .grade-feedback { background: var(--surface-nested); border: 1px solid var(--border-color); border-radius: 10px; padding: 0.75rem 1rem; font-size: 0.875rem; color: var(--text-secondary); margin-top: 0.75rem; }
        .btn-turn-in { background: linear-gradient(135deg, #2563EB, #3B82F6); border: none; color: white; font-weight: 600; padding: 0.75rem 2rem; border-radius: 10px; transition: all 0.25s; font-size: 1rem; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.25); }
        .btn-turn-in:hover { transform: translateY(-2px); box-shadow: 0 8px 25px rgba(37, 99, 235, 0.35); color: white; }
        .btn-unsubmit { background: var(--bg-card); border: 2px solid #DC2626; color: #DC2626; font-weight: 600; padding: 0.65rem 1.5rem; border-radius: 10px; transition: all 0.2s; }
        .btn-unsubmit:hover { background: var(--danger-soft); }
        .answer-textarea { width: 100%; border: 1.5px solid var(--input-border); background: var(--input-bg); color: var(--text-main); border-radius: 10px; padding: 0.75rem 1rem; font-family: inherit; font-size: 0.9rem; min-height: 120px; resize: vertical; outline: none; transition: border-color 0.25s; }
        .answer-textarea:focus { border-color: #2563EB; box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15); }
        .cw-stat-box { background: var(--surface-nested); border: 1px solid var(--border-color); border-radius: 10px; }
        .answer-preview-box { background: var(--surface-nested); border: 1px solid var(--border-color); border-radius: 10px; padding: 0.75rem; font-size: 0.875rem; color: var(--text-secondary); white-space: pre-wrap; }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/classroom/${classwork.classroom.id}/classwork"/>
    <jsp:param name="backTitle" value="Back to class"/>
    <jsp:param name="pageTitle" value="${classwork.classroom.className}"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="classes"/>
</jsp:include>

<!-- MAIN CONTENT -->
<div class="main-content">

    <!-- Breadcrumb -->
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div class="breadcrumbs-bar mb-0">
            <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <a href="${pageContext.request.contextPath}/classroom/${classwork.classroom.id}?tab=classwork"><c:out value="${classwork.classroom.className}"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <span class="crumb-current"><c:out value="${classwork.title}"/></span>
        </div>
        <a href="${pageContext.request.contextPath}/classroom/${classwork.classroom.id}?tab=classwork" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="classwork.backToClasswork" text="Back to Classwork"/>
        </a>
    </div>

    <!-- Flash Messages & Warnings -->
    <c:if test="${not empty notiWarning}">
        <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center justify-content-between mb-3 shadow-sm" role="alert" style="border-radius:12px; border-left: 5px solid #ffc107;">
            <div class="d-flex align-items-center gap-2">
                <i class="fas fa-exclamation-triangle fa-lg text-warning"></i>
                <div>
                    <strong><spring:message code="common.notice" text="Notice:"/></strong> ${notiWarning}
                </div>
            </div>
            <c:if test="${isTeacher}">
                <a href="${pageContext.request.contextPath}/classroom/${classwork.classroom.id}/classwork/${classwork.id}/edit" class="btn btn-sm btn-outline-warning fw-bold ms-3" style="border-radius:8px;">
                    <i class="fas fa-calendar-plus me-1"></i><spring:message code="classwork.setDueDate" text="Set Due Date"/>
                </a>
            </c:if>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${empty notiWarning and empty classwork.dueDate and isTeacher}">
        <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center justify-content-between mb-3 shadow-sm" role="alert" style="border-radius:12px; border-left: 5px solid #ffc107;">
            <div class="d-flex align-items-center gap-2">
                <i class="fas fa-calendar-times fa-lg text-warning"></i>
                <div>
                    <strong><spring:message code="common.notice" text="Notice:"/></strong> <spring:message code="classwork.noDueDateNotice" text="Due date has not been set for this classwork yet."/>
                </div>
            </div>
            <a href="${pageContext.request.contextPath}/classroom/${classwork.classroom.id}/classwork/${classwork.id}/edit" class="btn btn-sm btn-outline-warning fw-bold ms-3" style="border-radius:8px;">
                <i class="fas fa-calendar-plus me-1"></i><spring:message code="classwork.setDueDate" text="Set Due Date"/>
            </a>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${classwork.status == 'DRAFT' and (isOwner or (isTeacher and classwork.teacher.id == sessionScope.loggedUser.id))}">
        <div class="alert alert-info alert-dismissible fade show d-flex align-items-center justify-content-between mb-3 shadow-sm" role="alert" style="border-radius:12px; border-left: 5px solid #0dcaf0;">
            <div class="d-flex align-items-center gap-2">
                <i class="fas fa-file-alt fa-lg text-info"></i>
                <div>
                    <strong><spring:message code="classwork.draftNoticeTitle" text="Draft Classwork:"/></strong> <spring:message code="classwork.draftBanner" text="This classwork is currently saved as a draft and hidden from students."/>
                </div>
            </div>
            <form action="${pageContext.request.contextPath}/classwork/${classwork.id}/publish" method="post" class="ms-3 mb-0">
                <button type="submit" class="btn btn-sm btn-success fw-bold px-3" style="border-radius:8px;">
                    <i class="fas fa-paper-plane me-1"></i><spring:message code="classwork.publishNow" text="Publish Now"/>
                </button>
            </form>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty successMsg}">
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center mb-3 shadow-sm" role="alert" style="border-radius:12px;">
            <i class="fas fa-check-circle me-2"></i>${successMsg}
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center mb-3 shadow-sm" role="alert" style="border-radius:12px;">
            <i class="fas fa-exclamation-circle me-2"></i>${errorMsg}
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <c:if test="${classwork.classroom.archived}">
        <div class="alert alert-secondary border border-secondary border-opacity-50 d-flex align-items-center gap-2 mb-3 shadow-sm" role="alert" style="border-radius:12px;">
            <i class="fas fa-archive text-secondary"></i>
            <div>
                <strong><spring:message code="classroom.archivedBadge" text="Archived (Read-Only)"/>:</strong>
                <span class="small"><spring:message code="classroom.archivedReadOnlyBanner" text="This classroom is archived and in read-only mode. Creating, editing, deleting, commenting, and submitting are disabled."/></span>
            </div>
        </div>
    </c:if>

    <div class="row g-3">
        <!-- Left: Detail -->
        <div class="col-lg-8">
            <!-- Header -->
            <div class="detail-header">
                <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2">
                    <div>
                        <c:choose>
                            <c:when test="${classwork.type == 'ASSIGNMENT'}"><span class="cw-type-pill pill-assignment"><i class="fas fa-clipboard-list"></i><spring:message code="classwork.assignment" text="Assignment"/></span></c:when>
                            <c:when test="${classwork.type == 'QUIZ'}"><span class="cw-type-pill pill-quiz"><i class="fas fa-question-circle"></i><spring:message code="classwork.quiz" text="Quiz"/></span></c:when>
                            <c:when test="${classwork.type == 'MATERIAL'}"><span class="cw-type-pill pill-material"><i class="fas fa-book"></i><spring:message code="classwork.material" text="Material"/></span></c:when>
                            <c:otherwise><span class="cw-type-pill pill-question"><i class="fas fa-comment-dots"></i><spring:message code="classwork.question" text="Question"/></span></c:otherwise>
                        </c:choose>
                    </div>
                    <c:if test="${not classwork.classroom.archived and (isOwner or (isTeacher and classwork.teacher.id == sessionScope.loggedUser.id))}">
                        <div class="d-flex align-items-center gap-2">
                            <a href="${pageContext.request.contextPath}/classroom/${classwork.classroom.id}/classwork/${classwork.id}/edit" class="btn btn-sm btn-outline-primary rounded-pill px-3">
                                <i class="fas fa-edit me-1"></i><spring:message code="common.edit" text="Edit"/>
                            </a>
                            <form action="${pageContext.request.contextPath}/classwork/${classwork.id}/delete" method="post" class="m-0" onsubmit="return confirm('Delete this classwork permanently?');">
                                <input type="hidden" name="classroomId" value="${classwork.classroom.id}">
                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3">
                                    <i class="fas fa-trash-alt me-1"></i><spring:message code="common.delete" text="Delete"/>
                                </button>
                            </form>
                        </div>
                    </c:if>
                </div>

                <h2 class="detail-title">${classwork.title}</h2>
                <div class="detail-meta">
                    <c:choose>
                        <c:when test="${not empty classwork.dueDate}">
                            <div class="detail-meta-item">
                                <i class="fas fa-calendar-alt text-primary"></i>
                                <spring:message code="dashboard.due" text="Due"/>: <fmt:formatDate value="${classwork.dueDate}" pattern="EEEE, MMM dd, yyyy 'at' hh:mm a"/>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="detail-meta-item text-warning">
                                <i class="fas fa-calendar-times"></i>
                                <spring:message code="classwork.noDueDate" text="No due date"/>
                            </div>
                        </c:otherwise>
                    </c:choose>
                    <c:if test="${not empty classwork.cutoffDateAsDate}">
                        <div class="detail-meta-item ${classwork.pastCutoff ? 'text-danger fw-semibold' : ''}">
                            <i class="fas fa-ban ${classwork.pastCutoff ? 'text-danger' : 'text-secondary'}"></i>
                            <spring:message code="classwork.cutoffBadge" text="Cutoff:"/> <fmt:formatDate value="${classwork.cutoffDateAsDate}" pattern="MMM dd, yyyy 'at' hh:mm a"/>
                        </div>
                    </c:if>
                    <c:if test="${not empty classwork.latePenaltyPerDay and classwork.latePenaltyPerDay > 0}">
                        <div class="detail-meta-item text-warning fw-semibold">
                            <i class="fas fa-percentage"></i>
                            <spring:message code="classwork.latePenaltyBadge" arguments="${classwork.latePenaltyPerDay}" text="Late Penalty: ${classwork.latePenaltyPerDay}% / day"/>
                        </div>
                    </c:if>
                    <c:if test="${not empty classwork.points}">
                        <div class="detail-meta-item">
                            <i class="fas fa-star text-warning"></i>
                            ${classwork.points} <spring:message code="classwork.pointsUnit" text="points"/>
                        </div>
                    </c:if>
                    <div class="detail-meta-item">
                        <i class="fas fa-user text-primary"></i>
                        ${classwork.teacher.name}
                    </div>
                    <div class="detail-meta-item">
                        <span class="status-badge status-${classwork.status.toString().toLowerCase()}"><spring:message code="classwork.status.${classwork.status}" text="${classwork.status}"/></span>
                    </div>
                </div>
            </div>

            <!-- Instructions -->
            <c:if test="${not empty classwork.instructions}">
                <div class="detail-instructions">
                    <h6><i class="fas fa-align-left me-2 text-primary"></i><spring:message code="classwork.instructions" text="Instructions"/></h6>
                    <div class="instructions-text">${classwork.instructions}</div>
                </div>
            </c:if>

            <!-- Attachments -->
            <c:if test="${not empty attachments}">
                <div class="detail-instructions">
                    <h6><i class="fas fa-paperclip me-2 text-primary"></i><spring:message code="classwork.attachments" text="Attachments"/></h6>
                    <div class="attachment-list">
                        <c:forEach var="att" items="${attachments}">
                            <c:set var="attHref" value="${fn:startsWith(att.fileUrl, 'http') ? att.fileUrl : (fn:startsWith(att.fileUrl, '/') ? pageContext.request.contextPath.concat(att.fileUrl) : (fn:startsWith(att.fileUrl, 'resources/') ? pageContext.request.contextPath.concat('/').concat(att.fileUrl) : pageContext.request.contextPath.concat('/uploads/').concat(att.fileUrl)))}" />
                            <a href="${attHref}" class="attachment-item" target="_blank">
                                <div class="attachment-icon
                                    <c:choose>
                                        <c:when test="${att.fileType == 'PDF'}">icon-pdf</c:when>
                                        <c:when test="${att.fileType == 'IMAGE'}">icon-image</c:when>
                                        <c:when test="${att.fileType == 'LINK'}">icon-link</c:when>
                                        <c:otherwise>icon-doc</c:otherwise>
                                    </c:choose>">
                                    <c:choose>
                                        <c:when test="${att.fileType == 'PDF'}"><i class="fas fa-file-pdf"></i></c:when>
                                        <c:when test="${att.fileType == 'IMAGE'}"><i class="fas fa-image"></i></c:when>
                                        <c:when test="${att.fileType == 'LINK'}"><i class="fas fa-link"></i></c:when>
                                        <c:when test="${att.fileType == 'VIDEO'}"><i class="fas fa-video"></i></c:when>
                                        <c:otherwise><i class="fas fa-file-alt"></i></c:otherwise>
                                    </c:choose>
                                </div>
                                <div>
                                    <div class="fw-semibold" style="font-size:0.9rem;">${att.fileName}</div>
                                    <div class="text-muted" style="font-size:0.78rem;">${att.fileType}</div>
                                </div>
                                <i class="fas fa-external-link-alt ms-auto" style="font-size:0.8rem;"></i>
                            </a>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <!-- Comments Section -->
            <div class="detail-instructions">
                <h6><i class="fas fa-comments me-2 text-primary"></i><spring:message code="classwork.classComments" text="Class Comments"/></h6>
                <c:if test="${not empty classworkComments}">
                    <c:forEach var="cmt" items="${classworkComments}">
                        <div class="comment-item" style="display:flex; gap:0.75rem; margin-bottom:0.75rem;">
                            <div style="width:36px; height:36px; border-radius:50%; background:linear-gradient(135deg, #2563EB, #3B82F6); display:flex; align-items:center; justify-content:center; color:white; font-weight:700; flex-shrink:0;">${cmt.user.name.substring(0,1).toUpperCase()}</div>
                            <div class="comment-bubble" style="flex:1; border-radius:12px; padding:0.6rem 1rem;">
                                <div class="d-flex justify-content-between align-items-center gap-2">
                                    <div class="comment-author" style="font-weight:600; font-size:0.85rem;">${cmt.user.name}
                                        <span class="text-muted" style="font-weight:400; font-size:0.78rem; margin-left:0.5rem;">
                                            <fmt:formatDate value="${cmt.createdAt}" pattern="MMM dd, hh:mm a"/>
                                        </span>
                                    </div>
                                    <c:if test="${not classwork.classroom.archived and (isTeacher or sessionScope.loggedUser.id == cmt.user.id)}">
                                        <form action="${pageContext.request.contextPath}/comment/${cmt.id}/delete" method="post" class="m-0"
                                              onsubmit="return confirm('Delete this comment?');">
                                            <button type="submit" class="btn btn-link btn-sm p-0 text-muted" title="<spring:message code='common.delete' text='Delete'/>" style="font-size:0.75rem;">
                                                <i class="fas fa-trash-alt"></i>
                                            </button>
                                        </form>
                                    </c:if>
                                </div>
                                <div class="comment-text" style="font-size:0.9rem;">${cmt.commentText}</div>
                            </div>
                        </div>
                    </c:forEach>
                </c:if>
                <c:if test="${not classwork.classroom.archived and (isTeacher or classwork.classroom.canStudentsComment)}">
                <div style="display:flex; gap:0.75rem; align-items:center; margin-top:0.75rem;">
                    <div style="width:36px; height:36px; border-radius:50%; background:linear-gradient(135deg, #2563EB, #3B82F6); display:flex; align-items:center; justify-content:center; color:white; font-weight:700; flex-shrink:0;">${sessionScope.loggedUser.name.substring(0,1).toUpperCase()}</div>
                    <form action="${pageContext.request.contextPath}/classwork/${classwork.id}/comment" method="post" style="flex:1; display:flex; gap:0.5rem;">
                        <input type="text" name="commentText" placeholder="<spring:message code='classroom.addComment' text='Add a class comment...'/>" class="comment-input" style="height:40px;" required>
                        <button type="submit" class="btn btn-sm btn-primary-gradient" style="height:40px; padding:0.3rem 0.9rem;">
                            <i class="fas fa-paper-plane"></i>
                        </button>
                    </form>
                </div>
                </c:if>
                <c:if test="${not classwork.classroom.archived and not isTeacher and not classwork.classroom.canStudentsComment}">
                    <div class="small text-muted mt-2"><i class="fas fa-lock me-1"></i><spring:message code="classroom.commentsRestrictedNote" text="Only teachers can post comments in this classroom."/></div>
                </c:if>
            </div>
        </div>

        <!-- Right: Submission Panel (student or teacher) -->
        <div class="col-lg-4">
            <c:choose>
                <c:when test="${(isEnrolled or (sessionScope.loggedUser.defaultRole == 'STUDENT' and not isTeacher)) and classwork.status == 'POSTED'}">
                    <div class="submission-panel">
                        <h6><i class="fas fa-upload me-2 text-primary"></i><spring:message code="classwork.yourWork" text="Your Work"/></h6>

                        <!-- Visual Submission Status Flow Stepper -->
                        <c:set var="stStep" value="${empty submission or submission.status == 'ASSIGNED' or submission.status == 'RETURNED' ? 1 : (submission.status == 'TURNED_IN' ? 2 : 3)}"/>
                        <div class="d-flex align-items-center justify-content-between gap-1 mb-3 p-2 rounded-3 border bg-light" style="font-size:0.72rem;">
                            <div class="d-flex align-items-center gap-1 ${stStep >= 1 ? 'fw-bold text-primary' : 'text-muted'}">
                                <i class="fas ${stStep > 1 ? 'fa-check-circle text-success' : 'fa-dot-circle'}"></i>
                                <span>${not empty submission and submission.status == 'RETURNED' ? 'Returned' : 'Assigned'}</span>
                            </div>
                            <i class="fas fa-chevron-right text-muted" style="font-size:0.6rem;"></i>
                            <div class="d-flex align-items-center gap-1 ${stStep >= 2 ? 'fw-bold text-primary' : 'text-muted'}">
                                <i class="fas ${stStep > 2 ? 'fa-check-circle text-success' : (stStep == 2 ? 'fa-dot-circle text-primary' : 'fa-circle opacity-25')}"></i>
                                <span>Turned In</span>
                            </div>
                            <i class="fas fa-chevron-right text-muted" style="font-size:0.6rem;"></i>
                            <div class="d-flex align-items-center gap-1 ${stStep == 3 ? 'fw-bold text-success' : 'text-muted'}">
                                <i class="fas ${stStep == 3 ? 'fa-star text-warning' : 'fa-circle opacity-25'}"></i>
                                <span>Graded</span>
                            </div>
                        </div>

                        <c:choose>
                            <c:when test="${not empty submission and (submission.status == 'TURNED_IN' or submission.status == 'GRADED')}">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <div class="submission-status mb-0
                                        <c:choose>
                                            <c:when test="${submission.status == 'TURNED_IN'}"> status-turned-in</c:when>
                                            <c:when test="${submission.status == 'GRADED'}"> status-graded</c:when>
                                            <c:otherwise> status-assigned</c:otherwise>
                                        </c:choose>">
                                        <c:choose>
                                            <c:when test="${submission.status == 'TURNED_IN'}"><i class="fas fa-check-circle"></i><spring:message code="classwork.turnedIn" text="Turned In"/></c:when>
                                            <c:when test="${submission.status == 'GRADED'}"><i class="fas fa-star"></i><spring:message code="classwork.graded" text="Graded"/></c:when>
                                            <c:otherwise><i class="fas fa-clock"></i><spring:message code="classwork.assigned" text="Assigned"/></c:otherwise>
                                        </c:choose>
                                    </div>
                                    <c:if test="${submission.late}">
                                        <span class="badge bg-danger text-white rounded-pill px-2 py-1 shadow-sm">
                                            <i class="fas fa-clock me-1"></i><spring:message code="classwork.turnedInLate" text="Turned in Late"/>
                                            <c:if test="${not empty submission.lateDays and submission.lateDays > 0}"> (${submission.lateDays}d)</c:if>
                                        </span>
                                    </c:if>
                                </div>

                                <c:if test="${not empty submission.turnedInAt}">
                                    <div class="text-muted small mb-3">
                                        <i class="fas fa-clock me-1 text-secondary"></i><spring:message code="classwork.turnedInAt" text="Turned in"/>: <fmt:formatDate value="${submission.turnedInAt}" pattern="MMM dd, hh:mm a"/>
                                    </div>
                                </c:if>

                                <c:if test="${submission.status == 'GRADED'}">
                                    <c:if test="${not empty submission.grade}">
                                        <div class="grade-display">
                                            <div class="grade-score">${submission.grade}</div>
                                            <div class="grade-max">/ ${classwork.points} <spring:message code="classwork.pointsUnit" text="points"/></div>
                                        </div>
                                        <c:if test="${not empty submission.penaltyDeducted and submission.penaltyDeducted > 0}">
                                            <div class="alert alert-warning py-2 px-3 mt-2 mb-2 small" style="border-radius:10px;">
                                                <strong><spring:message code="submissions.latePenaltyTitle" text="Late Penalty Breakdown"/>:</strong><br>
                                                <spring:message code="submissions.rawScoreLabel" text="Raw Score"/>: <strong>${submission.rawGrade}</strong>
                                                &bull; <spring:message code="submissions.penaltyDeductedLabel" text="Penalty"/>: <strong>-${submission.penaltyDeducted}</strong>
                                                &bull; <spring:message code="submissions.adjustedScoreLabel" text="Final"/>: <strong>${submission.grade}</strong>
                                            </div>
                                        </c:if>
                                    </c:if>
                                    <c:if test="${not empty submission.feedback}">
                                        <div class="grade-feedback">
                                            <strong><spring:message code="classwork.feedback" text="Feedback"/>:</strong> ${submission.feedback}
                                        </div>
                                    </c:if>
                                </c:if>

                                <c:if test="${not empty submission.answerText}">
                                    <div class="mb-3 mt-3">
                                        <label class="form-label text-muted" style="font-size:0.8rem;"><spring:message code="classwork.yourAnswer" text="Your Answer"/></label>
                                        <div class="answer-preview-box">${submission.answerText}</div>
                                    </div>
                                </c:if>

                                <c:if test="${not empty submissionAttachments}">
                                    <div class="mb-3">
                                        <label class="form-label text-muted" style="font-size:0.8rem;"><spring:message code="classwork.attachedFiles" text="Attached Files"/></label>
                                        <div class="d-flex flex-column gap-2">
                                            <c:forEach var="att" items="${submissionAttachments}">
                                                <c:set var="subAttHref" value="${fn:startsWith(att.fileUrl, 'http') ? att.fileUrl : (fn:startsWith(att.fileUrl, '/') ? pageContext.request.contextPath.concat(att.fileUrl) : (fn:startsWith(att.fileUrl, 'resources/') ? pageContext.request.contextPath.concat('/').concat(att.fileUrl) : pageContext.request.contextPath.concat('/uploads/').concat(att.fileUrl)))}" />
                                                <a href="${subAttHref}" target="_blank" class="attachment-item p-2" style="font-size:0.85rem;">
                                                    <i class="fas fa-paperclip text-primary me-2"></i>
                                                    <span class="text-truncate">${att.fileName}</span>
                                                    <i class="fas fa-external-link-alt ms-auto small text-muted"></i>
                                                </a>
                                            </c:forEach>
                                        </div>
                                    </div>
                                </c:if>

                                <c:choose>
                                    <c:when test="${submission.status == 'GRADED'}">
                                        <div class="alert alert-secondary py-2 px-3 small mb-0 mt-3" style="border-radius:10px;">
                                            <i class="fas fa-lock me-1"></i><spring:message code="classwork.gradedLockedNotice" text="This submission has been graded and is locked from editing or unsubmitting."/>
                                        </div>
                                    </c:when>
                                    <c:when test="${not classwork.classroom.archived}">
                                        <spring:message code="classwork.unsubmitConfirm" text="Unsubmit your work? You can make changes and turn it in again." var="unsubmitConfirmMsg"/>
                                        <form action="${pageContext.request.contextPath}/classwork/${classwork.id}/unsubmit" method="post" class="mt-3">
                                            <button type="submit" class="btn btn-unsubmit w-100" onclick="return confirm('${fn:escapeXml(unsubmitConfirmMsg)}')">
                                                <i class="fas fa-undo me-1"></i><spring:message code="classwork.unsubmit" text="Unsubmit"/>
                                            </button>
                                        </form>
                                    </c:when>
                                </c:choose>
                            </c:when>
                            <c:otherwise>
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <c:choose>
                                        <c:when test="${not empty submission and submission.status == 'RETURNED'}">
                                            <div class="submission-status status-returned mb-0">
                                                <i class="fas fa-undo"></i><spring:message code="classwork.returned" text="Returned"/>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="submission-status status-assigned mb-0">
                                                <i class="fas fa-clock"></i><spring:message code="classwork.assigned" text="Assigned"/>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                    <c:if test="${not empty classwork.dueDate}">
                                        <span class="text-muted small"><spring:message code="dashboard.due" text="Due"/>: <fmt:formatDate value="${classwork.dueDate}" pattern="MMM dd, hh:mm a"/></span>
                                    </c:if>
                                </div>

                                <c:if test="${not empty submission and submission.status == 'RETURNED'}">
                                    <div class="alert alert-warning py-2 px-3 mb-3 small" style="border-radius:10px;">
                                        <div class="fw-semibold mb-1"><i class="fas fa-undo me-1"></i><spring:message code="classwork.returnedForResubmissionDesc" text="Your teacher returned this submission for resubmission."/></div>
                                        <c:if test="${not empty submission.grade}">
                                            <div><strong>Previous Score:</strong> ${submission.grade} / ${classwork.points}</div>
                                        </c:if>
                                        <c:if test="${not empty submission.feedback}">
                                            <div class="mt-1"><strong><spring:message code="classwork.feedback" text="Feedback"/>:</strong> ${submission.feedback}</div>
                                        </c:if>
                                    </div>
                                </c:if>

                                <c:if test="${not empty submission and not empty submission.lastTurnedInAt}">
                                    <div class="alert alert-light border py-2 px-3 mb-3" style="border-radius:10px; font-size:0.8rem;">
                                        <div><i class="fas fa-history me-1"></i><strong><spring:message code="classwork.lastTurnedIn" text="Last Turned In:"/></strong> <fmt:formatDate value="${submission.lastTurnedInAt}" pattern="MMM dd, yyyy, hh:mm a"/></div>
                                        <c:if test="${not empty submission.unsubmittedAt}">
                                            <div class="mt-1"><i class="fas fa-undo me-1"></i><strong><spring:message code="classwork.unsubmittedLabel" text="Unsubmitted:"/></strong> <fmt:formatDate value="${submission.unsubmittedAt}" pattern="MMM dd, yyyy, hh:mm a"/> <span class="text-muted"><spring:message code="classwork.autoDeleteNotice" text="(Auto-deletes after 1 month)"/></span></div>
                                        </c:if>
                                    </div>
                                </c:if>

                                <c:choose>
                                    <c:when test="${classwork.classroom.archived}">
                                        <div class="alert alert-secondary py-3 px-3 mb-0" style="border-radius:12px;">
                                            <div class="fw-bold mb-1"><i class="fas fa-archive me-2"></i><spring:message code="classroom.archivedBadge" text="Archived (Read-Only)"/></div>
                                            <div class="small"><spring:message code="classroom.error.archivedReadOnly" text="This classroom is archived (read-only). Changes are not permitted."/></div>
                                        </div>
                                    </c:when>
                                    <c:when test="${classwork.pastCutoff}">
                                        <div class="alert alert-danger py-3 px-3 mb-0" style="border-radius:12px;">
                                            <div class="fw-bold mb-1"><i class="fas fa-lock me-2"></i><spring:message code="classwork.submissionsClosedTitle" text="Submissions Closed"/></div>
                                            <div class="small"><spring:message code="classwork.submissionsClosedDesc" text="The cutoff deadline has passed. New submissions, file changes, and resubmissions are no longer accepted."/></div>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <c:if test="${not empty submission and not empty submissionAttachments}">
                                            <div class="mb-3">
                                                <label class="form-label text-muted small"><spring:message code="classwork.previouslyAttached" text="Previously Attached Files"/></label>
                                                <div class="d-flex flex-column gap-2">
                                                    <c:forEach var="att" items="${submissionAttachments}">
                                                        <div class="d-flex align-items-center justify-content-between p-2 border rounded-3 bg-light" style="font-size:0.82rem;">
                                                            <span class="text-truncate me-2"><i class="fas fa-paperclip me-1 text-primary"></i>${att.fileName}</span>
                                                            <form action="${pageContext.request.contextPath}/submission/${submission.id}/attachment/${att.id}/delete" method="post" class="m-0">
                                                                <button type="submit" class="btn btn-link btn-sm text-danger p-0" title="Remove file">
                                                                    <i class="fas fa-times"></i>
                                                                </button>
                                                            </form>
                                                        </div>
                                                    </c:forEach>
                                                </div>
                                            </div>
                                        </c:if>

                                        <form action="${pageContext.request.contextPath}/classwork/${classwork.id}/submit" method="post" enctype="multipart/form-data">
                                            <c:if test="${classwork.type != 'MATERIAL'}">
                                                <div class="mb-3">
                                                    <label class="form-label" style="font-size:0.875rem; font-weight:500;"><spring:message code="classwork.yourAnswer" text="Your Answer"/></label>
                                                    <textarea class="answer-textarea" name="answerText" placeholder="<spring:message code='classwork.answerPlaceholder' text='Write your answer here...'/>">${not empty submission ? submission.answerText : ''}</textarea>
                                                </div>
                                                <div class="mb-3">
                                                    <label class="form-label" style="font-size:0.875rem; font-weight:500;"><spring:message code="classwork.attachFile" text="Attach File"/></label>
                                                    <input type="file" class="form-control" name="file" style="font-size:0.875rem;">
                                                </div>
                                                <button type="submit" class="btn btn-turn-in w-100">
                                                    <i class="fas fa-paper-plane me-2"></i>
                                                    <c:choose>
                                                        <c:when test="${not empty submission and submission.status == 'RETURNED'}">
                                                            <spring:message code="classwork.resubmitBtn" text="Resubmit Work"/>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <spring:message code="classwork.turnIn" text="Turn In"/>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </button>
                                            </c:if>
                                        </form>
                                    </c:otherwise>
                                </c:choose>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:when>
                <c:when test="${isTeacher}">
                    <!-- Teacher view panel -->
                    <div class="submission-panel">
                        <div class="d-flex align-items-center justify-content-between mb-3">
                            <h6 class="mb-0"><i class="fas fa-chart-bar me-2 text-primary"></i><spring:message code="classwork.submissionsTitle" text="Submissions"/></h6>
                            <span class="badge bg-light text-dark border rounded-pill px-2 py-1" style="font-size:0.75rem;">
                                <i class="fas fa-user-check text-success me-1"></i><spring:message code="classwork.turnedIn" text="Turned In"/>: ${submittedCount + gradedCount} / ${totalStudents} <spring:message code="classwork.students" text="Students"/>
                            </span>
                        </div>
                        <div class="d-flex gap-2 flex-wrap mb-3">
                            <div class="text-center p-3 flex-fill cw-stat-box">
                                <div style="font-size:1.5rem; font-weight:700; color:#2563EB;">${submittedCount}</div>
                                <div class="text-secondary" style="font-size:0.78rem;"><spring:message code="classwork.turnedIn" text="Turned In"/></div>
                            </div>
                            <div class="text-center p-3 flex-fill cw-stat-box">
                                <div style="font-size:1.5rem; font-weight:700; color:#DC2626;">${notSubmittedCount}</div>
                                <div class="text-secondary" style="font-size:0.78rem;"><spring:message code="classwork.notTurnedIn" text="Not Turned In"/></div>
                            </div>
                            <div class="text-center p-3 flex-fill cw-stat-box">
                                <div style="font-size:1.5rem; font-weight:700; color:#059669;">${gradedCount}</div>
                                <div class="text-secondary" style="font-size:0.78rem;"><spring:message code="classwork.graded" text="Graded"/></div>
                            </div>
                        </div>
                        <c:if test="${submittedCount > 0}">
                            <div class="alert alert-warning py-2 px-3 small d-flex align-items-center justify-content-between mb-3" style="border-radius:8px;">
                                <span><i class="fas fa-clock me-1 text-warning"></i><strong>${submittedCount}</strong>
                                    <c:choose>
                                        <c:when test="${submittedCount > 1}"><spring:message code="classwork.ungradedSubPlural" text="ungraded submissions"/></c:when>
                                        <c:otherwise><spring:message code="classwork.ungradedSubSingular" text="ungraded submission"/></c:otherwise>
                                    </c:choose>
                                </span>
                                <a href="${pageContext.request.contextPath}/classwork/${classwork.id}/submissions" class="btn btn-xs btn-outline-warning fw-bold py-0 px-2" style="font-size:0.75rem; border-radius:6px;"><spring:message code="classwork.gradeAction" text="Grade"/></a>
                            </div>
                        </c:if>
                        <a href="${pageContext.request.contextPath}/classwork/${classwork.id}/submissions" class="btn btn-primary-gradient w-100">
                            <i class="fas fa-users me-2"></i><spring:message code="classwork.viewAllSubmissions" text="View All Submissions"/>
                        </a>
                    </div>
                </c:when>
            </c:choose>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
