//
//  VentanaCazalados.swift
//  APPGeometria
//
//  Created by Anderson on 11/21/26.
//

import SwiftUI

struct VentanaCazalados : View{
    var IdMinijuego: Int
    var body : some View {
        NavigationStack{
            VStack{
                
                /*===================Ventana de descripcion (No interactiva) ===================*/
                
                HStack(spacing: 16) {
                    // Ícono principal con fondo circular
                    Image(systemName: "square")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.98, green: 0.2, blue: 0.45), // Rosa / Magenta
                                    Color(red: 0.95, green: 0.35, blue: 0.15), // Rojo
                                    Color(red: 0.99, green: 0.6, blue: 0.15)   // Naranja
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Textos: Nombre y Número
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Descripcion")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text("Observa cada figura, responde sus características y supera todos los retos del nivel.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                .padding(.horizontal)
                
                /*===================Ventana de practica ===================*/
                
                Button {
                    print("Hola mundo")
                }label : {
                    HStack(spacing: 16) {
                        // Ícono principal con fondo circular
                        Image(systemName: "filemenu.and.cursorarrow.rtl")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                        
                        
                        // Textos: Nombre y Número
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Consultar Preguntas")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text("Conoce las preguntas y respuestas de cada pruebas")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    .padding(.horizontal)
                }
                .buttonStyle(.plain)
                
                /*===================Boton para Empezar el minijuego ===================*/
                Spacer()
                
                /*===================Boton para empezar el selector de minijuegos ===================*/
                
                NavigationLink(destination: SelectorNivel(IdMinijuego: IdMinijuego, tipoVentana: "VentanaCazalados")) {
                    HStack(spacing: 16) {
                        VStack(alignment: .center, spacing: 4) {
                            HStack {
                                Image(systemName: "figure.run")
                                Text("Niveles")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    .padding(.horizontal)
                }
                .buttonStyle(.plain)
                .navigationTitle("Cazador de lados")
                
            }.background(
                Image("fondo1")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.2)
            )
        }
    }
}
#Preview {
    VentanaCazalados(IdMinijuego : 3)
}

