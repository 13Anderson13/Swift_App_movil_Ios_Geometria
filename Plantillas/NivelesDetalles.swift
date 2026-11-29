//
//  NivelesDetalles.swift
//  APPGeometria
//
//  Created by Anderson on 10/18/26.
//

import SwiftUI

struct NivelesDetalles : View {
    var niveles : vNiveles?
    @ObservedObject private var session = UserSession.shared
    
    var estaCompletado: Bool {
        guard let id = niveles?.id_nivel else { return false }
        return session.nivelesCompletados.contains(id) || (niveles?.estado == true)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        estaCompletado
                        ? LinearGradient(
                            colors: [Color.green, Color.teal],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient(
                            colors: [
                                Color(red: 0.98, green: 0.2, blue: 0.45),
                                Color(red: 0.95, green: 0.35, blue: 0.15),
                                Color(red: 0.99, green: 0.6, blue: 0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 54, height: 54)
                
                if estaCompletado {
                    Image(systemName: "checkmark")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(String(niveles?.numero_nivel ?? 0))")
                        .font(.title3)
                        .foregroundColor(.white)
                        .bold()
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(niveles?.titulo_nivel ?? "Nivel")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack(spacing: 2) {
                    Text("Dificultad: ")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    ForEach(0..<5) { i in
                        Image(systemName: i < (niveles?.dificultad ?? 1) ? "star.fill" : "star")
                            .font(.caption)
                            .foregroundColor(i < (niveles?.dificultad ?? 1) ? .yellow : .gray.opacity(0.4))
                    }
                }
                
                HStack(spacing: 4) {
                    Text("Estado:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if estaCompletado {
                        Text("Completado")
                            .font(.caption)
                            .bold()
                            .foregroundColor(.green)
                    } else {
                        Text("Pendiente")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary.opacity(0.6))
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    NivelesDetalles(niveles: vNiveles(
        id_nivel: 1,
        numero_nivel: 1,
        id_minijuego: 1,
        titulo_nivel: "Nivel 1: Básicos",
        dificultad: 2,
        estado: true
    ))
}
