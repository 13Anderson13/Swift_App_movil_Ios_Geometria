//
//  ClasificadorView.swift
//  APPGeometria
//
//  Created by Anderson on 11/21/26.
//

import SwiftUI

struct PreguntaClasificacion: Identifiable {
    let id = UUID()
    let enunciado: String
    let icono: String
    let opciones: [String]
    let respuestaCorrecta: String
}

struct ClasificadorView: View {
    var idNivel: Int
    var numeroNivel: Int

    @State private var preguntas: [PreguntaClasificacion] = []
    @State private var indiceActual: Int = 0
    @State private var errores: Int = 0
    @State private var completado: Bool = false
    @State private var cargando: Bool = true
    @State private var feedback: String? = nil

    var body: some View {
        VStack(spacing: 20) {
            if completado {
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.green)
                    Text("¡Nivel Completado!")
                        .font(.title).bold()
                    Text("Has clasificado todas las propiedades geométricas con éxito.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Text("Errores: \(errores)")
                        .font(.footnote)
                        .foregroundColor(errores == 0 ? .green : .orange)
                    
                    Button("Volver a intentar") {
                        reiniciar()
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 10)
                }
                .padding()
            } else if !preguntas.isEmpty {
                let actual = preguntas[indiceActual]

                HStack {
                    Text("Pregunta \(indiceActual + 1) de \(preguntas.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("Errores: \(errores)")
                        .font(.caption)
                        .foregroundColor(.red)
                        .bold()
                }

                Image(systemName: actual.icono.isEmpty ? "triangle" : actual.icono)
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())

                Text(actual.enunciado)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    ForEach(actual.opciones, id: \.self) { opcion in
                        Button(action: {
                            evaluar(opcion: opcion, correcta: actual.respuestaCorrecta)
                        }) {
                            Text(opcion)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(12)
                        }
                    }
                }

                if let feedback = feedback {
                    Text(feedback)
                        .font(.footnote).bold()
                        .foregroundColor(feedback.contains("¡Correcto!") ? .green : .red)
                }
            } else if cargando {
                ProgressView("Cargando preguntas...")
            } else {
                Text("No hay preguntas disponibles.")
            }
        }
        .padding()
        .navigationTitle("Nivel \(numeroNivel)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            cargarPreguntas()
        }
    }

    private func cargarPreguntas() {
        cargando = true
        APIService.shared.detalles_clasificador(id_nivel: idNivel) { lista, error in
            cargando = false
            if let lista = lista, !lista.isEmpty {
                self.preguntas = lista.map {
                    PreguntaClasificacion(
                        enunciado: $0.enunciado,
                        icono: $0.icono,
                        opciones: $0.opciones_json,
                        respuestaCorrecta: $0.respuesta_correcta
                    )
                }
            } else {
                // Fallback por defecto
                self.preguntas = [
                    PreguntaClasificacion(
                        enunciado: "¿Cuántos lados tiene un triángulo?",
                        icono: "triangle",
                        opciones: ["3", "4", "5", "6"],
                        respuestaCorrecta: "3"
                    ),
                    PreguntaClasificacion(
                        enunciado: "¿Cuántos lados iguales tiene un cuadrado?",
                        icono: "square",
                        opciones: ["2", "3", "4", "ninguno"],
                        respuestaCorrecta: "4"
                    ),
                    PreguntaClasificacion(
                        enunciado: "¿Cuántos vértices tiene un pentágono?",
                        icono: "pentagon",
                        opciones: ["4", "5", "6", "8"],
                        respuestaCorrecta: "5"
                    )
                ]
            }
        }
    }

    private func evaluar(opcion: String, correcta: String) {
        if opcion.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == correcta.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
            feedback = "¡Correcto!"
            if indiceActual + 1 < preguntas.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    self.indiceActual += 1
                    self.feedback = nil
                }
            } else {
                withAnimation {
                    completado = true
                }
                let puntajeCalculado = max(20, 100 - (errores * 15))
                UserSession.shared.registrarNivelCompletado(idNivel: idNivel, idMinijuego: 4, errores: errores, puntaje: puntajeCalculado)
            }
        } else {
            errores += 1
            feedback = "Inténtalo de nuevo"
        }
    }

    private func reiniciar() {
        indiceActual = 0
        errores = 0
        completado = false
        feedback = nil
    }
}
