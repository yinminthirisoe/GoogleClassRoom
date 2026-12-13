<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>403 Forbidden &ndash; Google Classroom</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/resources/css/theme.css" rel="stylesheet">
</head>
<body class="bg-light d-flex align-items-center justify-content-center" style="min-height:100vh; font-family:'Inter', sans-serif;">
<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-7 col-lg-5">
            <div class="card border-0 shadow-lg text-center p-4 p-md-5" style="border-radius:22px;">
                <div class="mx-auto mb-3 d-flex align-items-center justify-content-center bg-danger-subtle text-danger rounded-circle"
                     style="width:72px; height:72px; font-size:2rem;">
                    <i class="fas fa-ban"></i>
                </div>
                <div class="badge bg-danger-subtle text-danger rounded-pill px-3 py-1 mx-auto mb-2 fw-semibold">
                    403 Forbidden
                </div>
                <h4 class="fw-bold mb-2">
                    <spring:message code="error.accessDeniedTitle" text="Access Denied"/>
                </h4>
                <p class="text-muted mb-4">
                    <c:out value="${not empty errorMessage ? errorMessage : 'You do not have permission to perform this action.'}"/>
                </p>
                <div class="d-flex justify-content-center gap-2 flex-wrap">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-primary-gradient rounded-pill px-4">
                        <i class="fas fa-home me-1"></i><spring:message code="common.backToDashboard" text="Back to Dashboard"/>
                    </a>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
