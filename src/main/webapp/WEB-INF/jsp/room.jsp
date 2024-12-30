<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>房间详情</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/dashboard.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/room.css">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <div class="profile-section">
                <div class="avatar">
                    <span class="material-icons">account_circle</span>
                </div>
                <div class="user-info">
                    <h3>${sessionScope.username}</h3>
                    <p class="user-role">普通用户</p>
                </div>
            </div>
            <nav class="menu">
                <a href="${pageContext.request.contextPath}/success.jsp" class="menu-item">
                    <span class="material-icons">dashboard</span>
                    <span>控制台</span>
                </a>
                <a href="${pageContext.request.contextPath}/profile" class="menu-item">
                    <span class="material-icons">person</span>
                    <span>个人信息</span>
                </a>
                <a href="${pageContext.request.contextPath}/studentInfo" class="menu-item">
                    <span class="material-icons">school</span>
                    <span>学生信息</span>
                </a>
                <a href="${pageContext.request.contextPath}/dormitory" class="menu-item active">
                    <span class="material-icons">apartment</span>
                    <span>宿舍管理</span>
                </a>
                <form action="${pageContext.request.contextPath}/logout" method="post" class="logout-form">
                    <button type="submit" class="menu-item logout">
                        <span class="material-icons">logout</span>
                        <span>退出登录</span>
                    </button>
                </form>
            </nav>
        </div>

        <div class="main-content">
            <div class="room-card">
                <div class="info-grid">
                    <div class="info-item">
                        <span class="info-label">房间号</span>
                        <span class="info-value">${room.roomNumber}号</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">所在楼层</span>
                        <span class="info-value">${room.floor}层</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">床位数</span>
                        <span class="info-value">${room.capacity}个</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">已入住</span>
                        <span class="info-value">${room.currentOccupancy}人</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">状态</span>
                        <span class="room-status ${room.status eq '空闲' ? 'status-available' : room.status eq '已满' ? 'status-full' : 'status-maintenance'}">${room.status}</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">所属宿舍楼</span>
                        <span class="info-value">${room.buildingName}</span>
                    </div>
                </div>
            </div>

            <div class="students-section">
                <h2>入住学生</h2>
                <c:choose>
                    <c:when test="${not empty room.students}">
                        <div class="students-grid">
                            <c:forEach items="${room.students}" var="student">
                                <div class="student-card">
                                    <div class="student-header">
                                        <span class="student-name">${student.name}</span>
                                        <span class="bed-number">${student.bedNumber}号床</span>
                                    </div>
                                    <div class="student-details">
                                        <div class="detail-item">
                                            <span class="detail-label">学号</span>
                                            <span class="detail-value">${student.studentId}</span>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">班级</span>
                                            <span class="detail-value">${student.className}</span>
                                        </div>
                                        <div class="detail-item">
                                            <span class="detail-label">联系方式</span>
                                            <span class="detail-value">${student.phone}</span>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="empty-state">
                            <span class="material-icons">hotel</span>
                            <p>暂无学生入住</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</body>
</html> 