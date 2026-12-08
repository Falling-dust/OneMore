# Build the documentation website

1. Update the OneMore Wiki notebook and export it with the notebook Archive command.
2. Use a separate working folder containing the exported OneMore Wiki.zip and the top-level build assets from this docs directory.
3. Run **./build.ps1 './OneMore Wiki.zip'** in PowerShell.
4. Serve that working folder with a local HTTP server and check navigation and search.
5. Copy the final generated website into docs, review the diff, and commit it. The Pages workflow deploys changes to docs on main.

The build script needs Windows and the HTML document COM components used by the OneNote export.

## Search index

Install the [Pagefind CLI](https://pagefind.app/) and put it on PATH before building.
The script indexes the generated .htm and .html files. If Pagefind is missing,
the script warns and skips indexing; regenerate the index before publishing changed pages.
Keep only the index for the final website and validate search before publishing.
