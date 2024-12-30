<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>学生信息</title>
    <link rel="stylesheet" type="text/css" href="static/css/common.css">
    <link rel="stylesheet" type="text/css" href="static/css/dashboard.css">
    <link rel="stylesheet" type="text/css" href="static/css/studentInfo.css">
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
                <a href="success.jsp" class="menu-item">
                    <span class="material-icons">dashboard</span>
                    <span>控制台</span>
                </a>
                <a href="profile" class="menu-item">
                    <span class="material-icons">person</span>
                    <span>个人信息</span>
                </a>
                <a href="studentInfo" class="menu-item active">
                    <span class="material-icons">school</span>
                    <span>学生信息</span>
                </a>
                <a href="dormitory" class="menu-item">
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
            <div class="student-info-container">
                <div class="search-section">
                    <h2>学生信息查询</h2>
                    <form class="search-form" action="studentInfo" method="get">
                        <div class="form-group">
                            <label for="studentId">学号</label>
                            <input type="text" id="studentId" name="studentId" placeholder="请输入学号">
                        </div>
                        <div class="form-group">
                            <label for="name">姓名</label>
                            <input type="text" id="name" name="name" placeholder="请输入姓名">
                        </div>
                        <div class="form-group">
                            <label for="className">班级</label>
                            <input type="text" id="className" name="className" placeholder="请输入班级">
                        </div>
                        <button type="submit" class="search-button">
                            <span class="material-icons">search</span>
                            搜索
                        </button>
                    </form>
                </div>

                <div class="student-table">
                    <table>
                        <thead>
                            <tr>
                                <th>学号</th>
                                <th>姓名</th>
                                <th>性别</th>
                                <th>班级</th>
                                <th>宿舍</th>
                                <th>床位</th>
                                <th>联系方式</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${students}" var="student">
                                <tr>
                                    <td>${student.studentId}</td>
                                    <td>${student.name}</td>
                                    <td>${student.gender}</td>
                                    <td>${student.className}</td>
                                    <td>${student.dormitoryInfo}</td>
                                    <td>${student.bedNumber}</td>
                                    <td>${student.phone}</td>
                                    <td>
                                        <button class="action-icon" onclick="editStudent('${student.studentId}', '${student.name}', '${student.gender}', '${student.className}', '${student.phone}')">
                                            <span class="material-icons">edit</span>
                                        </button>
                                        <button class="action-icon" onclick="deleteStudent('${student.studentId}')">
                                            <span class="material-icons">delete</span>
                                        </button>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <div class="pagination">
                    <button onclick="changePage(${currentPage - 1})" ${currentPage == 1 ? 'disabled' : ''}>
                        <span class="material-icons">chevron_left</span>
                        上一页
                    </button>
                    <span class="page-info">第 ${currentPage} 页 / 共 ${totalPages} 页</span>
                    <button onclick="changePage(${currentPage + 1})" ${currentPage == totalPages ? 'disabled' : ''}>
                        下一页
                        <span class="material-icons">chevron_right</span>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- 修改学生信息对话框 -->
    <div class="dialog" id="editStudentDialog" style="display: none;">
        <div class="dialog-content">
            <div class="dialog-header">
                <h2>修改学生信息</h2>
                <button class="close-button" onclick="hideEditDialog()">
                    <span class="material-icons">close</span>
                </button>
            </div>
            <form id="editStudentForm" onsubmit="submitEditStudent(event)">
                <input type="hidden" id="editStudentId" name="studentId">
                <div class="form-group">
                    <label for="editName">姓名</label>
                    <input type="text" id="editName" name="name" required>
                </div>
                <div class="form-group">
                    <label for="editGender">性别</label>
                    <select id="editGender" name="gender" required>
                        <option value="男">男</option>
                        <option value="女">女</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="editClassName">班级</label>
                    <input type="text" id="editClassName" name="className" required 
                           placeholder="格式：专业2023-1班">
                </div>
                <div class="form-group">
                    <label for="editPhone">联系方式</label>
                    <input type="tel" id="editPhone" name="phone" required 
                           pattern="1[3-9]\d{9}" title="请输入正确的手机号码">
                </div>
                <div class="form-actions">
                    <button type="button" class="cancel-button" onclick="hideEditDialog()">取消</button>
                    <button type="submit" class="submit-button">保存</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function changePage(page) {
            const urlParams = new URLSearchParams(window.location.search);
            urlParams.set('page', page);
            window.location.href = 'studentInfo?' + urlParams.toString();
        }

        function editStudent(studentId, name, gender, className, phone) {
            console.log('editStudent called with:', { studentId, name, gender, className, phone });
            document.getElementById('editStudentId').value = studentId;
            document.getElementById('editName').value = name;
            document.getElementById('editGender').value = gender;
            document.getElementById('editClassName').value = className;
            document.getElementById('editPhone').value = phone;
            document.getElementById('editStudentDialog').style.display = 'flex';
        }

        function hideEditDialog() {
            console.log('hideEditDialog called');
            document.getElementById('editStudentDialog').style.display = 'none';
        }

        function submitEditStudent(event) {
            console.log('submitEditStudent called');
            event.preventDefault();
            const formData = new FormData(event.target);
            const data = {};
            formData.forEach((value, key) => {
                data[key] = value;
            });
            console.log('Form data:', data);

            const urlParams = new URLSearchParams();
            for (const [key, value] of Object.entries(data)) {
                urlParams.append(key, value);
            }

            fetch('${pageContext.request.contextPath}/student/update', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: urlParams.toString()
            })
            .then(response => {
                console.log('Response status:', response.status);
                return response.json();
            })
            .then(data => {
                console.log('Response data:', data);
                if (data.success) {
                    alert('学生信息更新成功');
                    hideEditDialog();
                    window.location.reload();
                } else {
                    alert(data.message || '更新失败，请稍后重试');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('更新学生信息失败，请稍后重试');
            });
        }

        function deleteStudent(studentId) {
            console.log('deleteStudent called with:', studentId);
            if (confirm('确定要删除这个学生吗？此操作不可恢复。')) {
                console.log('Delete confirmed for student:', studentId);
                const urlParams = new URLSearchParams();
                urlParams.append('studentId', studentId);

                fetch('${pageContext.request.contextPath}/student/delete', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: urlParams.toString()
                })
                .then(response => {
                    console.log('Response status:', response.status);
                    return response.json();
                })
                .then(data => {
                    console.log('Response data:', data);
                    if (data.success) {
                        alert('学生删除成功');
                        window.location.reload();
                    } else {
                        alert(data.message || '删除失败，请稍后重试');
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('删除学生失败，请稍后重试');
                });
            }
        }
    </script>
</body>
</html> 