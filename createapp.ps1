param (
    [string]$name = "testname", # 应用程序名称
    [string]$windowname, # 窗体名称
    [string]$classname # classname
)

Write-Output "创建文件$name.exe"
Add-Type -TypeDefinition @"
using System;
using System.Windows.Forms;

public class MyApp {
    [STAThread]
    public static void Main() {
        MessageBox.Show("$name", "$name");
    }
}
"@ -ReferencedAssemblies System.Windows.Forms -OutputAssembly "$name.exe" -OutputType WindowsApplication
