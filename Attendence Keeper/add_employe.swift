//
//  add_employe.swift
//  Attendence Keeper
//
//  Created by Nakhul Krishna on 08/08/25.
//

import SwiftUI

struct addEmployeeRequest: View {
    @State private var name = ""
    @State private var contactNumber = ""
    @State private var emailId = ""
    @State private var employeeId = ""
    @State private var seniority = ""
    @State private var selectedDesignation = "Select Designation"
    @State private var selectedTeams = "Select Teams"
    
    @State private var snackbarMessage: String?
    @State private var showSnackbar = false
    @State private var isAdmin = false
    
    @EnvironmentObject var viewModel: DesignationViewModel
    @EnvironmentObject var employeeViewModel: EmployeeViewModel
    @EnvironmentObject var adminviewModel: AdminViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    headerSection
                    Spacer().frame(height: 15)
                    formSection
                    Spacer()
                    submitButton
                }
                .padding()
            }
            .overlay(
                SnackbarView(message: snackbarMessage, show: $showSnackbar)
            )
            .navigationTitle("Employee Details")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading) {
            Text("Application Form")
                .font(.system(size: 20))
                .fontWeight(.bold)
            
            Spacer().frame(height: 10)
            
            Text("Fill fields below to add your employee data that you want to add.")
                .font(.system(size: 15))
                .foregroundColor(.gray)
            
            Spacer().frame(height: 35)
            
            HStack {
                Text("Employee Details")
                    .font(.system(size: 15))
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("Admin")
                    .font(.system(size: 15))
                    .fontWeight(.bold)
                    .foregroundColor(isAdmin ? .blue : .gray)
                    .scaleEffect(isAdmin ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isAdmin)
                    .onTapGesture {
                        withAnimation {
                            isAdmin.toggle()
                        }
                    }
            }
        }
    }
    
    // MARK: - Form Section
    private var formSection: some View {
        VStack(alignment: .leading) {
            ExtractedView(label: "Name", text: $name)
            Spacer().frame(height: 20)
            
            ExtractedView(label: "Contact Number", text: $contactNumber)
            Spacer().frame(height: 20)
            
            ExtractedView(label: "Email ID", text: $emailId)
            Spacer().frame(height: 15)
            
            if !isAdmin {  Text("Designation Details") .font(.system(size: 15))
                .fontWeight(.bold)
                Spacer().frame(height: 15)}
            
               

            
            ExtractedView(label: "Employee ID", text: $employeeId)
            Spacer().frame(height: 15)
            
            if !isAdmin {  designationMenu
                Spacer().frame(height: 15)
            }
            if !isAdmin {
                teamsMenu
                Spacer().frame(height: 15)
            }
            
            if !isAdmin {  ExtractedView(label: "Seniority", text: $seniority) }
        }
    }
    
    // MARK: - Designation Menu
    private var designationMenu: some View {
        Menu {
            ForEach(viewModel.designations) { designation in
                Button(designation.name) {
                    selectedDesignation = designation.name
                }
            }
        } label: {
            pickerLabel(text: selectedDesignation, placeholder: "Select Designation")
        }
    }
    
    // MARK: - Teams Menu
    private var teamsMenu: some View {
        Menu {
            ForEach(viewModel.teams) { team in
                Button(team.name) {
                    selectedTeams = team.name
                }
            }
        } label: {
            pickerLabel(text: selectedTeams, placeholder: "Select Teams")
        }
    }
    
    // MARK: - Picker Label Style
    private func pickerLabel(text: String, placeholder: String) -> some View {
        HStack {
            Text(text)
                .foregroundColor(text == placeholder ? .gray : .primary)
            Spacer()
            Image(systemName: "chevron.down")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.blue.opacity(0.08))
        .frame(height: 44)
        .cornerRadius(7)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 5)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Submit Button
    private var submitButton: some View {
        Button(action: {
            if validationForm() {
                let epochId = String(Int(Date().timeIntervalSince1970 * 1000))
                
                if isAdmin {
                    let newAdmin = Admin(
                        id: epochId,
                        type: "admin",
                        name: name,
                        contactNumber: contactNumber,
                        emailId: emailId,
                        employeeId: employeeId,
                        createdAt: Date()
                    )
                    adminviewModel.addAdmin(newAdmin) { error in
                        handleResult(error: error, successMessage: "Admin added successfully!")
                    }
                } else {
                    let newEmployee = Employee(
                        id: epochId,
                        type: selectedTeams,
                        name: name,
                        contactNumber: contactNumber,
                        emailId: emailId,
                        employeeId: employeeId,
                        designation: selectedDesignation,
                        seniority: seniority,
                        createdAt: Date()
                    )
                    employeeViewModel.addEmployee(newEmployee) { error in
                        handleResult(error: error, successMessage: "Employee added successfully!")
                    }
                }
            }
        }) {
            HStack {
                Spacer()
                Text(isAdmin ? "Add Admin" : "Add Employee")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                Spacer()
            }
            .padding()
            .background(Color.blue)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
        }
        .padding(.top, 30)
    }
    
    // MARK: - Helpers
    private func handleResult(error: Error?, successMessage: String) {
        if let error = error {
            snackbarMessage = "Error: \(error.localizedDescription)"
        } else {
            snackbarMessage = successMessage
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                dismiss()
            }
        }
        showSnackbar = true
    }
    
    private func validationForm() -> Bool {
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            return showError("Please enter the employee's name.")
        }
        if contactNumber.trimmingCharacters(in: .whitespaces).isEmpty || contactNumber.count < 10 {
            return showError("Please enter a valid contact number.")
        }
        if !emailId.isEmpty {
            let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
            let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
            if !emailPred.evaluate(with: emailId) {
                return showError("Please enter a valid email address.")
            }
        }
        if employeeId.trimmingCharacters(in: .whitespaces).isEmpty {
            return showError("Please enter an employee ID.")
        }
        if !isAdmin && selectedDesignation == "Select Designation" {
            return showError("Please select a designation.")
        }
        if !isAdmin && selectedTeams == "Select Teams" {
            return showError("Please select a team.")
        }
        if !isAdmin && seniority.trimmingCharacters(in: .whitespaces).isEmpty {
            return showError("Please enter seniority.")
        }
        return true
    }
    
    private func showError(_ message: String) -> Bool {
        snackbarMessage = message
        showSnackbar = true
        return false
    }
}

// MARK: - Snackbar View
struct SnackbarView: View {
    var message: String?
    @Binding var show: Bool
    
    var body: some View {
        VStack {
            Spacer()
            if show, let message = message {
                Text(message)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.85))
                    )
                    .shadow(radius: 5)
                    .padding(.bottom, 20)
                    .scaleEffect(show ? 1 : 0.8)
                    .opacity(show ? 1 : 0)
                    .offset(y: show ? 0 : 80)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: show)
                    .onAppear {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                show = false
                            }
                        }
                    }
            }
        }
    }
}

// MARK: - Extracted TextField View
struct ExtractedView: View {
    var label: String
    @Binding var text: String
    
    var body: some View {
        TextField(label, text: $text)
            .padding()
            .background(Color.blue.opacity(0.05))
            .frame(height: 44)
            .cornerRadius(7)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
    }
}
