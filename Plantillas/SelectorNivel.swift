//
//  SelectorNivel.swift
//  APPGeometria
//
//  Created by Anderson on 10/18/26.
//

import SwiftUI

struct SelectorNivel : View {
    var IdMinijuego : Int
    var tipoVentana : String? = nil
    
    @ObservedObject private var session = UserSession.shared
    @State private var nivelesList : [vNiveles] = []
    @State private var errorMsg: String?
    @State private var cargando: Bool = true

    var body: some View {
        VStack {
            Text("Completa niveles hasta ser un experto en las geometrías básicas")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .padding(.top, 8)
            
            if cargando {
                Spacer()
                ProgressView("Cargando niveles del web service...")
                Spacer()
            } else if let errorMsg = errorMsg {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text("Error al cargar niveles")
                        .font(.headline)
                    Text(errorMsg)
                        .font(.caption)
                        .foregroundColor(.red)
                    Button("Reintentar") {
                        cargarNiveles()
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 4)
                }
                .padding()
                Spacer()
            } else if nivelesList.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "tray.fill")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                    Text("No hay niveles disponibles aún para este minijuego.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            } else {
                List(nivelesList) { nivel in
                    NavigationLink(destination: vistaMinijuego(para: nivel)) {
                        NivelesDetalles(niveles: nivel)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Selector de Niveles")
        .background(
            Image("fondo1")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .opacity(0.15)
        )
        .onAppear {
            cargarNiveles()
            session.cargarProgreso()
        }
    }
    
    private func cargarNiveles() {
        cargando = true
        errorMsg = nil
        APIService.shared.niveles_match_shadow(id_minijuego: IdMinijuego) { niveles, error in
            cargando = false
            if let niveles = niveles, !niveles.isEmpty {
                self.nivelesList = niveles
            } else if let error = error {
                self.errorMsg = error
            } else {
                // Si la lista vino vacía de la base de datos, crear niveles por defecto
                self.nivelesList = [
                    vNiveles(id_nivel: IdMinijuego * 10 + 1, numero_nivel: 1, id_minijuego: IdMinijuego, titulo_nivel: "Nivel 1: Inicial", dificultad: 1, estado: false),
                    vNiveles(id_nivel: IdMinijuego * 10 + 2, numero_nivel: 2, id_minijuego: IdMinijuego, titulo_nivel: "Nivel 2: Avanzado", dificultad: 2, estado: false)
                ]
            }
        }
    }
    
    @ViewBuilder
    private func vistaMinijuego(para nivel: vNiveles) -> some View {
        if tipoVentana == "VentanaMatchShadow" || IdMinijuego == 1 {
            ParejasView(idNivel: nivel.id_nivel, numeroNivel: nivel.numero_nivel)
        } else if tipoVentana == "VentanaCazalados" || IdMinijuego == 2 {
            AngulosView(idNivel: nivel.id_nivel, numeroNivel: nivel.numero_nivel)
        } else if tipoVentana == "VentanaAreaAngulo" || IdMinijuego == 3 {
            PerimetroAreaView(idNivel: nivel.id_nivel, numeroNivel: nivel.numero_nivel)
        } else if tipoVentana == "VentanaTrianguloAngulos" || IdMinijuego == 4 {
            ClasificadorView(idNivel: nivel.id_nivel, numeroNivel: nivel.numero_nivel)
        } else {
            ParejasView(idNivel: nivel.id_nivel, numeroNivel: nivel.numero_nivel)
        }
    }
}
