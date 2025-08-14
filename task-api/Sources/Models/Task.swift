//
//  Task.swift
//  task-api
//
//  Created by Egor Tsopin on 14.08.2025.
//
import Vapor
import Fluent


final class Task: Model, Content, @unchecked Sendable {
    static let schema = "tasks"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "title")
    var title: String
    
    @Field(key: "description")
    var description: String?
    
    @Field(key: "completed")
    var completed: Bool
    
    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?
    
    @Timestamp(key: "updated_at", on: .update)
    var updatedAt: Date?
    
    init() {}
    
    init(id: UUID? = nil, title: String, description: String? = nil, completed: Bool = false) {
        self.id = id
        self.title = title
        self.description = description
        self.completed = completed
    }
}
