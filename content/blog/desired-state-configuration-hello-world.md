+++
title = "Desired State Configuration - Hello world"
description = "Demonstration of Invoke-DscResource"
date = 2020-04-12

tags = ["powershell", "dsc"]

+++

## Config
This is a simple dsc config
```powershell
$Property = @{
    DestinationPath = "C:\temp\HelloWorld.txt"
    Contents        = "Hello World from DSC!"
}
```
## Testing the config
Now let's test the config and see the results.
```powershell
$result = Invoke-DscResource -Name File -Method Test -ModuleName PsDesiredStateConfiguration -Property $Property -Verbose
$result | Format-List *

> InDesiredState : False
```


## Set and verify the config
```powershell
$result = Invoke-DscResource -Name File -Method Set -ModuleName PsDesiredStateConfiguration -Property $Property -Verbose
$result | Format-List *

> RebootRequired : False
```

Now after wee have set the config let's use the Method Test again to see if it had any effect
```powershell
$result = Invoke-DscResource -Name File -Method Test -ModuleName PsDesiredStateConfiguration -Property $Property -Verbose

> InDesiredState : True
```
