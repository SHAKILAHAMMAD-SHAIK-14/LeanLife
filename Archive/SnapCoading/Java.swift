//
//  Java.swift
//  app
//
//  Created by general on 02/12/26.
//

import SwiftUI

struct Java: View {
    var body: some View {
        VStack{
            List{
                Section("Unit 1 - Introduction of java"){
                    NavigationLink("1.1 History of java")
                    {
                        ScrollView{
                            VStack(alignment: .leading, spacing: 20){
                                Image(.javaa)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:100,height:100)
                                
                                Text("History of java")
                                    .font(.largeTitle)
                                    .bold()
                                
                                Text("The evolution of Java programming language")
                                    .foregroundStyle(.secondary)
                                
                                GroupBox("1991 - Development Begins"){
                                    Text("Java development  [Highlight start] began in 1991 [Highlight end]  at Sun Microsystems.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("1996 - Official Launch"){
                                    Text("Sun Microsystems announced Java on May 23, 1995, and released  [Highlight start] Java 1.0 on January 23, 1996 [Highlight end] ")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("2007 - Open Source"){
                                    Text("Java became an open - source programming language.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("2010 - Change"){
                                    Text("racle acquired Sun Microsystems, becoming Java's steward.")
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                GroupBox("2014 - Stream API"){
                                    Text("Java 8 delivered lambda expressions and the Stream API.")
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
        }.navigationTitle("Java Programming")
    }
}

#Preview {
    NavigationStack{
        Java()
    }
}

