# Hex-Preview Yazi Plugin

A Yazi plugin that provides a hex view for files with fallback mechanisms and MIME type display.

## Features

-   **Priority Fallback**: Tries `hevi` -> `xxd` -> `hexdump`.
-   **MIME Type**: Displays MIME type at the top of the preview.
-   **Scrolling**: Supports vertical scrolling.

## Installation

1.  **Install via `ya pkg`**:
    ```sh
    ya pkg install epnasis/hex-preview
    ```

    Or manually copy the plugin:
    ```sh
    git clone https://github.com/epnasis/hex-preview.yazi.git ~/.config/yazi/plugins/hex-preview.yazi
    ```

2.  **Configure `yazi.toml`**:
    Add the following to your `yazi.toml` under `[plugin]`:
    
    ```toml
    [plugin]
    prepend_previewers = [
        { mime = "*", run = "hex-preview" },
    ]
    ```
    *Note: Adjust the `mime` or `name` matchers as preferred (e.g., restrict to binary files if desired).*

3.  **Dependencies**:
    Ensure at least one of the following tools is installed and in your PATH:
    -   `hevi` (Recommended)
    -   `xxd`
    -   `hexdump`
    
    And `file` command for MIME detection.

## Usage

Select a file in Yazi. The preview pane should show the hex dump.

## Credits

-   Core logic and idea adapted from [hevi.yazi](https://github.com/lihuax-me/hevi.yazi) by [lihuax-me](https://github.com/lihuax-me).
