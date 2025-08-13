import SwiftUI

struct AttendanceHistoryList: View {
    @StateObject private var viewModel = EmployeeViewModel()
    @StateObject private var adminView = AdminViewModel()
    
    @State private var isAdmin: Bool = false // toggle state

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if isAdmin {
                        // Admin list
                        LazyVStack(spacing: 16) {
                            ForEach(adminView.admin) { admin in
                                AttendecneHistory(
                                    employee: Employee(
                                        id: admin.id,
                                        type: admin.type,
                                        name: admin.name,
                                        contactNumber: admin.contactNumber,
                                        emailId: admin.emailId,
                                        employeeId: admin.employeeId,
                                        designation: "Admin",
                                        seniority: "High",
                                        createdAt: admin.createdAt
                                    )
                                )
                            }
                        }
                    } else {
                        // Employee list
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.employees) { employee in
                                AttendecneHistory(employee: employee)
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                                    .animation(.easeInOut(duration: 0.3), value: viewModel.employees.count)
                            }
                        }
                    }
                }
                .padding()
                .animation(.easeInOut, value: isAdmin) // smooth switch
            }
            .navigationTitle(isAdmin ? "Admins" : "Employees") // change title too
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            isAdmin.toggle()
                        }
                    }) {
                        Image("shuffle")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .rotationEffect(.degrees(isAdmin ? 180 : 0)) // rotate
                            .opacity(isAdmin ? 0.5 : 1) // fade
                            .animation(.easeInOut(duration: 0.4), value: isAdmin)
                    }
                }
            }

        }
    }
}
