cask "pbs-mackup" do
  version "0.8.1"
  sha256 "00d9c710748a9734a645d77a564873d950d7385d1e2c0ec0ae13812da616c319"

  url "https://github.com/0x23me/pbs-mackup/releases/download/v#{version}/PBSMackup-#{version}.zip"
  name "PBS Mackup"
  desc "Home folder backups to a Proxmox Backup Server"
  homepage "https://github.com/0x23me/pbs-mackup"

  # The app updates itself, so "brew upgrade" leaves it alone unless asked with --greedy.
  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "PBSMackup.app"

  uninstall launchctl: [
              "me.0x23.pbs-mackup.helper",
              "me.0x23.pbs-mackup.manual",
              "me.0x23.pbs-mackup.restore",
              "me.0x23.pbs-mackup.scheduled",
            ],
            quit:      "me.0x23.pbs-mackup"

  # The restore daemon cleans up its authorization right, state and staging folder after a
  # restore; script and delete cover an uninstall mid-restore. The /Users staging folder holds
  # only restored data. Kept on purpose: <home>.before-restore (the user's original files) and
  # the Keychain (holds the encryption key).
  zap script: {
        executable:   "/usr/bin/security",
        args:         ["authorizationdb", "remove", "me.0x23.pbs-mackup.restore-home"],
        must_succeed: false,
        sudo:         true,
      },
      delete: [
        "/Library/Application Support/me.0x23.pbs-mackup",
        "/Users/.pbs-mackup-restore-*",
      ],
      trash:  [
        "~/Library/Application Support/pbs-mackup",
        "~/Library/Caches/me.0x23.pbs-mackup",
        "~/Library/Caches/pbs-mackup",
        "~/Library/Group Containers/33C888LZ98.me.0x23.pbs-mackup",
        "~/Library/HTTPStorages/me.0x23.pbs-mackup",
        "~/Library/Preferences/me.0x23.pbs-mackup.plist",
      ]

  caveats <<~EOS
    Switch on Full Disk Access for PBS Mackup in System Settings.
  EOS
end
