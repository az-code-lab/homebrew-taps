# The Homebrew cask, kept here rather than only in the tap: it describes this
# app, so it belongs next to the app and inside the test suite's reach
# (ReleasePipelineTests holds it to the project's real bundle id, deployment
# target and product name). ./release.sh renders it into the tap on every
# release, rewriting the two lines below and nothing else — so the tap copy
# is output, and hand-edits there are overwritten.
#
# version/sha256 are placeholders. A real value never lives in this file:
# release.sh knows them only after it has built and hashed the DMG.
cask "dbclient" do
  version "0.5.9"
  sha256 "2148867b8422888cc9d5164f625372360994ef2ee554d56aeb0a534e53ea0535"

  url "https://github.com/az-code-lab/dbclient-releases/releases/download/v#{version}/DBClient.dmg"
  name "DBClient"
  desc "Database client for PostgreSQL, MySQL, MongoDB, Redis, and other engines"
  homepage "https://dbclient.net/"

  # A bare symbol is already the MINIMUM release, not an exact match — the
  # ">= :tahoe" string still parses, but `brew style` rewrites it. This is
  # LSMinimumSystemVersion 26.0 said in Homebrew's words.
  #
  # Apple Silicon only, and not by choice: the SQL Server driver links
  # Homebrew's FreeTDS, which ships arm64-only, so there is no x86_64 slice to
  # build. Without this an Intel Mac installs the app and then cannot open it.
  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "DBClient.app"

  # `dbclient abc.sqlite`, `dbclient postgresql://…` in the Terminal: the
  # script inside the app, linked into Homebrew's bin. Dropbear's SSH client
  # is a `dbclient` too; on a Mac that has that formula Homebrew keeps its
  # link, says so, and installs the app all the same.
  binary "#{appdir}/DBClient.app/Contents/Resources/dbclient"

  # Quit the running app before an upgrade replaces its bundle. Homebrew
  # reopens the apps it quit once the new version is in place, so what runs
  # after `brew upgrade` is the new version, not the old process carrying on
  # until someone quits it. A dialog that holds the quit past Homebrew's
  # ten-second wait is left alone: Homebrew warns, still replaces the files,
  # and the new version opens at the next launch.
  uninstall quit: "dev.azcode.DBClient"

  # Saved connections live in Application Support; their passwords live in the
  # keychain under "dev.azcode.dbclient.connections", which a cask cannot
  # remove — `zap` deletes files, not keychain items. The Containers path is
  # where an early sandboxed build kept its data (ConnectionStore still
  # migrates out of it).
  zap trash: [
    "~/Library/Application Support/DBClient",
    "~/Library/Caches/dev.azcode.DBClient",
    "~/Library/Containers/dev.azcode.DBClient",
    "~/Library/HTTPStorages/dev.azcode.DBClient",
    "~/Library/Preferences/dev.azcode.DBClient.plist",
    "~/Library/Saved Application State/dev.azcode.DBClient.savedState",
  ]
end
