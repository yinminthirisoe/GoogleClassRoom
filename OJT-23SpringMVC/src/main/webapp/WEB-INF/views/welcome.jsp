<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="welcome.title" text="Google Classroom – Learn & Teach Together"/></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <script>
        (function(){
            var t = localStorage.getItem('gc_theme') || document.documentElement.getAttribute('data-theme') || 'light';
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <style>
        body {
            background: var(--bg-body);
            font-family: 'Plus Jakarta Sans', 'Inter', sans-serif;
            color: var(--text-main);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }
        .public-navbar {
            background: var(--bg-navbar);
            backdrop-filter: blur(10px);
            border-bottom: 1px solid var(--border-color);
            padding: 0.85rem 1.5rem;
            position: sticky;
            top: 0;
            z-index: 1030;
        }
        .hero-banner {
            background: linear-gradient(135deg, #1E3A8A 0%, #2563EB 60%, #38BDF8 100%);
            color: white;
            padding: 4.5rem 1.5rem 4rem;
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        .hero-banner::after {
            content: '';
            position: absolute;
            bottom: -30px;
            left: 0;
            right: 0;
            height: 60px;
            background: var(--bg-body);
            border-radius: 50% 50% 0 0;
        }
        .hero-title {
            font-size: 2.8rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            margin-bottom: 1rem;
            color: #FFFFFF !important;
        }
        .hero-subtitle {
            font-size: 1.15rem;
            opacity: 0.95;
            max-width: 650px;
            margin: 0 auto 2rem;
            line-height: 1.6;
            color: #F8FAFC !important;
        }
        .public-class-card {
            background: var(--bg-card);
            border-radius: 18px;
            border: 1px solid var(--border-color);
            box-shadow: var(--card-shadow);
            overflow: hidden;
            transition: all 0.25s ease;
            display: flex;
            flex-direction: column;
            height: 100%;
        }
        .public-class-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--card-hover);
            border-color: rgba(59, 130, 246, 0.45);
        }
        .class-card-cover {
            height: 120px;
            position: relative;
            padding: 1rem;
            color: white;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .class-card-cover .cover-overlay {
            position: absolute;
            inset: 0;
            background: linear-gradient(180deg, rgba(15,23,42,0.25) 0%, rgba(15,23,42,0.65) 100%);
        }
        .class-card-title {
            font-size: 1.15rem;
            font-weight: 700;
            position: relative;
            z-index: 1;
            text-shadow: 0 1px 3px rgba(0,0,0,0.4);
            color: #FFFFFF;
        }
        .class-card-sec {
            font-size: 0.82rem;
            opacity: 0.95;
            position: relative;
            z-index: 1;
            color: rgba(255,255,255,0.95);
        }
        .class-card-body {
            padding: 1.25rem;
            flex-grow: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .modal-content {
            border-radius: 22px;
            border: 1px solid var(--border-color);
            box-shadow: 0 25px 60px rgba(15, 23, 42, 0.3);
            overflow: hidden;
            background: var(--bg-card);
            color: var(--text-main);
        }
        .modal-header-gradient {
            background: linear-gradient(135deg, #2563EB, #3B82F6);
            color: white;
            padding: 1.75rem 2rem 1.25rem;
            border-bottom: none;
        }
        .modal-header-gradient h4,
        .modal-header-gradient p {
            color: #FFFFFF !important;
        }
        .modal-body {
            padding: 2rem;
        }
        .auth-input {
            border-radius: 12px;
            border: 1.5px solid var(--input-border);
            padding: 0.75rem 1rem;
            font-size: 0.95rem;
            transition: all 0.2s;
            background-color: var(--input-bg);
            color: var(--text-main);
        }
        .auth-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15);
        }
        .btn-auth-submit {
            background: linear-gradient(135deg, #2563EB, #3B82F6);
            color: white;
            border: none;
            border-radius: 12px;
            padding: 0.8rem 1.5rem;
            font-weight: 700;
            font-size: 1rem;
            box-shadow: 0 4px 14px rgba(37, 99, 235, 0.25);
            transition: all 0.2s;
        }
        .btn-auth-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(37, 99, 235, 0.35);
            color: white;
        }
        .search-pill {
            border-radius: 50px;
            border: 1.5px solid var(--border-color);
            padding: 0.65rem 1.5rem;
            background: var(--bg-card);
            box-shadow: var(--card-shadow);
            max-width: 480px;
            margin: -2rem auto 2.5rem;
            position: relative;
            z-index: 10;
        }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- PUBLIC NAVBAR -->
<nav class="public-navbar d-flex align-items-center justify-content-between">
    <a class="d-flex align-items-center gap-2 text-decoration-none" href="${pageContext.request.contextPath}/">
        <div class="brand-icon" style="width:40px; height:40px; border-radius:12px; background:linear-gradient(135deg, #2563EB, #3B82F6); display:flex; align-items:center; justify-content:center; color:white;">
            <i class="fas fa-graduation-cap fa-lg"></i>
        </div>
        <span class="fw-bold fs-5 brand-text"><spring:message code="app.name" text="Google Classroom"/></span>
    </a>

    <div class="d-flex align-items-center gap-2">
        <!-- Day / Night Mode Toggle -->
        <button class="theme-toggle-btn icon-btn" id="themeToggleBtn" title="<spring:message code='nav.toggleTheme' text='Toggle Day/Night Mode'/>" onclick="toggleTheme()">
            <i class="fas fa-moon"></i>
        </button>

        <!-- Language Switcher -->
        <div class="dropdown">
            <button class="icon-btn dropdown-toggle" data-bs-toggle="dropdown" title="<spring:message code='nav.changeLanguage' text='Change Language'/>">
                <i class="fas fa-globe"></i>
            </button>
            <ul class="dropdown-menu dropdown-menu-end shadow border-0" style="border-radius:12px;">
                <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('en')">🇬🇧 English</a></li>
                <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('my')">🇲🇲 မြန်မာစာ (Myanmar)</a></li>
            </ul>
        </div>

        <c:choose>
            <c:when test="${not empty sessionScope.loggedUser or not empty sessionScope.loggedInUser}">
                <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-primary rounded-pill px-4 fw-semibold shadow-sm">
                    <i class="fas fa-columns me-1"></i><spring:message code="welcome.goToDashboard" text="Go to Dashboard"/>
                </a>
            </c:when>
            <c:otherwise>
                <button type="button" class="btn btn-outline-primary rounded-pill px-3 fw-semibold" data-bs-toggle="modal" data-bs-target="#loginModal">
                    <i class="fas fa-sign-in-alt me-1"></i><spring:message code="welcome.signIn" text="Sign In"/>
                </button>
                <button type="button" class="btn btn-primary rounded-pill px-4 fw-semibold shadow-sm" data-bs-toggle="modal" data-bs-target="#registerModal">
                    <i class="fas fa-user-plus me-1"></i><spring:message code="welcome.register" text="Register"/>
                </button>
            </c:otherwise>
        </c:choose>
    </div>
</nav>

<!-- HERO HEADER BANNER -->
<section class="hero-banner">
    <div class="container position-relative" style="z-index:2;">
        <span class="badge bg-white text-primary rounded-pill px-3 py-2 fw-bold text-uppercase mb-3 shadow-sm" style="letter-spacing:1px; font-size:0.75rem;">
            <spring:message code="welcome.heroBadge" text="Online Classroom & Learning Hub"/>
        </span>
        <h1 class="hero-title"><spring:message code="welcome.heroTitle" text="Discover, Learn & Connect"/></h1>
        <p class="hero-subtitle">
            <spring:message code="welcome.heroSubtitleNoCert" text="Browse active online classes, connect with passionate teachers, submit assignments, and track your grades."/>
        </p>
        <c:if test="${empty sessionScope.loggedUser and empty sessionScope.loggedInUser}">
            <div class="d-flex justify-content-center gap-3 flex-wrap">
                <button type="button" class="btn btn-light rounded-pill px-4 py-2 fw-bold text-primary shadow" data-bs-toggle="modal" data-bs-target="#registerModal">
                    <i class="fas fa-rocket me-1"></i><spring:message code="welcome.getStartedFree" text="Get Started Free"/>
                </button>
                <button type="button" class="btn btn-outline-light rounded-pill px-4 py-2 fw-semibold" data-bs-toggle="modal" data-bs-target="#loginModal">
                    <i class="fas fa-lock me-1"></i><spring:message code="welcome.signIn" text="Sign In"/>
                </button>
            </div>
        </c:if>
    </div>
</section>

<!-- SEARCH BAR FOR PUBLIC CLASSES -->
<div class="container">
    <div class="search-pill d-flex align-items-center gap-2">
        <i class="fas fa-search text-muted"></i>
        <input type="text" id="publicSearchInput" class="form-control border-0 p-0 shadow-none" placeholder="<spring:message code='welcome.searchPlaceholder' text='Search available classes by name, subject, or teacher...'/>" oninput="filterPublicClasses()">
    </div>
</div>

<!-- PUBLIC CLASSES GRID SECTION -->
<main class="container py-3 flex-grow-1">
    <!-- Compact Flow Overview Strip -->
    <div class="workflow-card mb-4">
        <div class="workflow-stepper">
            <c:set var="isAuth" value="${not empty sessionScope.loggedUser or not empty sessionScope.loggedInUser}"/>
            <c:choose>
                <c:when test="${isAuth}">
                    <a href="${pageContext.request.contextPath}/dashboard" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-user-check"></i></div>
                        <div class="workflow-step-num">1</div>
                        <div class="workflow-step-title">Go to Dashboard</div>
                    </a>
                </c:when>
                <c:otherwise>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#registerModal">
                        <div class="workflow-step-icon"><i class="fas fa-user-plus"></i></div>
                        <div class="workflow-step-num">1</div>
                        <div class="workflow-step-title">Register / Login</div>
                    </button>
                </c:otherwise>
            </c:choose>
            <a href="#publicClassGrid" class="workflow-step">
                <div class="workflow-step-icon"><i class="fas fa-chalkboard"></i></div>
                <div class="workflow-step-num">2</div>
                <div class="workflow-step-title">Browse / Join Class</div>
            </a>
            <c:choose>
                <c:when test="${isAuth}">
                    <a href="${pageContext.request.contextPath}/dashboard" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-stream"></i></div>
                        <div class="workflow-step-num">3</div>
                        <div class="workflow-step-title">Stream &amp; Updates</div>
                    </a>
                    <a href="${pageContext.request.contextPath}/todo" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-tasks"></i></div>
                        <div class="workflow-step-num">4</div>
                        <div class="workflow-step-title">Classwork</div>
                    </a>
                    <a href="${pageContext.request.contextPath}/todo" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-paper-plane"></i></div>
                        <div class="workflow-step-num">5</div>
                        <div class="workflow-step-title">Submit Work</div>
                    </a>
                    <a href="${pageContext.request.contextPath}/todo" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-star"></i></div>
                        <div class="workflow-step-num">6</div>
                        <div class="workflow-step-title">Grade &amp; Feedback</div>
                    </a>
                </c:when>
                <c:otherwise>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#loginModal">
                        <div class="workflow-step-icon"><i class="fas fa-stream"></i></div>
                        <div class="workflow-step-num">3</div>
                        <div class="workflow-step-title">Stream &amp; Updates</div>
                    </button>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#loginModal">
                        <div class="workflow-step-icon"><i class="fas fa-tasks"></i></div>
                        <div class="workflow-step-num">4</div>
                        <div class="workflow-step-title">Classwork</div>
                    </button>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#loginModal">
                        <div class="workflow-step-icon"><i class="fas fa-paper-plane"></i></div>
                        <div class="workflow-step-num">5</div>
                        <div class="workflow-step-title">Submit Work</div>
                    </button>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#loginModal">
                        <div class="workflow-step-icon"><i class="fas fa-star"></i></div>
                        <div class="workflow-step-num">6</div>
                        <div class="workflow-step-title">Grade &amp; Feedback</div>
                    </button>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-chalkboard text-primary me-2"></i><spring:message code="welcome.availableClasses" text="Available Online Classes"/></h3>
            <p class="text-muted small mb-0"><spring:message code="welcome.availableSubtitle" text="Public view of active classes. Sign in to join discussions and turn in assignments."/></p>
        </div>
        <span class="badge bg-primary-subtle text-primary rounded-pill px-3 py-2 fw-semibold" id="classCountBadge">
            ${not empty publicClassrooms ? publicClassrooms.size() : 0} <spring:message code="welcome.classesAvailable" text="Classes Available"/>
        </span>
    </div>

    <!-- Alert Messages if any -->
    <c:if test="${not empty registerSuccess}">
        <div class="alert alert-success alert-dismissible fade show rounded-3 mb-4">
            <i class="fas fa-check-circle me-2"></i>${registerSuccess}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty loginError}">
        <div class="alert alert-danger alert-dismissible fade show rounded-3 mb-4">
            <i class="fas fa-exclamation-circle me-2"></i>${loginError}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <!-- Grid -->
    <c:choose>
        <c:when test="${not empty publicClassrooms}">
            <div class="row g-4" id="publicClassGrid">
                <c:forEach var="c" items="${publicClassrooms}">
                    <div class="col-lg-4 col-md-6 public-class-col"
                         data-name="<c:out value='${c.className}'/>"
                         data-subject="<c:out value='${c.subject}'/>"
                         data-section="<c:out value='${c.section}'/>"
                         data-teacher="<c:out value='${c.owner != null ? c.owner.name : ""}'/>">
                        <div class="public-class-card">
                            <c:set var="coverStyle" value="${not empty c.themeColor ? 'background:' += c.themeColor += ';' : 'background:linear-gradient(135deg, #2563EB, #3B82F6);'}" />
                            <c:if test="${not empty c.themeImage}">
                                <c:set var="coverImgUrl" value="${fn:startsWith(c.themeImage, 'http') ? c.themeImage : (fn:startsWith(c.themeImage, '/') ? pageContext.request.contextPath.concat(c.themeImage) : (fn:startsWith(c.themeImage, 'resources/') ? pageContext.request.contextPath.concat('/').concat(c.themeImage) : pageContext.request.contextPath.concat('/uploads/').concat(c.themeImage)))}" />
                                <c:set var="coverStyle" value="background: url('${coverImgUrl}') center/cover no-repeat;" />
                            </c:if>
                            <div class="class-card-cover" style="${coverStyle}">
                                <c:if test="${not empty c.themeImage}">
                                    <div class="cover-overlay"></div>
                                </c:if>
                                <div class="class-card-title">${c.className}</div>
                                <div class="class-card-sec">
                                    <c:if test="${not empty c.section}">${c.section}</c:if>
                                    <c:if test="${not empty c.subject}"> &bull; ${c.subject}</c:if>
                                </div>
                            </div>
                            <div class="class-card-body">
                                <div>
                                    <div class="d-flex align-items-center gap-2 mb-2">
                                        <div class="rounded-circle d-flex align-items-center justify-content-center text-white fw-bold" style="width:32px; height:32px; background:linear-gradient(135deg, #2563EB, #3B82F6); font-size:0.85rem;">
                                            ${c.owner != null ? c.owner.name.substring(0,1).toUpperCase() : 'T'}
                                        </div>
                                        <div>
                                            <spring:message code="welcome.instructor" text="Instructor" var="instructorFallback"/>
                                            <div class="fw-semibold small text-dark">${c.owner != null ? c.owner.name : instructorFallback}</div>
                                            <div class="text-muted" style="font-size:0.72rem;"><spring:message code="welcome.instructor" text="Instructor"/></div>
                                        </div>
                                    </div>
                                    <c:if test="${not empty c.room}">
                                        <div class="text-muted small mb-2"><i class="fas fa-door-open me-1 text-primary"></i><spring:message code="welcome.room" text="Room"/>: ${c.room}</div>
                                    </c:if>
                                    <c:if test="${not empty c.attachmentUrl}">
                                        <div class="small text-muted mb-2"><i class="fas fa-paperclip me-1 text-success"></i><spring:message code="welcome.syllabusAvailable" text="Syllabus available"/></div>
                                    </c:if>
                                </div>
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center mt-3">
                                    <span class="badge bg-light text-secondary border px-2 py-1" style="font-size:0.75rem;">
                                        <spring:message code="welcome.code" text="Code"/>: ${c.classCode}
                                    </span>
                                    <c:choose>
                                        <c:when test="${not empty sessionScope.loggedUser or not empty sessionScope.loggedInUser}">
                                            <a href="${pageContext.request.contextPath}/classroom/${c.id}" class="btn btn-sm btn-outline-primary rounded-pill px-3 fw-semibold">
                                                <spring:message code="welcome.openClass" text="Open Class"/> <i class="fas fa-arrow-right ms-1"></i>
                                            </a>
                                        </c:when>
                                        <c:otherwise>
                                            <button type="button" class="btn btn-sm btn-primary-gradient rounded-pill px-3 fw-semibold" data-bs-toggle="modal" data-bs-target="#loginModal">
                                                <spring:message code="welcome.joinView" text="Join / View"/> <i class="fas fa-sign-in-alt ms-1"></i>
                                            </button>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card border-0 shadow-sm text-center py-5 rounded-4">
                <i class="fas fa-chalkboard fa-3x text-muted opacity-50 mb-3"></i>
                <h5 class="fw-bold"><spring:message code="welcome.noClassesTitle" text="No Public Classes Available Yet"/></h5>
                <p class="text-muted small mb-3"><spring:message code="welcome.noClassesPrompt" text="Be the first to create an online class and invite students!"/></p>
                <button type="button" class="btn btn-primary rounded-pill px-4 align-self-center" data-bs-toggle="modal" data-bs-target="#loginModal">
                    <i class="fas fa-plus me-1"></i><spring:message code="welcome.signInToCreate" text="Sign In to Create Class"/>
                </button>
            </div>
        </c:otherwise>
    </c:choose>

    <div id="noPublicMatch" class="card border-0 shadow-sm text-center py-5 rounded-4 d-none">
        <i class="fas fa-search-minus fa-3x text-muted opacity-50 mb-3"></i>
        <h5 class="fw-bold"><spring:message code="welcome.noMatchTitle" text="No classes match your search"/></h5>
        <p class="text-muted small"><spring:message code="welcome.noMatchDesc" text="Try searching with a different term."/></p>
    </div>
</main>

<!-- FOOTER -->
<footer class="bg-white border-top py-4 text-center text-muted small mt-auto">
    <div class="container">
        <spring:message code="welcome.footerCopyright" text="Google Classroom • Online Education Platform © 2026. All rights reserved."/>
    </div>
</footer>

<!-- ═══════════ LOGIN MODAL BOX ═══════════ -->
<div class="modal fade" id="loginModal" tabindex="-1" aria-labelledby="loginModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header modal-header-gradient">
                <div>
                    <h4 class="modal-title fw-bold" id="loginModalLabel"><i class="fas fa-sign-in-alt me-2"></i><spring:message code="welcome.loginModalTitle" text="Welcome Back"/></h4>
                    <p class="mb-0 small opacity-90"><spring:message code="welcome.loginModalSub" text="Sign in to your Google Classroom account"/></p>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <c:if test="${not empty loginError}">
                    <div class="alert alert-danger small py-2 rounded-3 mb-3"><i class="fas fa-exclamation-circle me-1"></i>${loginError}</div>
                </c:if>
                <form action="${pageContext.request.contextPath}/login" method="post">
                    <input type="hidden" name="source" value="welcome">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold text-muted"><spring:message code="auth.email" text="Email Address"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0 text-muted"><i class="fas fa-envelope"></i></span>
                            <input type="email" name="email" class="form-control auth-input border-start-0" placeholder="you@example.com" required autocomplete="email">
                        </div>
                    </div>
                    <div class="mb-4">
                        <label class="form-label small fw-semibold text-muted"><spring:message code="auth.password" text="Password"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0 text-muted"><i class="fas fa-lock"></i></span>
                            <input type="password" name="password" class="form-control auth-input border-start-0" placeholder="••••••••" required autocomplete="current-password">
                        </div>
                    </div>
                    <button type="submit" class="btn btn-auth-submit w-100 mb-3">
                        <i class="fas fa-sign-in-alt me-2"></i><spring:message code="auth.signIn" text="Sign In"/>
                    </button>
                    <div class="text-center small text-muted">
                        <spring:message code="welcome.noAccount" text="Don't have an account?"/>
                        <a href="#" class="text-primary fw-semibold text-decoration-none" data-bs-target="#registerModal" data-bs-toggle="modal"><spring:message code="welcome.createOneHere" text="Create one here"/></a>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- ═══════════ REGISTER MODAL BOX ═══════════ -->
<div class="modal fade" id="registerModal" tabindex="-1" aria-labelledby="registerModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header modal-header-gradient" style="background:linear-gradient(135deg, #0284C7, #2563EB);">
                <div>
                    <h4 class="modal-title fw-bold" id="registerModalLabel"><i class="fas fa-user-plus me-2"></i><spring:message code="welcome.registerModalTitle" text="Join Google Classroom"/></h4>
                    <p class="mb-0 small opacity-90"><spring:message code="welcome.registerModalSub" text="Create a new student or teacher account"/></p>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <c:if test="${not empty registerError}">
                    <div class="alert alert-danger small py-2 rounded-3 mb-3"><i class="fas fa-exclamation-circle me-1"></i>${registerError}</div>
                </c:if>
                <form action="${pageContext.request.contextPath}/register" method="post">
                    <input type="hidden" name="source" value="welcome">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold text-muted"><spring:message code="auth.fullName" text="Full Name"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0 text-muted"><i class="fas fa-user"></i></span>
                            <input type="text" name="name" class="form-control auth-input border-start-0" placeholder="e.g. Daw Khin Khin" required>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold text-muted"><spring:message code="auth.email" text="Email Address"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0 text-muted"><i class="fas fa-envelope"></i></span>
                            <input type="email" name="email" class="form-control auth-input border-start-0" placeholder="name@example.com" required>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold text-muted"><spring:message code="auth.password" text="Password"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0 text-muted"><i class="fas fa-lock"></i></span>
                            <input type="password" name="password" class="form-control auth-input border-start-0" placeholder="<spring:message code='welcome.minChars' text='At least 6 characters'/>" minlength="6" required>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold text-muted"><spring:message code="welcome.joiningAs" text="I am joining as a"/></label>
                        <select name="defaultRole" id="welcomeRoleSelect" class="form-select auth-input">
                            <option value="STUDENT" selected><spring:message code="welcome.studentOpt" text="Student (Join classes &amp; study)"/></option>
                            <option value="TEACHER"><spring:message code="welcome.teacherOpt" text="Teacher (Create classes &amp; teach)"/></option>
                            <option value="OWNER"><spring:message code="welcome.ownerOptClean" text="Owner (Create &amp; manage school classes)"/></option>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-auth-submit w-100 mb-3" style="background:linear-gradient(135deg, #0284C7, #2563EB);">
                        <i class="fas fa-user-check me-2"></i><spring:message code="auth.createAccount" text="Create Account"/>
                    </button>
                    <div class="text-center small text-muted">
                        <spring:message code="welcome.alreadyAccount" text="Already have an account?"/>
                        <a href="#" class="text-primary fw-semibold text-decoration-none" data-bs-target="#loginModal" data-bs-toggle="modal"><spring:message code="welcome.signInLink" text="Sign in"/></a>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function filterPublicClasses() {
        const query = (document.getElementById('publicSearchInput').value || '').toLowerCase().trim();
        const cols = document.querySelectorAll('.public-class-col');
        let visibleCount = 0;
        cols.forEach(col => {
            const name = (col.getAttribute('data-name') || '').toLowerCase();
            const subj = (col.getAttribute('data-subject') || '').toLowerCase();
            const sec = (col.getAttribute('data-section') || '').toLowerCase();
            const teacher = (col.getAttribute('data-teacher') || '').toLowerCase();
            if (name.includes(query) || subj.includes(query) || sec.includes(query) || teacher.includes(query)) {
                col.style.display = '';
                visibleCount++;
            } else {
                col.style.display = 'none';
            }
        });
        const noMatch = document.getElementById('noPublicMatch');
        if (noMatch) {
            noMatch.classList.toggle('d-none', visibleCount > 0 || cols.length === 0);
        }
    }

    document.addEventListener('DOMContentLoaded', function() {
        <c:if test="${openLoginModal}">
            var loginM = new bootstrap.Modal(document.getElementById('loginModal'));
            loginM.show();
        </c:if>
        <c:if test="${openRegisterModal}">
            var regM = new bootstrap.Modal(document.getElementById('registerModal'));
            regM.show();
        </c:if>
    });
</script>
</body>
</html>
