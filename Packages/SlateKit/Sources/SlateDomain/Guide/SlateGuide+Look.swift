import Foundation

extension SlateGuide {
    static let look = Topic(
        id: "look",
        title: "Folder colours and icons",
        summary: "The eight colours and the 16 icons, that only top-level folders have them, and where they are kept.",
        text: """
        A top-level folder has a colour and an icon. The sidebar shows the icon in the colour, and the path of a note starts with it.

        ## Colours

        Right-click a folder and choose Colour: eight dots. The colours are:

        - `red`
        - `orange`
        - `yellow`
        - `green`
        - `teal`
        - `blue` (the default)
        - `purple`
        - `pink`

        ## Icons

        Right-click a folder and choose Icon. There are 16 icons. Each has a name and a symbol:

        | Name | Symbol |
        |---|---|
        | Folder | `folder.fill` (the default) |
        | Star | `star.fill` |
        | Heart | `heart.fill` |
        | Idea | `lightbulb.fill` |
        | Book | `book.fill` |
        | Work | `briefcase.fill` |
        | Home | `house.fill` |
        | Shopping | `cart.fill` |
        | Travel | `airplane` |
        | School | `graduationcap.fill` |
        | Nature | `leaf.fill` |
        | Music | `music.note` |
        | Photos | `camera.fill` |
        | Gifts | `gift.fill` |
        | Tools | `hammer.fill` |
        | People | `person.2.fill` |

        The Drafts folder of a new notes folder starts with a pencil icon (`square.and.pencil`). A project shows a box (`shippingbox.fill`).

        From a terminal: `slate folder color Work green` and `slate folder icon Work Star` (or `star.fill`). An agent uses the tool `set_folder_look`.

        ## Only top-level folders

        - Sub-folders have no colour and no icon of their own. They show an outline folder icon in the colour of their top-level folder.
        - A top-level folder that moves into another folder loses its colour and its icon.

        ## Where they are kept

        The colour, the icon and the order of the top-level folders are in `.slate/spaces.json` in the notes folder, under the keys `color` and `icon` (topic `format`). A folder that is missing there is blue, with the folder icon, at the end of the list. When this file changes on disk, a running Slate reads it again.
        """
    )
}
