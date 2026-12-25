cask "dhito" do
  version "0.5.6"
  sha256 "99d32f043ad79622afb0ab42eebb7003c4dd48c252834d2ac9b98fa8c6184189"

  # The DMG asset name is not versioned, but the release tag in the path is, so
  # each version resolves to its own immutable URL. Do not switch this to the
  # /releases/latest/download/ alias: its contents change under a fixed URL, and
  # the sha256 above could then never match for more than one release.
  url "https://github.com/manzitwaal/ml-release/releases/download/v#{version}/dhito-production.dmg",
      verified: "github.com/manzitwaal/ml-release/"
  name "Dhito"
  desc "On-device semantic search for local documents, images, audio, and video"
  homepage "https://dhito.io/"

  livecheck do
    url :url
    strategy :github_latest
  end

  # Dhito ships a Tauri updater and updates itself in place. Declaring that here
  # stops Homebrew from treating a self-updated bundle as a corrupted install.
  auto_updates true
  # Verified against the 0.4.22 DMG: Contents/MacOS/dhito is arm64-only, as are
  # the bundled ffmpeg and ffprobe. An arm64-only binary cannot run under
  # Rosetta, so on an Intel Mac this would install cleanly and then fail to
  # launch. Fail at install time with a clear message instead.
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "dhito.app"

  # The index, models, and logs live outside the bundle and survive an ordinary
  # uninstall — deliberately, so reinstalling does not force a multi-hour
  # re-index. `brew uninstall --zap` is the way to reclaim that disk space.
  zap trash: [
    "~/Library/Application Support/com.dhito.app",
    "~/Library/Caches/com.dhito.dhito",
    "~/Library/Preferences/com.dhito.dhito.plist",
    "~/Library/Saved Application State/com.dhito.dhito.savedState",
    "~/Library/WebKit/com.dhito.dhito",
  ]

  # What lands on disk, and what goes online. Worth stating explicitly because
  # the DMG is not the whole story: the AI models are fetched on first use and
  # take more room than the app. Keep in step with dhito.io/privacy. The sed in
  # the release workflow only rewrites the version and sha256 lines above, so
  # this text survives an automated cask bump.
  caveats <<~EOS
    Dhito runs its AI on your Mac. The app takes about 1 GB. Its AI models are
    not included and download once each, the first time they are needed:
    roughly 3 to 5 GB in total. Most of that is the chat model: 1.3 GB on Macs
    with less than 16 GB of memory, 2.7 GB on the rest.

    Your files are never uploaded. Dhito goes online to check your license and
    updates, download its models, fetch daily currency rates, send an error
    report after a crash, and send feedback when you choose to. Feedback on
    unhelpful results includes your search unless you untick "Include query".
    Details: https://dhito.io/privacy/

    The first pass over a large library can take hours. Files become
    searchable as each one finishes.

    Free for 14 days with no account and no card, then $4.99 a month, or $99
    once for one Mac.
  EOS
end
