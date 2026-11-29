//
//  UserSession.swift
//  APPGeometria
//

import Foundation
import Combine

class UserSession: ObservableObject {
    static let shared = UserSession()
    
    private let userDefaultsKey = "usuario_sesion_activa"
    
    @Published var usuarioActual: vConsultarUsuarios? {
        didSet {
            guardarSesion()
        }
    }
    
    @Published var nivelesCompletados: Set<Int> = []
    
    var estaAutenticado: Bool {
        return usuarioActual != nil
    }
    
    private init() {
        cargarSesionGuardada()
    }
    
    func iniciarSesion(usuario: vConsultarUsuarios) {
        DispatchQueue.main.async {
            self.usuarioActual = usuario
            self.cargarProgreso()
        }
    }
    
    func cerrarSesion() {
        DispatchQueue.main.async {
            self.usuarioActual = nil
            self.nivelesCompletados.removeAll()
            UserDefaults.standard.removeObject(forKey: self.userDefaultsKey)
        }
    }
    
    func registrarNivelCompletado(idNivel: Int, idMinijuego: Int, errores: Int = 0, puntaje: Int = 100) {
        guard let usuario = usuarioActual else { return }
        
        DispatchQueue.main.async {
            self.nivelesCompletados.insert(idNivel)
        }
        
        let dto = dtoGuardarProgreso(
            id_usuario: usuario.id_usuarios,
            id_nivel: idNivel,
            id_minijuego: idMinijuego,
            errores: errores,
            puntaje: puntaje
        )
        
        APIService.shared.guardarProgreso(dto: dto) { exito, error in
            if let error = error {
                print("Error al guardar progreso: \(error)")
            } else {
                print("Progreso guardado con éxito para nivel \(idNivel)")
            }
        }
    }
    
    func cargarProgreso() {
        guard let usuario = usuarioActual else { return }
        
        APIService.shared.consultarProgreso(id_usuario: usuario.id_usuarios) { niveles, error in
            if let niveles = niveles {
                DispatchQueue.main.async {
                    self.nivelesCompletados = Set(niveles)
                }
            }
        }
    }
    
    private func guardarSesion() {
        if let usuario = usuarioActual,
           let data = try? JSONEncoder().encode(usuario) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }
    
    private func cargarSesionGuardada() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let usuario = try? JSONDecoder().decode(vConsultarUsuarios.self, from: data) {
            self.usuarioActual = usuario
            self.cargarProgreso()
        }
    }
}
