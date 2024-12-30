package com.example.servlet;

import com.example.model.Room;
import com.example.model.Student;
import com.example.util.DatabaseUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/dormitory/room")
public class RoomServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "缺少房间ID");
            return;
        }

        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "无效的房间ID");
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            // 获取房间信息
            String roomSql = "SELECT r.*, b.building_name, b.building_number " +
                           "FROM dormitory_rooms r " +
                           "JOIN dormitory_buildings b ON r.building_id = b.id " +
                           "WHERE r.id = ?";
            PreparedStatement roomStmt = conn.prepareStatement(roomSql);
            roomStmt.setInt(1, id);
            ResultSet roomRs = roomStmt.executeQuery();

            if (!roomRs.next()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "未找到指定的房间");
                return;
            }

            Room room = new Room();
            room.setId(roomRs.getInt("id"));
            room.setFloor(roomRs.getInt("floor"));
            room.setRoomNumber(roomRs.getInt("room_number"));
            room.setCapacity(roomRs.getInt("capacity"));
            room.setCurrentOccupancy(roomRs.getInt("current_occupancy"));
            room.setStatus(roomRs.getString("status"));
            room.setBuildingName(roomRs.getString("building_name"));
            room.setBuildingNumber(roomRs.getInt("building_number"));

            // 获取床位和学生信息
            String bedSql = "SELECT b.*, s.student_id, s.name, s.class_name, s.phone " +
                          "FROM dormitory_beds b " +
                          "LEFT JOIN students s ON b.id = s.bed_id " +
                          "WHERE b.room_id = ? " +
                          "ORDER BY b.bed_number";
            PreparedStatement bedStmt = conn.prepareStatement(bedSql);
            bedStmt.setInt(1, id);
            ResultSet bedRs = bedStmt.executeQuery();

            List<Student> students = new ArrayList<>();
            while (bedRs.next()) {
                String studentId = bedRs.getString("student_id");
                if (studentId != null) {
                    Student student = new Student();
                    student.setStudentId(studentId);
                    student.setName(bedRs.getString("name"));
                    student.setClassName(bedRs.getString("class_name"));
                    student.setPhone(bedRs.getString("phone"));
                    student.setBedNumber(bedRs.getInt("bed_number"));
                    students.add(student);
                }
            }
            room.setStudents(students);

            request.setAttribute("room", room);
            request.getRequestDispatcher("/WEB-INF/jsp/room.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "数据库错误");
        }
    }
} 