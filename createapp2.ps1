param (
    [string]$name = "testname",        # exe 名称
    [string]$windowname = "默认窗体",   # 窗体标题（标题栏显示 & MessageBox 标题）
    [string]$classname = "MyCustomClass" # Win32 窗口类名
)

Write-Output "创建文件 $name.exe"

Add-Type -TypeDefinition @"
using System;
using System.Windows.Forms;

public class MyForm : Form {
    private string customClassName;

    public MyForm(string title, string className) {
        this.Text = title;  // 窗体标题
        this.customClassName = className;
        this.Width = 400;
        this.Height = 300;
    }

    // 重写窗口类名
    protected override CreateParams CreateParams {
        get {
            CreateParams cp = base.CreateParams;
            if (!string.IsNullOrEmpty(customClassName)) {
                cp.ClassName = customClassName;
            }
            return cp;
        }
    }
}

public static class MyApp {
    [STAThread]
    public static void Main() {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);

        // 先弹一个提示框（标题和窗体一致）
        MessageBox.Show("$name", "$windowname");

        // 再显示主窗体
        Application.Run(new MyForm("$windowname", "$classname"));
    }
}
"@ -ReferencedAssemblies System.Windows.Forms -OutputAssembly "$name.exe" -OutputType WindowsApplication
