+++
title = "Clean your powershell code"
description = "Remove trailing space and format your files"
date = 2021-05-25

tags = ["powershell", "ci-cd"]

+++

## Scenario
You have the following code and it looks awful. Note the trailing spaces after "hello" and the row after.
```powershell
function foo
{
"hello"     
    
    }
```

The ScriptAnalyzer don't like it.
```powershell
> Invoke-ScriptAnalyzer -Path .\test.ps1

RuleName                            Severity     ScriptName Line  Message
--------                            --------     ---------- ----  -------
PSAvoidTrailingWhitespace           Information  test.ps1   2     Line has trailing whitespace
PSAvoidTrailingWhitespace           Information  test.ps1   3     Line has trailing whitespace
```


## Solution
The following command can be used to fix this. First Set-Content removes the errors of Invoke-ScriptAnalyzer. The second Set-Content formats the code with Invoke-Formatter. This is a solution for Invoke-Formatter not being able to specifie a file.
```powershell
Get-ChildItem '*.ps*' -Recurse | ForEach-Object {
    Set-Content -Path $_.FullName -Value (Get-Content $_.FullName | Foreach {$_.TrimEnd()});
    Set-Content -Path $_.FullName -NoNewline -Value (Invoke-Formatter -ScriptDefinition (Get-Content -Raw -Path $_.FullName))
}
```

The file now looks like this
```powershell
function foo {
    "hello"

}

```
## Conclusion
This can be a part of your CI/CD pipeline to always have the same formatting standard.
