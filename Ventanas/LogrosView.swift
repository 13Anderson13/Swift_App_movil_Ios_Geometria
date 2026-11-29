//
//  LogrosView.swift
//  APPGeometria
//

import SwiftUI

struct LogrosView: View {
    @ObservedObject private var session = UserSession.shared
    @State private var listaLogros: [vConsultarLogros] = []
    @State private var cargando: Bool = true
    @State private var errorMsg: String? = nil
    
    var logrosDesbloqueadosCount: Int {
        listaLogros.filter { $0.desbloqueado == true }.count
    }
    
    var porcentajeProgreso: Double {
        guard !listaLogros.isEmpty else { return 0.0 }
        return Double(logrosDesbloqueadosCount) / Double(listaLogros.count)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Header de Progreso General
                VStack(spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tus Logros Geométricos")
                                .font(.title3).bold()
                            Text("\(logrosDesbloqueadosCount) de \(listaLogros.count) desbloqueados")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.2), lineWidth: 6)
                                .frame(width: 50, height: 50)
                            Circle()
                                .trim(from: 0, to: CGFloat(porcentajeProgreso))
                                .stroke(
                                    LinearGradient(colors: [.orange, .yellow], startPoint: .top, endPoint: .bottom),
                                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .frame(width: 50, height: 50)
                            Text("\(Int(porcentajeProgreso * 100))%")
                                .font(.caption2)
                                .bold()
                        }
                    }
                    
                    ProgressView(value: porcentajeProgreso)
                        .tint(.orange)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
                .padding(.horizontal)
                
                // Lista de Logros
                if cargando {
                    Spacer()
                    ProgressView("Cargando logros...")
                    Spacer()
                } else if let errorMsg = errorMsg, listaLogros.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text("No se pudieron cargar los logros")
                            .font(.headline)
                        Text(errorMsg)
                            .font(.caption)
                            .foregroundColor(.red)
                        Button("Reintentar") {
                            cargarLogros()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(listaLogros) { logro in
                                itemLogro(logro: logro)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Logros")
            .navigationBarTitleDisplayMode(.inline)
            .background(
                Image("fondo2")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.12)
            )
            .onAppear {
                cargarLogros()
            }
        }
    }
    
    @ViewBuilder
    private func itemLogro(logro: vConsultarLogros) -> some View {
        let isUnlocked = logro.desbloqueado == true
        
        HStack(spacing: 16) {
            // Icono
            ZStack {
                Circle()
                    .fill(
                        isUnlocked
                        ? LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [.gray.opacity(0.4), .gray.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 52, height: 52)
                
                Image(systemName: isUnlocked ? (logro.icono.isEmpty ? "trophy.fill" : logro.icono) : "lock.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
            }
            
            // Descripción
            VStack(alignment: .leading, spacing: 4) {
                Text(logro.nombre_logro)
                    .font(.headline)
                    .foregroundColor(isUnlocked ? .primary : .secondary)
                
                Text(logro.descripcion_logro)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let fecha = logro.fecha_desbloqueo, isUnlocked {
                    Text("Desbloqueado: \(fecha)")
                        .font(.caption2)
                        .foregroundColor(.green)
                }
            }
            
            Spacer()
            
            // Badge
            if isUnlocked {
                Image(systemName: "checkmark.seal.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            } else {
                Text("Bloqueado")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isUnlocked ? Color.yellow.opacity(0.4) : Color.gray.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
    
    private func cargarLogros() {
        cargando = true
        errorMsg = nil
        let idUsuario = session.usuarioActual?.id_usuarios
        
        APIService.shared.consultarLogros(id_usuario: idUsuario) { logros, error in
            cargando = false
            if let logros = logros, !logros.isEmpty {
                self.listaLogros = logros
            } else {
                if let error = error {
                    self.errorMsg = error
                }
                // Fallback visual informativo
                self.listaLogros = [
                    vConsultarLogros(id_logro: 1, nombre_logro: "INICIO DE SESIÓN", descripcion_logro: "Inicia sesión en la plataforma", icono: "person.fill.checkmark", desbloqueado: session.estaAutenticado, fecha_desbloqueo: nil),
                    vConsultarLogros(id_logro: 2, nombre_logro: "PRIMER PASO", descripcion_logro: "Supera tu primer reto geométrico", icono: "star.fill", desbloqueado: !session.nivelesCompletados.isEmpty, fecha_desbloqueo: nil),
                    vConsultarLogros(id_logro: 3, nombre_logro: "MAESTRO DE SOMBRAS", descripcion_logro: "Completa el nivel de Relacionar Figuras", icono: "heart.fill", desbloqueado: session.nivelesCompletados.contains(1), fecha_desbloqueo: nil),
                    vConsultarLogros(id_logro: 4, nombre_logro: "CAZADOR DE ÁNGULOS", descripcion_logro: "Identifica ángulos agudos, rectos y obtusos", icono: "triangle.fill", desbloqueado: false, fecha_desbloqueo: nil),
                    vConsultarLogros(id_logro: 5, nombre_logro: "EXPERTO EN ÁREAS", descripcion_logro: "Calcula con precisión áreas y perímetros", icono: "square.fill", desbloqueado: false, fecha_desbloqueo: nil),
                    vConsultarLogros(id_logro: 6, nombre_logro: "GENIO GEOMÉTRICO", descripcion_logro: "Supera todas las preguntas del Clasificador", icono: "circle.hexagongrid.fill", desbloqueado: false, fecha_desbloqueo: nil)
                ]
            }
        }
    }
}

#Preview {
    LogrosView()
}
