<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="classwork.createClasswork" text="Create Classwork"/> – <spring:message code="app.name" text="Google Classroom"/></title>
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
        .create-cw-layout { max-width: 820px; margin: 0 auto; }
        .create-cw-card { background: var(--bg-card); border-radius: 16px; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); overflow: hidden; }
        .create-cw-header { background: linear-gradient(135deg, #2563EB, #3B82F6); padding: 1.75rem 2rem; color: white; }
        .create-cw-header h4 { font-weight: 700; margin: 0; color: white !important; }
        .create-cw-header p { margin: 0.3rem 0 0; opacity: 0.95; font-size: 0.9rem; color: rgba(255, 255, 255, 0.95) !important; }
        .create-cw-body { padding: 2rem; }
        .form-label { font-size: 0.875rem; font-weight: 600; color: var(--text-main); }
        .type-selector { display: flex; gap: 0.75rem; flex-wrap: wrap; }
        .type-option { flex: 1; min-width: 110px; }
        .type-option input { display: none; }
        .type-option label { display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 0.4rem; padding: 1rem 0.5rem; border: 2px solid var(--border-color); border-radius: 12px; cursor: pointer; text-align: center; transition: all 0.25s; font-size: 0.85rem; color: var(--text-secondary); background: var(--bg-card); }
        .type-option label:hover { border-color: #2563EB; background: var(--primary-soft); }
        .type-option input:checked + label { border-color: #2563EB; background: var(--primary-soft); color: var(--text-accent); font-weight: 600; }
        .type-option .type-icon { font-size: 1.5rem; }
        .section-divider { border: none; border-top: 1.5px solid var(--border-color); margin: 1.5rem 0; }
        .btn-cancel-cw { border: 1.5px solid var(--border-color); color: var(--text-secondary); background: var(--surface-nested); padding: 0.65rem 1.5rem; border-radius: 10px; font-weight: 600; transition: all 0.2s; text-decoration: none; display: inline-flex; align-items: center; gap: 0.4rem; }
        .btn-cancel-cw:hover { border-color: var(--primary); background: var(--primary-soft); color: var(--text-accent); }
        .btn-post-cw { background: linear-gradient(135deg, #2563EB, #3B82F6); border: none; color: white; padding: 0.65rem 2rem; border-radius: 10px; font-weight: 600; transition: all 0.25s; display: inline-flex; align-items: center; gap: 0.4rem; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.25); }
        .btn-post-cw:hover { transform: translateY(-2px); box-shadow: 0 8px 25px rgba(37, 99, 235, 0.35); color: white; }
        .points-nopt { font-size: 0.8rem; color: var(--text-muted); margin-top: 0.3rem; }
        .required-star { color: var(--danger); }
        .instruction-toolbar { display: flex; gap: 0.4rem; padding: 0.5rem; background: var(--surface-nested); border: 1.5px solid var(--border-color); border-bottom: none; border-radius: 10px 10px 0 0; }
        .toolbar-btn { background: var(--bg-card); border: 1px solid var(--border-color); border-radius: 6px; padding: 0.25rem 0.6rem; font-size: 0.8rem; cursor: pointer; color: var(--text-secondary); transition: all 0.2s; }
        .toolbar-btn:hover { background: var(--primary-soft); border-color: #2563EB; color: var(--text-accent); }
        .instructions-editor {
            min-height: 140px;
            border: 1.5px solid var(--border-color);
            border-top: none;
            border-radius: 0 0 10px 10px !important;
            padding: 0.75rem 1rem;
            outline: none;
            overflow-y: auto;
            background: var(--input-bg);
            line-height: 1.6;
            font-family: inherit;
            font-size: 0.95rem;
            color: var(--text-main);
        }
        .instructions-editor:focus {
            border-color: #2563EB;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15);
            outline: none;
        }
        .instructions-editor[data-placeholder]:empty:before {
            content: attr(data-placeholder);
            color: var(--text-muted);
            pointer-events: none;
        }
        .instructions-editor ul, .instructions-editor ol { padding-left: 1.5rem; margin: 0.4rem 0; }
        .instructions-editor a { color: var(--text-accent); text-decoration: underline; }
        .cw-dropzone { border: 1.5px dashed var(--border-color); border-radius: 12px; padding: 1.25rem; background: var(--surface-nested); text-align: center; }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/classroom/${classroom.id}/classwork"/>
    <jsp:param name="backTitle" value="Back to class"/>
    <jsp:param name="pageTitle" value="${classroom.className}"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="classes"/>
</jsp:include>

<!-- MAIN CONTENT -->
<div class="main-content">
    <div class="create-cw-layout">
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
            <div class="breadcrumbs-bar mb-0">
                <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
                <i class="fas fa-chevron-right crumb-sep"></i>
                <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=classwork"><c:out value="${classroom.className}"/></a>
                <i class="fas fa-chevron-right crumb-sep"></i>
                <span class="crumb-current"><spring:message code="classwork.createClasswork" text="Create Classwork"/></span>
            </div>
            <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=classwork" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
                <i class="fas fa-arrow-left me-1"></i><spring:message code="classwork.backToClasswork" text="Back to Classwork"/>
            </a>
        </div>

        <div class="create-cw-card">
            <div class="create-cw-header">
                <h4><i class="fas fa-plus-circle me-2"></i><spring:message code="classwork.createClasswork" text="Create Classwork"/></h4>
                <p><spring:message code="classwork.forClass" text="For"/> <strong>${classroom.className}</strong></p>
            </div>
            <div class="create-cw-body">

                <c:if test="${not empty error}">
                    <div class="alert alert-danger d-flex align-items-center gap-2 mb-3" style="border-radius:10px; font-size:0.875rem;">
                        <i class="fas fa-exclamation-circle"></i> ${error}
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/classwork/create" method="post" enctype="multipart/form-data" onsubmit="syncInstructionsEditor()">

                    <!-- Type -->
                    <div class="mb-4">
                        <label class="form-label"><spring:message code="classwork.type" text="Type"/> <span class="required-star">*</span></label>
                        <div class="type-selector">
                            <div class="type-option">
                                <input type="radio" name="type" id="typeAssignment" value="ASSIGNMENT" checked>
                                <label for="typeAssignment">
                                    <span class="type-icon">📋</span><spring:message code="classwork.assignment" text="Assignment"/>
                                </label>
                            </div>
                            <div class="type-option">
                                <input type="radio" name="type" id="typeQuiz" value="QUIZ">
                                <label for="typeQuiz">
                                    <span class="type-icon">❓</span><spring:message code="classwork.quiz" text="Quiz"/>
                                </label>
                            </div>
                            <div class="type-option">
                                <input type="radio" name="type" id="typeQuestion" value="QUESTION">
                                <label for="typeQuestion">
                                    <span class="type-icon">💬</span><spring:message code="classwork.question" text="Question"/>
                                </label>
                            </div>
                            <div class="type-option">
                                <input type="radio" name="type" id="typeMaterial" value="MATERIAL">
                                <label for="typeMaterial">
                                    <span class="type-icon">📚</span><spring:message code="classwork.material" text="Material"/>
                                </label>
                            </div>
                        </div>
                    </div>

                    <hr class="section-divider">

                    <!-- Title -->
                    <div class="mb-3">
                        <label class="form-label"><spring:message code="classwork.titleLabel" text="Title"/> <span class="required-star">*</span></label>
                        <input type="text" class="form-control" name="title" placeholder="<spring:message code='classwork.titlePlaceholder' text='Enter a title...'/>" value="${not empty classwork.title ? classwork.title : param.title}" required maxlength="200">
                    </div>

                    <!-- Instructions -->
                    <div class="mb-3">
                        <label class="form-label"><spring:message code="classwork.instructions" text="Instructions"/></label>
                        <div class="instruction-toolbar">
                            <button type="button" class="toolbar-btn" onmousedown="event.preventDefault()" onclick="formatText('bold')" title="<spring:message code='classwork.toolbar.bold' text='Bold'/>"><i class="fas fa-bold"></i></button>
                            <button type="button" class="toolbar-btn" onmousedown="event.preventDefault()" onclick="formatText('italic')" title="<spring:message code='classwork.toolbar.italic' text='Italic'/>"><i class="fas fa-italic"></i></button>
                            <button type="button" class="toolbar-btn" onmousedown="event.preventDefault()" onclick="formatText('underline')" title="<spring:message code='classwork.toolbar.underline' text='Underline'/>"><i class="fas fa-underline"></i></button>
                            <button type="button" class="toolbar-btn" onmousedown="event.preventDefault()" onclick="formatText('insertUnorderedList')" title="<spring:message code='classwork.toolbar.bulletList' text='Bullet List'/>"><i class="fas fa-list-ul"></i></button>
                            <button type="button" class="toolbar-btn" onmousedown="event.preventDefault()" onclick="formatText('createLink')" title="<spring:message code='classwork.toolbar.insertLink' text='Insert Link'/>"><i class="fas fa-link"></i></button>
                        </div>
                        <div class="form-control instructions-editor" id="instructionsEditor" contenteditable="true"
                             data-placeholder="<spring:message code='classwork.instructionsPlaceholder' text='Add instructions, resources, or context for your students...'/>">${not empty classwork.instructions ? classwork.instructions : param.instructions}</div>
                        <input type="hidden" name="instructions" id="instructionsInput" value="${not empty classwork.instructions ? classwork.instructions : param.instructions}">
                    </div>

                    <hr class="section-divider">

                    <!-- Points, Due Date, Status row -->
                    <div class="row g-3 mb-3">
                        <div class="col-md-4">
                            <label class="form-label"><spring:message code="classwork.points" text="Points"/></label>
                            <input type="number" class="form-control" name="points" value="${not empty classwork.points ? classwork.points : (not empty param.points ? param.points : 100)}"
                                   min="0" max="10000" id="pointsInput">
                            <div class="points-nopt">
                                <input type="checkbox" id="noPoints" onchange="togglePoints(this)"> <spring:message code="classwork.ungradedOption" text="Ungraded"/>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label"><spring:message code="classwork.dueDate" text="Due Date"/></label>
                            <fmt:formatDate value="${classwork.dueDate}" pattern="yyyy-MM-dd'T'HH:mm" var="formattedDueDate" />
                            <input type="datetime-local" class="form-control" name="dueDate" value="${not empty formattedDueDate ? formattedDueDate : param.dueDate}">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label"><spring:message code="classwork.status" text="Status"/></label>
                            <select class="form-select" name="status" id="cwStatusSelect" onchange="toggleScheduleInput()">
                                <option value="POSTED" ${(empty classwork.status or classwork.status == 'POSTED') and (empty param.status or param.status == 'POSTED') ? 'selected' : ''}><spring:message code="classroom.postNow" text="Post now"/></option>
                                <option value="SCHEDULED" ${classwork.status == 'SCHEDULED' or param.status == 'SCHEDULED' ? 'selected' : ''}><spring:message code="classwork.scheduleLater" text="Schedule for later"/></option>
                                <option value="DRAFT" ${classwork.status == 'DRAFT' or param.status == 'DRAFT' ? 'selected' : ''}><spring:message code="classroom.saveAsDraft" text="Save as draft"/></option>
                            </select>
                        </div>
                    </div>

                    <!-- Scheduled Publish Date/Time (visible when Status = SCHEDULED) -->
                    <div class="mb-3 p-3 rounded-3 border bg-light ${classwork.status == 'SCHEDULED' or param.status == 'SCHEDULED' ? '' : 'd-none'}" id="scheduledAtWrap">
                        <label class="form-label mb-1"><i class="fas fa-clock me-1 text-warning"></i><spring:message code="schedule.publishAtLabel" text="Scheduled Publish Date & Time"/> <span class="required-star">*</span></label>
                        <input type="datetime-local" class="form-control" name="scheduledAt" id="scheduledAtInput"
                               value="${not empty classwork.scheduledAtFormatted ? classwork.scheduledAtFormatted : param.scheduledAt}">
                        <small class="text-muted"><spring:message code="schedule.publishAtHint" text="Auto-publishes to students and sends notifications at this time"/></small>
                    </div>

                    <!-- Cutoff Date & Late Penalty Policy -->
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="form-label"><spring:message code="classwork.cutoffDate" text="Cutoff Date (Hard Close)"/></label>
                            <input type="datetime-local" class="form-control" name="cutoffDate"
                                   value="${not empty classwork.cutoffDateFormatted ? classwork.cutoffDateFormatted : param.cutoffDate}">
                            <small class="text-muted"><spring:message code="classwork.cutoffDateHint" text="Optional: blocks all student submissions after this time"/></small>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label"><spring:message code="classwork.latePenaltyPerDay" text="Late Penalty (% / day)"/></label>
                            <input type="number" class="form-control" name="latePenaltyPerDay" min="0" max="100" step="0.5"
                                   value="${classwork.latePenaltyPerDay != null ? classwork.latePenaltyPerDay : (not empty param.latePenaltyPerDay ? param.latePenaltyPerDay : 0)}">
                            <small class="text-muted"><spring:message code="classwork.latePenaltyHint" text="Optional % deducted from score per late day (default 0)"/></small>
                        </div>
                    </div>

                    <!-- Topic & Grade Category -->
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="form-label"><spring:message code="classwork.topicOptional" text="Topic (optional)"/></label>
                            <select class="form-select" name="topicId">
                                <option value=""><spring:message code="classwork.noTopicOpt" text="No topic"/></option>
                                <c:if test="${not empty topics}">
                                    <c:forEach var="t" items="${topics}">
                                        <option value="${t.id}" ${param.topicId == t.id ? 'selected' : ''}>${t.topicName}</option>
                                    </c:forEach>
                                </c:if>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label"><spring:message code="classwork.gradeCategory" text="Grade Category (optional)"/></label>
                            <select class="form-select" name="gradeCategoryId">
                                <option value=""><spring:message code="classwork.noCategory" text="No category"/></option>
                                <c:if test="${not empty gradeCategories}">
                                    <c:forEach var="cat" items="${gradeCategories}">
                                        <option value="${cat.id}" ${param.gradeCategoryId == cat.id ? 'selected' : ''}>${cat.categoryName} (${cat.weightPercentage}%)</option>
                                    </c:forEach>
                                </c:if>
                            </select>
                        </div>
                    </div>

                    <!-- File Attachment -->
                    <div class="mb-4">
                        <label class="form-label"><spring:message code="classwork.attachFilesLabel" text="Attach Files"/></label>
                        <div class="cw-dropzone">
                            <i class="fas fa-cloud-upload-alt fa-2x mb-2 text-primary"></i>
                            <p class="mb-2 text-secondary" style="font-size:0.9rem;"><spring:message code="classwork.dragDrop" text="Drag & drop files here or"/></p>
                            <label for="fileInput" class="btn btn-sm btn-outline-primary" style="border-radius:8px; cursor:pointer;">
                                <i class="fas fa-folder-open me-1"></i><spring:message code="classwork.browseFiles" text="Browse Files"/>
                            </label>
                            <input type="file" id="fileInput" name="file" class="d-none" multiple onchange="showFileNames(this)">
                            <div id="fileNames" class="mt-2 small text-muted"></div>
                        </div>
                    </div>

                    <!-- Action Buttons -->
                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}/classwork" class="btn-cancel-cw">
                            <i class="fas fa-times"></i><spring:message code="common.cancel" text="Cancel"/>
                        </a>
                        <div class="d-flex gap-2">
                            <button type="submit" class="btn-cancel-cw" style="cursor:pointer; border-color:#2563EB; color:var(--text-accent);"
                                    onclick="var s=document.getElementById('cwStatusSelect'); if(s){s.value='DRAFT';} toggleScheduleInput();">
                                <i class="fas fa-save"></i><spring:message code="classwork.saveDraft" text="Save as Draft"/>
                            </button>
                            <button type="submit" class="btn btn-post-cw">
                                <i class="fas fa-paper-plane"></i><spring:message code="common.post" text="Post"/>
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function toggleScheduleInput() {
        var select = document.getElementById('cwStatusSelect');
        var wrap = document.getElementById('scheduledAtWrap');
        var input = document.getElementById('scheduledAtInput');
        if (!select || !wrap || !input) return;
        var isScheduled = (select.value === 'SCHEDULED');
        wrap.classList.toggle('d-none', !isScheduled);
        input.required = isScheduled;
    }
    toggleScheduleInput();
    function togglePoints(cb) {
        document.getElementById('pointsInput').disabled = cb.checked;
        if (cb.checked) document.getElementById('pointsInput').value = '';
        else document.getElementById('pointsInput').value = '100';
    }
    function showFileNames(input) {
        var names = Array.from(input.files).map(function(f){ return f.name; }).join(', ');
        document.getElementById('fileNames').textContent = names || '';
    }
</script>
</body>
</html>
