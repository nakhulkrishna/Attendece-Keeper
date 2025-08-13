//
//  AdminSettingsView.swift
//  Attendence Keeper
//
//  Created by Nakhul Krishna on 11/08/25.
//

import SwiftUI

struct AdminSettingsView: View {
//    @EnvironmentObject var adminViewModel: AdminViewModel
    
    var body: some View {
       
        ZStack {
            ScrollView {
                VStack {
                    VStack(spacing: 16) {
                        
                            CheckinStatus(
                                isFullwidth : true,
                                iconName: "office", label: "Settings", subLabel: "Setup your office", time: "")
                           
                     

                        
                            CheckinStatus(
                                isFullwidth : true,
                                iconName: "group", label: "Workers", subLabel: "Office Worker", time: "")
                            CheckinStatus(
                                isFullwidth : true,
                                iconName: "group", label: "Workers", subLabel: "Office Worker", time: "")
                  
                        CheckinStatus(
                            isFullwidth : true,
                            iconName: "group", label: "Workers", subLabel: "Office Worker", time: "" )
                        
                        
                    }
                    .padding()
                }
            }
        }
    }
}


#Preview {
    AdminSettingsView()
}
