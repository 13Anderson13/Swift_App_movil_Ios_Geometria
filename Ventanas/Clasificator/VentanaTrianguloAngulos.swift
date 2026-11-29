//
//  VentanaTrianguloAngulos.swift
//  APPGeometria
//
//  Created by Anderson on 11/21/26.
//

import SwiftUI

struct VentanaTrianguloAngulos : View{
    var IdMinijuego: Int
    var body : some View {
        NavigationStack{
            VStack{
                
                /*===================Ventana de descripcion (No interactiva) ===================*/
                
                HStack(spacing: 16) {
                    // Ícono principal con fondo circular
                    Image(systemName: "circle")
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
                        
                        Text("Fíjate en el borde o en el relleno de cada figura y elige el resultado correcto para avanzar.")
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
                            Text("Practica / Entrenamiento")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text("Realiacemos una practica para entender el concepto")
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
                
                Button {
                    print("Hola mundo")
                }label : {
                    HStack(spacing: 16) {
                        // Textos: Nombre y Número
                        VStack(alignment: .center, spacing: 4) {
                            HStack{
                                Image(systemName: "stopwatch")
                                Text("Contra Reloj")
                            }.font(.headline)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.red, .pink],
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
                
                /*===================Boton para empezar el selector de minijuegos ===================*/
                
                NavigationLink(destination: SelectorNivel(IdMinijuego: IdMinijuego, tipoVentana: "VentanaTrianguloAngulos")) {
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
                .navigationTitle("Perimetro vs Area")
                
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
    VentanaTrianguloAngulos(IdMinijuego : 4)
}
