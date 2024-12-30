package com.example.util;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

public class StudentDataGenerator {
    // 姓氏数组
    private static final String[] SURNAMES = {
        "张", "李", "王", "刘", "陈", "杨", "黄", "赵", "吴", "周", 
        "徐", "孙", "马", "朱", "胡", "郭", "何", "高", "林", "罗"
    };
    
    // 名字第二个字的常用字
    private static final String[] NAME_CHARS = {
        "伟", "华", "建", "明", "军", "平", "永", "杰", "志", "国",
        "玉", "婷", "倩", "蓉", "娟", "英", "文", "丽", "佳", "思"
    };
    
    private static final Random random = new Random();
    private static List<Integer> classIds = null;
    private static List<Integer> maleBuildingIds = null;
    private static List<Integer> femaleBuildingIds = null;
    
    // 初始化班级ID列表
    private static void initClassIds() {
        if (classIds != null) {
            return;
        }
        
        classIds = new ArrayList<>();
        String sql = "SELECT id FROM demo.classes";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                classIds.add(rs.getInt("id"));
            }
            
        } catch (SQLException e) {
            //noinspection CallToPrintStackTrace
            e.printStackTrace();
            throw new RuntimeException("无法获取班级信息");
        }
        
        if (classIds.isEmpty()) {
            throw new RuntimeException("班级表中没有数据");
        }
    }
    
    // 初始化宿舍楼ID列表
    private static void initBuildingIds() {
        if (maleBuildingIds != null && femaleBuildingIds != null) {
            return;
        }
        
        maleBuildingIds = new ArrayList<>();
        femaleBuildingIds = new ArrayList<>();
        String sql = "SELECT id, gender FROM demo.dormitory_buildings";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                if ("男".equals(rs.getString("gender"))) {
                    maleBuildingIds.add(rs.getInt("id"));
                } else {
                    femaleBuildingIds.add(rs.getInt("id"));
                }
            }
            
        } catch (SQLException e) {
            //noinspection CallToPrintStackTrace
            e.printStackTrace();
            throw new RuntimeException("无法获取宿舍楼信息");
        }
        
        if (maleBuildingIds.isEmpty() || femaleBuildingIds.isEmpty()) {
            throw new RuntimeException("宿舍楼数据不完整");
        }
    }
    
    // 生成随机学号
    private static String generateStudentId() {
        // 生成8位学号，以2023开头
        return "2023" + String.format("%04d", random.nextInt(10000));
    }
    
    // 生成随机姓名
    private static String generateName() {
        String surname = SURNAMES[random.nextInt(SURNAMES.length)];
        String nameChar = NAME_CHARS[random.nextInt(NAME_CHARS.length)];
        // 随机决定是否添加第三个字
        return random.nextBoolean() ? surname + nameChar : surname + nameChar + NAME_CHARS[random.nextInt(NAME_CHARS.length)];
    }
    
    // 获取可用的床位ID
    private static synchronized int getAvailableBedId(String gender) {
        initBuildingIds();
        List<Integer> buildingIds = "男".equals(gender) ? maleBuildingIds : femaleBuildingIds;
        int buildingId = buildingIds.get(random.nextInt(buildingIds.size()));
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // 查找可用的床位
            String sql = "SELECT b.id FROM demo.dormitory_beds b " +
                        "JOIN demo.dormitory_rooms r ON b.room_id = r.id " +
                        "WHERE r.building_id = ? AND b.status = '空闲' " +
                        "AND r.status != '维修中' " +
                        "AND r.current_occupancy < r.capacity " +
                        "LIMIT 1";
            
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, buildingId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                int bedId = rs.getInt("id");
                
                // 更新床位状态
                sql = "UPDATE demo.dormitory_beds SET status = '已占用' WHERE id = ?";
                stmt = conn.prepareStatement(sql);
                stmt.setInt(1, bedId);
                stmt.executeUpdate();
                
                // 更新房间入住人数
                sql = "UPDATE demo.dormitory_rooms r " +
                      "JOIN demo.dormitory_beds b ON r.id = b.room_id " +
                      "SET r.current_occupancy = r.current_occupancy + 1, " +
                      "r.status = CASE WHEN r.current_occupancy + 1 >= r.capacity THEN '已满' ELSE '空闲' END " +
                      "WHERE b.id = ?";
                stmt = conn.prepareStatement(sql);
                stmt.setInt(1, bedId);
                stmt.executeUpdate();
                
                return bedId;
            } else {
                throw new RuntimeException("没有可用的床位");
            }
        } catch (SQLException e) {
            //noinspection CallToPrintStackTrace
            e.printStackTrace();
            throw new RuntimeException("分配床位失败");
        }
    }
    
    // 生成随机手机号
    private static String generatePhone() {
        // 手机号前三位
        String[] prefixes = {"130", "131", "132", "133", "134", "135", "136", "137", "138", "139",
                            "150", "151", "152", "153", "155", "156", "157", "158", "159",
                            "180", "181", "182", "183", "184", "185", "186", "187", "188", "189"};
        String prefix = prefixes[random.nextInt(prefixes.length)];
        // 生成后8位
        return prefix + String.format("%08d", random.nextInt(100000000));
    }
    
    // 生成一条随机学生记录并插入数据库
    public static void generateAndInsertStudent() {
        // 确保班级ID列表已初始化
        initClassIds();
        
        String sql = "INSERT INTO demo.students (student_id, name, gender, phone, class_id, bed_id, check_in_date) " +
                    "VALUES (?, ?, ?, ?, ?, ?, CURDATE())";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String studentId = generateStudentId();
            String name = generateName();
            String gender = random.nextBoolean() ? "男" : "女";
            int bedId = getAvailableBedId(gender);
            String phone = generatePhone();
            int classId = classIds.get(random.nextInt(classIds.size()));
            
            stmt.setString(1, studentId);
            stmt.setString(2, name);
            stmt.setString(3, gender);
            stmt.setString(4, phone);
            stmt.setInt(5, classId);
            stmt.setInt(6, bedId);
            
            stmt.executeUpdate();
            
        } catch (SQLException e) {
            //noinspection CallToPrintStackTrace
            e.printStackTrace();
        }
    }
    
    // 批量生成学生数据
    public static void generateMultipleStudents(int count) {
        System.out.println("开始生成" + count + "条学生数据...");
        long startTime = System.currentTimeMillis();
        
        try {
            // 预先初始化班级ID列表和宿舍楼信息
            initClassIds();
            initBuildingIds();
            
            for (int i = 0; i < count; i++) {
                generateAndInsertStudent();
                if ((i + 1) % 100 == 0) {
                    System.out.println("已生成 " + (i + 1) + " 条数据...");
                }
            }
            
            long endTime = System.currentTimeMillis();
            System.out.println("数据生成完成！");
            System.out.println("总耗时: " + (endTime - startTime) / 1000.0 + " 秒");
            
        } catch (RuntimeException e) {
            System.err.println("错误: " + e.getMessage());
        }
    }
    
    public static void main(String[] args) {
        // 生成1000条学生数据
        generateMultipleStudents(300);
    }
} 