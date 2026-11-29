//
//  dtoInsertarUsuario.swift
//  APPGeometria
//

import Foundation

struct dtoInsertarUsuario: Encodable {
    let login: String
    let password: String
    let nombre: String
    let apellido: String
    let email: String
    let telefono: String
}
