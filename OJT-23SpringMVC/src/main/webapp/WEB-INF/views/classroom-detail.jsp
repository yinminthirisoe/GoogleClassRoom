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
    <title>${classroom.className} – <spring:message code="app.name" text="Google Classroom"/></title>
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
        /* ── CLASS HEADER BANNER ── */
        .classroom-header-banner {
            background: ${not empty classroom.themeColor ? classroom.themeColor : 'linear-gradient(135deg, #2563EB, #3B82F6)'};
            border-radius: 16px;
            padding: 2.5rem 2rem;
            color: white;
            position: relative;
            overflow: visible;
            margin-bottom: 0;
            box-shadow: 0 10px 25px -4px rgba(37, 99, 235, 0.25);
        }
        .classroom-header-banner::before {
            content: '';
            position: absolute; top: 12px; right: 24px; width: 120px; height: 120px;
            background: rgba(255,255,255,0.08); border-radius: 50%;
            pointer-events: none;
        }
        .classroom-header-banner .class-title  { font-size: 2rem; font-weight: 700; margin: 0; color: #FFFFFF !important; }
        .classroom-header-banner .class-section { opacity: .95; font-size: 1rem; margin-top: .25rem; color: rgba(255,255,255,0.95); }
        .classroom-header-banner .class-code-box {
            display: inline-flex; align-items: center; gap: .5rem;
            background: rgba(255,255,255,.2); border-radius: 8px;
            padding: .4rem .75rem; font-size: .9rem; cursor: pointer;
            border: 1px solid rgba(255,255,255,.3); margin-top: 1rem; transition: background .2s;
            color: #FFFFFF;
        }
        .classroom-header-banner .class-code-box:hover { background: rgba(255,255,255,.3); }
        .banner-light-btn {
            background: #FFFFFF !important;
            color: #1E293B !important;
            border: none !important;
        }
        .banner-light-btn:hover {
            background: #F1F5F9 !important;
            color: #0F172A !important;
        }

        /* ── TABS ── */
        .classroom-tabs { background: var(--bg-card); border-radius: 14px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); overflow: hidden; margin-bottom: 1.5rem; }
        .classroom-tabs .nav-link { color: var(--text-secondary); font-weight: 500; padding: 1rem 1.5rem; border: none; border-bottom: 3px solid transparent; border-radius: 0; font-size: .9rem; transition: all .2s; }
        .classroom-tabs .nav-link:hover  { color: var(--text-accent); background: var(--primary-soft); }
        .classroom-tabs .nav-link.active { color: var(--text-accent); border-bottom-color: var(--text-accent); background: var(--bg-card); font-weight: 600; }
        .classroom-tabs .nav-link i { margin-right: .4rem; }

        /* ── STREAM COMPOSE ── */
        .announcement-compose { background: var(--bg-card); border-radius: 14px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); padding: 1.25rem 1.5rem; margin-bottom: 1.25rem; }
        .compose-trigger { display: flex; align-items: center; gap: 1rem; cursor: pointer; }
        .compose-avatar { width: 40px; height: 40px; border-radius: 50%; background: linear-gradient(135deg, #2563EB, #3B82F6); display: flex; align-items: center; justify-content: center; color: white; font-weight: 700; font-size: 1rem; flex-shrink: 0; }
        .compose-placeholder { flex: 1; border: 1.5px solid var(--border-color); border-radius: 24px; padding: .65rem 1.25rem; color: var(--text-muted); font-size: .9rem; }
        .compose-placeholder:hover { border-color: var(--text-accent); }
        .compose-form { display: none; }
        .compose-form.show { display: block; }
        .compose-textarea { width: 100%; border: none; outline: none; resize: none; font-family: inherit; font-size: .95rem; color: var(--text-main); background: transparent; min-height: 80px; padding: .5rem 0; }

        /* ── ANNOUNCEMENT CARDS ── */
        .announcement-card { background: var(--bg-card); border-radius: 14px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); padding: 1.25rem 1.5rem; margin-bottom: 1rem; transition: all .25s ease; }
        .announcement-card:hover { box-shadow: var(--card-hover); transform: translateY(-2px); border-color: rgba(59, 130, 246, 0.35); }
        .ann-author-row { display: flex; align-items: center; gap: .75rem; margin-bottom: .75rem; }
        .ann-author-avatar { width: 38px; height: 38px; border-radius: 50%; background: linear-gradient(135deg, #2563EB, #3B82F6); display: flex; align-items: center; justify-content: center; color: white; font-weight: 700; font-size: .9rem; flex-shrink: 0; }
        .ann-author-name { font-weight: 600; font-size: .9rem; color: var(--text-main); }
        .ann-author-time { font-size: .78rem; color: var(--text-muted); }
        .ann-content { color: var(--text-secondary); font-size: .95rem; line-height: 1.6; white-space: pre-wrap; }
        .ann-actions { display: flex; align-items: center; gap: 1.5rem; margin-top: 1rem; padding-top: .75rem; border-top: 1px solid var(--border-color); }
        .ann-action-btn { background: none; border: none; color: var(--text-secondary); font-size: .85rem; cursor: pointer; display: flex; align-items: center; gap: .4rem; padding: .3rem .5rem; border-radius: 8px; transition: all .2s; }
        .ann-action-btn:hover { background: var(--primary-soft); color: var(--text-accent); }
        .ann-action-btn.liked { color: var(--text-accent); }
        .ann-recipient-box { background: var(--surface-nested); border: 1px solid var(--border-color); border-radius: 10px; font-size: .88rem; }

        /* ── COMMENTS ── */
        .comments-section { margin-top: 1rem; padding-top: .75rem; border-top: 1px solid var(--border-color); }
        .comment-item { display: flex; gap: .65rem; margin-bottom: .65rem; }
        .comment-avatar { width: 28px; height: 28px; border-radius: 50%; background: var(--primary-soft); display: flex; align-items: center; justify-content: center; font-size: .75rem; font-weight: 700; color: var(--text-accent); flex-shrink: 0; }
        .comment-bubble { background: var(--surface-nested); border-radius: 12px; padding: .5rem .85rem; flex: 1; border: 1px solid var(--border-color); }
        .comment-author { font-weight: 600; font-size: .8rem; color: var(--text-main); }
        .comment-text   { font-size: .85rem; color: var(--text-secondary); }
        .comment-input-row { display: flex; gap: .65rem; align-items: center; margin-top: .65rem; }
        .comment-input { flex: 1; border: 1.5px solid var(--input-border); background: var(--input-bg); color: var(--text-main); border-radius: 24px; padding: .4rem 1rem; font-size: .85rem; outline: none; font-family: inherit; }
        .comment-input:focus { border-color: var(--primary); }

        /* ── EMPTY STATE ── */
        .stream-empty { text-align: center; padding: 3rem; color: var(--text-muted); background: var(--bg-card); border-radius: 14px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); }
        .stream-empty i { font-size: 3rem; margin-bottom: 1rem; opacity: .45; }
        .stream-empty h6 { font-weight: 600; color: var(--text-main); }

        /* ── GRADES TAB ── */
        .grade-row { display: flex; align-items: center; gap: 1rem; padding: .9rem 1rem; border-radius: 10px; background: var(--surface-nested); margin-bottom: .6rem; border: 1px solid var(--border-color); transition: background .2s; }
        .grade-row:hover { background: var(--primary-soft); border-color: rgba(37, 99, 235, 0.25); }
        .grade-cw-icon { width: 36px; height: 36px; border-radius: 50%; background: linear-gradient(135deg, #2563EB, #3B82F6); display: flex; align-items: center; justify-content: center; color: white; font-size: .85rem; flex-shrink: 0; }
        .grade-cw-title { font-weight: 600; font-size: .9rem; color: var(--text-main); flex: 1; }
        .grade-cw-due { font-size: .78rem; color: var(--text-muted); }
        .grade-badge { font-size: .82rem; font-weight: 600; padding: .3rem .75rem; border-radius: 20px; }

        /* ── NEW ANNOUNCEMENT BUTTON ── */
        .new-ann-btn {
            display: inline-flex; align-items: center; gap: .5rem;
            background: var(--primary-soft); color: var(--text-accent); border: 1px solid rgba(59, 130, 246, 0.3);
            border-radius: 20px; padding: .5rem 1.25rem; font-size: .9rem;
            font-weight: 600; cursor: pointer; transition: all .2s;
            margin-bottom: 1rem;
        }
        .new-ann-btn:hover { background: var(--primary-soft-hover); transform: translateY(-1px); }

        /* ── CLASSWORK LIST & INSTRUCTIONS ── */
        .topic-header { font-weight: 700; font-size: 0.95rem; color: var(--text-main); margin: 1.15rem 0 0.65rem; padding-bottom: 0.35rem; border-bottom: 1px solid var(--border-color); }
        .classwork-list-item {
            display: flex;
            align-items: flex-start;
            gap: 1rem;
            padding: 1.1rem 1.25rem;
            background: var(--bg-card);
            border-radius: 14px;
            box-shadow: var(--card-shadow);
            margin-bottom: 0.75rem;
            border: 1px solid var(--border-color);
            transition: all 0.2s ease;
        }
        .classwork-list-item:hover {
            transform: translateY(-2px);
            box-shadow: var(--card-hover);
            border-color: rgba(59, 130, 246, 0.35);
        }
        .cw-icon-col { flex-shrink: 0; }
        .cw-type-icon {
            width: 42px; height: 42px; border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 1.15rem;
        }
        .cw-assignment { background: #E0F2FE; color: #2563EB; border: 1px solid rgba(37, 99, 235, 0.25); }
        .cw-quiz { background: #FFFBEB; color: #D97706; border: 1px solid rgba(217, 119, 6, 0.25); }
        .cw-material { background: #E0F2FE; color: #0284C7; border: 1px solid rgba(2, 132, 199, 0.25); }
        .cw-question { background: #F0F9FF; color: #0284C7; border: 1px solid rgba(2, 132, 199, 0.25); }
        .cw-info { flex: 1; min-width: 0; }
        .cw-title { font-weight: 600; font-size: 0.95rem; color: var(--text-main); display: inline-block; }
        .cw-title:hover { color: var(--text-accent); }
        .cw-instructions {
            color: var(--text-secondary);
            font-size: 0.85rem;
            line-height: 1.6;
            margin-top: 0.35rem;
            word-break: break-word;
        }
        .cw-instructions ul, .cw-instructions ol { padding-left: 1.25rem; margin: 0.3rem 0; }
        .cw-instructions ul { list-style-type: disc; }
        .cw-instructions ol { list-style-type: decimal; }
        .cw-instructions li { margin-bottom: 0.2rem; }
        .cw-instructions a { color: var(--text-accent); text-decoration: underline; }
        .cw-instructions p { margin-bottom: 0.3rem; }
        .cw-instructions p:last-child { margin-bottom: 0; }
        .cw-instructions b, .cw-instructions strong { font-weight: 600; }
        .cw-meta { font-size: 0.78rem; color: var(--text-secondary); margin-top: 0.35rem; }
        .cw-badges { flex-shrink: 0; }
        .status-badge {
            font-size: 0.75rem; font-weight: 600; padding: 0.25rem 0.65rem;
            border-radius: 20px; display: inline-block;
        }
        .status-badge.status-posted { background: #E0F2FE; color: #0284C7; border: 1px solid rgba(2, 132, 199, 0.25); }
        .status-badge.status-scheduled { background: #FFFBEB; color: #D97706; border: 1px solid rgba(217, 119, 6, 0.25); }
        .status-badge.status-draft { background: #E8F2FC; color: #475569; border: 1px solid #D8E8F8; }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/dashboard"/>
    <jsp:param name="backTitle" value="Back to Dashboard"/>
    <jsp:param name="pageTitle" value="${classroom.className}"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="classes"/>
</jsp:include>

<!-- MAIN CONTENT -->
<div class="main-content">

    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <nav class="breadcrumbs-bar mb-0">
            <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <span class="crumb-current"><c:out value="${classroom.className}"/></span>
        </nav>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="classroom.backToDashboard" text="Back to Dashboard"/>
        </a>
    </div>

    <!-- Flash Messages & Notifications -->
    <c:if test="${not empty notiWarning}">
        <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center justify-content-between mb-3 shadow-sm" role="alert" style="border-radius:12px; border-left: 5px solid #ffc107;">
            <div class="d-flex align-items-center gap-2">
                <i class="fas fa-exclamation-triangle fa-lg text-warning"></i>
                <div>
                    <strong><spring:message code="common.notice" text="Notice:"/></strong> ${notiWarning}
                </div>
            </div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty successMessage or not empty successMsg}">
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center mb-3 shadow-sm" role="alert" style="border-radius:12px;">
            <i class="fas fa-check-circle me-2"></i>${not empty successMessage ? successMessage : successMsg}
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMessage or not empty errorMsg}">
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center mb-3 shadow-sm" role="alert" style="border-radius:12px;">
            <i class="fas fa-exclamation-circle me-2"></i>${not empty errorMessage ? errorMessage : errorMsg}
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <c:if test="${classroom.archived}">
        <div class="alert alert-secondary border border-secondary border-opacity-50 d-flex align-items-center justify-content-between flex-wrap gap-2 mb-3 shadow-sm" role="alert" style="border-radius:14px; border-left: 5px solid #64748b !important;">
            <div class="d-flex align-items-center gap-2">
                <i class="fas fa-archive fa-lg text-secondary"></i>
                <div>
                    <strong><spring:message code="classroom.archivedBadge" text="Archived (Read-Only)"/>:</strong>
                    <span class="small"><spring:message code="classroom.archivedReadOnlyBannerClean" text="This classroom is archived and in read-only mode. Members can still view content and download existing reports, but creating, editing, deleting, commenting, and submitting are disabled."/></span>
                </div>
            </div>
            <c:if test="${isOwner}">
                <spring:message code="dashboard.restoreConfirm" text="Restore this classroom to active classes?" var="restoreHeaderConfirmMsg"/>
                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/unarchive" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(restoreHeaderConfirmMsg)}');">
                    <button type="submit" class="btn btn-sm btn-success rounded-pill px-3 fw-semibold">
                        <i class="fas fa-undo me-1"></i><spring:message code="classroom.restoreBtn" text="Unarchive / Restore"/>
                    </button>
                </form>
            </c:if>
        </div>
    </c:if>

    <!-- Class Header Banner -->
    <c:set var="bannerStyle" value="${not empty classroom.themeColor ? 'background:' += classroom.themeColor += ';' : ''}" />
    <c:if test="${not empty classroom.themeImage}">
        <c:set var="bannerImgUrl" value="${fn:startsWith(classroom.themeImage, 'http') ? classroom.themeImage : (fn:startsWith(classroom.themeImage, '/') ? pageContext.request.contextPath.concat(classroom.themeImage) : (fn:startsWith(classroom.themeImage, 'resources/') ? pageContext.request.contextPath.concat('/').concat(classroom.themeImage) : pageContext.request.contextPath.concat('/uploads/').concat(classroom.themeImage)))}" />
        <c:set var="bannerStyle" value="background: linear-gradient(180deg, rgba(15,23,42,0.45), rgba(15,23,42,0.75)), url('${bannerImgUrl}') center/cover no-repeat;" />
    </c:if>
    <div class="classroom-header-banner mb-3" style="${bannerStyle}">
        <div class="d-flex justify-content-between align-items-start flex-wrap gap-2">
            <div>
                <h2 class="class-title">${classroom.className}</h2>
                <div class="class-section">${classroom.section}
                    <c:if test="${not empty classroom.subject}"> &bull; ${classroom.subject}</c:if>
                    <c:if test="${not empty classroom.room}"> &bull; <spring:message code="classroom.room" text="Room"/> ${classroom.room}</c:if>
                </div>
            </div>
            <div class="d-flex align-items-center gap-2 flex-wrap">
                <c:choose>
                    <c:when test="${isOwner}">
                        <span class="badge bg-warning text-dark rounded-pill px-3 py-2 shadow-sm fw-semibold">
                            <i class="fas fa-crown me-1"></i><spring:message code="role.OWNER" text="Owner"/>
                        </span>
                    </c:when>
                    <c:when test="${isTeacher}">
                        <span class="badge bg-info text-dark rounded-pill px-3 py-2 shadow-sm fw-semibold">
                            <i class="fas fa-user-shield me-1"></i><spring:message code="people.coTeacher" text="Co-Teacher"/>
                        </span>
                    </c:when>
                    <c:otherwise>
                        <span class="badge bg-light text-dark rounded-pill px-3 py-2 shadow-sm fw-semibold">
                            <i class="fas fa-user-graduate me-1 text-primary"></i><spring:message code="role.STUDENT" text="Student"/>
                        </span>
                    </c:otherwise>
                </c:choose>
                <c:if test="${classroom.archived}">
                    <span class="badge bg-dark text-white rounded-pill px-3 py-2 shadow-sm"><i class="fas fa-archive me-1"></i><spring:message code="classroom.archivedBadge" text="Archived (Read-Only)"/></span>
                </c:if>
                <c:if test="${classroom.completed}">
                    <span class="badge bg-success rounded-pill px-3 py-2 shadow-sm"><i class="fas fa-check-circle me-1"></i><spring:message code="classroom.completed" text="Class Completed"/></span>
                </c:if>
                <c:if test="${not empty classroom.attachmentUrl}">
                    <c:set var="classAttHref" value="${fn:startsWith(classroom.attachmentUrl, 'http') ? classroom.attachmentUrl : (fn:startsWith(classroom.attachmentUrl, '/') ? pageContext.request.contextPath.concat(classroom.attachmentUrl) : (fn:startsWith(classroom.attachmentUrl, 'resources/') ? pageContext.request.contextPath.concat('/').concat(classroom.attachmentUrl) : pageContext.request.contextPath.concat('/uploads/').concat(classroom.attachmentUrl)))}" />
                    <spring:message code="classroom.classFile" text="Class File" var="classFileFallback"/>
                    <a href="${classAttHref}" target="_blank" class="btn btn-sm banner-light-btn rounded-pill px-3 shadow-sm fw-semibold" style="font-size:0.82rem;">
                        <i class="fas fa-paperclip me-1 text-primary"></i>${not empty classroom.attachmentName ? classroom.attachmentName : classFileFallback}
                    </a>
                </c:if>
                <div class="dropdown">
                    <button type="button" class="btn btn-sm banner-light-btn rounded-circle shadow-sm d-flex align-items-center justify-content-center"
                            style="width:34px; height:34px;" data-bs-toggle="dropdown" aria-expanded="false"
                            title="<spring:message code='classroom.classActions' text='Class Actions'/>">
                        <i class="fas fa-ellipsis-v"></i>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end border-0 shadow-lg" style="border-radius:12px; min-width:225px; z-index:1060;">
                        <c:if test="${isOwner and not classroom.archived}">
                            <li>
                                <button type="button" class="dropdown-item py-2" data-bs-toggle="modal" data-bs-target="#editClassModal">
                                    <i class="fas fa-edit me-2 text-primary"></i><spring:message code="classroom.editClass" text="Edit Class"/>
                                </button>
                            </li>
                            <li>
                                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/complete" method="post" class="m-0">
                                    <button type="submit" class="dropdown-item py-2">
                                        <i class="fas ${classroom.completed ? 'fa-check-double text-success' : 'fa-flag-checkered text-primary'} me-2"></i>
                                        <c:choose>
                                            <c:when test="${classroom.completed}"><spring:message code="classroom.completed" text="Class Completed"/></c:when>
                                            <c:otherwise><spring:message code="classroom.finishClass" text="Finish Class"/></c:otherwise>
                                        </c:choose>
                                    </button>
                                </form>
                            </li>
                        </c:if>
                        <c:if test="${isTeacher}">
                            <li>
                                <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/classroom/${classroom.id}/report/preview">
                                    <i class="fas fa-file-pdf me-2 text-danger"></i><spring:message code="classroom.pdfReport" text="PDF Grade Report"/>
                                </a>
                            </li>
                            <li>
                                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/grades/save-report" method="post" class="m-0">
                                    <button type="submit" class="dropdown-item py-2">
                                        <i class="fas fa-file-alt me-2 text-secondary"></i><spring:message code="classroom.saveTxtReport" text="Save TXT Report"/>
                                    </button>
                                </form>
                            </li>
                        </c:if>
                        <c:if test="${isOwner}">
                            <li><hr class="dropdown-divider my-1"></li>
                            <c:choose>
                                <c:when test="${not classroom.archived}">
                                    <li>
                                        <spring:message code="dashboard.archiveConfirm" text="Archive this classroom? It will be moved to Archived Classes." var="archiveBannerConfirmMsg"/>
                                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/archive" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(archiveBannerConfirmMsg)}');">
                                            <button type="submit" class="dropdown-item py-2 text-warning">
                                                <i class="fas fa-archive me-2"></i><spring:message code="classroom.archiveBtn" text="Archive"/>
                                            </button>
                                        </form>
                                    </li>
                                </c:when>
                                <c:otherwise>
                                    <li>
                                        <spring:message code="dashboard.restoreConfirm" text="Restore this classroom to active classes?" var="restoreBannerConfirmMsg"/>
                                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/unarchive" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(restoreBannerConfirmMsg)}');">
                                            <button type="submit" class="dropdown-item py-2 text-success">
                                                <i class="fas fa-undo me-2"></i><spring:message code="classroom.restoreBtn" text="Restore Class"/>
                                            </button>
                                        </form>
                                    </li>
                                </c:otherwise>
                            </c:choose>
                            <li>
                                <button type="button" class="dropdown-item py-2 text-danger" data-bs-toggle="modal" data-bs-target="#deleteClassModal">
                                    <i class="fas fa-trash-alt me-2"></i><spring:message code="classroom.deleteClass" text="Delete Class"/>
                                </button>
                            </li>
                        </c:if>
                        <c:if test="${isTeacher}">
                            <li><hr class="dropdown-divider my-1"></li>
                        </c:if>
                        <li>
                            <button type="button" class="dropdown-item py-2 text-warning" data-bs-toggle="modal" data-bs-target="#reportClassModal">
                                <i class="fas fa-flag me-2"></i><spring:message code="classroom.reportClass" text="Report Class"/>
                            </button>
                        </li>
                    </ul>
                </div>
            </div>
        </div>
        <div class="d-flex align-items-center gap-3 mt-2" style="flex-wrap:wrap;">
            <div class="d-flex align-items-center gap-1 flex-wrap">
                <div class="class-code-box" style="${not classroom.classCodeEnabled ? 'opacity:0.7;' : ''}"
                     data-code="<c:out value='${classroom.classCode}'/>"
                     data-enabled="${classroom.classCodeEnabled}"
                     onclick="if(this.dataset.enabled === 'true') copyCode(this.dataset.code);"
                     title="<spring:message code='classroom.copyCodeHint' text='Click to copy class code'/>">
                    <i class="fas fa-key"></i>
                    <span><spring:message code="welcome.code" text="Code"/>: <strong>${classroom.classCode}</strong></span>
                    <c:choose>
                        <c:when test="${classroom.classCodeEnabled}">
                            <i class="fas fa-copy fa-sm"></i>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bg-danger ms-1" style="font-size:0.65rem;"><spring:message code="classroom.codeDisabled" text="Disabled"/></span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <c:if test="${classroom.classCodeEnabled and not classroom.archived}">
                    <button type="button" class="btn btn-sm banner-light-btn rounded-pill px-2 shadow-sm"
                            onclick="copyInviteLink('${classroom.classCode}')"
                            title="<spring:message code='classroom.copyInviteLink' text='Copy Invite Link'/>">
                        <i class="fas fa-link text-primary"></i>
                    </button>
                </c:if>
                <c:if test="${(isOwner or isClassCreator) and not classroom.archived}">
                    <spring:message code="classroom.regenerateCodeConfirm" text="Generate a new class code? The old code will immediately stop working." var="regenCodeConfirmMsg"/>
                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/regenerate-code" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(regenCodeConfirmMsg)}');">
                        <button type="submit" class="btn btn-sm banner-light-btn rounded-pill px-2 shadow-sm" title="<spring:message code='classroom.regenerateCode' text='Regenerate Code'/>">
                            <i class="fas fa-sync-alt text-primary"></i>
                        </button>
                    </form>
                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/toggle-join-code" method="post" class="m-0">
                        <button type="submit" class="btn btn-sm banner-light-btn rounded-pill px-2 shadow-sm"
                                title="${classroom.classCodeEnabled ? 'Disable class joining via code' : 'Enable class joining via code'}">
                            <i class="fas ${classroom.classCodeEnabled ? 'fa-lock-open text-success' : 'fa-lock text-danger'}"></i>
                        </button>
                    </form>
                </c:if>
            </div>
            <c:if test="${isOwner and not empty classroom.teacherInviteCode}">
                <div class="class-code-box" style="background:rgba(255,255,255,0.28); border-color:rgba(255,255,255,0.5);" onclick="copyCode('${classroom.teacherInviteCode}')" title="<spring:message code='classroom.copyTeacherCodeHint' text='Click to copy Co-Teacher invite code (Owner Only)'/>">
                    <i class="fas fa-user-shield"></i>
                    <span><spring:message code="classroom.teacherCode" text="Teacher Code"/>: <strong>${classroom.teacherInviteCode}</strong></span>
                    <i class="fas fa-copy fa-sm"></i>
                </div>
            </c:if>
            <div style="opacity:.92; font-size:.85rem;">
                <i class="fas fa-user-tie me-1"></i>
                <c:choose>
                    <c:when test="${classroom.owner.defaultRole == 'STUDENT'}"><spring:message code="people.classCreator" text="Creator"/>:</c:when>
                    <c:otherwise><spring:message code="classroom.teacher" text="Teacher"/>:</c:otherwise>
                </c:choose>
                ${classroom.owner.name}
            </div>
            <c:if test="${not empty membersCount}">
                <div style="opacity:.92; font-size:.85rem;">
                    <i class="fas fa-users me-1"></i>${membersCount} <spring:message code="classroom.members" text="members"/>
                </div>
            </c:if>
        </div>
    </div>

    <!-- Tabs Navigation -->
    <div class="classroom-tabs mb-3">
        <ul class="nav nav-tabs border-0" id="classroomTabs">
            <li class="nav-item">
                <button class="nav-link ${activeTab == 'stream' ? 'active' : ''}" id="tab-stream"
                        data-bs-toggle="tab" data-bs-target="#streamTab">
                    <i class="fas fa-stream"></i><spring:message code="classroom.tab.stream" text="Stream"/>
                </button>
            </li>
            <li class="nav-item">
                <button class="nav-link ${activeTab == 'classwork' ? 'active' : ''}" id="tab-classwork"
                        data-bs-toggle="tab" data-bs-target="#classworkTab">
                    <i class="fas fa-tasks"></i><spring:message code="classroom.tab.classwork" text="Classwork"/>
                </button>
            </li>
            <li class="nav-item">
                <button class="nav-link ${activeTab == 'people' ? 'active' : ''}" id="tab-people"
                        data-bs-toggle="tab" data-bs-target="#peopleTab">
                    <i class="fas fa-users"></i><spring:message code="classroom.tab.people" text="People"/>
                </button>
            </li>
            <li class="nav-item">
                <button class="nav-link ${activeTab == 'grades' ? 'active' : ''}" id="tab-grades"
                        data-bs-toggle="tab" data-bs-target="#gradesTab">
                    <i class="fas fa-star"></i>
                    <c:choose>
                        <c:when test="${isTeacher}"><spring:message code="classroom.tab.grades" text="Grades"/></c:when>
                        <c:otherwise><spring:message code="classroom.myGradesTab" text="My Grades"/></c:otherwise>
                    </c:choose>
                </button>
            </li>
            <li class="nav-item">
                <button class="nav-link ${activeTab == 'reviews' ? 'active' : ''}" id="tab-reviews"
                        data-bs-toggle="tab" data-bs-target="#reviewsTab">
                    <i class="fas fa-star"></i><spring:message code="classroom.tab.reviewsOnly" text="Reviews"/>
                </button>
            </li>
        </ul>
    </div>

    <!-- Tab Content -->
    <div class="tab-content">

        <!-- ═══════════ STREAM TAB ═══════════ -->
        <div class="tab-pane fade ${activeTab == 'stream' || activeTab == null ? 'show active' : ''}" id="streamTab">
            <div class="row g-3">
                <!-- Main column -->
                <div class="col-lg-8">

                    <!-- Inline compose area (teachers/owners always; students only when streamPermission == POST_AND_COMMENT) -->
                    <c:if test="${not classroom.archived and (isTeacher or classroom.canStudentsPost)}">
                        <div class="announcement-compose">
                            <div class="compose-trigger" id="composeTrigger" onclick="showCompose()">
                                <div class="compose-avatar">${sessionScope.loggedUser.name.substring(0,1).toUpperCase()}</div>
                                <div class="compose-placeholder"><spring:message code="classroom.shareWithClass" text="Share something with your class..."/></div>
                            </div>
                            <div class="compose-form" id="composeForm">
                                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/announcement/create" method="post">
                                    <textarea class="compose-textarea" name="content" id="composeTextarea"
                                              placeholder="<spring:message code='classroom.announcePlaceholder' text='Announce something to your class...'/>" rows="3" required></textarea>
                                    <div class="d-flex justify-content-between align-items-center mt-2 flex-wrap gap-2">
                                        <div class="d-flex align-items-center gap-2 flex-wrap">
                                            <c:choose>
                                                <c:when test="${isTeacher}">
                                                    <select name="status" id="annStatusSelect" class="form-select form-select-sm"
                                                            style="border-radius:8px; width:auto; font-size:.8rem;" onchange="toggleAnnSchedule()">
                                                        <option value="POSTED"><spring:message code="classroom.postNow" text="Post now"/></option>
                                                        <option value="SCHEDULED"><spring:message code="classroom.schedule" text="Schedule"/></option>
                                                        <option value="DRAFT"><spring:message code="classroom.saveAsDraft" text="Save as draft"/></option>
                                                    </select>
                                                    <div id="annScheduleWrap" class="d-none">
                                                        <input type="datetime-local" name="scheduledAt" id="annScheduledAtInput"
                                                               class="form-control form-control-sm" style="border-radius:8px; font-size:.8rem;">
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <input type="hidden" name="status" value="POSTED">
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div class="d-flex gap-2">
                                            <button type="button" class="btn btn-sm btn-outline-secondary"
                                                    style="border-radius:8px;" onclick="hideCompose()"><spring:message code="common.cancel" text="Cancel"/></button>
                                            <button type="submit" class="btn btn-sm btn-primary-gradient"
                                                    style="border-radius:8px; padding: 0.35rem 0.9rem;">
                                                <i class="fas fa-paper-plane me-1"></i><spring:message code="common.post" text="Post"/>
                                            </button>
                                        </div>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </c:if>

                    <!-- Announcements List -->
                    <c:choose>
                        <c:when test="${not empty announcements}">
                            <spring:message code="classroom.deleteAnnConfirm" text="Delete this announcement?" var="delAnnConfirmMsg"/>
                            <c:forEach var="ann" items="${announcements}">
                                <div class="announcement-card">
                                    <div class="ann-author-row">
                                        <div class="ann-author-avatar">${ann.author.name.substring(0,1).toUpperCase()}</div>
                                        <div>
                                            <div class="ann-author-name">${ann.author.name}</div>
                                            <div class="ann-author-time d-flex align-items-center gap-2 flex-wrap">
                                                <c:if test="${not empty ann.postedAt}">
                                                    <span><fmt:formatDate value="${ann.postedAt}" pattern="MMM dd, yyyy hh:mm a"/></span>
                                                </c:if>
                                                <c:if test="${ann.status == 'SCHEDULED'}">
                                                    <span class="status-badge status-scheduled">
                                                        <i class="fas fa-clock me-1"></i><spring:message code="schedule.scheduledForLabel" text="Scheduled for:"/>
                                                        <c:if test="${not empty ann.scheduledAtAsDate}">
                                                            <fmt:formatDate value="${ann.scheduledAtAsDate}" pattern="MMM dd, yyyy hh:mm a"/>
                                                        </c:if>
                                                    </span>
                                                </c:if>
                                                <c:if test="${ann.status == 'DRAFT'}">
                                                    <span class="status-badge status-draft"><spring:message code="schedule.draftLabel" text="Draft"/></span>
                                                </c:if>
                                            </div>
                                        </div>
                                        <c:set var="canEditThisAnn" value="${isOwner or (isTeacher and sessionScope.loggedUser.id == ann.author.id)}"/>
                                        <c:set var="canDelThisAnn" value="${isOwner or (isTeacher and (sessionScope.loggedUser.id == ann.author.id or ann.author.defaultRole == 'STUDENT')) or (classroom.allowStudentPosts and sessionScope.loggedUser.id == ann.author.id)}"/>
                                        <c:if test="${not classroom.archived and (canEditThisAnn or canDelThisAnn)}">
                                            <span id="annRaw${ann.id}" class="d-none"><c:out value="${ann.content}"/></span>
                                            <div class="dropdown ms-auto">
                                                <button class="btn-card-icon dropdown-toggle" data-bs-toggle="dropdown">
                                                    <i class="fas fa-ellipsis-v fa-sm"></i>
                                                </button>
                                                <ul class="dropdown-menu dropdown-menu-end border-0 shadow-sm" style="border-radius:10px;">
                                                    <c:if test="${canEditThisAnn}">
                                                        <li>
                                                            <a class="dropdown-item" href="#"
                                                               onclick="openEditAnnouncementModal(${ann.id}); return false;">
                                                                <i class="fas fa-edit me-2 text-primary"></i><spring:message code="common.edit" text="Edit"/>
                                                            </a>
                                                        </li>
                                                    </c:if>
                                                    <c:if test="${canDelThisAnn}">
                                                        <li>
                                                            <a class="dropdown-item text-danger" href="#"
                                                               onclick="if(confirm('${fn:escapeXml(delAnnConfirmMsg)}')) document.getElementById('delAnn${ann.id}').submit(); return false;">
                                                                <i class="fas fa-trash me-2"></i><spring:message code="common.delete" text="Delete"/>
                                                            </a>
                                                        </li>
                                                    </c:if>
                                                </ul>
                                                <form id="delAnn${ann.id}"
                                                      action="${pageContext.request.contextPath}/announcement/${ann.id}/delete"
                                                      method="post" style="display:none;">
                                                </form>
                                            </div>
                                        </c:if>
                                    </div>
                                    <div class="ann-content">${ann.content}</div>
                                    <div class="ann-actions">
                                        <button class="ann-action-btn" ${classroom.archived ? 'disabled' : ''} onclick="${classroom.archived ? 'return false;' : 'toggleLike(this, '.concat(ann.id).concat(')')}">
                                            <i class="fas fa-thumbs-up"></i>
                                            <span>${not empty ann.likes ? ann.likes.size() : 0}</span>
                                        </button>
                                        <button class="ann-action-btn" onclick="toggleComments('comments-${ann.id}')">
                                            <i class="fas fa-comment"></i>
                                            <span>${not empty ann.comments ? ann.comments.size() : 0} <spring:message code="classroom.comments" text="comments"/></span>
                                        </button>
                                    </div>
                                    <!-- Comments Section -->
                                    <div class="comments-section" id="comments-${ann.id}" style="display:none;">
                                        <c:if test="${not empty ann.comments}">
                                            <c:forEach var="cmt" items="${ann.comments}">
                                                <div class="comment-item align-items-start">
                                                    <div class="comment-avatar">${cmt.user.name.substring(0,1).toUpperCase()}</div>
                                                    <div class="comment-bubble flex-grow-1">
                                                        <div class="d-flex justify-content-between align-items-center gap-2">
                                                            <div class="comment-author">${cmt.user.name}</div>
                                                            <c:if test="${not classroom.archived and (isTeacher or sessionScope.loggedUser.id == cmt.user.id)}">
                                                                <form action="${pageContext.request.contextPath}/comment/${cmt.id}/delete" method="post" class="m-0"
                                                                      onsubmit="return confirm('Delete this comment?');">
                                                                    <button type="submit" class="btn btn-link btn-sm p-0 text-muted" title="<spring:message code='common.delete' text='Delete'/>" style="font-size:0.75rem;">
                                                                        <i class="fas fa-trash-alt"></i>
                                                                    </button>
                                                                </form>
                                                            </c:if>
                                                        </div>
                                                        <div class="comment-text">${cmt.commentText}</div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </c:if>
                                        <c:if test="${not classroom.archived and (isTeacher or classroom.canStudentsComment)}">
                                            <div class="comment-input-row">
                                                <div class="comment-avatar">${sessionScope.loggedUser.name.substring(0,1).toUpperCase()}</div>
                                                <form action="${pageContext.request.contextPath}/announcement/${ann.id}/comment"
                                                      method="post" style="flex:1; display:flex; gap:.5rem;">
                                                    <input type="text" class="comment-input" name="commentText"
                                                           placeholder="<spring:message code='classroom.addComment' text='Add a class comment...'/>" required>
                                                    <button type="submit" class="btn btn-sm btn-primary-gradient"
                                                            style="border-radius:8px; padding:.3rem .75rem;">
                                                        <i class="fas fa-paper-plane"></i>
                                                    </button>
                                                </form>
                                            </div>
                                        </c:if>
                                        <c:if test="${not classroom.archived and not isTeacher and not classroom.canStudentsComment}">
                                            <div class="small text-muted pt-1"><i class="fas fa-lock me-1"></i><spring:message code="classroom.commentsRestrictedNote" text="Only teachers can post comments in this classroom."/></div>
                                        </c:if>
                                    </div>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="stream-empty">
                                <svg width="80" height="80" viewBox="0 0 80 80" fill="none" xmlns="http://www.w3.org/2000/svg" style="opacity:.5;margin-bottom:1rem;">
                                    <rect x="10" y="20" width="60" height="8" rx="4" fill="#2563EB"/>
                                    <rect x="10" y="36" width="45" height="6" rx="3" fill="#2563EB"/>
                                    <rect x="10" y="50" width="30" height="6" rx="3" fill="#2563EB"/>
                                    <circle cx="62" cy="58" r="12" fill="#2563EB" opacity=".3"/>
                                    <path d="M57 58h10M62 53v10" stroke="white" stroke-width="2" stroke-linecap="round"/>
                                </svg>
                                <h6><spring:message code="classroom.emptyStreamTitle" text="This is where you'll see updates for this class"/></h6>
                                <p class="text-muted small mb-0">
                                    <c:choose>
                                        <c:when test="${isTeacher}">
                                            <spring:message code="classroom.emptyStreamTeacher" text="Use the stream to connect with your class. Share something to get started!"/>
                                        </c:when>
                                        <c:otherwise>
                                            <spring:message code="classroom.emptyStreamStudent" text="Use the stream to connect with your class and check for announcements."/>
                                        </c:otherwise>
                                    </c:choose>
                                </p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Right Sidebar Panel -->
                <div class="col-lg-4">
                    <!-- Class Code Card -->
                    <div class="card border-0 shadow-sm mb-3" style="border-radius:14px;">
                        <div class="card-body">
                            <h6 class="fw-bold mb-3"><i class="fas fa-info-circle me-2 text-primary"></i><spring:message code="classroom.classInfo" text="Class Info"/></h6>
                            <div class="d-flex flex-column gap-2" style="font-size:.875rem;">
                                <div class="d-flex align-items-center justify-content-between gap-2">
                                    <div>
                                        <span class="text-muted"><spring:message code="dashboard.classCode" text="Class Code"/>:</span>
                                        <strong style="cursor:pointer;" onclick="copyCode('${classroom.classCode}')" title="<spring:message code='classroom.copyHint' text='Click to copy'/>">
                                            ${classroom.classCode} <i class="fas fa-copy fa-xs text-primary"></i>
                                        </strong>
                                    </div>
                                    <c:if test="${isTeacher and not classroom.archived}">
                                        <spring:message code="classroom.regenerateCodeConfirm" text="Generate a new class code? The old code will immediately stop working." var="regenInfoConfirmMsg"/>
                                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/regenerate-code" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(regenInfoConfirmMsg)}');">
                                            <button type="submit" class="btn btn-xs btn-outline-primary rounded-pill px-2 py-0" style="font-size:0.75rem;">
                                                <i class="fas fa-sync-alt me-1"></i><spring:message code="classroom.regenerateCode" text="Regenerate Code"/>
                                            </button>
                                        </form>
                                    </c:if>
                                </div>
                                <div>
                                    <span class="text-muted"><spring:message code="classroom.enrollmentCapacity" text="Enrollment Capacity:"/></span>
                                    <c:choose>
                                        <c:when test="${not empty classroom.maxStudents}">
                                            <strong>${studentCount} / ${classroom.maxStudents}</strong>
                                            <c:if test="${isCapacityFull}">
                                                <span class="badge bg-danger rounded-pill ms-1"><spring:message code="classroom.capacityFullBadge" text="Full"/></span>
                                            </c:if>
                                        </c:when>
                                        <c:otherwise>
                                            <span>${studentCount} (<spring:message code="classroom.capacityUnlimited" text="Unlimited"/>)</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <c:if test="${not empty classroom.subject}">
                                    <div><span class="text-muted"><spring:message code="classroom.subject" text="Subject"/>:</span> ${classroom.subject}</div>
                                </c:if>
                                <c:if test="${not empty classroom.room}">
                                    <div><span class="text-muted"><spring:message code="classroom.room" text="Room"/>:</span> ${classroom.room}</div>
                                </c:if>
                                <div><span class="text-muted"><spring:message code="classroom.teacher" text="Teacher"/>:</span> ${classroom.owner.name}</div>
                            </div>
                        </div>
                    </div>
                    <!-- Upcoming -->
                    <div class="card border-0 shadow-sm" style="border-radius:14px;">
                        <div class="card-body">
                            <h6 class="fw-bold mb-3"><i class="fas fa-bolt me-2 text-warning"></i><spring:message code="classroom.upcoming" text="Upcoming"/></h6>
                            <c:choose>
                                <c:when test="${not empty classworks}">
                                    <c:forEach var="cw" items="${classworks}" end="2">
                                        <c:if test="${not empty cw.dueDate}">
                                            <div style="display:flex;align-items:center;gap:.6rem;margin-bottom:.5rem;">
                                                <i class="fas fa-clipboard-list text-primary" style="font-size:.8rem;"></i>
                                                <div>
                                                    <div class="fw-semibold" style="font-size:.82rem;">${cw.title}</div>
                                                    <div class="text-muted" style="font-size:.75rem;">
                                                        <spring:message code="dashboard.due" text="Due"/>: <fmt:formatDate value="${cw.dueDate}" pattern="MMM dd"/>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:if>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <p class="text-muted" style="font-size:.85rem; margin:0;"><spring:message code="classroom.noUpcoming" text="No upcoming classwork"/></p>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- ═══════════ CLASSWORK TAB ═══════════ -->
        <div class="tab-pane fade ${activeTab == 'classwork' ? 'show active' : ''}" id="classworkTab">
            <jsp:include page="classwork-tab.jsp"/>
        </div>

        <!-- ═══════════ PEOPLE TAB ═══════════ -->
        <div class="tab-pane fade ${activeTab == 'people' ? 'show active' : ''}" id="peopleTab">
            <jsp:include page="people.jsp"/>
        </div>

        <!-- ═══════════ GRADES TAB ═══════════ -->
        <div class="tab-pane fade ${activeTab == 'grades' ? 'show active' : ''}" id="gradesTab">
            <jsp:include page="grades.jsp"/>
        </div>

        <!-- ═══════════ TEACHER REVIEWS TAB ═══════════ -->
        <div class="tab-pane fade ${activeTab == 'reviews' ? 'show active' : ''}" id="reviewsTab">
            <div class="row g-4">
                <!-- Left: Student Review Form (Student Only) -->
                <c:if test="${not isTeacher}">
                    <div class="col-lg-6">
                        <div class="card border-0 shadow-sm" style="border-radius:16px;">
                            <div class="card-body p-4">
                                <h5 class="fw-bold mb-2"><i class="fas fa-star text-warning me-2"></i><spring:message code="classroom.reviewTeacher" text="Review Teacher"/> (${classroom.owner.name})</h5>
                                <c:choose>
                                    <c:when test="${classroom.archived}">
                                        <div class="alert alert-secondary py-2 px-3 small mb-0" style="border-radius:10px;">
                                            <i class="fas fa-archive me-1"></i><spring:message code="classroom.archivedBadge" text="Archived (Read-Only)"/>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <p class="text-muted small mb-3">
                                            <c:choose>
                                                <c:when test="${classroom.completed}"><spring:message code="classroom.reviewCompletedDesc" text="This online class is completed! Share your feedback for your teacher."/></c:when>
                                                <c:otherwise><spring:message code="classroom.reviewPendingDesc" text="You can rate and review your teacher after completing the online class."/></c:otherwise>
                                            </c:choose>
                                        </p>
                                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/review" method="post">
                                            <div class="mb-3">
                                                <label class="form-label fw-semibold small"><spring:message code="classroom.rating" text="Rating"/></label>
                                                <select name="rating" class="form-select" required>
                                                    <option value="5" ${myReview != null && myReview.rating == 5 ? 'selected' : ''}><spring:message code="classroom.rating5" text="★★★★★ (5 - Excellent)"/></option>
                                                    <option value="4" ${myReview != null && myReview.rating == 4 ? 'selected' : ''}><spring:message code="classroom.rating4" text="★★★★☆ (4 - Very Good)"/></option>
                                                    <option value="3" ${myReview != null && myReview.rating == 3 ? 'selected' : ''}><spring:message code="classroom.rating3" text="★★★☆☆ (3 - Good)"/></option>
                                                    <option value="2" ${myReview != null && myReview.rating == 2 ? 'selected' : ''}><spring:message code="classroom.rating2" text="★★☆☆☆ (2 - Fair)"/></option>
                                                    <option value="1" ${myReview != null && myReview.rating == 1 ? 'selected' : ''}><spring:message code="classroom.rating1" text="★☆☆☆☆ (1 - Needs Improvement)"/></option>
                                                </select>
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label fw-semibold small"><spring:message code="classroom.yourReview" text="Your Review"/></label>
                                                <textarea name="comment" rows="3" class="form-control" placeholder="<spring:message code='classroom.reviewPlaceholder' text='Write your review for the teacher...'/>">${myReview != null ? myReview.comment : ''}</textarea>
                                            </div>
                                            <button type="submit" class="btn btn-primary-gradient rounded-pill px-4">
                                                <i class="fas fa-paper-plane me-1"></i>
                                                <c:choose>
                                                    <c:when test="${myReview != null}"><spring:message code="classroom.updateReview" text="Update Review"/></c:when>
                                                    <c:otherwise><spring:message code="classroom.submitReview" text="Submit Review"/></c:otherwise>
                                                </c:choose>
                                            </button>
                                        </form>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                </c:if>

                <!-- Right: Teacher Reviews List -->
                <div class="${isTeacher ? 'col-lg-12' : 'col-lg-6'}">
                    <div class="card border-0 shadow-sm" style="border-radius:16px;">
                        <div class="card-body p-4">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h5 class="fw-bold mb-0"><i class="fas fa-comments text-primary me-2"></i><spring:message code="classroom.studentReviews" text="Student Reviews"/></h5>
                                <span class="badge bg-warning text-dark rounded-pill px-3 py-2">
                                    <i class="fas fa-star me-1"></i>${avgRating} / 5.0 (${reviewCount})
                                </span>
                            </div>
                            <c:choose>
                                <c:when test="${not empty reviews}">
                                    <div class="d-flex flex-column gap-3">
                                        <c:forEach var="rev" items="${reviews}">
                                            <div class="p-3 bg-light rounded-3 border">
                                                <div class="d-flex justify-content-between align-items-center mb-1">
                                                    <span class="fw-bold text-dark">${rev.student.name}</span>
                                                    <span class="text-warning fw-bold">
                                                        <c:forEach begin="1" end="${rev.rating}">★</c:forEach><c:forEach begin="${rev.rating + 1}" end="5">☆</c:forEach>
                                                    </span>
                                                </div>
                                                <spring:message code="classroom.noComment" text="No written comment." var="noCommentText"/>
                                                <p class="text-muted small mb-1">${not empty rev.comment ? rev.comment : noCommentText}</p>
                                                <small class="text-muted" style="font-size:0.72rem;"><fmt:formatDate value="${rev.createdAt}" pattern="MMM dd, yyyy"/></small>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="text-center text-muted py-4 small">
                                        <i class="far fa-star fa-2x mb-2 opacity-50"></i>
                                        <div><spring:message code="classroom.noReviewsYet" text="No reviews submitted yet."/></div>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- ═══════════ CLASS SETTINGS MODAL (Owner Only) ═══════════ -->
<c:if test="${isOwner}">
    <div class="modal fade" id="editClassModal" data-portal="body" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-bottom">
                    <div>
                        <h5 class="modal-title fw-bold mb-0"><i class="fas fa-sliders-h me-2 text-primary"></i><spring:message code="classroom.editSettings" text="Class Settings"/></h5>
                        <small class="text-muted"><spring:message code="classroom.updateInfoSub" text="Update class details and banner theme"/></small>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/update" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="archived" value="${classroom.archived}">
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold"><spring:message code="createClass.name" text="Class Name"/></label>
                            <input type="text" name="className" class="form-control" value="<c:out value='${classroom.className}'/>" required maxlength="150">
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold"><spring:message code="createClass.section" text="Section"/></label>
                                <input type="text" name="section" class="form-control" value="<c:out value='${classroom.section}'/>" maxlength="100">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold"><spring:message code="createClass.room" text="Room"/></label>
                                <input type="text" name="room" class="form-control" value="<c:out value='${classroom.room}'/>" maxlength="50">
                            </div>
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold"><spring:message code="createClass.subject" text="Subject"/></label>
                                <input type="text" name="subject" class="form-control" value="<c:out value='${classroom.subject}'/>" maxlength="100">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold"><spring:message code="classroom.maxStudentsLabel" text="Max Students"/></label>
                                <input type="number" name="maxStudents" min="1" class="form-control" value="${classroom.maxStudents}" placeholder="<spring:message code='classroom.maxStudentsPlaceholder' text='Optional'/>">
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold"><spring:message code="createClass.themePalette" text="Theme Palette"/></label>
                            <select name="themeColor" class="form-select">
                                <c:if test="${not empty classroom.themeColor and classroom.themeColor != 'linear-gradient(135deg, #2563EB, #3B82F6)' and classroom.themeColor != 'linear-gradient(135deg, #0284C7, #0D9488)' and classroom.themeColor != 'linear-gradient(135deg, #059669, #10B981)' and classroom.themeColor != 'linear-gradient(135deg, #E11D48, #F59E0B)' and classroom.themeColor != 'linear-gradient(135deg, #334155, #64748B)'}">
                                    <option value="<c:out value='${classroom.themeColor}'/>" selected>Current Theme</option>
                                </c:if>
                                <option value="linear-gradient(135deg, #2563EB, #3B82F6)" ${classroom.themeColor == 'linear-gradient(135deg, #2563EB, #3B82F6)' ? 'selected' : ''}>Sky Blue</option>
                                <option value="linear-gradient(135deg, #0284C7, #0D9488)" ${classroom.themeColor == 'linear-gradient(135deg, #0284C7, #0D9488)' ? 'selected' : ''}>Ocean Teal</option>
                                <option value="linear-gradient(135deg, #059669, #10B981)" ${classroom.themeColor == 'linear-gradient(135deg, #059669, #10B981)' ? 'selected' : ''}>Emerald Mint</option>
                                <option value="linear-gradient(135deg, #E11D48, #F59E0B)" ${classroom.themeColor == 'linear-gradient(135deg, #E11D48, #F59E0B)' ? 'selected' : ''}>Rose Amber</option>
                                <option value="linear-gradient(135deg, #334155, #64748B)" ${classroom.themeColor == 'linear-gradient(135deg, #334155, #64748B)' ? 'selected' : ''}>Slate Dusk</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold"><i class="fas fa-image me-1 text-primary"></i><spring:message code="createClass.coverImage" text="Class Cover Image (Optional)"/></label>
                            <input type="file" class="form-control" name="imageFile" accept="image/*">
                        </div>
                        <div class="mt-3 pt-2 border-top">
                            <label class="form-label small fw-semibold"><i class="fas fa-comments me-1 text-primary"></i><spring:message code="classroom.streamPermissions" text="Stream Posting &amp; Commenting Permissions"/></label>
                            <select name="streamPermission" class="form-select">
                                <option value="POST_AND_COMMENT" ${classroom.effectiveStreamPermission == 'POST_AND_COMMENT' ? 'selected' : ''}>
                                    <spring:message code="classroom.streamPerm.postAndComment" text="Students can post and comment"/>
                                </option>
                                <option value="COMMENT_ONLY" ${classroom.effectiveStreamPermission == 'COMMENT_ONLY' ? 'selected' : ''}>
                                    <spring:message code="classroom.streamPerm.commentOnly" text="Students can only comment"/>
                                </option>
                                <option value="TEACHER_ONLY" ${classroom.effectiveStreamPermission == 'TEACHER_ONLY' ? 'selected' : ''}>
                                    <spring:message code="classroom.streamPerm.teacherOnly" text="Only teachers can post or comment"/>
                                </option>
                            </select>
                        </div>
                    </div>
                    <div class="modal-footer border-0 pt-0 px-4 pb-4">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius:10px;"><spring:message code="common.cancel" text="Cancel"/></button>
                        <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                            <i class="fas fa-save me-1"></i><spring:message code="classroom.saveSettings" text="Save Class Settings"/>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>

<!-- Edit Announcement Modal (Teacher & Owner) -->
<c:if test="${isTeacher and not classroom.archived}">
    <div class="modal fade" id="editAnnouncementModal" data-portal="body" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-bottom">
                    <h5 class="modal-title fw-bold mb-0"><i class="fas fa-edit me-2 text-primary"></i><spring:message code="classroom.editAnnouncement" text="Edit Announcement"/></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form id="editAnnouncementForm" method="post">
                    <div class="modal-body p-4">
                        <label class="form-label small fw-semibold"><spring:message code="classroom.announcementContent" text="Announcement Content"/></label>
                        <textarea name="content" id="editAnnouncementContent" class="form-control" rows="4" required style="border-radius:12px;"></textarea>
                    </div>
                    <div class="modal-footer border-0 pt-0 px-4 pb-4">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius:10px;"><spring:message code="common.cancel" text="Cancel"/></button>
                        <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                            <i class="fas fa-save me-1"></i><spring:message code="common.save" text="Save Changes"/>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>

<!-- Delete Classroom Confirmation Modal (Owner Only) -->
<c:if test="${isOwner}">
    <div class="modal fade" id="deleteClassModal" data-portal="body" tabindex="-1" aria-labelledby="deleteClassModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold text-danger" id="deleteClassModalLabel">
                        <i class="fas fa-exclamation-triangle me-2"></i><spring:message code="classroom.deleteClassroom" text="Delete Classroom"/>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body py-3">
                    <p class="mb-2"><spring:message code="classroom.deleteConfirmPrompt" text="Are you sure you want to delete"/> <strong>${classroom.className}</strong>?</p>
                    <div class="alert alert-warning d-flex align-items-center gap-2 mb-0" style="border-radius:10px; font-size:0.875rem;">
                        <i class="fas fa-info-circle flex-shrink-0"></i>
                        <span><spring:message code="classroom.deleteConfirmText" text="This will permanently delete all announcements, classworks, submissions, attachments, topics, and enrolled student records. This action cannot be undone."/></span>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius:10px;"><spring:message code="common.cancel" text="Cancel"/></button>
                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/delete" method="post" style="display:inline;">
                        <button type="submit" class="btn btn-danger" style="border-radius:10px; font-weight:600;">
                            <i class="fas fa-trash me-1"></i><spring:message code="classroom.deleteClass" text="Delete Class"/>
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</c:if>

<!-- Report Class Modal -->
<div class="modal fade" id="reportClassModal" data-portal="body" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
            <div class="modal-header border-bottom">
                <h5 class="modal-title fw-bold mb-0"><i class="fas fa-flag text-warning me-2"></i><spring:message code="classroom.reportClass" text="Report Class"/></h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/report" method="post">
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <span class="small text-muted"><spring:message code="classroom.reportingClassLabel" text="Classroom:"/></span>
                        <strong class="ms-1"><c:out value="${classroom.className}"/></strong>
                    </div>
                    <div class="mb-2">
                        <label class="form-label fw-semibold small"><spring:message code="classroom.reportReasonPrompt" text="Reason for reporting this class"/></label>
                        <textarea name="reason" class="form-control" rows="4" required maxlength="1000"
                                  placeholder="<spring:message code='classroom.reportReasonPlaceholder' text='Describe what is inappropriate or why this class should be reviewed by the Owner...'/>"></textarea>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0 px-4 pb-4">
                    <button type="button" class="btn btn-light rounded-pill px-4" data-bs-dismiss="modal"><spring:message code="common.cancel" text="Cancel"/></button>
                    <button type="submit" class="btn btn-warning rounded-pill px-4 fw-semibold">
                        <i class="fas fa-paper-plane me-1"></i><spring:message code="classroom.submitReport" text="Submit Report"/>
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Copy Code Toast -->
<div class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index: 1090;">
    <div id="copyToast" class="toast align-items-center border-0 shadow-lg"
         style="background: #2563EB; color: white; border-radius: 14px;" role="alert" aria-live="assertive" aria-atomic="true">
        <div class="d-flex">
            <div class="toast-body py-2 px-3 d-flex align-items-center gap-2">
                <i class="fas fa-check-circle fs-5 text-white"></i>
                <div>
                    <div><spring:message code="classroom.codeCopied" text="Class code copied to clipboard!"/></div>
                    <div class="small opacity-75 font-monospace fw-bold" id="copiedCodeText"></div>
                </div>
            </div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    /* ── Inline Compose & Scheduling ── */
    function toggleAnnSchedule() {
        var sel = document.getElementById('annStatusSelect');
        var wrap = document.getElementById('annScheduleWrap');
        var inp = document.getElementById('annScheduledAtInput');
        if (!sel || !wrap || !inp) return;
        var isScheduled = (sel.value === 'SCHEDULED');
        wrap.classList.toggle('d-none', !isScheduled);
        inp.required = isScheduled;
    }
    function showCompose() {
        document.getElementById('composeTrigger').style.display = 'none';
        document.getElementById('composeForm').classList.add('show');
        document.getElementById('composeTextarea').focus();
    }
    function hideCompose() {
        document.getElementById('composeTrigger').style.display = 'flex';
        document.getElementById('composeForm').classList.remove('show');
    }

    /* ── Comments & Announcement Edit ── */
    function toggleComments(id) {
        var el = document.getElementById(id);
        el.style.display = (el.style.display === 'none') ? 'block' : 'none';
    }
    function openEditAnnouncementModal(annId) {
        var form = document.getElementById('editAnnouncementForm');
        var raw = document.getElementById('annRaw' + annId);
        var textarea = document.getElementById('editAnnouncementContent');
        if (!form || !raw || !textarea) return;
        form.action = '${pageContext.request.contextPath}/announcement/' + annId + '/edit';
        textarea.value = raw.textContent || '';
        new bootstrap.Modal(document.getElementById('editAnnouncementModal')).show();
    }

    function openPeopleTab() {
        var peopleBtn = document.getElementById('tab-people');
        if (peopleBtn && typeof bootstrap !== 'undefined') {
            new bootstrap.Tab(peopleBtn).show();
            peopleBtn.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }
    }

    function openSidebarPeopleModal(modalId) {
        openPeopleTab();
        var m = document.getElementById(modalId);
        if (m && typeof bootstrap !== 'undefined') {
            setTimeout(function() { bootstrap.Modal.getOrCreateInstance(m).show(); }, 150);
        }
    }

    function openStreamAnnouncementCompose() {
        var streamBtn = document.getElementById('tab-stream');
        if (streamBtn && typeof bootstrap !== 'undefined') {
            new bootstrap.Tab(streamBtn).show();
        }
        if (typeof showCompose === 'function' && document.getElementById('composeForm')) {
            showCompose();
            document.getElementById('composeForm').scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
    }

    /* ── Invite Link Helper ── */
    function copyInviteLink(code) {
        var url = window.location.origin + '${pageContext.request.contextPath}/classroom/join?code=' + encodeURIComponent(code);
        if (typeof copyCode === 'function') {
            copyCode(url);
        } else if (navigator.clipboard) {
            navigator.clipboard.writeText(url);
        }
    }

    /* ── Like ── */
    function toggleLike(btn, annId) {
        btn.classList.toggle('liked');
        fetch('${pageContext.request.contextPath}/announcement/' + annId + '/like', { method: 'POST' });
    }

    /* ── Persist Active Tab (respect ?tab=... query param and explicit URL suffix) ── */
    var activeTabKey = 'classroomTab-${classroom.id}';
    var savedTab = sessionStorage.getItem(activeTabKey);
    var pathEndsWithExplicitTab = /\/(stream|classwork|people|grades)\/?$/.test(window.location.pathname);
    var urlParams = new URLSearchParams(window.location.search);
    var queryTab = urlParams.get('tab');

    if (queryTab) {
        var qTabEl = document.querySelector('#tab-' + queryTab);
        if (qTabEl) new bootstrap.Tab(qTabEl).show();
    } else if (!pathEndsWithExplicitTab && savedTab) {
        var tabEl = document.querySelector('[data-bs-target="' + savedTab + '"]');
        if (tabEl) new bootstrap.Tab(tabEl).show();
    }

    document.addEventListener('DOMContentLoaded', function() {
        if (typeof bootstrap === 'undefined') return;
        if (urlParams.get('edit') === '1') {
            var editModal = document.getElementById('editClassModal');
            if (editModal) bootstrap.Modal.getOrCreateInstance(editModal).show();
        } else if (urlParams.get('openAssignTeacher') === '1') {
            openSidebarPeopleModal('assignTeacherModal');
        } else if (urlParams.get('openAddStudent') === '1') {
            openSidebarPeopleModal('addStudentModal');
        } else if (urlParams.get('openSendInvite') === '1') {
            openSidebarPeopleModal('sendInviteModal');
        } else if (urlParams.get('compose') === '1') {
            openStreamAnnouncementCompose();
        }
    });

    document.querySelectorAll('#classroomTabs .nav-link').forEach(function(t) {
        t.addEventListener('shown.bs.tab', function(e) {
            sessionStorage.setItem(activeTabKey, e.target.dataset.bsTarget);
        });
    });
</script>
</body>
</html>
