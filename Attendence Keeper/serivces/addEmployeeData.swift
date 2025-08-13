//
//  addEmployeeData.swift
//  Attendence Keeper
//
//  Created by Nakhul Krishna on 09/08/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
import Combine

struct Employee: Identifiable, Codable {
    
    var id: String          // This will store your custom document ID
    var type: String
    var name: String
    var contactNumber: String
    var emailId: String
    var employeeId: String
    var designation: String
    var seniority: String
    var createdAt: Date?
    
    
    // Convert to dictionary for Firestore saving
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "type": type,
            "name": name,
            "contactNumber": contactNumber,
            "emailId": emailId,
            "employeeId": employeeId,
            "designation": designation,
            "seniority": seniority,
            "createdAt": createdAt ?? Date()
        ]
    }
}

struct Admin: Identifiable, Codable {
    
    var id: String
    var type: String
    var name: String
    var contactNumber: String
    var emailId: String
    var employeeId: String

    var createdAt: Date?
    
    
    // Convert to dictionary for Firestore saving
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "type": "admin",
            "name": name,
            "contactNumber": contactNumber,
            "emailId": emailId,
            "employeeId": employeeId,
            "createdAt": createdAt ?? Date()
        ]
    }
}

func currentTimestampMillis() -> String {
    let now = Date()
    return String(Int(now.timeIntervalSince1970 * 1000))
}


class AdminViewModel: ObservableObject {
    @Published var admin : [Admin] = []
    
    
    
    init() {
 fetchAdmin()
    }
    
    func addAdmin(_ admin: Admin, completion: @escaping (Error?) -> Void) {
        let db = Firestore.firestore()

        Auth.auth().createUser(withEmail: admin.emailId, password: admin.employeeId) { authResult, error in
            if let error = error {
                print("❌ Failed to create Auth account: \(error.localizedDescription)")
                completion(error)
                return
            }
            
            guard let uid = authResult?.user.uid else {
                print("❌ Auth UID not found")
                completion(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "UID not found"]))
                return
            }
            
            print("✅ Auth account created with UID: \(uid)")
            
            // Generate timestamp string as document ID
            let timestampId = String(Int(Date().timeIntervalSince1970 * 1000))
            
            var adminToSave = admin
            adminToSave.id = timestampId // your timestamp-based doc ID
            
            // Add firebaseAuthUid inside data, so you can map later
            var dataToSave = adminToSave.toDictionary()
            dataToSave["firebaseAuthUid"] = uid
            
            db.collection("admin").document(timestampId).setData(dataToSave) { error in
                if let error = error {
                    print("❌ Failed to save admin in Firestore: \(error.localizedDescription)")
                } else {
                    print("✅ Admin saved in Firestore with document ID = \(timestampId)")
                }
                completion(error)
            }
        }
    }

    func fetchAdmin() {
        print("📡 fetchAdmin() called")
        let db = Firestore.firestore()
        
        db.collection("admin")
            .order(by: "createdAt", descending: true)
            .getDocuments { [weak self] snapshot, error in
                if let error = error {
                    print("❌ Firestore error: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No documents found")
                    self?.admin = []
                    return
                }
                
                print("✅ Found \(documents.count) admin documents")
                
                self?.admin = documents.compactMap { doc in
                    do {
                        let admin = try doc.data(as: Admin.self)
                        print("📄 Loaded admin: \(admin)")
                        return admin
                    } catch {
                        print("❌ Decoding failed for \(doc.documentID): \(error)")
                        print("📦 Raw Firestore data: \(doc.data())")
                        return nil
                    }
                }
            }
    }


    
}


class EmployeeViewModel: ObservableObject {
    @Published var employees: [Employee] = []
    @Published var employeesFiltered: [Employee] = []
    @Published var designationCounts: [String: Int] = [:] // NEW
    
    init() {
        fetchEmployees()
    }
    
    func addEmployee(_ employee: Employee, completion: @escaping (Error?) -> Void) {
        let db = Firestore.firestore()

        Auth.auth().createUser(withEmail: employee.emailId, password: employee.employeeId) { authResult, error in
            if let error = error {
                print("❌ Failed to create Auth account: \(error.localizedDescription)")
                completion(error)
                return
            }
            
            guard let uid = authResult?.user.uid else {
                print("❌ Auth UID not found")
                completion(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "UID not found"]))
                return
            }
            
            print("✅ Auth account created with UID: \(uid)")
            
            // Generate timestamp string as document ID
            let timestampId = String(Int(Date().timeIntervalSince1970 * 1000))
            
            var employeeToSave = employee
            employeeToSave.id = timestampId // your timestamp-based doc ID
            
            // Add firebaseAuthUid inside data, so you can map later
            var dataToSave = employeeToSave.toDictionary()
            dataToSave["firebaseAuthUid"] = uid
            
            db.collection("employees").document(uid).setData(dataToSave) { error in
                if let error = error {
                    print("❌ Failed to save employee in Firestore: \(error.localizedDescription)")
                } else {
                    print("✅ Employee saved in Firestore with document ID = \(timestampId)")
                }
                completion(error)
            }
        }
    }

    
    func fetchEmployees() {
        let db = Firestore.firestore()
        
        db.collection("employees")
            .order(by: "createdAt", descending: true)
            .getDocuments { [weak self] snapshot, error in
                if let error = error {
                    print("Error fetching employees: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    self?.employees = []
                    return
                }
                
                self?.employees = documents.compactMap { doc in
                    try? doc.data(as: Employee.self)
                }
            }
    }
    
    func fetchEmployeesBydesignation(name : String) {
        let db = Firestore.firestore()
        
        db.collection("employees")
            .order(by: "createdAt", descending: true)
            .whereField( "type", isEqualTo: name)
            .getDocuments { snapshot, error in
                if let docs = snapshot?.documents {
                    let fetched = docs.compactMap { try? $0.data(as: Employee.self) }
                    DispatchQueue.main.async {
                        self.employeesFiltered = fetched
                        self.designationCounts[name] = fetched.count // store the count
                    }
                }
            }
    }
}







