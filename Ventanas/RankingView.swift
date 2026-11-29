//
//  RankingView.swift
//  APPGeometria
//

import SwiftUI

struct RankingView: View {
    @ObservedObject private var session = UserSession.shared
    @State private var ranking: [vUsuarioRanking] = []
    @State private var cargando: Bool = true
    @State private var errorMsg: String? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Encabezado descriptivo
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Tabla de Clasificación")
                            .font(.title3).bold()
                        Text("Orden de usuarios según niveles superados y puntaje")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chart.bar.xaxis")
                        .font(.title)
                        .foregroundColor(.blue)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(14)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal)

                if cargando {
                    Spacer()
                    ProgressView("Cargando clasificación de usuarios...")
                    Spacer()
                } else if let errorMsg = errorMsg, ranking.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "wifi.slash")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text("No se pudo cargar el ranking")
                            .font(.headline)
                        Text(errorMsg)
                            .font(.caption)
                            .foregroundColor(.red)
                        Button("Reintentar") {
                            cargarRanking()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    Spacer()
                } else {
                    List {
                        ForEach(ranking) { usuario in
                            filaUsuario(usuario: usuario)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        cargarRanking()
                    }
                }
            }
            .navigationTitle("Ranking")
            .navigationBarTitleDisplayMode(.inline)
            .background(
                Image("fondo1")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.12)
            )
            .onAppear {
                cargarRanking()
            }
        }
    }

    @ViewBuilder
    private func filaUsuario(usuario: vUsuarioRanking) -> some View {
        let esUsuarioActual = session.usuarioActual?.id_usuarios == usuario.id_usuarios

        HStack(spacing: 14) {
            // Posición con medalla
            ZStack {
                Circle()
                    .fill(colorParaPosicion(usuario.posicion))
                    .frame(width: 42, height: 42)

                if usuario.posicion == 1 {
                    Text("🥇")
                        .font(.title3)
                } else if usuario.posicion == 2 {
                    Text("🥈")
                        .font(.title3)
                } else if usuario.posicion == 3 {
                    Text("🥉")
                        .font(.title3)
                } else {
                    Text("\(usuario.posicion)")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
            }

            // Datos del usuario
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(usuario.nombre_completo.isEmpty ? usuario.login : usuario.nombre_completo)
                        .font(.headline)
                        .foregroundColor(.primary)
                    if esUsuarioActual {
                        Text("(Tú)")
                            .font(.caption2)
                            .bold()
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .foregroundColor(.blue)
                            .cornerRadius(6)
                    }
                }

                Text("@\(usuario.login)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Niveles y Puntos
            VStack(alignment: .trailing, spacing: 3) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.yellow)
                    Text("\(usuario.puntos) pts")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.primary)
                }

                Text("\(usuario.niveles_completados) niveles")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(esUsuarioActual ? Color.blue : Color.gray.opacity(0.2), lineWidth: esUsuarioActual ? 2 : 1)
        )
        .shadow(color: Color.black.opacity(esUsuarioActual ? 0.08 : 0.03), radius: 4, x: 0, y: 2)
    }

    private func colorParaPosicion(_ posicion: Int) -> Color {
        switch posicion {
        case 1:
            return Color.yellow.opacity(0.3)
        case 2:
            return Color.gray.opacity(0.25)
        case 3:
            return Color.orange.opacity(0.25)
        default:
            return Color(.systemGray6)
        }
    }

    private func cargarRanking() {
        cargando = true
        errorMsg = nil
        APIService.shared.consultarRanking { list, error in
            cargando = false
            if let list = list, !list.isEmpty {
                self.ranking = list
            } else {
                if let error = error {
                    self.errorMsg = error
                }
                // Fallback con el usuario actual si no hay lista
                if let user = session.usuarioActual {
                    self.ranking = [
                        vUsuarioRanking(
                            posicion: 1,
                            id_usuarios: user.id_usuarios,
                            login: user.login,
                            nombre_completo: "\(user.nombre) \(user.apellido)".trimmingCharacters(in: .whitespaces),
                            niveles_completados: session.nivelesCompletados.count,
                            puntos: session.nivelesCompletados.count * 100
                        )
                    ]
                }
            }
        }
    }
}

#Preview {
    RankingView()
}
