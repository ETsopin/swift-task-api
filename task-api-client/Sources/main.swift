import OpenAPIRuntime
import OpenAPIURLSession
import Foundation

struct TaskAPIClient {
    static func main() async throws {
        // 1. Создаем клиент
        let client = Client(
            serverURL: try Servers.Server1.url(),
            transport: URLSessionTransport()
        )
        
        // 2. Создаем новую задачу
        let createResponse = try await client.createTask(.init(
            body: .json(.init(
                title: "Learn OpenAPI Client",
                description: "Create a Swift client for my API",
                completed: false
            ))
        ))
        
        let createdTask: Components.Schemas.Task
        switch createResponse {
        case .created(let response):
            createdTask = try response.body.json
            print("✅ Created task: \(createdTask.title) (ID: \(createdTask.id))")
        default:
            print("❌ Failed to create task")
            return
        }
        
        // 3. Получаем список задач
        let listResponse = try await client.listTasks()
        guard case .ok(let list) = listResponse else {
            print("❌ Failed to list tasks")
            return
        }
        
        print("\n📋 All Tasks:")
        for task in try list.body.json {
            print("- \(task.title) [\(task.completed ? "✓" : " ")]")
        }
        
        // 4. Обновляем задачу
        let updateResponse = try await client.updateTask(.init(
            path: .init(taskId: createdTask.id),
            body: .json(.init(
                title: "Updated: \(createdTask.title)",
                completed: true
            ))
        ))
        
        switch updateResponse {
        case .ok(let response):
            print("\n🔄 Updated task: \(try response.body.json.title)")
        default:
            print("\n❌ Failed to update task")
        }
        
        // 5. Удаляем задачу
        let deleteResponse = try await client.deleteTask(.init(
            path: .init(taskId: createdTask.id)
        ))
        
        if case .noContent = deleteResponse {
            print("\n🗑️ Deleted task successfully")
        } else {
            print("\n❌ Failed to delete task")
        }
    }
}


try await TaskAPIClient.main()
