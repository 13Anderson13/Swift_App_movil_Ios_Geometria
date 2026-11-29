//
//  vPerimetrovsArea.swift
//  APPGeometria
//

import Foundation

nonisolated struct vPerimetrovsArea: Decodable, Sendable, Identifiable {
    var id: Int { id_detalle }
    let id_detalle: Int
    let id_nivel: Int
    let orden: Int
    let base_disponible: Int
    let altura: Int
    let modo: String
    let opciones_json: [Int]
    let respuesta_correcta: Int
}
