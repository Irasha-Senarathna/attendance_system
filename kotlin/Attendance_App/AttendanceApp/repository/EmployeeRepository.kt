import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase

class EmployeeRepository(context: Context) {

    private val dbHelper = DbProvider(context)

    // Insert employee
    fun insert(employee: Employee): Long {
        val db = dbHelper.writableDatabase
        val values = ContentValues().apply {
            put("name", employee.name)
            put("employeeCode", employee.employeeCode)
        }
        return db.insert("employees", null, values)
    }

    // Update employee
    fun update(employee: Employee): Int {
        if (employee.id == null) throw Exception("Employee id is null")
        val db = dbHelper.writableDatabase
        val values = ContentValues().apply {
            put("name", employee.name)
            put("employeeCode", employee.employeeCode)
        }
        return db.update("employees", values, "id = ?", arrayOf(employee.id.toString()))
    }

    // Delete employee
    fun delete(id: Int): Int {
        val db = dbHelper.writableDatabase
        return db.delete("employees", "id = ?", arrayOf(id.toString()))
    }

    // Get by ID
    fun getById(id: Int): Employee? {
        val db = dbHelper.readableDatabase
        val cursor = db.query(
            "employees",
            null,
            "id = ?",
            arrayOf(id.toString()),
            null,
            null,
            null
        )
        return if (cursor.moveToFirst()) {
            val employee = Employee.fromCursor(cursor)
            cursor.close()
            employee
        } else {
            cursor.close()
            null
        }
    }

    // Get all employees
    fun getAll(): List<Employee> {
        val db = dbHelper.readableDatabase
        val cursor = db.query(
            "employees",
            null,
            null,
            null,
            null,
            null,
            "name ASC"
        )
        val list = mutableListOf<Employee>()
        while (cursor.moveToNext()) {
            list.add(Employee.fromCursor(cursor))
        }
        cursor.close()
        return list
    }

    // Get by employee code
    fun getByCode(code: String): Employee? {
        val db = dbHelper.readableDatabase
        val cursor = db.query(
            "employees",
            null,
            "employeeCode = ?",
            arrayOf(code),
            null,
            null,
            null
        )
        return if (cursor.moveToFirst()) {
            val employee = Employee.fromCursor(cursor)
            cursor.close()
            employee
        } else {
            cursor.close()
            null
        }
    }
}
