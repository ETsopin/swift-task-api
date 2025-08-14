//
//  configure.swift
//  task-api
//
//  Created by Egor Tsopin on 14.08.2025.
//

import Vapor
import Fluent
import FluentPostgresDriver  // Changed import
import OpenAPIRuntime
import OpenAPIVapor

public func configure(_ app: Application) async throws {
    // Configure PostgreSQL database
    app.databases.use(.postgres(
        hostname: Environment.get("DATABASE_HOST") ?? "localhost",
        port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? 5432,
        username: Environment.get("DATABASE_USERNAME") ?? "postgres",
        password: Environment.get("DATABASE_PASSWORD") ?? "1234",
        database: Environment.get("DATABASE_NAME") ?? "task_api"
    ), as: .psql)

    // Create Task table migration
    app.migrations.add(CreateTask())
    
    try await app.autoMigrate()

//    // Create API implementation
//    let taskAPI = TaskAPIImpl(db: app.db)
//    
//    // Register OpenAPI routes
//    try app.register(collection: OpenAPICollection(
//        api: taskAPI,
//        docPath: "openapi",
//        webUIEnabled: true
//    ))
}
