using Godot;
using System.Diagnostics;
using System.IO;

namespace GGPrint;

public static class GG
{
    static readonly bool _isEditor = OS.HasFeature("editor");

    /// <summary>
    /// Prints the text to the output panel with a hyperlink that jumps to the call site when clicked.
    /// </summary>
    /// <remarks>
    /// The call is removed entirely from non-debug builds.
    /// </remarks>
    /// <param name="text">The text to print.</param>
    /// <param name="stackDepth">
    /// How many frames to go up the call stack to find the call site.
    /// <para>Example stack frame:</para>
    /// <code>
    /// 2: _Input            &lt;- stackDepth 2
    /// 1: |_ HandleInputs   &lt;- stackDepth 1
    /// 0:    |_ PrintInputs &lt;- stackDepth 0 (default)
    ///          |_ GG.Print
    /// </code>
    /// Inside a helper such as <c>PrintInputs</c>, pass <c>1</c> to link to its caller, <c>HandleInputs</c>.
    /// </param>
    [Conditional("DEBUG")]
    public static void Print(string text, int stackDepth = 0)
    {
        if (!_isEditor)
        {
            return;
        }

        StackFrame frame = new(stackDepth + 1, true);
        string methodName = frame.GetMethod()?.Name ?? "";
        string filePath = frame.GetFileName() ?? "";
        int line = frame.GetFileLineNumber();

        GD.PrintRich(BuildHyperlink(text, methodName, filePath, line));
    }

    static string BuildHyperlink(string text, string methodName, string filePath, int line)
    {
        string fileRes = ProjectSettings.LocalizePath(filePath);
        string fileName = Path.GetFileName(filePath);
        return $"[[url={{\"function\":\"{methodName}\",\"line\":{line},\"source\":\"{fileRes}\"}}]{fileName}:{line}[/url]]: {text}";
    }
}
