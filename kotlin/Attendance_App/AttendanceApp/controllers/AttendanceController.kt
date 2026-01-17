import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.*

class AttendanceController {

    private val service = AttendanceService(App.context) // pass context if needed
    private val repo = AttendanceRepository(App.context)

    private var _attendance: List<Attendance> = emptyList()
    val attendance: List<Attendance> get() = _attendance

    // Refresh all attendance records
    suspend fun refreshAll() {
        _attendance = withContext(Dispatchers.IO) {
            repo.getAll()
        }
    }

    // Check-in logic
    suspend fun checkIn(employeeId: Int): Attendance {
        val now = Date()
        val a = withContext(Dispatchers.IO) {
            service.checkIn(employeeId, now)
        }
        refreshAll()
        return a
    }

    // Check-out logic
    suspend fun checkOut(employeeId: Int): Attendance {
        val now = Date()
        val a = withContext(Dispatchers.IO) {
            service.checkOut(employeeId, now)
        }
        refreshAll()
        return a
    }
}
