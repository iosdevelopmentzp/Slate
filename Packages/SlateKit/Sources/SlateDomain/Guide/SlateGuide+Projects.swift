import Foundation

extension SlateGuide {
    static let projects = Topic(
        id: "projects",
        title: "Projects and tasks",
        summary: "Projects, a linked repository, task folders, the task note and its sections, the status.",
        text: """
        ## Projects

        - A project is a top-level folder for the notes, tasks and files of one code repository.
        - Projects have their own group in the sidebar, under the folders, with a box icon.
        - The "+" of the Projects header has New Project and Import Folder…. Import Folder… copies a folder from your Mac, with its notes, files and sub-folders, into a new project. A folder dropped from Finder on the Projects header does the same.
        - The menu of a top-level folder ends with Make a Project. The menu of a project ends with Make a Folder, which makes it an ordinary folder again. Its notes do not move.
        - Link Repository… (or Change Repository…) in the menu of a project links it to a repository on this Mac. Slate also keeps the address of its `origin`, so a clone in another place finds the same project.
        - A project stays at the top level. It cannot move into a folder.

        ## Tasks

        - A task is a folder in a project, with a task note of the same name. It can be directly in the project or in a sub-folder like `Features` or `Bugs`.
        - New Task, at the top of the menu of a project, opens a field under the project. Type `ABC-123 Fix login` and press Return: Slate makes the task folder and the task note, and opens both.
        - A task note has the sections Overview, Status, Key facts, Questions, Plan and Log.
        - The Plan is a checklist. The Log has one dated line per work session. It keeps the newest 20 lines; older lines move to a note `ABC-123 Log archive` in the task folder.
        - Under the title of a task note is its status menu, its ticket and its branch. A click on the ticket or the branch copies it.

        ## Status

        A task has one of five statuses. On screen and in the file:

        | On screen | In the file |
        |---|---|
        | To do | `todo` |
        | In progress | `active` |
        | In review | `review` |
        | Done | `done` |
        | Dropped | `dropped` |

        In the list of a project, task folders show their status as the colour of their icon and a short tag. They are sorted: in progress, in review, to do, done, dropped.

        ## Links in a project

        In a note of a project, a code path like `Sources/Login/LoginView.swift:42` opens the file in Xcode at that line, when Slate finds it in the linked repository. `!123` opens a merge request and a commit hash opens the commit, from the git remote. A ticket key like `ABC-123` opens with the Ticket address of Settings → General → Links.

        ## From a terminal and from agents

        - `slate project` shows the project of the current repository and its tasks. `slate project add MyApp --repo .` links a repository.
        - `slate task new "ABC-123 Fix login"`, `slate task status ABC-123 review` and `slate task log ABC-123 "Wrote the test."` work with a task.
        - An agent uses `project_context`, `start_task`, `set_task_status`, `set_plan_item` and `log_progress` through `slate mcp` (topic `agents`). The skill `slate-task` tells Claude Code how to keep the documentation of a task in Slate.
        """
    )
}
