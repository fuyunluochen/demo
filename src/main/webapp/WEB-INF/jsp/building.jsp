<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>宿舍楼详情</title>
    <link rel="stylesheet" type="text/css" href="../../static/css/common.css">
    <link rel="stylesheet" type="text/css" href="../../static/css/dashboard.css">
    <link rel="stylesheet" type="text/css" href="../../static/css/building.css">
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
                <a href="../success" class="menu-item">
                    <span class="material-icons">dashboard</span>
                    <span>控制台</span>
                </a>
                <a href="../profile" class="menu-item">
                    <span class="material-icons">person</span>
                    <span>个人信息</span>
                </a>
                <a href="../studentInfo" class="menu-item">
                    <span class="material-icons">school</span>
                    <span>学生信息</span>
                </a>
                <a href="../dormitory" class="menu-item active">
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
            <div class="building-card">
                <div class="info-grid">
                    <div class="info-item">
                        <span class="info-label">楼栋编号</span>
                        <span class="info-value">${building.buildingNumber}号楼</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">楼栋名称</span>
                        <span class="info-value">${building.buildingName}</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">总楼层</span>
                        <span class="info-value">${building.totalFloors}层</span>
                    </div>
                    <div class="info-item">
                        <span class="info-label">性别限制</span>
                        <span class="info-value">${building.gender}生宿舍</span>
                    </div>
                </div>

                <div class="description">
                    <h3>楼栋说明</h3>
                    <p>${building.description}</p>
                </div>
            </div>

            <div class="rooms-section">
                <h2>房间列表</h2>
                <div class="rooms-grid">
                    <c:forEach items="${rooms}" var="room">
                        <div class="room-card">
                            <div class="room-details">
                                <div class="detail-item">
                                    <span class="detail-label">房间号</span>
                                    <span class="detail-value">${room.roomNumber}号</span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">床位数</span>
                                    <span class="detail-value">${room.capacity}个</span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">已入住</span>
                                    <span class="detail-value">${room.currentOccupancy}人</span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">状态</span>
                                    <span class="room-status ${room.status eq '空闲' ? 'status-available' : room.status eq '已满' ? 'status-full' : 'status-maintenance'}">${room.status}</span>
                                </div>
                            </div>
                            <div class="room-actions">
                                <button class="view-button" onclick="location.href='room?id=${room.id}'">
                                    <span class="material-icons">visibility</span>
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>
</body>
</html> 