<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%-- Classwork tab: included inside classroom-detail.jsp --%>
<div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
    <h6 class="fw-bold mb-0"><i class="fas fa-tasks me-2 text-primary"></i><spring:message code="classwork.title" text="Classwork"/></h6>
    <c:if test="${not classroom.archived and isTeacher}">
        <div class="d-flex align-items-center gap-2">
            <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" data-bs-toggle="modal" data-bs-target="#manageTopicsModal">
                <i class="fas fa-bookmark me-1"></i><spring:message code="classwork.manageTopics" text="Manage Topics"/>
            </button>
            <a href="${pageContext.request.contextPath}/classroom/${classroom.id}/classwork/create" class="btn btn-sm btn-primary-gradient">
                <i class="fas fa-plus me-1"></i><spring:message code="common.create" text="Create"/>
            </a>
        </div>
    </c:if>
</div>

<c:choose>
    <c:when test="${not empty classworks}">
        <%-- 1. Render classworks grouped by each Topic cleanly (no repeated topic headers) --%>
        <c:if test="${not empty topics}">
            <c:forEach var="topic" items="${topics}">
                <c:set var="hasTopicItems" value="false"/>
                <c:forEach var="cw" items="${classworks}">
                    <c:if test="${(cw.status == 'POSTED' or isTeacher) and not empty cw.topic and cw.topic.id == topic.id}">
                        <c:set var="hasTopicItems" value="true"/>
                    </c:if>
                </c:forEach>
                <c:if test="${hasTopicItems}">
                    <div class="topic-header">
                        <i class="fas fa-bookmark me-2 text-primary"></i><c:out value="${topic.topicName}"/>
                    </div>
                    <c:forEach var="cw" items="${classworks}">
                        <c:if test="${(cw.status == 'POSTED' or isTeacher) and not empty cw.topic and cw.topic.id == topic.id}">
                            <div class="classwork-list-item d-flex align-items-center justify-content-between gap-3 flex-wrap flex-md-nowrap">
                                <a href="${pageContext.request.contextPath}/classwork/${cw.id}" class="d-flex align-items-center gap-3 text-decoration-none flex-grow-1 min-w-0">
                                    <div class="cw-icon-col">
                                        <c:choose>
                                            <c:when test="${cw.type == 'ASSIGNMENT'}"><div class="cw-type-icon cw-assignment"><i class="fas fa-clipboard-list"></i></div></c:when>
                                            <c:when test="${cw.type == 'QUIZ'}"><div class="cw-type-icon cw-quiz"><i class="fas fa-question-circle"></i></div></c:when>
                                            <c:when test="${cw.type == 'MATERIAL'}"><div class="cw-type-icon cw-material"><i class="fas fa-book"></i></div></c:when>
                                            <c:otherwise><div class="cw-type-icon cw-question"><i class="fas fa-comment-dots"></i></div></c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div class="cw-info">
                                        <div class="cw-title"><c:out value="${cw.title}"/></div>
                                        <div class="cw-meta">
                                            <c:if test="${not empty cw.dueDate}">
                                                <i class="fas fa-calendar me-1"></i><spring:message code="dashboard.due" text="Due"/>: <fmt:formatDate value="${cw.dueDate}" pattern="MMM dd, yyyy hh:mm a"/>
                                            </c:if>
                                            <c:if test="${empty cw.dueDate and isTeacher}">
                                                <span class="text-warning"><i class="fas fa-exclamation-circle me-1"></i><spring:message code="classwork.noDueDate" text="No due date"/></span>
                                            </c:if>
                                            <c:if test="${cw.status == 'SCHEDULED' and not empty cw.scheduledAtAsDate}">
                                                <span class="ms-2 text-warning fw-semibold"><i class="fas fa-clock me-1"></i><spring:message code="schedule.scheduledForLabel" text="Scheduled for:"/> <fmt:formatDate value="${cw.scheduledAtAsDate}" pattern="MMM dd, yyyy hh:mm a"/></span>
                                            </c:if>
                                            <c:if test="${not empty cw.points}">
                                                <span class="ms-2"><i class="fas fa-star me-1 text-warning"></i>${cw.points} <spring:message code="dashboard.pts" text="pts"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </a>
                                <div class="cw-badges d-flex align-items-center gap-2 flex-wrap justify-content-end">
                                    <c:if test="${isTeacher and not empty cwProgressMap[cw.id]}">
                                        <c:set var="prog" value="${cwProgressMap[cw.id]}"/>
                                        <span class="badge bg-light text-dark border rounded-pill px-2 py-1" style="font-size:0.75rem;">
                                            <i class="fas fa-user-check text-success me-1"></i><spring:message code="classwork.turnedIn" text="Turned In"/>: ${prog.turnedIn} / ${prog.totalStudents} <spring:message code="classwork.students" text="Students"/>
                                        </span>
                                        <c:if test="${prog.ungraded > 0}">
                                            <span class="badge bg-warning-subtle text-warning border border-warning rounded-pill px-2 py-1" style="font-size:0.75rem;">
                                                <i class="fas fa-clock me-1"></i>${prog.ungraded} <spring:message code="classwork.ungraded" text="Ungraded"/>
                                            </span>
                                        </c:if>
                                    </c:if>

                                    <span class="status-badge status-${cw.status.toString().toLowerCase()}">
                                        <spring:message code="classwork.status.${cw.status}" text="${cw.status}"/>
                                    </span>

                                    <c:if test="${(cw.status == 'DRAFT' or cw.status == 'SCHEDULED') and (isOwner or (isTeacher and cw.teacher.id == sessionScope.loggedUser.id)) and not classroom.archived}">
                                        <form action="${pageContext.request.contextPath}/classwork/${cw.id}/publish" method="post" style="display:inline;">
                                            <button type="submit" class="btn btn-sm btn-success rounded-pill px-3 py-1" style="font-size:0.75rem;" title="<spring:message code='classwork.publishHint' text='Publish this draft'/>">
                                                <i class="fas fa-paper-plane me-1"></i><spring:message code="classwork.publish" text="Publish"/>
                                            </button>
                                        </form>
                                    </c:if>

                                    <c:if test="${isTeacher}">
                                        <c:if test="${not classroom.archived and (isOwner or cw.teacher.id == sessionScope.loggedUser.id)}">
                                            <a href="${pageContext.request.contextPath}/classroom/${classroom.id}/classwork/${cw.id}/edit"
                                               class="btn btn-xs btn-outline-secondary" style="font-size:0.75rem; padding:0.25rem 0.6rem; border-radius:6px;"
                                               title="<spring:message code='common.edit' text='Edit'/>">
                                                <i class="fas fa-edit"></i>
                                            </a>
                                        </c:if>
                                        <a href="${pageContext.request.contextPath}/classwork/${cw.id}/submissions"
                                           class="btn btn-xs btn-outline-primary" style="font-size:0.75rem; padding:0.25rem 0.6rem; border-radius:6px;"
                                           title="<spring:message code='classwork.viewSubmissions' text='View Submissions'/>">
                                            <i class="fas fa-users"></i>
                                        </a>
                                    </c:if>
                                </div>
                            </div>
                        </c:if>
                    </c:forEach>
                </c:if>
            </c:forEach>
        </c:if>

        <%-- 2. Render classworks with No Topic --%>
        <c:set var="hasNoTopicItems" value="false"/>
        <c:forEach var="cw" items="${classworks}">
            <c:if test="${(cw.status == 'POSTED' or isTeacher) and empty cw.topic}">
                <c:set var="hasNoTopicItems" value="true"/>
            </c:if>
        </c:forEach>
        <c:if test="${hasNoTopicItems}">
            <div class="topic-header text-muted">
                <i class="fas fa-bookmark me-2"></i><spring:message code="classwork.noTopic" text="No Topic"/>
            </div>
            <c:forEach var="cw" items="${classworks}">
                <c:if test="${(cw.status == 'POSTED' or isTeacher) and empty cw.topic}">
                    <div class="classwork-list-item d-flex align-items-center justify-content-between gap-3 flex-wrap flex-md-nowrap">
                        <a href="${pageContext.request.contextPath}/classwork/${cw.id}" class="d-flex align-items-center gap-3 text-decoration-none flex-grow-1 min-w-0">
                            <div class="cw-icon-col">
                                <c:choose>
                                    <c:when test="${cw.type == 'ASSIGNMENT'}"><div class="cw-type-icon cw-assignment"><i class="fas fa-clipboard-list"></i></div></c:when>
                                    <c:when test="${cw.type == 'QUIZ'}"><div class="cw-type-icon cw-quiz"><i class="fas fa-question-circle"></i></div></c:when>
                                    <c:when test="${cw.type == 'MATERIAL'}"><div class="cw-type-icon cw-material"><i class="fas fa-book"></i></div></c:when>
                                    <c:otherwise><div class="cw-type-icon cw-question"><i class="fas fa-comment-dots"></i></div></c:otherwise>
                                </c:choose>
                            </div>
                            <div class="cw-info">
                                <div class="cw-title"><c:out value="${cw.title}"/></div>
                                <div class="cw-meta">
                                    <c:if test="${not empty cw.dueDate}">
                                        <i class="fas fa-calendar me-1"></i><spring:message code="dashboard.due" text="Due"/>: <fmt:formatDate value="${cw.dueDate}" pattern="MMM dd, yyyy hh:mm a"/>
                                    </c:if>
                                    <c:if test="${empty cw.dueDate and isTeacher}">
                                        <span class="text-warning"><i class="fas fa-exclamation-circle me-1"></i><spring:message code="classwork.noDueDate" text="No due date"/></span>
                                    </c:if>
                                    <c:if test="${cw.status == 'SCHEDULED' and not empty cw.scheduledAtAsDate}">
                                        <span class="ms-2 text-warning fw-semibold"><i class="fas fa-clock me-1"></i><spring:message code="schedule.scheduledForLabel" text="Scheduled for:"/> <fmt:formatDate value="${cw.scheduledAtAsDate}" pattern="MMM dd, yyyy hh:mm a"/></span>
                                    </c:if>
                                    <c:if test="${not empty cw.points}">
                                        <span class="ms-2"><i class="fas fa-star me-1 text-warning"></i>${cw.points} <spring:message code="dashboard.pts" text="pts"/></span>
                                    </c:if>
                                </div>
                            </div>
                        </a>
                        <div class="cw-badges d-flex align-items-center gap-2 flex-wrap justify-content-end">
                            <c:if test="${isTeacher and not empty cwProgressMap[cw.id]}">
                                <c:set var="prog" value="${cwProgressMap[cw.id]}"/>
                                <span class="badge bg-light text-dark border rounded-pill px-2 py-1" style="font-size:0.75rem;">
                                    <i class="fas fa-user-check text-success me-1"></i><spring:message code="classwork.turnedIn" text="Turned In"/>: ${prog.turnedIn} / ${prog.totalStudents} <spring:message code="classwork.students" text="Students"/>
                                </span>
                                <c:if test="${prog.ungraded > 0}">
                                    <span class="badge bg-warning-subtle text-warning border border-warning rounded-pill px-2 py-1" style="font-size:0.75rem;">
                                        <i class="fas fa-clock me-1"></i>${prog.ungraded} <spring:message code="classwork.ungraded" text="Ungraded"/>
                                    </span>
                                </c:if>
                            </c:if>

                            <span class="status-badge status-${cw.status.toString().toLowerCase()}">
                                <spring:message code="classwork.status.${cw.status}" text="${cw.status}"/>
                            </span>

                            <c:if test="${(cw.status == 'DRAFT' or cw.status == 'SCHEDULED') and (isOwner or (isTeacher and cw.teacher.id == sessionScope.loggedUser.id)) and not classroom.archived}">
                                <form action="${pageContext.request.contextPath}/classwork/${cw.id}/publish" method="post" style="display:inline;">
                                    <button type="submit" class="btn btn-sm btn-success rounded-pill px-3 py-1" style="font-size:0.75rem;" title="<spring:message code='classwork.publishHint' text='Publish this draft'/>">
                                        <i class="fas fa-paper-plane me-1"></i><spring:message code="classwork.publish" text="Publish"/>
                                    </button>
                                </form>
                            </c:if>

                            <c:if test="${isTeacher}">
                                <c:if test="${not classroom.archived and (isOwner or cw.teacher.id == sessionScope.loggedUser.id)}">
                                    <a href="${pageContext.request.contextPath}/classroom/${classroom.id}/classwork/${cw.id}/edit"
                                       class="btn btn-xs btn-outline-secondary" style="font-size:0.75rem; padding:0.25rem 0.6rem; border-radius:6px;"
                                       title="<spring:message code='common.edit' text='Edit'/>">
                                        <i class="fas fa-edit"></i>
                                    </a>
                                </c:if>
                                <a href="${pageContext.request.contextPath}/classwork/${cw.id}/submissions"
                                   class="btn btn-xs btn-outline-primary" style="font-size:0.75rem; padding:0.25rem 0.6rem; border-radius:6px;"
                                   title="<spring:message code='classwork.viewSubmissions' text='View Submissions'/>">
                                    <i class="fas fa-users"></i>
                                </a>
                            </c:if>
                        </div>
                    </div>
                </c:if>
            </c:forEach>
        </c:if>
    </c:when>
    <c:otherwise>
        <div class="stream-empty">
            <i class="fas fa-tasks d-block" style="font-size:3rem; opacity:0.35; margin-bottom:1rem;"></i>
            <h6><spring:message code="classwork.noClasswork" text="No classwork yet"/></h6>
            <p class="text-muted" style="font-size:0.9rem;">
                <c:choose>
                    <c:when test="${isTeacher}">
                        <spring:message code="classwork.noClassworkTeacher" text="Create your first assignment, quiz, or material."/>
                    </c:when>
                    <c:otherwise><spring:message code="classwork.noClassworkStudent" text="Your teacher hasn't assigned anything yet."/></c:otherwise>
                </c:choose>
            </p>
            <c:if test="${not classroom.archived and isTeacher}">
                <a href="${pageContext.request.contextPath}/classroom/${classroom.id}/classwork/create" class="btn btn-sm btn-primary-gradient">
                    <i class="fas fa-plus me-1"></i><spring:message code="classwork.createClasswork" text="Create Classwork"/>
                </a>
            </c:if>
        </div>
    </c:otherwise>
</c:choose>

<!-- Manage Topics Modal (Teachers Only, uses existing TopicController endpoints) -->
<c:if test="${not classroom.archived and isTeacher}">
    <div class="modal fade" id="manageTopicsModal" data-portal="body" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-bottom">
                    <h5 class="modal-title fw-bold mb-0"><i class="fas fa-bookmark me-2 text-primary"></i><spring:message code="classwork.manageTopics" text="Manage Topics"/></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/topic/create" method="post" class="d-flex gap-2 mb-4">
                        <input type="text" name="topicName" class="form-control" placeholder="<spring:message code='classwork.topicName' text='Topic Name'/>" required maxlength="100">
                        <button type="submit" class="btn btn-primary-gradient px-3 text-nowrap">
                            <i class="fas fa-plus me-1"></i><spring:message code="classwork.addTopic" text="Add Topic"/>
                        </button>
                    </form>

                    <c:choose>
                        <c:when test="${not empty topics}">
                            <div class="d-flex flex-column gap-2">
                                <c:forEach var="t" items="${topics}">
                                    <div class="d-flex align-items-center gap-2 p-2 rounded-3 border bg-light">
                                        <form action="${pageContext.request.contextPath}/topic/${t.id}/update" method="post" class="d-flex align-items-center gap-2 flex-grow-1 m-0">
                                            <input type="text" name="topicName" class="form-control form-control-sm" value="<c:out value='${t.topicName}'/>" required maxlength="100">
                                            <button type="submit" class="btn btn-sm btn-outline-primary" title="<spring:message code='common.save' text='Save'/>">
                                                <i class="fas fa-check"></i>
                                            </button>
                                        </form>
                                        <form action="${pageContext.request.contextPath}/topic/${t.id}/delete" method="post" class="m-0" onsubmit="return confirm('Delete this topic?');">
                                            <button type="submit" class="btn btn-sm btn-outline-danger" title="<spring:message code='common.delete' text='Delete'/>">
                                                <i class="fas fa-trash"></i>
                                            </button>
                                        </form>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center text-muted small py-3">
                                <spring:message code="classwork.noTopicsYet" text="No topics created yet."/>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</c:if>
