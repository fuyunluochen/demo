package com.example.servlet;

import com.example.util.DatabaseUtil;
import com.google.gson.JsonObject;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/student/update", "/student/delete"})
public class StudentServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        request.setCharacterEncoding("UTF-8");
        String pathInfo = request.getServletPath();
        
        try {
            switch (pathInfo) {
                case "/student/update":
                    updateStudent(request, response);
                    break;
                case "/student/delete":
                    deleteStudent(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "数据库错误");
        }
    }

    private void updateStudent(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String studentId = request.getParameter("studentId");
        String name = request.getParameter("name");
        String gender = request.getParameter("gender");
        String className = request.getParameter("className");
        String phone = request.getParameter("phone");

        try (Connection conn = DatabaseUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 首先检查学生是否存在
                String checkStudentSql = "SELECT s.gender as current_gender, b.gender as building_gender " +
                                       "FROM demo.students s " +
                                       "LEFT JOIN demo.dormitory_beds bed ON s.bed_id = bed.id " +
                                       "LEFT JOIN demo.dormitory_rooms r ON bed.room_id = r.id " +
                                       "LEFT JOIN demo.dormitory_buildings b ON r.building_id = b.id " +
                                       "WHERE s.student_id = ?";
                PreparedStatement checkStudentStmt = conn.prepareStatement(checkStudentSql);
                checkStudentStmt.setString(1, studentId);
                ResultSet studentRs = checkStudentStmt.executeQuery();

                if (!studentRs.next()) {
                    conn.rollback();
                    sendErrorResponse(response, "未找到指定学生");
                    return;
                }

                String currentGender = studentRs.getString("current_gender");
                String buildingGender = studentRs.getString("building_gender");

                // 如果学生已入住宿舍，检查性别是否匹配
                if (buildingGender != null && !gender.equals(currentGender)) {
                    if (!gender.equals(buildingGender)) {
                        conn.rollback();
                        sendErrorResponse(response, "不能修改性别：该学生已入住" + buildingGender + "生宿舍楼");
                        return;
                    }
                }

                // 解析班级信息
                String[] classInfo = className.split("-");
                if (classInfo.length != 2 || !classInfo[1].endsWith("班")) {
                    conn.rollback();
                    sendErrorResponse(response, "班级格式不正确，应为：专业2023-1班");
                    return;
                }

                String majorWithGrade = classInfo[0];
                String classNumberStr = classInfo[1].substring(0, classInfo[1].length() - 1);

                // 提取专业和年级
                if (majorWithGrade.length() < 5) {
                    conn.rollback();
                    sendErrorResponse(response, "班级格式不正确，应为：专业2023-1班");
                    return;
                }

                String major = majorWithGrade.substring(0, majorWithGrade.length() - 4);
                int grade;
                int classNumber;

                try {
                    grade = Integer.parseInt(majorWithGrade.substring(majorWithGrade.length() - 4));
                    classNumber = Integer.parseInt(classNumberStr);
                } catch (NumberFormatException e) {
                    conn.rollback();
                    sendErrorResponse(response, "班级格式不正确，年级或班号必须是数字");
                    return;
                }

                // 获取或创建班级
                int classId;
                String getClassSql = "SELECT id FROM demo.classes WHERE major = ? AND grade = ? AND class_number = ?";
                PreparedStatement getClassStmt = conn.prepareStatement(getClassSql);
                getClassStmt.setString(1, major);
                getClassStmt.setInt(2, grade);
                getClassStmt.setInt(3, classNumber);
                ResultSet classRs = getClassStmt.executeQuery();

                if (classRs.next()) {
                    classId = classRs.getInt("id");
                } else {
                    // 创建新班级
                    String createClassSql = "INSERT INTO demo.classes (major, grade, class_number, class_name) VALUES (?, ?, ?, ?)";
                    PreparedStatement createClassStmt = conn.prepareStatement(createClassSql, PreparedStatement.RETURN_GENERATED_KEYS);
                    createClassStmt.setString(1, major);
                    createClassStmt.setInt(2, grade);
                    createClassStmt.setInt(3, classNumber);
                    createClassStmt.setString(4, className);
                    createClassStmt.executeUpdate();

                    ResultSet generatedKeys = createClassStmt.getGeneratedKeys();
                    if (generatedKeys.next()) {
                        classId = generatedKeys.getInt(1);
                    } else {
                        throw new SQLException("创建班级失败");
                    }
                }

                // 更新学生信息
                String updateStudentSql = "UPDATE demo.students SET name = ?, gender = ?, class_id = ?, phone = ? WHERE student_id = ?";
                PreparedStatement updateStudentStmt = conn.prepareStatement(updateStudentSql);
                updateStudentStmt.setString(1, name);
                updateStudentStmt.setString(2, gender);
                updateStudentStmt.setInt(3, classId);
                updateStudentStmt.setString(4, phone);
                updateStudentStmt.setString(5, studentId);

                int rowsAffected = updateStudentStmt.executeUpdate();
                if (rowsAffected > 0) {
                    conn.commit();
                    sendSuccessResponse(response, "学生信息更新成功");
                } else {
                    conn.rollback();
                    sendErrorResponse(response, "更新失败，请稍后重试");
                }
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    private void deleteStudent(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String studentId = request.getParameter("studentId");

        try (Connection conn = DatabaseUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 首先检查学生是否存在且获取相关信息
                String checkSql = "SELECT s.bed_id, r.id as room_id " +
                                "FROM demo.students s " +
                                "LEFT JOIN demo.dormitory_beds b ON s.bed_id = b.id " +
                                "LEFT JOIN demo.dormitory_rooms r ON b.room_id = r.id " +
                                "WHERE s.student_id = ?";
                PreparedStatement checkStmt = conn.prepareStatement(checkSql);
                checkStmt.setString(1, studentId);
                ResultSet rs = checkStmt.executeQuery();
                
                Integer bedId = null;
                Integer roomId = null;
                if (rs.next()) {
                    bedId = rs.getInt("bed_id");
                    if (!rs.wasNull()) {
                        roomId = rs.getInt("room_id");
                    }
                } else {
                    conn.rollback();
                    sendErrorResponse(response, "未找到指定学生");
                    return;
                }

                // 删除学生记录
                String deleteSql = "DELETE FROM demo.students WHERE student_id = ?";
                PreparedStatement deleteStmt = conn.prepareStatement(deleteSql);
                deleteStmt.setString(1, studentId);
                int rowsAffected = deleteStmt.executeUpdate();

                if (rowsAffected > 0) {
                    // 如果学生有床位，更新相关信息
                    if (bedId != null && roomId != null) {
                        // 更新床位状态为空闲
                        String updateBedSql = "UPDATE demo.dormitory_beds SET status = '空闲' WHERE id = ?";
                        PreparedStatement updateBedStmt = conn.prepareStatement(updateBedSql);
                        updateBedStmt.setInt(1, bedId);
                        updateBedStmt.executeUpdate();

                        // 更新房间当前入住人数和状态
                        String updateRoomSql = "UPDATE demo.dormitory_rooms " +
                                             "SET current_occupancy = current_occupancy - 1, " +
                                             "status = CASE " +
                                             "  WHEN current_occupancy - 1 = 0 THEN '空闲' " +
                                             "  WHEN current_occupancy - 1 = capacity THEN '已满' " +
                                             "  ELSE status " +
                                             "END " +
                                             "WHERE id = ? AND current_occupancy > 0";
                        PreparedStatement updateRoomStmt = conn.prepareStatement(updateRoomSql);
                        updateRoomStmt.setInt(1, roomId);
                        updateRoomStmt.executeUpdate();
                    }
                    
                    conn.commit();
                    sendSuccessResponse(response, "学生删除成功");
                } else {
                    conn.rollback();
                    sendErrorResponse(response, "删除失败，请稍后重试");
                }
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    private void sendSuccessResponse(HttpServletResponse response, String message) throws IOException {
        JsonObject json = new JsonObject();
        json.addProperty("success", true);
        json.addProperty("message", message);
        sendJsonResponse(response, json);
    }

    private void sendErrorResponse(HttpServletResponse response, String message) throws IOException {
        JsonObject json = new JsonObject();
        json.addProperty("success", false);
        json.addProperty("message", message);
        sendJsonResponse(response, json);
    }

    private void sendJsonResponse(HttpServletResponse response, JsonObject json) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(json.toString());
    }
} 