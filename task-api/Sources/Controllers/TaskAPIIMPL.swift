//
//  TaskAPIIMPL.swift
//  task-api
//
//  Created by Egor Tsopin on 14.08.2025.
//


import OpenAPIRuntime
import OpenAPIVapor
import Vapor
import Fluent

struct TaskAPIImpl: APIProtocol {
    let db: Database
    
    func createTask(_ input: Operations.CreateTask.Input) async throws -> Operations.CreateTask.Output {
        guard case .json(let newTask) = input.body else { throw Abort(.badRequest) }
        
        let task = Task(
            title: newTask.title,
            description: newTask.description,
            completed: newTask.completed ?? false
        )
        
        try await task.save(on: db)
        
        let response = Components.Schemas.Task(
            id: task.id!.uuidString,
            title: task.title,
            description: task.description,
            completed: task.completed,
            createdAt: task.createdAt!,
            updatedAt: task.updatedAt!
        )
        
        return .created(.init(body: .json(response)))
    }
    
    func listTasks(_ input: Operations.ListTasks.Input) async throws -> Operations.ListTasks.Output {
        let tasks = try await Task.query(on: db).all()
        let response = tasks.map {
            Components.Schemas.Task(
                id: $0.id!.uuidString,
                title: $0.title,
                description: $0.description,
                completed: $0.completed,
                createdAt: $0.createdAt!,
                updatedAt: $0.updatedAt!
            )
        }
        return .ok(.init(body: .json(response)))
    }
    
    func getTask(_ input: Operations.GetTask.Input) async throws -> Operations.GetTask.Output {
        guard let id = UUID(uuidString: input.path.taskId) else { throw Abort(.badRequest) }
        guard let task = try await Task.find(id, on: db) else { throw Abort(.notFound) }
        
        let response = Components.Schemas.Task(
            id: task.id!.uuidString,
            title: task.title,
            description: task.description,
            completed: task.completed,
            createdAt: task.createdAt!,
            updatedAt: task.updatedAt!
        )
        
        return .ok(.init(body: .json(response)))
    }
    
    func updateTask(_ input: Operations.UpdateTask.Input) async throws -> Operations.UpdateTask.Output {
        guard let id = UUID(uuidString: input.path.taskId) else { throw Abort(.badRequest) }
        guard case .json(let update) = input.body else { throw Abort(.badRequest) }
        guard let task = try await Task.find(id, on: db) else { throw Abort(.notFound) }
        
        task.title = update.title ?? task.title
        task.description = update.description ?? task.description
        if let completed = update.completed { task.completed = completed }
        
        try await task.save(on: db)
        
        let response = Components.Schemas.Task(
            id: task.id!.uuidString,
            title: task.title,
            description: task.description,
            completed: task.completed,
            createdAt: task.createdAt!,
            updatedAt: task.updatedAt!
        )
        
        return .ok(.init(body: .json(response)))
    }
    
    func deleteTask(_ input: Operations.DeleteTask.Input) async throws -> Operations.DeleteTask.Output {
        guard let id = UUID(uuidString: input.path.taskId) else { throw Abort(.badRequest) }
        guard let task = try await Task.find(id, on: db) else { throw Abort(.notFound) }
        
        try await task.delete(on: db)
        return .noContent(.init())
    }
}
