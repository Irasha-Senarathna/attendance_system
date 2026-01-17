import android.content.Context
import java.util.*

class AttendanceService(context: Context) {

    private val repo = AttendanceRepository(context)

    // Check-in logic: create attendance if not exists for today
    fun checkIn(
        employeeId: Int,
        time: Date,
        shiftId: Int? = null,
        note: String? = null
    ): Attendance {
        val today = getStartOfDay(time)
        val existing = repo.getByEmployeeAndDate(employeeId, today)

        return if (existing != null) {
            if (existing.checkIn == null) existing.checkIn = time
            if (existing.shiftId == null) existing.shiftId = shiftId
            if (existing.note == null) existing.note = note
            repo.update(existing)
            existing
        } else {
            val attendance = Attendance(
                employeeId = employeeId,
                date = today,
                checkIn = time,
                shiftId = shiftId,
                note = note
            )
            val id = repo.insert(attendance)
            attendance.id = id.toInt()
            attendance
        }
    }

    // Check-out logic: find today's record and set checkOut
    fun checkOut(employeeId: Int, time: Date, note: String? = null): Attendance {
        val today = getStartOfDay(time)
        val existing = repo.getByEmployeeAndDate(employeeId, today)

        return if (existing == null) {
            val attendance = Attendance(
                employeeId = employeeId,
                date = today,
                checkOut = time,
                note = note
            )
            attendance.id = repo.insert(attendance).toInt()
            attendance
        } else {
            existing.checkOut = time
            existing.note = listOfNotNull(existing.note, note).joinToString(" | ")
            repo.update(existing)
            existing
        }
    }

    // Get monthly report for an employee
    fun getMonthlyReport(employeeId: Int, monthYear: Date): List<Attendance> {
        val calendar = Calendar.getInstance()
        calendar.time = monthYear
        val first = getStartOfDay(Calendar.getInstance().apply {
            set(calendar.get(Calendar.YEAR), calendar.get(Calendar.MONTH), 1, 0, 0, 0)
        }.time)

        val last = Calendar.getInstance().apply {
            set(calendar.get(Calendar.YEAR), calendar.get(Calendar.MONTH) + 1, 0, 23, 59, 59)
        }.time

        return repo.getAllBetween(first, last)
    }

    // Helper to get start of the day
    private fun getStartOfDay(date: Date): Date {
        val calendar = Calendar.getInstance()
        calendar.time = date
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        return calendar.time
    }
}
