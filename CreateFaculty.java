
package com.haziri;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.Scanner;
import org.mindrot.jbcrypt.BCrypt;

public class CreateFaculty {

    public static void main(String[] args) {

        Scanner sc = new Scanner(System.in);

        System.out.print("Enter faculty name: ");
        String name = sc.nextLine().trim();

        System.out.print("Enter faculty email: ");
        String email = sc.nextLine().trim();

        System.out.print("Enter faculty password: ");
        String password = sc.nextLine();

        if (name.isEmpty() || email.isEmpty() || password.trim().isEmpty()) {
            System.out.println("All fields are required.");
            sc.close();
            return;
        }

        String hashedPassword = BCrypt.hashpw(
            password, BCrypt.gensalt(12)
        );

        String sql = "INSERT INTO faculty " +
                     "(full_name, email, password_hash) VALUES (?, ?, ?)";

        try (Connection con = DB.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, hashedPassword);

            ps.executeUpdate();

            System.out.println("Faculty account created successfully!");

        } catch (Exception e) {
            System.out.println("Error: " + e.getMessage());
        }

        sc.close();
    }
}

