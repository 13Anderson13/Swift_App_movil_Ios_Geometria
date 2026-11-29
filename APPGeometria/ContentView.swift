//
//  ContentView.swift
//  APPGeometria
//
//  Created by Macbook Pro 2015 on 9/7/26.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var session = UserSession.shared

    var body: some View {
        if session.estaAutenticado {
            VentanaInicio()
        } else {
            Login()
        }
    }
}

#Preview {
    ContentView()
}
