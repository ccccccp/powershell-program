param (
    [string]$name,
    [int]$age
)
 
Write-Output "你好 ，$name，你的年龄是 $age 岁。"
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, CPU
