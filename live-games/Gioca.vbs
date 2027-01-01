' Doppio clic per giocare. Non apre nessuna finestra nera.
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)
If sh.Run("cmd /c node -v", 0, True) <> 0 Then
  MsgBox "Serve Node.js: scaricalo da nodejs.org (versione LTS), installalo e riprova.", 48, "Giochi Live"
  WScript.Quit
End If
sh.CurrentDirectory = here
sh.Run "node """ & here & "\bridge\launcher.js""", 0, False
