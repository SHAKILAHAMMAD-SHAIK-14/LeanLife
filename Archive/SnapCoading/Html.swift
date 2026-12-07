//
//  Html.swift
//  app
//
//  Created by general on 02/12/26.
//

import SwiftUI

struct Html: View {
    var body: some View {
        VStack{
            List{
                Section("Unit 1 - Introduction of Html"){
                    NavigationLink("1.1 History of Html")
                    {
                        Text("History of Html")
                            .fontWeight(.bold)
                        Text("HTML uses elements and tags (wrapped in < and >) to label different parts of a page—such as headings, paragraphs, links, images, lists, and forms—so browsers know what each piece of content is. It pairs with CSS for visual styling and JavaScript for interactive behavior ")

                            .multilineTextAlignment(.center)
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
        }.navigationTitle("Html Programming")
    }
}

#Preview {
    NavigationStack{
        Html()
    }
}


