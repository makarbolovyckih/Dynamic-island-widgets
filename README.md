# Island Hub (no Mac needed)
1. Push everything in this folder to a GitHub repo (keep `.github/` and `project.yml` at the repo root).
2. Actions tab → "Build IPA" → wait ~5 min → download the `IslandHub-ipa` artifact → unzip to get IslandHub.ipa.
3. The IPA is unsigned. Install it with Sideloadly (Windows) or AltStore/SideStore, signing with your Apple ID.
4. Open the app, allow Calendar / Music / Location, then add the controls: Control Center → + → Add a Control.
If the build fails, download the `build-log` artifact and send me the errors.
