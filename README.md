# simple-mpv-protocol

A lightweight, zero-dependency Windows URL protocol handler (`simple-mpv-protocol://`) for launching local `mpv` directly from web apps like **Seanime**, **Jellyfin**, or any browser link.

Uses a dedicated `simple-mpv-protocol://` scheme, accepts raw URLs (`simple-mpv-protocol://https://...`).

## Features
- **Plug-and-Play Installer:** Automatically detects the folder path—no manual `.reg` editing required.
- **No Admin Required:** Registers under `HKEY_CURRENT_USER` cleanly.
- **Browser Colon Fix:** Automatically repairs `simple-mpv-protocol://http//...` to `http://...` before passing to `mpv`.
- **Configurable:** Set your `mpv.exe` path and optional startup flags in `config.toml`.

## Installation

1. **Download / Clone** this repository to a permanent folder on your PC (e.g., `C:\Tools\simple-mpv-protocol\`).
   > **Note:** If you move the folder later, simply double-click **`install.bat`** again to update the path in Windows registry.
2. **Configure `config.toml`:**
   Open `config.toml` and set the path to your `mpv.exe` (use double backslashes `\\` or forward slashes `/`), plus an optional URL `whitelist`:
   ```toml
   mpv = "C:\\Path\\To\\mpv.exe"
   # Optional extra mpv flags:
   # args = "--force-window=immediate"

   # Optional URL whitelist (prefix match).
   # If non-empty, ONLY URLs starting with these entries will be opened.
   # Leave empty [] or commented out to allow all URLs.
   whitelist = [
       "[http://192.168.18.5:43211](http://192.168.18.5:43211)",
       "[https://test-streams.mux.dev](https://test-streams.mux.dev)"
   ]
   ```
3. **Register the Protocol:**
   Double-click **`install.bat`**. You should see `[SUCCESS] simple-mpv-protocol:// registered!`.

## Testing

1. Press **`Win + R`** on your keyboard.
2. Paste the following test URL and press **Enter**:
   ```text
   simple-mpv-protocol://https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8
   ```
3. `mpv` should launch and begin playing the test stream (as long as `https://test-streams.mux.dev` is in your `whitelist` or `whitelist` is empty).

*(To test in a browser, paste the same link into your address bar, check **"Always allow"**, and click **Open**.)*

## Usage example with Seanime

1. Open Seanime and go to **Settings > Media Player** (or **Playback**).
2. Enable **External Player Link**.
3. Set the URL template to:
   ```text
   simple-mpv-protocol://{url}
   ```
4. Optionally, Add your Seanime server URL (e.g., `http://192.168.18.5:43211`) to `whitelist` in `config.toml`.
5. Click **Save**. Clicking play on any episode will now launch your local `mpv` player directly.

## Uninstall

Double-click **`uninstall.bat`** to remove the `simple-mpv-protocol://` scheme from the Windows Registry, then delete the folder.

## Disclaimer & Security Notice

- **Use at Your Own Risk:** This software is provided "as is", without warranty of any kind. The author is not responsible for any system issues, misconfigurations, or unintended behavior resulting from its use.
- **Use the Whitelist:** Registering a custom URL protocol allows websites in your browser to trigger `mpv` on your machine. Configure `whitelist` in `config.toml` with your trusted server URLs so unauthorized websites cannot pass arbitrary network streams or local file paths to `mpv`.
- **Execution Policy:** The registry command runs PowerShell with `-ExecutionPolicy Bypass` strictly for `mpv-protocol.ps1` so Windows allows the local script to execute without requiring system-wide policy changes. Keep your installation folder in a standard user-owned directory where untrusted third-party scripts cannot modify `mpv-protocol.ps1` or `config.toml`.