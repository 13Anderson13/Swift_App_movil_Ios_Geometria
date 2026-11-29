//
//  VentanaInicio.swift
//  APPGeometria
//
//  Created by Macbook Pro 2015 on 9/15/26.
//

import SwiftUI

struct VentanaInicio : View {
    @ObservedObject private var session = UserSession.shared
    
    // Variables de estado para almacenar la lista que viene del web service
    @State private var minijuegos: [vConsultarMinijuego] = []
    @State private var mensajeError: String? = nil
    @State private var minijuegoSeleccionado: vConsultarMinijuego?
    
    // Modales para Logros y Ranking
    @State private var mostrarLogros = false
    @State private var mostrarRanking = false
    @State private var cargando = true

    var body : some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Tarjeta de Perfil / Usuario
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 50, height: 50)
                            
                            Text(String((session.usuarioActual?.nombre.prefix(1)) ?? "G"))
                                .font(.title3)
                                .bold()
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("¡Hola, \(session.usuarioActual?.nombre ?? "Estudiante")!")
                                .font(.headline)
                            Text("\(session.nivelesCompletados.count) niveles completados")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        // Botón de Cerrar Sesión
                        Button(action: {
                            session.cerrarSesion()
                        }) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.subheadline)
                                .foregroundColor(.red.opacity(0.8))
                                .padding(8)
                                .background(Color.red.opacity(0.1))
                                .clipShape(Circle())
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
                    .padding(.horizontal)
                    
                    // Accesos rápidos: Logros y Ranking
                    HStack(spacing: 12) {
                        Button(action: {
                            mostrarLogros = true
                        }) {
                            HStack {
                                Image(systemName: "trophy.fill")
                                    .foregroundColor(.orange)
                                Text("Ver Logros")
                                    .font(.subheadline)
                                    .bold()
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)

                        Button(action: {
                            mostrarRanking = true
                        }) {
                            HStack {
                                Image(systemName: "chart.bar.fill")
                                    .foregroundColor(.blue)
                                Text("Ranking")
                                    .font(.subheadline)
                                    .bold()
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    // Sección de Minijuegos
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Actividades Disponibles")
                            .font(.headline)
                            .padding(.horizontal)
                            .padding(.top, 4)

                        if cargando {
                            ProgressView("Cargando minijuegos...")
                                .padding()
                                .frame(maxWidth: .infinity)
                        } else {
                            ForEach(minijuegos) { item in
                                menudinamico(
                                    nombre: item.nombre_minijuego ?? "Minijuego",
                                    icono: item.icono ?? "star.fill",
                                    identificador: Int32(item.id_minijuego),
                                    descripcion: item.descripcion ?? "Sin descripción",
                                    ventana: item.ventana,
                                    accion: {
                                        minijuegoSeleccionado = item
                                    }
                                )
                            }
                        }
                    }
                }
                .padding(.vertical, 10)
            }
            .navigationTitle("Minijuegos")
            .navigationBarBackButtonHidden(true)
            .background(
                Image("fondo2")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.18)
            )
            .sheet(item: $minijuegoSeleccionado) { item in
                VentanaIntermediario.obtenerVentana(
                    item.ventana,
                    IdMinijuego: Int(item.id_minijuego)
                )
            }
            .sheet(isPresented: $mostrarLogros) {
                LogrosView()
            }
            .sheet(isPresented: $mostrarRanking) {
                RankingView()
            }
        }
        .onAppear {
            obtenerMenu()
            session.cargarProgreso()
        }
    }
    
    private func obtenerMenu() {
        cargando = true
        APIService.shared.menu { listaMinijuegos, error in
            cargando = false
            if let lista = listaMinijuegos, !lista.isEmpty {
                self.minijuegos = lista
            } else {
                if let error = error {
                    self.mensajeError = error
                    print("Error al cargar minijuegos: \(error)")
                }
                // Catálogo completo de minijuegos con sus controladores respectivos
                self.minijuegos = [
                    vConsultarMinijuego(
                        id_minijuego: 1,
                        nombre_minijuego: "Relacionar Figuras",
                        icono: "heart",
                        descripcion: "Aprende y relaciona figuras arrastrándolas a su respectiva sombra",
                        ventana: "VentanaMatchShadow"
                    ),
                    vConsultarMinijuego(
                        id_minijuego: 2,
                        nombre_minijuego: "Cazador de Ángulos",
                        icono: "triangle",
                        descripcion: "Identifica y clasifica ángulos agudos, rectos y obtusos",
                        ventana: "VentanaCazalados"
                    ),
                    vConsultarMinijuego(
                        id_minijuego: 3,
                        nombre_minijuego: "Perímetro vs Área",
                        icono: "square.split.diagonal.2x2",
                        descripcion: "Aprende a calcular el área y perímetro de distintas figuras",
                        ventana: "VentanaAreaAngulo"
                    ),
                    vConsultarMinijuego(
                        id_minijuego: 4,
                        nombre_minijuego: "Clasificador Geométrico",
                        icono: "circle.hexagongrid",
                        descripcion: "Clasifica y pon a prueba tus conocimientos sobre vértices y lados",
                        ventana: "VentanaTrianguloAngulos"
                    )
                ]
            }
        }
    }
}

#Preview {
    VentanaInicio()
}
