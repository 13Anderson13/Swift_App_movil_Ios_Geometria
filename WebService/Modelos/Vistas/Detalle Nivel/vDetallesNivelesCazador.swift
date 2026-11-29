//
//  vDetallesNivelesCazador.swift
//  APPGeometria
//
//  Created by Anderson on 11/23/26.
//
import Foundation

nonisolated struct vDetallesNivelesCazador : Decodable, Sendable, Identifiable {
    var id : Int {id_detalle}
    let id_detalle : Int
    let id_nivel : Int
    let orden : Int
    let grados : Double
    let mostrar_grados : Bool
    let tipo_esperado : String
}
