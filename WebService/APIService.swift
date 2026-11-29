//
//  APIService.swift
//  APPGeometria
//
//  Created by Macbook Pro 2015 on 9/15/26.
//
import Foundation

class APIService {
    static let shared = APIService()
    private init() {}

    //==============================================================
    // FUNCIONES USUARIO
    //==============================================================
    
    // -- POST (Validar / Iniciar Sesión)
    func validarUsuario(dto: dtoValidarUsuario, completion: @escaping (vConsultarUsuarios?, String?) -> Void) {
        guard let url = URL(string: "\(APIConfig.baseURL)/Usuario/Logear") else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(dto)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            guard let data = data,
                  let usuario = try? JSONDecoder().decode(vConsultarUsuarios.self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Usuario o contraseña incorrectos") }
                return
            }
            DispatchQueue.main.async { completion(usuario, nil) }
        }.resume()
    }
    
    // -- POST (Registrar Usuario)
    func registrarUsuario(dto: dtoInsertarUsuario, completion: @escaping (Bool, String?) -> Void) {
        guard let url = URL(string: "\(APIConfig.baseURL)/Usuario/Insertar") else {
            completion(false, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(dto)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(false, error.localizedDescription) }
                return
            }
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                DispatchQueue.main.async { completion(true, nil) }
            } else {
                let errorMsg = data != nil ? (String(data: data!, encoding: .utf8) ?? "Error en el registro") : "Error en el registro"
                DispatchQueue.main.async { completion(false, errorMsg) }
            }
        }.resume()
    }
    
    // -- GET (Ranking / Tabla de Posiciones de Usuarios)
    func consultarRanking(completion: @escaping ([vUsuarioRanking]?, String?) -> Void) {
        guard let url = URL(string: "\(APIConfig.baseURL)/Usuario/Ranking") else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            guard let data = data,
                  let ranking = try? JSONDecoder().decode([vUsuarioRanking].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "No se pudo obtener el ranking") }
                return
            }
            DispatchQueue.main.async { completion(ranking, nil) }
        }.resume()
    }
    
    // -- POST (Guardar Progreso / Completar Nivel)
    func guardarProgreso(dto: dtoGuardarProgreso, completion: @escaping (Bool, String?) -> Void) {
        guard let url = URL(string: "\(APIConfig.baseURL)/Usuario/GuardarProgreso") else {
            completion(false, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(dto)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(false, error.localizedDescription) }
                return
            }
            DispatchQueue.main.async { completion(true, nil) }
        }.resume()
    }
    
    // -- GET (Obtener niveles completados por usuario)
    func consultarProgreso(id_usuario: Int, id_minijuego: Int = 0, completion: @escaping ([Int]?, String?) -> Void) {
        var components = URLComponents(string: "\(APIConfig.baseURL)/Usuario/Progreso")
        components?.queryItems = [
            URLQueryItem(name: "id_usuario", value: String(id_usuario)),
            URLQueryItem(name: "id_minijuego", value: String(id_minijuego))
        ]
        
        guard let url = components?.url else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            guard let data = data,
                  let niveles = try? JSONDecoder().decode([Int].self, from: data) else {
                DispatchQueue.main.async { completion([], nil) }
                return
            }
            DispatchQueue.main.async { completion(niveles, nil) }
        }.resume()
    }
    
    //==============================================================
    // FUNCIONES MINIJUEGOS (MENÚ Y NIVELES)
    //==============================================================
    
    // -- GET (Consultar el menú de minijuegos)
    func menu(completion: @escaping ([vConsultarMinijuego]?, String?) -> Void) {
        guard let url = URL(string: "\(APIConfig.baseURL)/Minijuego/Menu") else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            
            guard let data = data,
                  let minijuegos = try? JSONDecoder().decode([vConsultarMinijuego].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Error al decodificar minijuegos") }
                return
            }
            
            DispatchQueue.main.async { completion(minijuegos, nil) }
        }.resume()
    }
    
    // -- GET (Selector de niveles por minijuego)
    func niveles_match_shadow(id_minijuego: Int, completion: @escaping ([vNiveles]?, String?) -> Void) {
        var components = URLComponents(string: "\(APIConfig.baseURL)/NivelesMatchShadow/Niveles")
        components?.queryItems = [
            URLQueryItem(name: "id_minijuego", value: String(id_minijuego))
        ]
        
        guard let url = components?.url else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            
            guard let data = data,
                  let niveles = try? JSONDecoder().decode([vNiveles].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Error al decodificar niveles") }
                return
            }
            
            DispatchQueue.main.async { completion(niveles, nil) }
        }.resume()
    }
    
    //==============================================================
    // DETALLES MINIJUEGO 1: MATCH SHADOW (Emparejamiento dinámico)
    //==============================================================
    
    func detalles_niveles_match_shadow(id_nivel: Int, numero_nivel: Int, completion: @escaping ([vDetallesNivelesMatch]?, String?) -> Void) {
        var components = URLComponents(string: "\(APIConfig.baseURL)/NivelesMatchShadow/Detalles")
        components?.queryItems = [
            URLQueryItem(name: "id_nivel", value: String(id_nivel)),
            URLQueryItem(name: "numero_nivel", value: String(numero_nivel))
        ]
        
        guard let url = components?.url else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            
            guard let data = data,
                  let detalles = try? JSONDecoder().decode([vDetallesNivelesMatch].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Error al decodificar detalles de sombras") }
                return
            }
            
            DispatchQueue.main.async { completion(detalles, nil) }
        }.resume()
    }
    
    //==============================================================
    // DETALLES MINIJUEGO 2: CAZADOR DE ÁNGULOS
    //==============================================================
    
    func detalles_cazador_angulos(id_nivel: Int, orden: Int = 0, completion: @escaping ([vDetallesNivelesCazador]?, String?) -> Void) {
        var components = URLComponents(string: "\(APIConfig.baseURL)/NivelesMatchShadow/Detalles_Cazador")
        components?.queryItems = [
            URLQueryItem(name: "id_nivel", value: String(id_nivel)),
            URLQueryItem(name: "orden", value: String(orden))
        ]
        
        guard let url = components?.url else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            
            guard let data = data,
                  let detalles = try? JSONDecoder().decode([vDetallesNivelesCazador].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Error al decodificar ángulos") }
                return
            }
            
            DispatchQueue.main.async { completion(detalles, nil) }
        }.resume()
    }
    
    //==============================================================
    // DETALLES MINIJUEGO 3: PERÍMETRO VS ÁREA
    //==============================================================
    
    func detalles_area_perimetro(id_nivel: Int, orden: Int = 0, completion: @escaping ([vPerimetrovsArea]?, String?) -> Void) {
        var components = URLComponents(string: "\(APIConfig.baseURL)/NivelesMatchShadow/Detalle_AreavsPerimetro")
        components?.queryItems = [
            URLQueryItem(name: "id_nivel", value: String(id_nivel)),
            URLQueryItem(name: "orden", value: String(orden))
        ]
        
        guard let url = components?.url else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            
            guard let data = data,
                  let detalles = try? JSONDecoder().decode([vPerimetrovsArea].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Error al decodificar ejercicios de área y perímetro") }
                return
            }
            
            DispatchQueue.main.async { completion(detalles, nil) }
        }.resume()
    }
    
    //==============================================================
    // DETALLES MINIJUEGO 4: CLASIFICADOR GEOMÉTRICO
    //==============================================================
    
    func detalles_clasificador(id_nivel: Int, orden: Int = 0, completion: @escaping ([vDetallesNivelesClasificador]?, String?) -> Void) {
        var components = URLComponents(string: "\(APIConfig.baseURL)/NivelesMatchShadow/Detalle_Clasificador")
        components?.queryItems = [
            URLQueryItem(name: "id_nivel", value: String(id_nivel)),
            URLQueryItem(name: "orden", value: String(orden))
        ]
        
        guard let url = components?.url else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            
            guard let data = data,
                  let detalles = try? JSONDecoder().decode([vDetallesNivelesClasificador].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Error al decodificar clasificador") }
                return
            }
            
            DispatchQueue.main.async { completion(detalles, nil) }
        }.resume()
    }
    
    //==============================================================
    // LOGROS
    //==============================================================
    
    func consultarLogros(id_usuario: Int? = nil, completion: @escaping ([vConsultarLogros]?, String?) -> Void) {
        let endpoint = (id_usuario != nil)
            ? "\(APIConfig.baseURL)/Logros/Usuario?id_usuario=\(id_usuario!)"
            : "\(APIConfig.baseURL)/Logros/Logros"
        
        guard let url = URL(string: endpoint) else {
            completion(nil, "URL Inválida")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error.localizedDescription) }
                return
            }
            
            guard let data = data,
                  let logros = try? JSONDecoder().decode([vConsultarLogros].self, from: data) else {
                DispatchQueue.main.async { completion(nil, "Error al decodificar logros") }
                return
            }
            
            DispatchQueue.main.async { completion(logros, nil) }
        }.resume()
    }
    
    func desbloquearLogro(id_usuario: Int, id_logro: Int, completion: @escaping (Bool, String?) -> Void) {
        guard let url = URL(string: "\(APIConfig.baseURL)/Logros/Desbloquear") else {
            completion(false, "URL Inválida")
            return
        }
        
        let body: [String: Any] = ["id_usuario": id_usuario, "id_logro": id_logro]
        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(false, error.localizedDescription) }
                return
            }
            DispatchQueue.main.async { completion(true, nil) }
        }.resume()
    }
}
