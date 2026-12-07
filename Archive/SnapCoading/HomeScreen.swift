//
//  HomeScreen.swift
//  app
//
//  Created by general on 02/12/26.
//

import SwiftUI

struct HomeScreen: View {
    @State private var Swift : Bool = false
    @State private var java : Bool = false
    @State private var html : Bool = false
    var body: some View {
        
        VStack(spacing: 20){
            
            
            Button{
                Swift = true
            }label: {
                HStack{
                    
                    Image(.swiftt)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .offset(x:-40)
                    
                    Text("Swift Programming")
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)
                }
                .frame(width: 350, height: 100)
                .background(.blue.opacity(0.10))
                .cornerRadius(20)
            }
            Button{
                html = true
            }label: {
                HStack{
                    
                    Image(.htmll)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .offset(x:-90)
                    
                    Text("Html")
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)
                }
                .frame(width: 350, height: 100)
                .background(.purple.opacity(0.10))
                .cornerRadius(20)
            }
            Button{
                java = true
            }label: {
                HStack{
                    
                    Image(.javaa)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .offset(x:-40)
                    
                    Text("Java Programming")
                        .fontWeight(.semibold)
                        .foregroundStyle(.black)
                }
                .frame(width: 350, height: 100)
                .background(.pink.opacity(0.10))
                .cornerRadius(20)
            }
            
            
        }
        .navigationTitle("Study Corner")
        .navigationDestination(isPresented: $Swift){
            SwiftProgramming()
        }
        .navigationDestination(isPresented: $java){
            Java()
        }
        .navigationDestination(isPresented: $html){
            Html()
        }
    }
}

#Preview {
    NavigationStack{
        HomeScreen()
    }
}

