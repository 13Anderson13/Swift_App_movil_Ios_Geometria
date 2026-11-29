//
//  dtoGuardarProgreso.swift
//  APPGeometria
//

import Foundation

struct dtoGuardarProgreso: Encodable {
    let id_usuario: Int
    let id_nivel: Int
    let id_minijuego: Int
    let errores: Int
    let puntaje: Int
}
