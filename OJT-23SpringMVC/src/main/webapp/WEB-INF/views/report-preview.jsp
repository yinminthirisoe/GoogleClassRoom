<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="en" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PDF Grade Report Preview – ${classroom.className}</title>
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
        .preview-container {
            max-width: 1100px;
            margin: 0 auto;
        }
        .report-card {
            background: var(--bg-card);
            border-radius: 18px;
            box-shadow: var(--card-shadow);
            border: 1px solid var(--border-color);
            overflow: hidden;
        }
        .report-header-banner {
            background: linear-gradient(135deg, #2563EB, #3B82F6);
            color: #ffffff;
            padding: 2.2rem 2.5rem;
            position: relative;
        }
        .report-header-banner h2 {
            font-weight: 700;
            font-size: 1.75rem;
            margin-bottom: 0.35rem;
            color: #ffffff !important;
        }
        .report-header-banner .meta-item {
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            font-size: 0.9rem;
            opacity: 0.95;
            margin-right: 1.2rem;
            color: #ffffff;
        }
        .stat-badge {
            background: rgba(255, 255, 255, 0.22);
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.35);
            border-radius: 12px;
            padding: 0.5rem 1rem;
            font-size: 0.85rem;
            font-weight: 600;
            color: #ffffff;
        }
        .server-path-box {
            background: var(--surface-nested);
            border: 1.5px dashed var(--border-color);
            border-radius: 12px;
            padding: 1rem 1.25rem;
        }
        .server-path-text {
            font-family: 'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, Courier, monospace;
            font-size: 0.88rem;
            color: var(--text-main);
            word-break: break-all;
            user-select: all;
        }
        .btn-action {
            border-radius: 10px;
            padding: 0.6rem 1.3rem;
            font-weight: 600;
            font-size: 0.9rem;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.2s ease;
        }
        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.12);
        }
        .pdf-frame-wrapper {
            background: var(--surface-nested);
            border-radius: 14px;
            overflow: hidden;
            border: 1px solid var(--border-color);
            height: 750px;
        }
        .pdf-frame {
            width: 100%;
            height: 100%;
            border: none;
        }
        @media print {
            body * {
                visibility: hidden;
            }
            .pdf-frame-wrapper, .pdf-frame-wrapper * {
                visibility: visible;
            }
            .pdf-frame-wrapper {
                position: absolute;
                left: 0;
                top: 0;
                width: 100%;
                height: 100%;
            }
        }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/classroom/${classroom.id}/grades"/>
    <jsp:param name="backTitle" value="Back to Grades"/>
    <jsp:param name="pageTitle" value="${classroom.className}"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="classes"/>
</jsp:include>

<div class="main-content">
<div class="preview-container">

    <!-- Breadcrumb -->
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <nav aria-label="breadcrumb" class="mb-0">
            <ol class="breadcrumb mb-0" style="font-size:0.875rem;">
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/dashboard" class="text-decoration-none text-muted"><spring:message code="common.dashboard" text="Dashboard"/></a></li>
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/classroom/${classroom.id}" class="text-decoration-none text-muted">${classroom.className}</a></li>
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=grades" class="text-decoration-none text-muted"><spring:message code="classroom.tab.grades" text="Grades"/></a></li>
                <li class="breadcrumb-item active text-primary fw-semibold" aria-current="page">PDF Report Preview</li>
            </ol>
        </nav>
        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=grades" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="classroom.backToClassroom" text="Back to Classroom"/>
        </a>
    </div>

    <!-- Flash message alerts -->
    <c:if test="${not empty successMsg}">
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 mb-3 shadow-sm" style="border-radius:12px;">
            <i class="fas fa-check-circle fa-lg"></i>
            <div>${successMsg}</div>
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-3 shadow-sm" style="border-radius:12px;">
            <i class="fas fa-exclamation-circle fa-lg"></i>
            <div>${errorMsg}</div>
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <!-- Main Report Card -->
    <div class="report-card mb-4">
        <!-- Header Banner -->
        <div class="report-header-banner">
            <div class="d-flex justify-content-between align-items-start flex-wrap gap-3">
                <div>
                    <div class="d-flex align-items-center gap-2 mb-1">
                        <span class="badge bg-white text-primary px-3 py-1 rounded-pill fw-bold" style="font-size:0.75rem; letter-spacing:0.5px;">
                            <i class="fas fa-file-pdf me-1 text-danger"></i>OFFICIAL PDF REPORT
                        </span>
                    </div>
                    <h2>${classroom.className} – Gradebook Report</h2>
                    <div class="d-flex align-items-center flex-wrap gap-2 mt-2">
                        <span class="meta-item"><i class="fas fa-chalkboard-teacher"></i>Teacher: <strong>${classroom.owner.name}</strong></span>
                        <c:if test="${not empty classroom.section}">
                            <span class="meta-item"><i class="fas fa-layer-group"></i>Section: <strong>${classroom.section}</strong></span>
                        </c:if>
                        <c:if test="${not empty classroom.subject}">
                            <span class="meta-item"><i class="fas fa-book"></i>Subject: <strong>${classroom.subject}</strong></span>
                        </c:if>
                        <span class="meta-item"><i class="fas fa-key"></i>Code: <strong>${classroom.classCode}</strong></span>
                    </div>
                </div>
                <div class="d-flex flex-column align-items-md-end gap-2">
                    <div class="stat-badge">
                        <i class="fas fa-users me-1"></i>${report.totalStudents} Enrolled Student(s)
                    </div>
                    <div class="stat-badge">
                        <i class="fas fa-tasks me-1"></i>${report.totalAssignments} Graded Assignment(s)
                    </div>
                </div>
            </div>
        </div>

        <div class="card-body p-4">

            <!-- Saved Server Filepath Section -->
            <div class="server-path-box mb-4">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-2">
                    <div class="d-flex align-items-center gap-2">
                        <i class="fas fa-hdd text-primary"></i>
                        <span class="fw-bold text-dark" style="font-size:0.95rem;">Saved Server Filepath</span>
                        <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1" style="font-size:0.75rem;">
                            <i class="fas fa-check me-1"></i>Saved Physically to Disk
                        </span>
                    </div>
                    <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3 fw-semibold shadow-sm" id="copyPathBtn" onclick="copyServerFilePath()">
                        <i class="fas fa-copy me-1" id="copyIcon"></i><span id="copyBtnText">Copy Filepath</span>
                    </button>
                </div>
                <div class="d-flex align-items-center bg-white p-2 px-3 rounded border">
                    <code class="server-path-text flex-grow-1" id="serverFilePathCode">${report.serverFilePath}</code>
                </div>
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mt-2" style="font-size:0.8rem; color:#636e72;">
                    <span><i class="fas fa-file-alt me-1"></i>Filename: <strong>${report.fileName}</strong></span>
                    <span><i class="fas fa-calendar-alt me-1"></i>Timestamp: <strong>${report.generatedDateStr}</strong></span>
                    <c:if test="${report.fileSizeBytes > 0}">
                        <span><i class="fas fa-weight-hanging me-1"></i>Size: <strong><fmt:formatNumber value="${report.fileSizeBytes / 1024}" maxFractionDigits="1"/> KB</strong></span>
                    </c:if>
                </div>
            </div>

            <!-- Action Buttons Toolbar -->
            <div class="d-flex align-items-center justify-content-between flex-wrap gap-3 pb-3 mb-4 border-bottom">
                <div class="d-flex align-items-center gap-2 flex-wrap">
                    <!-- Download PDF Button (Forces File Download) -->
                    <a href="${pageContext.request.contextPath}${report.downloadUrl}" class="btn btn-action btn-primary-gradient shadow-sm" id="downloadPdfBtn">
                        <i class="fas fa-download"></i>Download PDF
                    </a>

                    <!-- Open PDF in Browser (Native application/pdf viewer) -->
                    <a href="${pageContext.request.contextPath}${report.viewUrl}" target="_blank" class="btn btn-action btn-outline-primary" id="openBrowserPdfBtn">
                        <i class="fas fa-external-link-alt"></i>Open PDF in Browser
                    </a>

                    <!-- Print Report Button -->
                    <button type="button" class="btn btn-action btn-outline-dark" onclick="printReportPdf()" id="printReportBtn">
                        <i class="fas fa-print"></i>Print Report
                    </button>
                </div>

                <div class="d-flex align-items-center gap-2">
                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/report/pdf" method="post" class="m-0">
                        <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3" title="Regenerate updated PDF with latest grades">
                            <i class="fas fa-sync-alt me-1"></i>Regenerate PDF
                        </button>
                    </form>
                </div>
            </div>

            <!-- Embedded PDF Document Viewer -->
            <div class="d-flex justify-content-between align-items-center mb-2">
                <h6 class="fw-bold mb-0 text-dark"><i class="fas fa-eye me-2 text-primary"></i>Embedded PDF Document Preview</h6>
                <small class="text-muted">Viewing: ${report.fileName}</small>
            </div>
            <div class="pdf-frame-wrapper">
                <iframe id="pdfPreviewIframe" class="pdf-frame" src="${pageContext.request.contextPath}${report.viewUrl}"></iframe>
            </div>

        </div>
    </div>
</div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    // Copy Exact Server Filepath to Clipboard
    function copyServerFilePath() {
        var pathText = document.getElementById('serverFilePathCode').innerText.trim();
        var copyBtnText = document.getElementById('copyBtnText');
        var copyIcon = document.getElementById('copyIcon');

        if (navigator.clipboard && window.isSecureContext) {
            navigator.clipboard.writeText(pathText).then(function() {
                showCopiedFeedback();
            }).catch(function(err) {
                fallbackCopy(pathText);
            });
        } else {
            fallbackCopy(pathText);
        }

        function showCopiedFeedback() {
            copyBtnText.innerText = 'Copied!';
            copyIcon.className = 'fas fa-check text-success me-1';
            setTimeout(function() {
                copyBtnText.innerText = 'Copy Filepath';
                copyIcon.className = 'fas fa-copy me-1';
            }, 2500);
        }

        function fallbackCopy(text) {
            var textArea = document.createElement("textarea");
            textArea.value = text;
            textArea.style.position = "fixed";
            textArea.style.left = "-999999px";
            textArea.style.top = "-999999px";
            document.body.appendChild(textArea);
            textArea.focus();
            textArea.select();
            try {
                document.execCommand('copy');
                showCopiedFeedback();
            } catch (err) {
                prompt("Copy this filepath:", text);
            }
            document.body.removeChild(textArea);
        }
    }

    // Print Report
    function printReportPdf() {
        var iframe = document.getElementById('pdfPreviewIframe');
        if (iframe && iframe.contentWindow) {
            try {
                iframe.contentWindow.focus();
                iframe.contentWindow.print();
                return;
            } catch (e) {
                console.log("Could not print iframe directly, using window.print():", e);
            }
        }
        window.print();
    }
</script>
</body>
</html>
