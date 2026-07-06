import Foundation

struct Profile {
    var firstName = ""
    var lastName = ""
    var email = ""
    var password = ""
    var phone = ""
    var street = ""
    var city = ""
    var state = ""
    var zip = ""

    var asJavaScriptObject: String {
        let values: [String: String] = [
            "firstName": firstName,
            "lastName": lastName,
            "email": email,
            "password": password,
            "phone": phone,
            "street": street,
            "city": city,
            "state": state,
            "zip": zip
        ]

        guard
            let data = try? JSONSerialization.data(withJSONObject: values, options: []),
            let json = String(data: data, encoding: .utf8)
        else {
            return "{}"
        }

        return json
    }
}
