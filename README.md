# 📝 ProiectTodo

A smart, AI-powered task management mobile application built with Flutter. Designed to help you organize your daily tasks efficiently with priority management, deadlines, and AI-assisted task analysis.

---

## ✨ Features

- **Task Management** — Create, edit, and delete tasks with ease
- **Priority Levels** — Assign priority tags: 🔴 High / 🟡 Medium / 🟢 Low
- **Smart Filtering** — View All, Active, or Completed tasks instantly
- **Progress Tracking** — Visual progress counter to keep you motivated
- **Deadlines** — Set due dates for your tasks using a date picker
- **AI Analysis** — AI-powered task analysis that automatically suggests priority, description, and recommendations based on your task title and existing workload
- **Clean UI** — Minimal and intuitive design for a smooth user experience

---

## 📱 Screenshots

> *App running on Pixel 6 (Android)*

The home screen displays all your tasks grouped by status, each showing the task name, description, and priority badge.

---

## 🛠️ Tech Stack

| Technology | Usage |
|---|---|
| [Flutter](https://flutter.dev/) | Cross-platform mobile framework |
| Dart | Programming language |
| Android Studio | IDE |
| Git + GitHub | Version control |

---

## 📁 Project Structure

```
lib/
├── models/
│   └── task.dart           # Task data model
├── screens/
│   ├── home_screen.dart    # Main task list screen
│   └── add_screen.dart     # Add / edit task screen
├── services/
│   └── ai_service.dart     # AI task analysis service
├── widgets/
│   └── task_card.dart      # Reusable task card widget
└── main.dart               # App entry point
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK installed ([Install Flutter](https://flutter.dev/docs/get-started/install))
- Android Studio or VS Code
- An Android or iOS device / emulator

### Installation

```bash
# Clone the repository
git clone https://github.com/Mustangul14/proiect_todo.git

# Navigate to the project folder
cd proiect_todo

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## 🤖 AI Service

The `AiService` class provides intelligent task analysis. Given a task title and the list of existing tasks, it returns:

- **Priority suggestion** — based on task context
- **Description suggestion** — auto-generated task description
- **Task recommendation** — additional tips or sub-tasks

---

## 📄 License

This project was built as part of a university project at **Facultatea de Informatică, Timișoara**.

---

*Built with ❤️ using Flutter*
