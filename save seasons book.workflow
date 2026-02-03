
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE workflow PUBLIC "-//Apple//DTD WORKFLOW 1.0//EN" "file://localhost/System/Library/DTDs/AutomatorWorkflow-1.0.dtd">
<workflow version="1.0">
  <actions>
    <action identifier="com.apple.Automator.RunAppleScript" uuid="1A2B3C4D-5E6F-7081-9203-456789ABCDEF">
      <parameters>
        <string>
          on run {input, parameters}
            tell application "System Events"
              tell process "Pages"
                set frontmost to true
                delay 1
                click menu item "Print…" of menu "File" of menu bar 1
                delay 2
                keystroke "p" using command down -- Open Print Dialog
                delay 1
                click pop up button 1 of sheet 1 of window 1
                delay 1
                click menu item "Save as PDF…" of menu 1 of pop up button 1 of sheet 1 of window 1
                delay 2
                keystroke "BOOK (May 2025).pdf"
                delay 1
                keystroke return
              end tell
            end tell
            return input
          end run
        </string>
      </parameters>
    </action>
  </actions>
</workflow>
