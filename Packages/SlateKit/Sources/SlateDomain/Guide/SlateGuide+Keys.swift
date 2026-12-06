import Foundation

extension SlateGuide {
    static let keys = Topic(
        id: "keys",
        title: "Keys",
        summary: "Every key of Slate, by place.",
        text: """
        The keys are written in the order of the Mac menus: `⌃` Control, `⌥` Option, `⇧` Shift, `⌘` Command.

        ## In every app

        These work also when Slate is hidden. Settings → Shortcuts changes them.

        | Keys | Action |
        |---|---|
        | `⌥⌘N` | Show the Slate window on this desktop, or hide it when it is in front |
        | `⌃⌥Space` | Quick note |
        | (none) | New note: you can set a key for it |

        ## Slate and File

        | Keys | Action |
        |---|---|
        | `⌘,` | Settings |
        | `⌘H` | Hide Slate |
        | `⌘Q` | Quit Slate |
        | `⌘N` | New note in the listed folder |
        | `⇧⌘N` | New folder |
        | `⌘W` | Close the window (it hides) |
        | `⌘M` | Minimise the window |

        ## Edit

        | Keys | Action |
        |---|---|
        | `⌘Z`, `⇧⌘Z` | Undo, Redo |
        | `⌘X`, `⌘C`, `⌘V` | Cut, Copy, Paste |
        | `⌘A` | Select All. In a table cell, twice selects every cell |
        | `⌃⇧↑`, `⌃⇧↓` | Add a caret on the line above or below |
        | `⇧⌘O` | Go to Heading… |
        | `⌥⌘←`, `⌥⌘→` | Collapse or expand the section of the caret |
        | `⌥⇧⌘←`, `⌥⇧⌘→` | Collapse or expand every section |

        ## Format

        | Keys | Action |
        |---|---|
        | `⇧⌘T` | Title |
        | `⇧⌘H` | Heading |
        | `⇧⌘J` | Subheading |
        | `⇧⌘B` | Body |
        | `⇧⌘M` | Code Block |
        | `⇧⌘L` | Checklist |
        | `⇧⌘7` | Bulleted List |
        | `⇧⌘9` | Numbered List |
        | `⌘]`, `⌘[` | Indent, Outdent a list item |
        | `⌘'` | Quote |
        | `⌘B` | Bold |
        | `⌘I` | Italic |
        | `⇧⌘X` | Strikethrough |
        | `⇧⌘E` | Highlight in yellow; again removes it |
        | `⌘K` | Link |
        | `⇧⌘I` | Image |
        | `⇧⌘A` | Attach File |
        | `⌥⌘T` | Table |
        | `⇧⌘S` | Screenshot |
        | `⌥⇧⌘S` | Simulator Screenshot |
        | `⌥⇧⌘J` | Format JSON |

        ## Note

        | Keys | Action |
        |---|---|
        | `⇧⌘P` | Pin or Unpin |
        | `⌥⌘F` | Find in Note |
        | `⌘⌫` | Move to Trash (in the list; in the text it deletes to the start of the line) |
        | `⌘G`, `⇧⌘G` | Next and previous match in the find bar |

        ## Go

        | Keys | Action |
        |---|---|
        | `⌃⌘←`, `⌃⌘→` | Back and Forward through the opened notes |
        | `⌥⌘R` | Show in Folder: the folder of the open note |
        | `⌘↑`, `⌘↓` | Previous and next note. In the text: the start and the end of the note |
        | `⌥⌘↑`, `⌥⌘↓` | Previous and next note |
        | `⇧⌘[`, `⇧⌘]` | Previous and next folder |
        | `⌘1` … `⌘9` | The first nine folders |

        ## View

        | Keys | Action |
        |---|---|
        | `⌘0` | Hide or show the folders |
        | `⌥⌘0` | Hide or show the notes list |
        | `⇧⌘0` | Full Width for the open note |

        ## Search

        | Keys | Action |
        |---|---|
        | `⌘F` | In the note text: Find in Note. Anywhere else: the search field |
        | `⌃F` | Find in Note whenever a note is open |
        | `⇧⌘F` | The search field, also from the note text |
        | `↑`, `↓`, `Return` in the search field | Walk the results and open the marked one |
        | `Esc` | Leave the search field; again, clear the search |

        ## Moving with the keys

        | Keys | Action |
        |---|---|
        | `Tab`, `⇧Tab` | Next or previous column: folders, list, title, text. In the text they indent and outdent |
        | `⌃Tab`, `⌃⇧Tab` | Next or previous column from anywhere, also from the text |
        | `↑`, `↓` in the folders | The folder above or below |
        | `→`, `←` in the folders | Open a folder; close it, or go to its parent |
        | `Return` in the folders | Move to the list |
        | `↑`, `↓` in the list | The sub-folder, note or file above or below |
        | `Return` in the list | A note or a file: move into its text. A sub-folder: show it. In the Trash: restore the note |

        ## In the text

        | Keys | Action |
        |---|---|
        | `Return` | A new paragraph or list item; on an empty item, end the list |
        | `⇧Return` | A new line in a table cell |
        | `Tab`, `⇧Tab` | Indent and outdent a list item; next and previous table cell |
        | `⌥⌘↑`, `⌥⌘↓`, `⌥⌘←`, `⌥⌘→` in a table | Move the row or the column |
        | `[[` | Link to a note |
        | `⌘`-click | Open a link |

        ## The quick note field

        | Keys | Action |
        |---|---|
        | `Return` | Save |
        | `⌘Return` | Save and open the note |
        | `⇧Return` | A new line |
        | `Esc` | Close and keep the text |
        """
    )
}
