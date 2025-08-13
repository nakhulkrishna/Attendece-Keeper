//
//  addNewDesignation.swift
//  Attendence Keeper
//
//  Created by Nakhul Krishna on 08/08/25.
//

import SwiftUI
import FirebaseFirestore

struct Designation: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
}

struct Teams: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
}
class DesignationViewModel: ObservableObject {
    @Published var designations: [Designation] = []
    @Published var teams: [Teams] = []
    @Published var searchText: String = ""
    @Published var singles : String = ""
    
    private var db = Firestore.firestore()

    // Add new designation
    func addDesignation(name: String) {
     
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }

            let newDesignation = Designation(name: trimmed)
            do {
                _ = try db.collection("designations").addDocument(from: newDesignation)
                print("✅ Added designation: \(trimmed)")
            } catch {
                print("❌ Error adding designation \(trimmed): \(error.localizedDescription)")
            }
        
    }

    func addTeams(name: String) {
     
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }

            let newTeam = Teams(name: trimmed)
            do {
                _ = try db.collection("teams").addDocument(from: newTeam)
                print("✅ Added Team added: \(trimmed)")
            } catch {
                print("❌ Error adding Team \(trimmed): \(error.localizedDescription)")
            }
        
    }

    // Delete designation by ID
    func deleteDesignation(id: String) {
        db.collection("designations").document(id).delete { error in
            if let error = error {
                print("Error deleting designation: \(error.localizedDescription)")
            }
        }
    }

    
    func fetchDesignations() {
        db.collection("designations").addSnapshotListener { snapshot, error in
                    if let error = error {
                        print("Error fetching designations: \(error.localizedDescription)")
                        return
                    }
                    self.designations = snapshot?.documents.compactMap { doc in
                        try? doc.data(as: Designation.self)
                    } ?? []
                }
        }
    
    func fetchTeams() {
        db.collection("teams").addSnapshotListener { snapshot, error in
                    if let error = error {
                        print("Error fetching designations: \(error.localizedDescription)")
                        return
                    }
                    self.teams = snapshot?.documents.compactMap { doc in
                        try? doc.data(as: Teams.self)
                    } ?? []
                }
        }

}
