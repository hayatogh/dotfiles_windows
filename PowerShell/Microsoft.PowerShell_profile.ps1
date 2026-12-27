Set-PSReadlineKeyHandler Ctrl+b BackwardChar
Set-PSReadlineKeyHandler Ctrl+f ForwardChar
Set-PSReadlineKeyHandler Alt+b BackwardWord
Set-PSReadlineKeyHandler Alt+f ForwardWord
Set-PSReadlineKeyHandler Ctrl+a BeginningOfLine
Set-PSReadlineKeyHandler Ctrl+e EndOfLine
Set-PSReadlineKeyHandler Ctrl+u BackwardDeleteLine
Set-PSReadlineKeyHandler Ctrl+k ForwardDeleteLine
Set-PSReadlineKeyHandler Ctrl+d ViAcceptLineOrExit
Set-PSReadlineKeyHandler Ctrl+n HistorySearchForward
Set-PSReadlineKeyHandler Ctrl+p HistorySearchBackward
Set-PSReadLineKeyHandler Ctrl+Alt+w UnixWordRubout
Set-PSReadlineKeyHandler Tab MenuComplete
function _regex_rubout {
  param($re)
  $line = $null
  $cursor = $null
  [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
  [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $cursor, ($line.SubString(0, $cursor) -replace $re, ''))
}
Set-PSReadlineKeyHandler Alt+/ { _regex_rubout('[^/\\ ]*(/|\\)? *$') }

function prompt {
  $(if ($null -ne $PSDebugContext) { '[DBG]: ' }) + "$env:USERNAME@$env:COMPUTERNAME $PWD" + $(if ($NestedPromptLevel -ge 1) { '>>' }) + '> '
}

function ll { Get-ChildItem -Force @args }
function su { Start-Process -Verb RunAs wt }
function which {
  param ([switch]$a)
  $params = @{}
  if ($a) {
    $params = @{ All = $true }
  }
  Get-Command @params @args | % {
    $_ | Format-Table Name, CommandType, Definition -AutoSize -Wrap | Out-String -Width 512
  }
}
function open {
  param ([Parameter(ValueFromRemainingArguments)][string[]]$a)
  if ($a) { Invoke-Item $a } else { Invoke-Item . }
}
$alias:e = 'open'

if ([Environment]::IsPrivilegedProcess) {
  function register_ahk {
    $name     = "ahk"
    $action   = New-ScheduledTaskAction -Execute "`"C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe`"" -Argument ("`"" + [Environment]::GetFolderPath("MyDocuments") + "\base.ahk`"")
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopOnIdleEnd -ExecutionTimeLimit 0 -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)
    $trigger  = New-ScheduledTaskTrigger -AtLogon -User "$env:COMPUTERNAME\$env:USERNAME"

    Unregister-ScheduledTask -TaskName $name -Confirm:$false -ErrorAction SilentlyContinue
    Register-ScheduledTask -TaskName $name -Action $action -Settings $settings -Trigger $trigger -RunLevel Highest
  }

  function fontlink {
    New-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\FontLink\SystemLink\" -Name Consolas -Value 'HGRGM.TTC,HGRGM' -PropertyType MultiString -Force
  }
  function fontlink1 {
    New-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\FontLink\SystemLink\" -Name Consolas -Value 'BIZ-UDGOTHICR.TTC,BIZ UDGothic R' -PropertyType MultiString -Force
  }
}

$env:PSExecutionPolicyPreference = 'Bypass'
& {
  $local_profile = [Environment]::GetFolderPath('MyDocuments') + '\PowerShell\local_profile.psm1'
  if ([IO.File]::Exists($local_profile)) {
    Import-Module $local_profile
  }
}
