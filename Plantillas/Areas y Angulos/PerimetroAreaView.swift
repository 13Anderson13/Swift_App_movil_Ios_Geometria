//
//  PerimetroAreaView.swift
//  APPGeometria
//
//  Created by Anderson on 11/21/26.
//

import SwiftUI

struct EjercicioMedida: Identifiable {
    let id = UUID()
    let base: Int
    let altura: Int
    let modo: String // "perimetro" o "area"
    let opciones: [Int]
    let respuestaCorrecta: Int
}

struct PerimetroAreaView: View {
    var idNivel: Int
    var numeroNivel: Int

    @State private var ejercicios: [EjercicioMedida] = []
    @State private var indice: Int = 0
    @State private var errores: Int = 0
    @State private var completado: Bool = false
    @State private var cargando: Bool = true
    @State private var feedback: String? = nil

    var body: some View {
        VStack(spacing: 20) {
            if completado {
                VStack(spacing: 16) {
                    Image(systemName: "star.circle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.yellow)
                    Text("¡Reto Superado!")
                        .font(.title).bold()
                    Text("Has calculado correctamente áreas y perímetros.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Errores cometidos: \(errores)")
                        .font(.footnote)
                        .foregroundColor(errores == 0 ? .green : .orange)
                    
                    Button("Jugar de nuevo") {
                        reiniciar()
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 10)
                }
                .padding()
            } else if !ejercicios.isEmpty {
                let actual = ejercicios[indice]

                HStack {
                    Text("Ejercicio \(indice + 1) de \(ejercicios.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("Errores: \(errores)")
                        .font(.caption)
                        .foregroundColor(.red)
                        .bold()
                }

                Text(actual.modo.lowercased() == "area"
                     ? "Calcula el ÁREA (base: \(actual.base), altura: \(actual.altura))"
                     : "Calcula el PERÍMETRO (base: \(actual.base), altura: \(actual.altura))")
                    .font(.headline)
                    .multilineTextAlignment(.center)

                // Representación visual proporcional
                RoundedRectangle(cornerRadius: 8)
                    .fill(actual.modo.lowercased() == "area" ? Color.green.opacity(0.25) : Color.orange.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(actual.modo.lowercased() == "area" ? Color.green : Color.orange, lineWidth: 4)
                    )
                    .frame(
                        width: CGFloat(actual.base) * 35,
                        height: CGFloat(actual.altura) * 35
                    )
                    .animation(.easeInOut, value: indice)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(actual.opciones, id: \.self) { valor in
                        Button("\(valor)") {
                            responder(valor: valor, correcta: actual.respuestaCorrecta)
                        }
                        .buttonStyle(.bordered)
                        .font(.title3).bold()
                    }
                }

                if let feedback = feedback {
                    Text(feedback)
                        .font(.footnote).bold()
                        .foregroundColor(feedback.contains("¡Correcto!") ? .green : .red)
                }
            } else if cargando {
                ProgressView("Cargando ejercicios...")
            } else {
                Text("No hay ejercicios disponibles para este nivel.")
            }
        }
        .padding()
        .navigationTitle("Nivel \(numeroNivel)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            cargarEjercicios()
        }
    }

    private func cargarEjercicios() {
        cargando = true
        APIService.shared.detalles_area_perimetro(id_nivel: idNivel) { lista, error in
            cargando = false
            if let lista = lista, !lista.isEmpty {
                self.ejercicios = lista.map {
                    EjercicioMedida(
                        base: $0.base_disponible,
                        altura: $0.altura,
                        modo: $0.modo,
                        opciones: $0.opciones_json,
                        respuestaCorrecta: $0.respuesta_correcta
                    )
                }
            } else {
                // Fallback con datos por defecto
                self.ejercicios = [
                    EjercicioMedida(base: 4, altura: 3, modo: "area", opciones: [7, 12, 14, 16], respuestaCorrecta: 12),
                    EjercicioMedida(base: 4, altura: 3, modo: "perimetro", opciones: [7, 12, 14, 16], respuestaCorrecta: 14),
                    EjercicioMedida(base: 5, altura: 2, modo: "area", opciones: [10, 14, 15, 20], respuestaCorrecta: 10)
                ]
            }
        }
    }

    private func responder(valor: Int, correcta: Int) {
        if valor == correcta {
            feedback = "¡Correcto!"
            if indice + 1 < ejercicios.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    self.indice += 1
                    self.feedback = nil
                }
            } else {
                withAnimation {
                    completado = true
                }
                let puntajeCalculado = max(20, 100 - (errores * 15))
                UserSession.shared.registrarNivelCompletado(idNivel: idNivel, idMinijuego: 3, errores: errores, puntaje: puntajeCalculado)
            }
        } else {
            errores += 1
            feedback = "Incorrecto. Recuerda la fórmula."
        }
    }

    private func reiniciar() {
        indice = 0
        errores = 0
        completado = false
        feedback = nil
    }
}
