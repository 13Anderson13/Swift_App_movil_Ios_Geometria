//
//  Login.swift
//  APPGeometria
//
//  Created by Macbook Pro 2015 on 9/7/26.
//

import SwiftUI

struct Login: View {
    @ObservedObject private var session = UserSession.shared
    
    @State private var esRegistro = false // Toggle entre Login y Registro
    
    // Campos de Login
    @State private var email = ""
    @State private var password = ""
    
    // Campos adicionales para Registro
    @State private var nombre = ""
    @State private var apellido = ""
    @State private var telefono = ""
    
    @State private var mensajeError = ""
    @State private var mensajeExito = ""
    @State private var cargando = false
    @State private var mostrarInicio = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Logo de la aplicación
                    Image("Figura1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                        .padding(.top, 20)
                    
                    VStack(spacing: 4) {
                        Text("GeoApp")
                            .font(.largeTitle)
                            .bold()
                        Text(esRegistro ? "Crea tu cuenta para guardar tu progreso" : "Aprende geometría jugando")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    // Selector Login / Registro
                    Picker("Modo", selection: $esRegistro) {
                        Text("Iniciar Sesión").tag(false)
                        Text("Registrarse").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // Campos del formulario
                    VStack(alignment: .leading, spacing: 12) {
                        if esRegistro {
                            Group {
                                Text("Nombre")
                                    .font(.caption).bold()
                                TextField("Tu nombre", text: $nombre)
                                
                                Text("Apellido")
                                    .font(.caption).bold()
                                TextField("Tu apellido", text: $apellido)
                                
                                Text("Teléfono")
                                    .font(.caption).bold()
                                TextField("Tu teléfono", text: $telefono)
                                    .keyboardType(.phonePad)
                            }
                            .textFieldStyle(.roundedBorder)
                        }

                        Group {
                            Text(esRegistro ? "Usuario / Login" : "Correo o Usuario")
                                .font(.caption).bold()
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.secondary)
                                TextField(esRegistro ? "Ej. bruce_geo" : "Usuario o correo", text: $email)
                                    .autocapitalization(.none)
                            }
                            
                            Text("Contraseña")
                                .font(.caption).bold()
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(.secondary)
                                SecureField("Contraseña", text: $password)
                            }
                        }
                        .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal)

                    // Botón de acción principal
                    Button(action: {
                        if esRegistro {
                            ejecutarRegistro()
                        } else {
                            ejecutarLogin()
                        }
                    }) {
                        if cargando {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        } else {
                            Text(esRegistro ? "Crear Cuenta" : "Iniciar Sesión")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(10)
                                .shadow(color: .blue.opacity(0.3), radius: 6, x: 0, y: 3)
                        }
                    }
                    .padding(.horizontal)
                    .disabled(cargando)

                    // Mensajes de error o éxito
                    if !mensajeError.isEmpty {
                        Text(mensajeError)
                            .foregroundColor(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    if !mensajeExito.isEmpty {
                        Text(mensajeExito)
                            .foregroundColor(.green)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    // Navegación a VentanaInicio si está autenticado
                    NavigationLink(destination: VentanaInicio(), isActive: $mostrarInicio) {
                        EmptyView()
                    }
                    .hidden()
                }
                .padding(.bottom, 30)
            }
            .background(
                Image("fondo1")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.18)
            )
        }
    }

    private func ejecutarLogin() {
        guard !email.isEmpty, !password.isEmpty else {
            mensajeError = "Completa todos los campos"
            return
        }
        cargando = true
        mensajeError = ""
        mensajeExito = ""

        let dto = dtoValidarUsuario(login: email.trimmingCharacters(in: .whitespaces), password: password)

        APIService.shared.validarUsuario(dto: dto) { usuario, error in
            DispatchQueue.main.async {
                cargando = false
                if let usuario = usuario {
                    self.session.iniciarSesion(usuario: usuario)
                    // Auto-desbloquear logro de inicio de sesión
                    APIService.shared.desbloquearLogro(id_usuario: usuario.id_usuarios, id_logro: 1) { _, _ in }
                    self.mostrarInicio = true
                } else if let error = error {
                    self.mensajeError = error
                }
            }
        }
    }

    private func ejecutarRegistro() {
        guard !email.isEmpty, !password.isEmpty, !nombre.isEmpty else {
            mensajeError = "Completa el nombre, usuario y contraseña"
            return
        }
        cargando = true
        mensajeError = ""
        mensajeExito = ""

        let dto = dtoInsertarUsuario(
            login: email.trimmingCharacters(in: .whitespaces),
            password: password,
            nombre: nombre.trimmingCharacters(in: .whitespaces),
            apellido: apellido.trimmingCharacters(in: .whitespaces),
            email: email.contains("@") ? email : "\(email)@geoapp.com",
            telefono: telefono
        )

        APIService.shared.registrarUsuario(dto: dto) { exito, error in
            DispatchQueue.main.async {
                cargando = false
                if exito {
                    self.mensajeExito = "¡Cuenta creada con éxito! Ahora inicia sesión."
                    self.esRegistro = false
                } else {
                    self.mensajeError = error ?? "Error al registrar usuario"
                }
            }
        }
    }
}

#Preview {
    Login()
}
