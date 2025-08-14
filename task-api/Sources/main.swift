// The Swift Programming Language
// https://docs.swift.org/swift-book
import Vapor
import OpenAPIVapor


let app = try await Vapor.Application.make()

try await configure(app)

// Create a VaporTransport using your application.
let transport = VaporTransport(routesBuilder: app)

// Create API implementation
let taskAPI = TaskAPIImpl(db: app.db)

// Call the generated function on your implementation to add its request
// handlers to the app.
try taskAPI.registerHandlers(on: transport, serverURL: Servers.Server1.url())


// Start the app as you would normally.
try await app.execute()
