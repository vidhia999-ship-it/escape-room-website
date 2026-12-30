STRANGER THINGS PHYSICS ESCAPE ROOM — NETLIFY UPDATE

WHAT'S INCLUDED
- index.html: your existing game, updated with an admin question editor.
- netlify/functions/room-data.mjs: shared question/settings API using Netlify Blobs.
- netlify.toml and package.json: Netlify build configuration and dependency.

IMPORTANT: The public website link alone does not let someone publish changes to your Netlify account. These files must be deployed to the Netlify site connected to your GitHub repository.

DEPLOY STEPS
1. Download/extract this project folder.
2. Put index.html, netlify.toml, package.json, and the netlify folder in the ROOT of the GitHub repository that deploys shiny-platypus-82c9b4.netlify.app. Replace the old index.html.
3. Commit/push the files to GitHub. Netlify should start a deploy automatically.
4. In Netlify, open Site configuration (or Project configuration) > Environment variables.
5. Add ADMIN_PASSWORD with a strong passphrase of at least 10 characters. Do not put this value in index.html or share it in chat.
6. Trigger a new deploy after adding the environment variable.
7. Open the site, click ADMIN, and enter the passphrase. Use QUESTION MANAGER to edit the question, accepted answers (separate with |), hint, and success message. Click PUBLISH QUESTIONS FOR EVERYONE.

NOTES
- Questions and meeting URL are stored centrally in Netlify Blobs and are shared by visitors.
- The first deployment uses the 10 built-in questions already in index.html until an admin publishes edits. The function returns built-in questions when no shared set exists; the client keeps its built-in set in that case.
- Participant registrations are still browser-local in this version; they are not shared across devices.
- The new passcode change is stored in Netlify Blobs. ADMIN_PASSWORD remains the initial/reset passcode if no changed passcode has been saved.
- If the repository uses a non-root publish directory, adjust the Netlify publish setting so it points to the folder containing index.html.
