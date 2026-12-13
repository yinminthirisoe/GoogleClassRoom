<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="auth.loginTitle" text="Sign In – Google Classroom"/></title>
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
        body { background: var(--bg-body); font-family: 'Plus Jakarta Sans', 'Inter', sans-serif; color: var(--text-main); }
        .auth-topbar { position: fixed; top: 1rem; right: 1.25rem; z-index: 1050; display: flex; gap: 0.5rem; align-items: center; }
        .auth-wrapper { min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 1.5rem; }
        .auth-card { border-radius: 20px; overflow: hidden; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); max-width: 900px; width: 100%; background: var(--bg-card); }
        .auth-left { background: linear-gradient(135deg, #2563EB 0%, #3B82F6 100%); padding: 3rem 2.5rem; color: white; display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; }
        .auth-left .logo-icon { font-size: 4rem; margin-bottom: 1rem; color: #ffffff; }
        .auth-left h1 { font-weight: 700; font-size: 1.85rem; margin-bottom: 0.5rem; color: #ffffff !important; }
        .auth-left .tagline { opacity: 0.95; font-size: 1rem; letter-spacing: 0.5px; color: rgba(255,255,255,0.95); }
        .auth-left .features { margin-top: 2.5rem; text-align: left; width: 100%; }
        .auth-left .feature-item { display: flex; align-items: center; gap: 0.75rem; margin-bottom: 1rem; font-size: 0.95rem; color: #ffffff; }
        .auth-left .feature-item i { font-size: 1.1rem; opacity: 0.95; }
        .auth-right { background: var(--bg-card); padding: 3rem 2.5rem; }
        .auth-right h2 { font-weight: 700; color: var(--text-main); margin-bottom: 0.25rem; font-size: 1.6rem; }
        .auth-right .subtitle { color: var(--text-secondary); font-size: 0.9rem; margin-bottom: 2rem; }
        .form-label { font-size: 0.875rem; font-weight: 600; color: var(--text-main); }
        .form-control { border-radius: 10px; border: 1.5px solid var(--input-border); padding: 0.65rem 1rem; font-size: 0.95rem; transition: all 0.25s; font-family: inherit; color: var(--text-main); background-color: var(--input-bg); }
        .form-control:focus { border-color: #2563EB; box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15); }
        .input-group-text { border-radius: 10px 0 0 10px; border: 1.5px solid var(--input-border); background: var(--surface-nested); color: var(--text-secondary); }
        .input-group .form-control { border-radius: 0 10px 10px 0; }
        .btn-primary-gradient { background: #2563EB; border: none; color: white; font-weight: 600; padding: 0.75rem 1.5rem; border-radius: 10px; width: 100%; font-size: 1rem; transition: all 0.25s; letter-spacing: 0.3px; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.25); }
        .btn-primary-gradient:hover { background: #1D4ED8; transform: translateY(-2px); box-shadow: 0 8px 25px rgba(37, 99, 235, 0.35); color: white; }
        .alert-error { background: #FEE2E2; border: 1px solid #FCA5A5; color: #DC2626; border-radius: 10px; padding: 0.75rem 1rem; font-size: 0.875rem; display: flex; align-items: center; gap: 0.5rem; }
        [data-theme="dark"] .alert-error, body.dark-mode .alert-error { background: rgba(239,68,68,0.18); border-color: rgba(248,113,113,0.4); color: #FECACA; }
        .forgot-link { font-size: 0.85rem; color: var(--text-accent); text-decoration: none; font-weight: 500; }
        .forgot-link:hover { text-decoration: underline; color: var(--text-accent-hover); }
        .sign-up-link { text-align: center; margin-top: 1.5rem; font-size: 0.9rem; color: var(--text-secondary); }
        .sign-up-link a { color: var(--text-accent); font-weight: 600; text-decoration: none; }
        .sign-up-link a:hover { text-decoration: underline; color: var(--text-accent-hover); }
        @media (max-width: 767px) { .auth-left { padding: 2rem 1.5rem; } .auth-right { padding: 2rem 1.5rem; } }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<div class="auth-topbar">
    <a href="${pageContext.request.contextPath}/welcome" class="icon-btn" title="<spring:message code='app.name' text='Google Classroom'/>">
        <i class="fas fa-home"></i>
    </a>
    <button class="theme-toggle-btn icon-btn" id="themeToggleBtn" title="<spring:message code='nav.toggleTheme' text='Toggle Day/Night Mode'/>" onclick="toggleTheme()">
        <i class="fas fa-moon"></i>
    </button>
    <div class="dropdown">
        <button class="icon-btn dropdown-toggle" data-bs-toggle="dropdown" title="<spring:message code='nav.changeLanguage' text='Change Language'/>">
            <i class="fas fa-globe"></i>
        </button>
        <ul class="dropdown-menu dropdown-menu-end shadow border-0" style="border-radius:12px;">
            <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('en')">🇬🇧 English</a></li>
            <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('my')">🇲🇲 မြန်မာစာ (Myanmar)</a></li>
        </ul>
    </div>
</div>

<div class="auth-wrapper">
    <div class="auth-card">
        <div class="row g-0">
            <!-- Left Side -->
            <div class="col-md-5 auth-left">
                <div class="logo-icon">
                    <i class="fas fa-graduation-cap"></i>
                </div>
                <h1><spring:message code="app.name" text="Google Classroom"/></h1>
                <p class="tagline"><spring:message code="app.tagline" text="Learn • Share • Grow"/></p>
                <div class="features">
                    <div class="feature-item">
                        <i class="fas fa-chalkboard-teacher"></i>
                        <span><spring:message code="auth.feature1" text="Manage classes effortlessly"/></span>
                    </div>
                    <div class="feature-item">
                        <i class="fas fa-tasks"></i>
                        <span><spring:message code="auth.feature2" text="Assign and track classwork"/></span>
                    </div>
                    <div class="feature-item">
                        <i class="fas fa-comments"></i>
                        <span><spring:message code="auth.feature3" text="Collaborate in real time"/></span>
                    </div>
                    <div class="feature-item">
                        <i class="fas fa-chart-line"></i>
                        <span><spring:message code="auth.feature4" text="Track student progress"/></span>
                    </div>
                </div>
            </div>
            <!-- Right Side -->
            <div class="col-md-7 auth-right">
                <h2><spring:message code="auth.welcomeBack" text="Welcome Back!"/></h2>
                <p class="subtitle"><spring:message code="auth.signInSubtitle" text="Sign in to continue to Google Classroom"/></p>

                <c:if test="${not empty error}">
                    <div class="alert-error mb-3">
                        <i class="fas fa-exclamation-circle"></i>
                        ${error}
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/login" method="post">
                    <div class="mb-3">
                        <label class="form-label"><spring:message code="auth.email" text="Email Address"/></label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="fas fa-envelope"></i></span>
                            <input type="email" class="form-control" name="email" placeholder="you@example.com" required autofocus>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label"><spring:message code="auth.password" text="Password"/></label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="fas fa-lock"></i></span>
                            <input type="password" class="form-control" name="password" id="passwordField" placeholder="••••••••" required style="border-radius:0;">
                            <button type="button" class="btn btn-outline-secondary" style="border-radius:0 10px 10px 0;" onclick="togglePassword()">
                                <i class="fas fa-eye" id="eyeIcon"></i>
                            </button>
                        </div>
                    </div>
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox" name="rememberMe" id="rememberMe" style="accent-color:#2563EB;">
                            <label class="form-check-label text-secondary" for="rememberMe" style="font-size:0.875rem;"><spring:message code="auth.rememberMe" text="Remember me"/></label>
                        </div>
                        <a href="${pageContext.request.contextPath}/welcome" class="forgot-link"><i class="fas fa-chalkboard me-1"></i>Browse Classes</a>
                    </div>
                    <button type="submit" class="btn btn-primary-gradient">
                        <i class="fas fa-sign-in-alt me-2"></i><spring:message code="auth.signIn" text="Sign In"/>
                    </button>
                </form>

                <div class="sign-up-link">
                    <spring:message code="auth.noAccount" text="Don't have an account?"/> <a href="${pageContext.request.contextPath}/register"><spring:message code="auth.signUp" text="Sign Up"/></a>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function togglePassword() {
        var field = document.getElementById('passwordField');
        var icon = document.getElementById('eyeIcon');
        if (field.type === 'password') {
            field.type = 'text';
            icon.classList.replace('fa-eye', 'fa-eye-slash');
        } else {
            field.type = 'password';
            icon.classList.replace('fa-eye-slash', 'fa-eye');
        }
    }
</script>
</body>
</html>
