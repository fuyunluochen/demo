<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>宿舍管理</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/dashboard.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/static/css/dormitory.css">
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
            <div class="dormitory-container">
                <div class="page-header">
                    <h1>宿舍楼管理</h1>
                    <button class="add-button" onclick="showAddBuildingDialog()">
                        <span class="material-icons">add</span>
                        添加宿舍楼
                    </button>
                </div>

                <div class="building-cards">
                    <c:forEach items="${buildings}" var="building">
                        <div class="building-card">
                            <div class="building-header">
                                <h3 class="building-name">${building.buildingName}</h3>
                                <div class="building-actions">
                                    <button class="action-button view-button" onclick="viewBuilding('${building.id}')">
                                        <span class="material-icons">visibility</span>
                                    </button>
                                    <button class="action-button edit-button" onclick="editBuilding('${building.id}')">
                                        <span class="material-icons">edit</span>
                                    </button>
                                    <button class="action-button delete-button" onclick="deleteBuilding('${building.id}')">
                                        <span class="material-icons">delete</span>
                                    </button>
                                </div>
                            </div>
                            <div class="building-info">
                                <div class="info-item">
                                    <span class="info-label">楼栋编号</span>
                                    <span class="info-value">${building.buildingNumber}号楼</span>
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
                            <button class="view-more-button" onclick="viewAllRooms('${building.id}')">
                                <span class="material-icons">expand_more</span>
                                查看所有房间
                            </button>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>

    <!-- 添加宿舍楼对话框 -->
    <div class="dialog" id="addBuildingDialog" style="display: none;">
        <div class="dialog-content">
            <div class="dialog-header">
                <h2>添加宿舍楼</h2>
                <button class="close-button" onclick="hideAddBuildingDialog()">
                    <span class="material-icons">close</span>
                </button>
            </div>
            <form id="addBuildingForm" onsubmit="submitAddBuilding(event)">
                <div class="form-group">
                    <label for="buildingNumber">楼栋编号</label>
                    <input type="number" id="buildingNumber" name="buildingNumber" required min="1">
                </div>
                <div class="form-group">
                    <label for="buildingName">楼栋名称</label>
                    <input type="text" id="buildingName" name="buildingName" required>
                </div>
                <div class="form-group">
                    <label for="totalFloors">总楼层</label>
                    <input type="number" id="totalFloors" name="totalFloors" required min="1">
                </div>
                <div class="form-group">
                    <label for="gender">性别限制</label>
                    <select id="gender" name="gender" required>
                        <option value="男">男生宿舍</option>
                        <option value="女">女生宿舍</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="description">楼栋说明</label>
                    <textarea id="description" name="description" rows="4"></textarea>
                </div>
                <div class="form-actions">
                    <button type="button" class="cancel-button" onclick="hideAddBuildingDialog()">取消</button>
                    <button type="submit" class="submit-button">保存</button>
                </div>
            </form>
        </div>
    </div>

    <!-- 查看房间对话框 -->
    <div class="dialog" id="viewRoomsDialog" style="display: none;">
        <div class="dialog-content">
            <div class="dialog-header">
                <h2>房间列表</h2>
                <button class="close-button" onclick="hideViewRoomsDialog()">
                    <span class="material-icons">close</span>
                </button>
            </div>
            <div class="all-rooms-list"></div>
        </div>
    </div>

    <script>
        const pageContext = {
            request: {
                contextPath: '${pageContext.request.contextPath}'
            }
        };

        function showAddBuildingDialog() {
            document.getElementById('addBuildingDialog').style.display = 'flex';
        }

        function hideAddBuildingDialog() {
            document.getElementById('addBuildingDialog').style.display = 'none';
        }

        function submitAddBuilding(event) {
            event.preventDefault();
            const formData = new FormData(event.target);
            const data = {};
            formData.forEach((value, key) => {
                data[key] = value;
            });

            fetch(pageContext.request.contextPath + '/dormitory', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: new URLSearchParams({...data, action: 'addBuilding'})
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error('添加失败');
                }
                window.location.reload();
            })
            .catch(error => {
                console.error('Error:', error);
                alert('添加宿舍楼失败，请稍后重试');
            });
        }

        function viewBuilding(buildingId) {
            window.location.href = pageContext.request.contextPath + '/dormitory/building?id=' + buildingId;
        }

        function editBuilding(buildingId) {
            // TODO: 实现编辑功能
            alert('编辑功能开发中...');
        }

        function deleteBuilding(buildingId) {
            if (confirm('确定要删除这栋宿舍楼吗？此操作不可恢复！')) {
                fetch(pageContext.request.contextPath + '/dormitory', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: new URLSearchParams({
                        action: 'deleteBuilding',
                        id: buildingId
                    })
                })
                .then(response => response.json())
                .then(data => {
                    if (data.error) {
                        alert(data.error);
                    } else {
                        window.location.reload();
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('删除宿舍楼失败，请稍后重试');
                });
            }
        }

        function viewRoom(roomId) {
            window.location.href = pageContext.request.contextPath + '/dormitory/room?id=' + roomId;
        }

        function getStatusClass(status) {
            switch (status) {
                case '空闲':
                    return 'status-available';
                case '已满':
                    return 'status-full';
                default:
                    return 'status-maintenance';
            }
        }

        function viewAllRooms(buildingId) {
            fetch(pageContext.request.contextPath + '/dormitory/rooms?buildingId=' + buildingId)
                .then(response => response.json())
                .then(rooms => {
                    const roomsList = document.querySelector('.all-rooms-list');
                    roomsList.innerHTML = rooms.map(room => 
                        '<div class="room-item">' +
                            '<div class="room-info">' +
                                '<span class="room-number">' + room.floor + '层' + room.roomNumber + '号</span>' +
                                '<span class="room-status ' + getStatusClass(room.status) + '">' +
                                    room.status +
                                '</span>' +
                            '</div>' +
                            '<div class="room-actions">' +
                                '<button class="action-button view-button" onclick="viewRoom(\'' + room.id + '\')">' +
                                    '<span class="material-icons">visibility</span>' +
                                '</button>' +
                            '</div>' +
                        '</div>'
                    ).join('');
                    document.getElementById('viewRoomsDialog').style.display = 'flex';
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('获取房间信息失败，请稍后重试');
                });
        }

        function hideViewRoomsDialog() {
            document.getElementById('viewRoomsDialog').style.display = 'none';
        }
    </script>
</body>
</html> 