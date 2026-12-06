import Foundation

extension SlateGuide {
    static let updates = Topic(
        id: "updates",
        title: "Updates",
        summary: "The version, Check Now, Update Now, what an install does.",
        text: """
        Slate is built from its source on this Mac. It updates itself from the newest pushed version.

        ## The version

        Settings → General → Updates shows the version as a short commit, like `a1b2c3d`, and says whether Slate is up to date. `slate version` prints the version of the command.

        ## Check for updates

        - Slate checks at launch and every 5 minutes.
        - Check Now in Settings → General → Updates, or Slate → Check for Updates, checks at once.
        - A copy of Slate that was not installed with `Scripts/install.sh` does not check. Settings says so.

        ## Update Now

        - When there is an update, the bottom of the sidebar shows "Update available · 3 changes". A click shows the changes and Update Now.
        - Update Now builds the new version while you keep working. The sidebar shows the time, like "Building · 1:23".
        - At the end Slate closes for a moment, the new version replaces it in `/Applications`, and it opens again.
        - When a step fails, the old Slate keeps running. The sidebar shows "Update failed" with the end of the log and Try Again. The whole log is `~/Library/Application Support/Slate/update/update.log`.

        ## What an install does

        An update, or `Scripts/install.sh` from a checkout:

        - builds Slate and copies it to `/Applications/Slate.app`;
        - installs the `slate` command to `~/.local/bin/slate`; a running `slate mcp` starts the new version on its next call;
        - copies the skills for agents to `~/Library/Application Support/Slate/skills/` and links them into `~/.claude/skills/` and `~/.copilot/skills/` (topic `agents`). It never changes a skill folder that Slate did not make.

        Then `slate docs` describes the new version: the guide is inside the command.
        """
    )
}
