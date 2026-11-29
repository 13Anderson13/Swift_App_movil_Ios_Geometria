//
//  vDetallesNivelesClasificador.swift
//  APPGeometria
//
//  Created by Anderson on 11/23/26.
//

import Foundation

nonisolated struct vDetallesNivelesClasificador : Decodable, Sendable,Identifiable{
    var id : Int {id_detalle}
    let id_detalle : Int
    let id_nivel : Int
    let orden : Int
    let enunciado : String
    let icono : String
    let opciones_json : Array<String>
    let respuesta_correcta : String
}
