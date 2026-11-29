//
//  vUsuarioRanking.swift
//  APPGeometria
//

import Foundation

nonisolated struct vUsuarioRanking: Decodable, Sendable, Identifiable {
    var id: Int { id_usuarios }
    let posicion: Int
    let id_usuarios: Int
    let login: String
    let nombre_completo: String
    let niveles_completados: Int
    let puntos: Int
}
