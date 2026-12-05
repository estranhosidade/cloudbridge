ShouldUploadClipboardOnPaste() {
    global longTextThreshold

    ; Images are always eligible in special targets.
    if (IsClipboardImage())
        return true

    ; Explorer file-copy clipboard: only intercept supported text/code files.
    if (DllCall("IsClipboardFormatAvailable", "UInt", 15))
    {
        paths := GetClipboardFilePaths()
        return AreSupportedTextFiles(paths)
    }

    ; Plain text: only auto-upload when it exceeds the threshold.
    ; Short text now requires Win+V or Alt+V.
    clipboardText := Clipboard
    if (clipboardText = "")
        return false

    return StrLen(clipboardText) > longTextThreshold
}