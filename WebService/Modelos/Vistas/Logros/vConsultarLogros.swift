//
//  vConsultarLogros.swift
//  APPGeometria
//

import Foundation

nonisolated struct vConsultarLogros: Decodable, Sendable, Identifiable {
    var id: Int { id_logro }
    let id_logro: Int
    let nombre_logro: String
    let descripcion_logro: String
    let icono: String
    let desbloqueado: Bool?
    let fecha_desbloqueo: String?
}
