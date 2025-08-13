//
//  Attendence_KeeperApp.swift
//  Attendence Keeper
//
//  Created by Nakhul Krishna on 07/08/25.
//



import SwiftUI

import Firebase



class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Firebase configuration
        FirebaseApp.configure()
        return true
    }
}

@main
struct AttendanceApp: App {
    @StateObject private var designationViewModel = DesignationViewModel()
    @StateObject private var adminViewModel = AdminViewModel()
    @StateObject private var employeeViewModel = EmployeeViewModel()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(adminViewModel)
                .environmentObject(employeeViewModel)
                .environmentObject(designationViewModel) // ✅ shared everywhere
                .onAppear {
                    designationViewModel.fetchDesignations() // preload once
                    designationViewModel.fetchTeams() // preload once
                    employeeViewModel.fetchEmployees()
                    adminViewModel.fetchAdmin()
                }
                .preferredColorScheme(.light)
        }
    }
}




struct ContentView: View {
    
    @State private var isLoading = true
    @State private var navigateToSeemore = false
    @State private var navigateToAddEmployee = false
    @State private var navigateToAdminSettings = false
    @StateObject private var viewModel = DesignationViewModel()
    @StateObject private var employeeViewModel = EmployeeViewModel()
    @EnvironmentObject var adminViewModel: AdminViewModel

    
    @State private var designations: [String] = []
    @State private var team: [String] = []
    var body: some View {
        
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {

                        // Custom App Bar
                        CustomAppBar(
                            userName: "Nakhul Krishna",
                            navigateToAddEmployee: $navigateToAddEmployee,
                            designations: $designations,
                            team: $team,
                            viewModel: viewModel                        )

                        // Check-in/out Status
                        VStack(spacing: 16) {
                            HStack {
                                CheckinStatus(
                               
                                    iconName: "group", label: "Workers", subLabel: "Office Worker", time: "\(employeeViewModel.designationCounts["Office Workers"] ?? 0)")
                                CheckinStatus(iconName: "office-worker", label: "Engineers", subLabel: "Software Team",  time: "\(employeeViewModel.designationCounts["Software Engineer"] ?? 0)")
                            }

                            HStack {
                                CheckinStatus(isDayAvailable: true, iconName: "ui", label: "Designers", subLabel: "UI UX", time: "\(employeeViewModel.designationCounts["UI UX Teams"] ?? 0)")
                                CheckinStatus(isDayAvailable: true, iconName: "social-media", label: "Media Team", subLabel: "Social Media", time: "\(employeeViewModel.designationCounts["Media Teams"] ?? 0)")
                            }
                            CheckinStatus(
                                iconName: "settings", label: "Admin Settings", subLabel: "Manage Office", time: "")
                            
                            .onTapGesture {
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                                navigateToAdminSettings = true
                            }
                        }

                        // Employees Header
                        HStack(alignment: .bottom) {
                            Text("Employees")
                                .font(.system(size: 20))
                                .foregroundColor(.black)

                            Spacer()

                            Button(action: {
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                                navigateToSeemore = true
                            }) {
                                Text("See More")
                                    .font(.system(size: 15))
                                    .foregroundColor(.blue)
                            }
                        }

                        // Loading / Content
                        if isLoading {
                            VStack(spacing: 12) {
                                ForEach(0..<3) { _ in
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 80)
                                        .shimmer()
                                }
                            }
                            .transition(.opacity)
                        } else {
                            LazyVStack(spacing: 16) {
                                
                                ForEach(employeeViewModel.employees) { employeeData in
                                    AttendecneHistory(employee: employeeData )
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                                    .animation(.easeInOut(duration: 0.3), value: isLoading)
                                }

                            }
                        }
                    }
                    .padding()
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        isLoading = false
                    }
                    employeeViewModel.fetchEmployees()
                    employeeViewModel.fetchEmployeesBydesignation(name: "Software Engineer")
                    employeeViewModel.fetchEmployeesBydesignation(name: "Office Workers")
                    employeeViewModel.fetchEmployeesBydesignation(name: "UI UX Teams")
                    employeeViewModel.fetchEmployeesBydesignation(name: "Media Teams")

                }
            }
            .navigationDestination(isPresented: $navigateToSeemore) {
                AttendanceHistoryList()
                    .environmentObject(employeeViewModel) // ✅ pass existing VM
                    .environmentObject(adminViewModel)
            }
            .navigationDestination(isPresented: $navigateToAddEmployee) {
                addEmployeeRequest()
            }
            
            .navigationDestination(isPresented: $navigateToAdminSettings) {
                AdminSettingsView()
                    .environmentObject(adminViewModel)
            }

        }
    }
}

#Preview {
    ContentView()
}

