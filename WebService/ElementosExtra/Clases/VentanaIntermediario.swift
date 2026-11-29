//
//  VentanaIntermediario.swift
//  APPGeometria
//
//  Created by Anderson on 9/20/26.
//
//
//  VentanaIntermediario.swift
//  APPGeometria
//
//  Created by Anderson on 9/20/26.
//

import SwiftUI

struct VentanaIntermediario {
    @ViewBuilder
    static func obtenerVentana(_ nombre: String?,IdMinijuego: Int) -> some View {
        
        switch nombre {
            
        case "VentanaDefault":
            VentanaDefault()
            
        case "VentanaMatchShadow" :
            VentanaMatchShadow(IdMinijuego: IdMinijuego)
            
        case "VentanaCazalados" :
            VentanaCazalados(IdMinijuego: IdMinijuego)
            
        case "VentanaAreaAngulo" :
            VentanaAreaAngulo(IdMinijuego: IdMinijuego)
        
        case "VentanaTrianguloAngulos" :
            VentanaTrianguloAngulos(IdMinijuego: IdMinijuego)
            
        default:
            VentanaDefault()
        }
    }
}
