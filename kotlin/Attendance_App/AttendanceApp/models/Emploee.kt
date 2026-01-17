package models

data class Employee(
    var id: Int? = null,
    var name: String,
    var email: String,
    var phone: String,
    var position: String,
    var employeeCode: String
) {
    companion object {
        // Equivalent of Dart's factory Employee.fromMap()
        fun fromMap(map: Map<String, Any?>): Employee {
            return Employee(
                id = map["id"] as? Int,
                name = map["name"] as String,
                email = map["email"] as String,
                phone = map["phone"] as String,
                position = map["position"] as String,
                employeeCode = map["employeeCode"] as String
            )
        }
    }

    // Equivalent of Dart's toMap()
    fun toMap(): Map<String, Any?> {
        val map = mutableMapOf<String, Any?>(
            "name" to name,
            "email" to email,
            "phone" to phone,
            "position" to position,
            "employeeCode" to employeeCode
        )
        if (id != null) map["id"] = id
        return map
    }
}
