package repository

import db.DbProvider
import models.Admin
import java.sql.Connection
import java.sql.PreparedStatement
import java.sql.ResultSet
import java.sql.SQLException

class AdminRepository {

    private val dbProvider = DbProvider.instance

    // Insert admin into database
    fun insert(admin: Admin): Int {
        val db: Connection = dbProvider.getDatabase()
        val sql = """
            INSERT OR REPLACE INTO admins (id, username, passwordHash, name)
            VALUES (?, ?, ?, ?);
        """.trimIndent()

        try {
            db.prepareStatement(sql).use { stmt ->
                stmt.setObject(1, admin.id)
                stmt.setString(2, admin.username)
                stmt.setString(3, admin.passwordHash)
                stmt.setString(4, admin.name)
                return stmt.executeUpdate()
            }
        } catch (e: SQLException) {
            e.printStackTrace()
        }
        return -1
    }

    // Get admin by username
    fun getByUsername(username: String): Admin? {
        val db: Connection = dbProvider.getDatabase()
        val sql = "SELECT * FROM admins WHERE username = ?"

        try {
            db.prepareStatement(sql).use { stmt ->
                stmt.setString(1, username)
                val rs: ResultSet = stmt.executeQuery()

                if (rs.next()) {
                    val map = mapOf(
                        "id" to rs.getInt("id"),
                        "username" to rs.getString("username"),
                        "passwordHash" to rs.getString("passwordHash"),
                        "name" to rs.getString("name")
                    )
                    return Admin.fromMap(map)
                }
            }
        } catch (e: SQLException) {
            e.printStackTrace()
        }
        return null
    }
}
