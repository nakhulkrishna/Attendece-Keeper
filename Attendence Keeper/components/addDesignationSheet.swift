//
//  addDesignationSheet.swift
//  Attendence Keeper
//
//  Created by Nakhul Krishna on 08/08/25.
//
import SwiftUI
struct AddDesignationSheet: View {
    
    @Binding var designations: [String]
    @Binding var teams: [String]
    @State private var currentInput: String = ""
    @State private var currentInputTeam: String = ""
    @Environment(\.dismiss) var dismiss
    var viewModel: DesignationViewModel

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Add Designation")
                    .font(.headline)

                HStack {
                    TextField("Enter Designation", text: $currentInput)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundColor(.blue)
                        .onTapGesture {
                            let trimmed = currentInput.trimmingCharacters(in: .whitespacesAndNewlines)
                                                        guard !trimmed.isEmpty else { return }

                            viewModel.addDesignation(name: trimmed) // ✅ saves immediately
                                                        currentInput = ""
                            designations.append(trimmed)
                          
                        }
                }

                if !designations.isEmpty {
                    VStack(alignment: .leading) {
                        ForEach(designations, id: \.self) { item in
                            Text(item)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(.gray.opacity(0.07))
                                )
                        }
                    }
                }
                Text("Add Teams")
                    .font(.headline)

                HStack {
                    TextField("Enter Teams", text: $currentInputTeam)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundColor(.blue)
                        .onTapGesture {
                            let trimmed = currentInputTeam.trimmingCharacters(in: .whitespacesAndNewlines)
                                                        guard !trimmed.isEmpty else { return }

                            viewModel.addTeams(name: trimmed) // ✅ saves immediately
                                                        currentInput = ""
                            teams.append(trimmed)
                          
                        }
                }
                
                if !teams.isEmpty {
                    VStack(alignment: .leading) {
                        ForEach(teams, id: \.self) { item in
                            Text(item)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(.gray.opacity(0.07))
                                )
                        }
                    }
                }


                Spacer()
                Button(action: {
                    designations.removeAll()
                    dismiss() // just closes now
                }) {
                    Text("Close")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

            }
            .padding()
            .navigationTitle("New Designation")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ShimmerView: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        LinearGradient(gradient: Gradient(colors: [.clear, .white.opacity(0.6), .clear]),
                       startPoint: .leading,
                       endPoint: .trailing)
            .rotationEffect(.degrees(30))
            .offset(x: phase)
            .onAppear {
                withAnimation(Animation.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 350
                }
            }
    }
}

struct CheckinStatus: View {
    var isFullwidth: Bool = false
    var isDayAvailable: Bool = false
    var iconName: String
    var label: String
    var subLabel: String
    var time: String
    var body: some View {
        
        
        
        
        if !isFullwidth {    RoundedRectangle(cornerRadius: 16)
                .fill(Color.gray.opacity(0.1))
                .frame(width: .infinity, height: 100)
                .overlay(
                    VStack (alignment: .leading){
                        HStack {
                            Image(iconName)
                                .resizable()
                                .frame(width: 25, height: 25)
                            
                            VStack (alignment: .leading){
                                Text(label)
                                    .foregroundColor(.black)
                                    .font(.system(size: 15))
                                    .bold()
                                
                                Text(subLabel)
                                    .foregroundColor(.gray)
                                    .font(.footnote)
                                    .bold()
                            }
                            Spacer()
                            
                        }
                        Spacer()
                        
                        HStack {
                            Text(time)
                                .foregroundColor(.black)
                                .font(.system(size: 30))
                                .bold()
                            
                            
                            Color.clear.frame(width: 50, height: 30) // acts like a
                            
                        }
                        
                    }.padding()
                    
                )
            
        }
        
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.gray.opacity(0.1))
                .frame(width: .infinity, height: 70)
                .overlay(
                    VStack (alignment: .leading){
                        HStack {
                            Image(iconName)
                                .resizable()
                                .frame(width: 25, height: 25)
                            
                            VStack (alignment: .leading){
                                Text(label)
                                    .foregroundColor(.black)
                                    .font(.system(size: 15))
                                    .bold()
                                
                                Text(subLabel)
                                    .foregroundColor(.gray)
                                    .font(.footnote)
                                    .bold()
                            }
                            Spacer()
                            
                        }
                        
                    }.padding()
                    
                )
    }
}


struct AttendecneHistory: View {
    var employee: Employee?
    
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color.gray.opacity(0.1))
            .frame(maxWidth: .infinity, minHeight:80, maxHeight: 80)
            .overlay(
                HStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 100)
                        .fill(Color.blue)
                        .frame(width: 50, height: 50) // Add explicit height
                        .overlay(
                            Image(systemName: "person")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                                .foregroundColor(.white) // Set a color so it's visible
                        )


                        .padding(8)
                    
                    
                   
                    VStack (alignment: .leading){
              if let employee = employee {
                  Text(employee.name)
                      .font(.system(size: 15))
                      .foregroundColor(.black)
                      .fontWeight(.medium)
                  Text("\(employee.designation) | +91 \(employee.contactNumber)")
                      .font(.system(size: 14))
                      .foregroundColor(.gray)
                      .fontWeight(.medium)
                        }
                        
                    }
                    Spacer()
                    
                    
                }
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            )
    }
}
struct CustomAppBar: View {
    var userName: String
    @Binding var navigateToAddEmployee: Bool
    @Binding var designations: [String]
    @Binding var team: [String]

    @State private var isLongPressed = false
    @State private var showDesignationSheet = false
    var viewModel: DesignationViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(getGreeting())
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Spacer()

                Image(systemName: "plus")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .rotationEffect(.degrees(isLongPressed ? 45 : 0))
                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: isLongPressed)
                    .onTapGesture {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                        navigateToAddEmployee = true
                    }
                    .onLongPressGesture(minimumDuration: 0.3) {
                        isLongPressed = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            showDesignationSheet = true
                        }
                    }
                    .accessibilityLabel("Open QR Scanner")
            }

            Text("Admin \(userName)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.black)

            HStack {
                Text(getCurrentDate())
                    .font(.system(size: 13))
                    .foregroundColor(.black)
                    .fontWeight(.medium)

                Spacer()

                ZStack {
                    LocationWidget()
                }
            }
        }
        .sheet(isPresented: $showDesignationSheet, onDismiss: {
            isLongPressed = false
        }) {
            AddDesignationSheet(designations: $designations,teams: $team,viewModel: viewModel )
        }
    }

    private func getCurrentDate() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, d MMMM yyyy"
        return dateFormatter.string(from: Date())
    }

    private func getGreeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }
}

struct LocationWidget: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "location.fill")
                .foregroundColor(.white)

            Text("West Jakarta")
                .font(.system(size: 14))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.blue)
        .cornerRadius(30)
    }
}


extension View {
    func shimmer() -> some View {
        self
            .overlay(
                ShimmerView()
                    .mask(self)
            )
    }
}
