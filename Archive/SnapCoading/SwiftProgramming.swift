//
//  SwiftProgramming.swift
//  app
//
//  Created by general on 02/12/26.
//

import SwiftUI

struct SwiftProgramming: View {
    var body: some View {
        
        VStack{
            List{
                Section("Unit 1 - Introduction of swift"){
                    NavigationLink("1.1 History of Swift")
                    {
                        ScrollView{
                            VStack(alignment: .leading, spacing: 20){
                                Image(.swiftt)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:100,height:100)
                                
                                Text("History of Swift")
                                    .font(.largeTitle)
                                    .bold()
                                
                                Text("The evolution of Apple's programming language")
                                    .foregroundStyle(.secondary)
                                
                                GroupBox("2010 - Development Begins"){
                                    Text("Chris Lattner bStarted developing Swift at Apple.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("2014 - Official Launch"){
                                    Text("Apple introduce Swift at WWDC as a moder Programming language.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("2015 - Open Source"){
                                    Text("Swift became an open - source programming language.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("2016 - The Great Renaming"){
                                    Text("major breaking update overhauled API naming conventions and introduced the Swift Package Manager.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("2017- Codable"){
                                    Text("ntroduced the Codable protocol for easy JSON serialization, improved Unicode string handling, and surpassed Objective-C in developer popularity in early 2018.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                }
                            }
                        }
                    }
                    NavigationLink("1.2 Constant variable and data Type")
                    {
                        
                    }
                    NavigationLink("1.3 Operators")
                    {
                        
                    }
                    NavigationLink("1.4 Control flow")
                    {
                        
                    }
                    NavigationLink("1.5 Loops")
                    {
                        
                    }
                    
                }
            }
            
        }.navigationTitle("Swift Programming")
    }
}

#Preview {
    NavigationStack{
        SwiftProgramming()
    }
}


