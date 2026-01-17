import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.*

class MainActivity : ComponentActivity() {

    private lateinit var empRepo: EmployeeRepository
    private lateinit var attendanceRepo: AttendanceRepository
    private lateinit var attendanceService: AttendanceService

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        empRepo = EmployeeRepository(this)
        attendanceRepo = AttendanceRepository(this)
        attendanceService = AttendanceService(this)

        setContent {
            var demoEmployee by remember { mutableStateOf<Employee?>(null) }
            val scope = rememberCoroutineScope()
            val sdf = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault())

            // Initialize demo employee
            LaunchedEffect(Unit) {
                val code = "EMP001"
                val existing = empRepo.getByCode(code)
                demoEmployee = if (existing == null) {
                    val emp = Employee(
                        name = "John Doe",
                        email = "john@example.com",
                        phone = "+9477xxxxxxx",
                        position = "Staff",
                        employeeCode = code
                    )
                    emp.id = empRepo.insert(emp).toInt()
                    emp
                } else {
                    existing
                }
            }

            Scaffold(
                topBar = { TopAppBar(title = { Text("Cozy Cup - Attendance Demo") }) }
            ) { padding ->
                Box(modifier = Modifier.padding(padding).fillMaxSize()) {
                    if (demoEmployee == null) {
                        CircularProgressIndicator(modifier = Modifier.fillMaxSize())
                    } else {
                        Column(modifier = Modifier.padding(16.dp)) {
                            Text("Demo Employee: ${demoEmployee!!.name} (${demoEmployee!!.employeeCode})")
                            Spacer(modifier = Modifier.height(12.dp))

                            Row {
                                Button(onClick = {
                                    scope.launch {
                                        attendanceService.checkIn(demoEmployee!!.id!!, Date())
                                    }
                                }) {
                                    Text("Check In")
                                }

                                Spacer(modifier = Modifier.width(12.dp))

                                Button(onClick = {
                                    scope.launch {
                                        attendanceService.checkOut(demoEmployee!!.id!!, Date())
                                    }
                                }) {
                                    Text("Check Out")
                                }
                            }

                            Spacer(modifier = Modifier.height(20.dp))

                            Button(onClick = {
                                // PDF export logic placeholder
                            }) {
                                Text("Export PDF")
                            }

                            Spacer(modifier = Modifier.height(20.dp))

                            // Attendance list
                            var attendanceList by remember { mutableStateOf<List<Attendance>>(emptyList()) }

                            LaunchedEffect(demoEmployee) {
                                attendanceList = attendanceRepo.getAllByEmployee(demoEmployee!!.id!!)
                            }

                            LazyColumn {
                                items(attendanceList) { a ->
                                    Text("Date: ${sdf.format(a.date)}")
                                    Text("In: ${a.checkIn}, Out: ${a.checkOut}")
                                    Spacer(modifier = Modifier.height(8.dp))
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
