//
//  Cazador_Lados.swift
//  APPGeometria
//
//  Created by Anderson on 11/21/26.
//

import SwiftUI

struct RetoAngulo: Identifiable {
    let id = UUID()
    let grados: Double
    let mostrarGrados: Bool
    let tipoEsperado: String // "Agudo", "Recto", "Obtuso"
}

struct FormaAngulo: Shape {
    var grados: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let vertice = CGPoint(x: rect.minX + 40, y: rect.maxY - 40)
        let longitud: CGFloat = min(rect.width, rect.height) * 0.65

        // Lado base horizontal
        path.move(to: vertice)
        path.addLine(to: CGPoint(x: vertice.x + longitud, y: vertice.y))

        // Lado rotado hacia arriba
        let radianes = grados * .pi / 180
        let xFinal = vertice.x + longitud * cos(radianes)
        let yFinal = vertice.y - longitud * sin(radianes)

        path.move(to: vertice)
        path.addLine(to: CGPoint(x: xFinal, y: yFinal))

        return path
    }
}

struct AngulosView: View {
    var idNivel: Int
    var numeroNivel: Int

    @State private var retos: [RetoAngulo] = []
    @State private var indice: Int = 0
    @State private var errores: Int = 0
    @State private var completado: Bool = false
    @State private var cargando: Bool = true
    @State private var feedback: String? = nil

    private let opciones = ["Agudo", "Recto", "Obtuso"]

    var body: some View {
        VStack(spacing: 20) {
            if completado {
                VStack(spacing: 16) {
                    Image(systemName: "triangle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.purple)
                    Text("¡Ángulos Completados!")
                        .font(.title).bold()
                    Text("Has identificado correctamente todos los tipos de ángulos.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Errores: \(errores)")
                        .font(.footnote)
                        .foregroundColor(errores == 0 ? .green : .orange)
                    
                    Button("Jugar de nuevo") {
                        reiniciar()
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 10)
                }
                .padding()
            } else if !retos.isEmpty {
                let reto = retos[indice]

                HStack {
                    Text("Ángulo \(indice + 1) de \(retos.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("Errores: \(errores)")
                        .font(.caption)
                        .foregroundColor(.red)
                        .bold()
                }

                FormaAngulo(grados: reto.grados)
                    .stroke(Color.purple, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .frame(height: 200)
                    .padding()
                    .background(Color.purple.opacity(0.08))
                    .cornerRadius(16)

                if reto.mostrarGrados {
                    Text("\(Int(reto.grados))°")
                        .font(.title).bold()
                } else {
                    Text("¿Qué tipo de ángulo es?")
                        .font(.headline)
                }

                HStack(spacing: 12) {
                    ForEach(opciones, id: \.self) { tipo in
                        Button(action: {
                            validar(tipo: tipo, esperado: reto.tipoEsperado)
                        }) {
                            Text(tipo)
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.purple)
                    }
                }

                if let feedback = feedback {
                    Text(feedback)
                        .font(.footnote).bold()
                        .foregroundColor(feedback.contains("¡Correcto!") ? .green : .red)
                }
            } else if cargando {
                ProgressView("Cargando ángulos...")
            } else {
                Text("No hay ángulos disponibles.")
            }
        }
        .padding()
        .navigationTitle("Nivel \(numeroNivel)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            cargarRetos()
        }
    }

    private func cargarRetos() {
        cargando = true
        APIService.shared.detalles_cazador_angulos(id_nivel: idNivel) { lista, error in
            cargando = false
            if let lista = lista, !lista.isEmpty {
                self.retos = lista.map {
                    RetoAngulo(grados: $0.grados, mostrarGrados: $0.mostrar_grados, tipoEsperado: $0.tipo_esperado)
                }
            } else {
                // Fallback por defecto
                self.retos = [
                    RetoAngulo(grados: 45, mostrarGrados: true, tipoEsperado: "Agudo"),
                    RetoAngulo(grados: 90, mostrarGrados: false, tipoEsperado: "Recto"),
                    RetoAngulo(grados: 135, mostrarGrados: true, tipoEsperado: "Obtuso")
                ]
            }
        }
    }

    private func validar(tipo: String, esperado: String) {
        if tipo.lowercased() == esperado.lowercased() {
            feedback = "¡Correcto!"
            if indice + 1 < retos.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    self.indice += 1
                    self.feedback = nil
                }
            } else {
                withAnimation {
                    completado = true
                }
                let puntajeCalculado = max(20, 100 - (errores * 15))
                UserSession.shared.registrarNivelCompletado(idNivel: idNivel, idMinijuego: 2, errores: errores, puntaje: puntajeCalculado)
            }
        } else {
            errores += 1
            feedback = "No es correcto. Observa la abertura del ángulo."
        }
    }

    private func reiniciar() {
        indice = 0
        errores = 0
        completado = false
        feedback = nil
    }
}
