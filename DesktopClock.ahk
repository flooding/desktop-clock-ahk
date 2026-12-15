; ============================================================
; 桌面悬浮小时钟 / Desktop Clock
; 运行：双击本文件（需已安装 AutoHotkey）
; 操作：拖动窗口移动；鼠标滚轮调字号；右键菜单调字号/透明度/秒数/日期/置顶
; 配置：同目录 config.ini（首次运行自动生成）
; 说明：放在 .workbuddy 数据目录，避免被缓存清理误删
; ============================================================
#NoEnv
#SingleInstance Force
#Persistent
SetBatchLines, -1

Global ConfigFile := A_ScriptDir "\config.ini"
Global AppTitle    := "桌面时钟"
Global MenuReady   := 0

IniRead, FontSize,    %ConfigFile%, Settings, FontSize, 40
IniRead, Opacity,     %ConfigFile%, Settings, Opacity, 210
IniRead, ShowSeconds, %ConfigFile%, Settings, ShowSeconds, 1
IniRead, ShowDate,    %ConfigFile%, Settings, ShowDate, 1
IniRead, TopMost,     %ConfigFile%, Settings, TopMost, 1
IniRead, PosX,        %ConfigFile%, Settings, PosX,
IniRead, PosY,        %ConfigFile%, Settings, PosY,

if (FontSize < 20)
    FontSize := 40
if (Opacity < 80 || Opacity > 255)
    Opacity := 210
if (PosX = "" || PosY = "" || PosX = "ERROR" || PosY = "ERROR")
{
    PosX := A_ScreenWidth - 230
    PosY := 40
}

OnMessage(0x201, "WM_LBUTTONDOWN")
OnMessage(0x205, "WM_RBUTTONUP")
OnMessage(0x20A, "WM_MOUSEWHEEL")
OnMessage(0x232, "WM_EXITSIZEMOVE")

Gosub, BuildGUI
SetTimer, UpdateClock, 500
Gosub, UpdateClock
Gosub, SaveConfig
return

; ---------------- 界面 ----------------
BuildGUI:
    if (hGui != "")
    {
        WinGetPos, curX, curY, , , ahk_id %hGui%
        if (curX != "" && curX != "ERROR")
        {
            PosX := curX
            PosY := curY
        }
    }
    ; 先算好日期文本再 Add，AutoSize 才能算出正确宽度
    DateStr := FormatDate()
    Gui, Destroy
    Gui, +HwndhGui +LastFound -Caption +ToolWindow +E0x80000
    Gui, Color, 1F2024
    Gui, Font, s%FontSize% bold cFFFFFF, Segoe UI
    Gui, Add, Text, x18 y10 +HwndhTime BackgroundTrans vTimeText, 00:00:00
    if (ShowDate)
    {
        DateSize := Round(FontSize * 0.26)
        if (DateSize < 10)
            DateSize := 10
        if (DateSize > 30)
            DateSize := 30
        Gui, Font, s%DateSize% norm cB8BCC4, Microsoft YaHei
        Gui, Add, Text, x20 y+2 +HwndhDate BackgroundTrans vDateText, %DateStr%
    }
    else
        hDate := 0
    Gui, Show, x%PosX% y%PosY% AutoSize, %AppTitle%
    WinSet, Transparent, %Opacity%, ahk_id %hGui%
    if (TopMost)
        WinSet, AlwaysOnTop, On, ahk_id %hGui%
    else
        WinSet, AlwaysOnTop, Off, ahk_id %hGui%
    WinGetPos, , , w, h, ahk_id %hGui%
    if (w > 0 && h > 0)
        WinSet, Region, 0-0 W%w% H%h% R12-12, ahk_id %hGui%
return

FormatDate()
{
    FormatTime, d, , yyyy年M月d日
    WeekNames := ["星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"]
    d .= "  " WeekNames[A_WDay]
    return d
}

UpdateClock:
    TimeStr := A_Hour ":" A_Min
    if (ShowSeconds)
        TimeStr .= ":" A_Sec
    GuiControl, , TimeText, %TimeStr%
    if (ShowDate)
    {
        DateStr := FormatDate()
        GuiControl, , DateText, %DateStr%
    }
return

Rebuild:
    Gosub, BuildGUI
    Gosub, UpdateClock
    Gosub, SaveConfig
return

; ---------------- 鼠标交互 ----------------
WM_LBUTTONDOWN(wParam, lParam, msg, hwnd)
{
    global
    if (hwnd = hGui || hwnd = hTime || hwnd = hDate)
        PostMessage, 0xA1, 2, , , ahk_id %hGui%
}

WM_RBUTTONUP(wParam, lParam, msg, hwnd)
{
    global
    if (hwnd != hGui && hwnd != hTime && hwnd != hDate)
        return
    BuildMenu()
    Menu, ClockMenu, Show
}

WM_MOUSEWHEEL(wParam, lParam, msg, hwnd)
{
    global
    if (hwnd != hGui && hwnd != hTime && hwnd != hDate)
        return
    delta := (wParam >> 16) & 0xFFFF
    if (delta > 32767)
        FontSize -= 4
    else
        FontSize += 4
    if (FontSize < 20)
        FontSize := 20
    if (FontSize > 160)
        FontSize := 160
    Gosub, Rebuild
}

WM_EXITSIZEMOVE(wParam, lParam, msg, hwnd)
{
    global
    if (hwnd = hGui)
        Gosub, SaveConfig
}

; ---------------- 右键菜单 ----------------
BuildMenu()
{
    global
    ; 关键：菜单只构建一次，避免每次右键 Add 累积出大量空行
    if (MenuReady)
    {
        ; 仅刷新勾选状态
        if (ShowSeconds)
            Menu, ClockMenu, Check, 显示秒数
        else
            Menu, ClockMenu, UnCheck, 显示秒数
        if (ShowDate)
            Menu, ClockMenu, Check, 显示日期
        else
            Menu, ClockMenu, UnCheck, 显示日期
        if (TopMost)
            Menu, ClockMenu, Check, 窗口置顶
        else
            Menu, ClockMenu, UnCheck, 窗口置顶
        return
    }

    Menu, ClockMenu, Add, 字号加大  (+), Menu_FontUp
    Menu, ClockMenu, Add, 字号减小  (-), Menu_FontDown
    Menu, ClockMenu, Add, 透明度提高, Menu_OpUp
    Menu, ClockMenu, Add, 透明度降低, Menu_OpDown
    Menu, ClockMenu, Add
    Menu, ClockMenu, Add, 显示秒数, Menu_Seconds
    Menu, ClockMenu, Add, 显示日期, Menu_Date
    Menu, ClockMenu, Add, 窗口置顶, Menu_TopMost
    Menu, ClockMenu, Add
    Menu, ClockMenu, Add, 重置到右上角, Menu_ResetPos
    Menu, ClockMenu, Add, 退出, Menu_Exit

    if (ShowSeconds)
        Menu, ClockMenu, Check, 显示秒数
    if (ShowDate)
        Menu, ClockMenu, Check, 显示日期
    if (TopMost)
        Menu, ClockMenu, Check, 窗口置顶

    MenuReady := 1
}

Menu_FontUp:
    FontSize += 4
    if (FontSize > 160)
        FontSize := 160
    Gosub, Rebuild
return

Menu_FontDown:
    FontSize -= 4
    if (FontSize < 20)
        FontSize := 20
    Gosub, Rebuild
return

Menu_OpUp:
    Opacity += 15
    if (Opacity > 255)
        Opacity := 255
    Gosub, Rebuild
return

Menu_OpDown:
    Opacity -= 15
    if (Opacity < 80)
        Opacity := 80
    Gosub, Rebuild
return

Menu_Seconds:
    ShowSeconds := !ShowSeconds
    Gosub, Rebuild
return

Menu_Date:
    ShowDate := !ShowDate
    Gosub, Rebuild
return

Menu_TopMost:
    TopMost := !TopMost
    Gosub, Rebuild
return

Menu_ResetPos:
    PosX := A_ScreenWidth - 230
    PosY := 40
    Gosub, Rebuild
return

Menu_Exit:
    Gosub, SaveConfig
    ExitApp
return

; ---------------- 配置保存 ----------------
SaveConfig:
    WinGetPos, px, py, , , ahk_id %hGui%
    if (px != "" && px != "ERROR")
    {
        PosX := px
        PosY := py
    }
    IniWrite, %FontSize%,    %ConfigFile%, Settings, FontSize
    IniWrite, %Opacity%,     %ConfigFile%, Settings, Opacity
    IniWrite, %ShowSeconds%, %ConfigFile%, Settings, ShowSeconds
    IniWrite, %ShowDate%,    %ConfigFile%, Settings, ShowDate
    IniWrite, %TopMost%,     %ConfigFile%, Settings, TopMost
    IniWrite, %PosX%,        %ConfigFile%, Settings, PosX
    IniWrite, %PosY%,        %ConfigFile%, Settings, PosY
return
