<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="createClass.title" text="Create Class – Google Classroom"/></title>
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
        body { background: var(--bg-body); font-family: 'Plus Jakarta Sans', 'Inter', sans-serif; min-height: 100vh; color: var(--text-main); }
        .create-page-wrap { min-height: calc(100vh - 90px); display: flex; align-items: center; justify-content: center; padding: 1rem 0; }
        .modal-page-card { background: var(--bg-card); border-radius: 18px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); overflow: hidden; max-width: 560px; width: 100%; }
        .modal-page-header { background: linear-gradient(135deg, #2563EB, #3B82F6); padding: 2rem 2rem 1.5rem; color: white; }
        .modal-page-header h3 { font-weight: 700; margin: 0; color: white !important; }
        .modal-page-header p { margin: 0.3rem 0 0; opacity: 0.95; font-size: 0.9rem; color: rgba(255, 255, 255, 0.95) !important; }
        .modal-page-body { padding: 2rem; }
        .form-label { font-size: 0.875rem; font-weight: 600; color: var(--text-main); }
        .form-control { border-radius: 10px; border: 1.5px solid var(--input-border); padding: 0.7rem 1rem; transition: all 0.25s; font-family: inherit; color: var(--text-main); background-color: var(--input-bg); }
        .form-control:focus { border-color: #2563EB; box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15); }
        .btn-cancel { background: var(--surface-nested); border: 1.5px solid var(--border-color); color: var(--text-secondary); border-radius: 10px; padding: 0.65rem 1.5rem; font-weight: 600; transition: all 0.2s; text-decoration: none; display: inline-flex; align-items: center; }
        .btn-cancel:hover { background: var(--primary-soft); border-color: var(--primary); color: var(--text-accent); }
        .btn-create { background: linear-gradient(135deg, #2563EB, #3B82F6); border: none; color: white; border-radius: 10px; padding: 0.65rem 2rem; font-weight: 600; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.25); transition: all 0.2s; }
        .btn-create:hover { transform: translateY(-2px); box-shadow: 0 8px 25px rgba(37, 99, 235, 0.45); color: white; }
        .color-picker-row { display: flex; gap: 0.75rem; flex-wrap: wrap; margin-top: 0.5rem; }
        .color-swatch { width: 36px; height: 36px; border-radius: 50%; cursor: pointer; border: 3px solid transparent; transition: all 0.2s; box-shadow: 0 2px 6px rgba(0,0,0,0.15); }
        .color-swatch.active, .color-swatch:hover { border-color: var(--text-main); transform: scale(1.15); box-shadow: 0 4px 12px rgba(0,0,0,0.25); }
        .required-star { color: var(--danger); }
        .char-count { font-size: 0.75rem; color: var(--text-muted); float: right; }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/dashboard"/>
    <jsp:param name="backTitle" value="Back to Dashboard"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="createClass"/>
</jsp:include>

<div class="main-content">
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
    <div class="breadcrumbs-bar mb-0">
        <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
        <i class="fas fa-chevron-right crumb-sep"></i>
        <span class="crumb-current"><spring:message code="createClass.heading" text="Create New Class"/></span>
    </div>
    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
        <i class="fas fa-arrow-left me-1"></i><spring:message code="classroom.backToDashboard" text="Back to Dashboard"/>
    </a>
</div>
<div class="create-page-wrap">
    <div class="modal-page-card">
        <div class="modal-page-header">
            <div class="d-flex align-items-center gap-2 mb-2">
                <i class="fas fa-plus-circle fa-lg"></i>
                <h3><spring:message code="createClass.heading" text="Create New Class"/></h3>
            </div>
            <p><spring:message code="createClass.subtitle" text="Fill in the details to set up your classroom"/></p>
        </div>
        <div class="modal-page-body">

            <c:if test="${not empty error}">
                <div class="alert alert-danger d-flex align-items-center gap-2 mb-3" style="border-radius:10px; font-size:0.875rem;">
                    <i class="fas fa-exclamation-circle"></i> ${error}
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/classroom/create" method="post" enctype="multipart/form-data">
                <div class="mb-3">
                    <label class="form-label"><spring:message code="createClass.name" text="Class Name"/> <span class="required-star">*</span></label>
                    <input type="text" class="form-control" name="className" placeholder="<spring:message code='createClass.namePlaceholder' text='e.g. Introduction to Java'/>" maxlength="100"
                           value="${param.className}" required id="classNameInput"
                           oninput="document.getElementById('nameCount').textContent = this.value.length + '/100'">
                    <small class="char-count" id="nameCount">${not empty param.className ? param.className.length() : 0}/100</small>
                </div>
                <div class="mb-3">
                    <label class="form-label"><spring:message code="createClass.section" text="Section"/></label>
                    <input type="text" class="form-control" name="section" placeholder="<spring:message code='createClass.sectionPlaceholder' text='e.g. Period 1 or Section A'/>"
                           value="${param.section}" maxlength="50">
                </div>
                <div class="mb-3">
                    <label class="form-label"><spring:message code="createClass.subject" text="Subject"/></label>
                    <input type="text" class="form-control" name="subject" placeholder="<spring:message code='createClass.subjectPlaceholder' text='e.g. Computer Science'/>"
                           value="${param.subject}" maxlength="100">
                </div>
                <div class="row g-3 mb-3">
                    <div class="col-md-6">
                        <label class="form-label"><spring:message code="createClass.room" text="Room"/></label>
                        <input type="text" class="form-control" name="room" placeholder="<spring:message code='createClass.roomPlaceholder' text='e.g. Room 101 / Online'/>"
                               value="${param.room}" maxlength="50">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label"><spring:message code="classroom.maxStudentsLabel" text="Max Students"/></label>
                        <input type="number" class="form-control" name="maxStudents" min="1"
                               placeholder="<spring:message code='classroom.maxStudentsPlaceholder' text='Optional'/>"
                               value="${param.maxStudents}">
                    </div>
                </div>
                <div class="mb-4">
                    <label class="form-label"><spring:message code="createClass.themePalette" text="Theme Palette"/></label>
                    <div class="color-picker-row">
                        <div class="color-swatch active" style="background:linear-gradient(135deg, #2563EB, #3B82F6);" onclick="pickColor('linear-gradient(135deg, #2563EB, #3B82F6)', this)" title="<spring:message code='createClass.palette.sky' text='Sky Blue'/>"></div>
                        <div class="color-swatch" style="background:linear-gradient(135deg, #0284C7, #0D9488);" onclick="pickColor('linear-gradient(135deg, #0284C7, #0D9488)', this)" title="<spring:message code='createClass.palette.ocean' text='Ocean-Teal'/>"></div>
                        <div class="color-swatch" style="background:linear-gradient(135deg, #059669, #10B981);" onclick="pickColor('linear-gradient(135deg, #059669, #10B981)', this)" title="<spring:message code='createClass.palette.emerald' text='Emerald-Mint'/>"></div>
                        <div class="color-swatch" style="background:linear-gradient(135deg, #E11D48, #F59E0B);" onclick="pickColor('linear-gradient(135deg, #E11D48, #F59E0B)', this)" title="<spring:message code='createClass.palette.rose' text='Rose-Amber'/>"></div>
                        <div class="color-swatch" style="background:linear-gradient(135deg, #2563EB, #38BDF8);" onclick="pickColor('linear-gradient(135deg, #2563EB, #38BDF8)', this)" title="<spring:message code='createClass.palette.royal' text='Royal Sky'/>"></div>
                        <div class="color-swatch" style="background:linear-gradient(135deg, #334155, #64748B);" onclick="pickColor('linear-gradient(135deg, #334155, #64748B)', this)" title="<spring:message code='createClass.palette.slate' text='Slate Dusk'/>"></div>
                    </div>
                    <input type="hidden" name="themeColor" id="themeColorInput" value="linear-gradient(135deg, #2563EB, #3B82F6)">
                </div>
                <div class="mb-3">
                    <label class="form-label"><i class="fas fa-image me-1 text-primary"></i><spring:message code="createClass.coverImage" text="Class Cover Image (Optional)"/></label>
                    <input type="file" class="form-control" name="imageFile" id="classImageInput" accept="image/*" onchange="previewClassImage(this)">
                    <div id="classImagePreviewWrap" class="mt-2 d-none">
                        <img id="classImagePreview" src="data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 1 1%27/%3E" alt="Preview" style="width:100%; max-height:150px; object-fit:cover; border-radius:10px; border:1px solid var(--border-color);" onerror="this.onerror=null;this.src='data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 1 1%27/%3E';">
                    </div>
                </div>
                <div class="mb-4">
                    <label class="form-label"><i class="fas fa-paperclip me-1 text-primary"></i><spring:message code="createClass.attachment" text="Class File / Syllabus (Optional)"/></label>
                    <input type="file" class="form-control" name="attachmentFile">
                </div>
                <div class="mb-4">
                    <label class="form-label fw-semibold"><i class="fas fa-comments me-1 text-primary"></i><spring:message code="classroom.streamPermissions" text="Stream Posting &amp; Commenting Permissions"/></label>
                    <select class="form-select" name="streamPermission">
                        <option value="POST_AND_COMMENT"><spring:message code="classroom.streamPerm.postAndComment" text="Students can post and comment"/></option>
                        <option value="COMMENT_ONLY" selected><spring:message code="classroom.streamPerm.commentOnly" text="Students can only comment"/></option>
                        <option value="TEACHER_ONLY"><spring:message code="classroom.streamPerm.teacherOnly" text="Only teachers can post or comment"/></option>
                    </select>
                </div>
                <div class="d-flex gap-2 justify-content-end">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-cancel">
                        <i class="fas fa-times me-1"></i><spring:message code="common.cancel" text="Cancel"/>
                    </a>
                    <button type="submit" class="btn btn-create">
                        <i class="fas fa-plus me-1"></i><spring:message code="createClass.submit" text="Create Class"/>
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function pickColor(color, el) {
        document.querySelectorAll('.color-swatch').forEach(s => s.classList.remove('active'));
        el.classList.add('active');
        document.getElementById('themeColorInput').value = color;
    }
    function previewClassImage(input) {
        const wrap = document.getElementById('classImagePreviewWrap');
        const img = document.getElementById('classImagePreview');
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                img.src = e.target.result;
                wrap.classList.remove('d-none');
            };
            reader.readAsDataURL(input.files[0]);
        } else {
            wrap.classList.add('d-none');
        }
    }
</script>
</body>
</html>
