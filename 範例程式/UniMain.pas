unit UniMain;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, SPComm, ComCtrls, Menus, ShellAPI, ActnList;

  const
  WM_TRAYNOTIFY=2000;

type
  TfrmDrawTest = class(TForm)
    Label1: TLabel;
    ComboComPort: TComboBox;
    Label2: TLabel;
    Label3: TLabel;
    edDSR: TEdit;
    edCTS: TEdit;
    Timer1: TTimer;
    Comm1: TComm;
    StatusBar1: TStatusBar;
    btTest: TButton;
    btOpen: TButton;
    Label4: TLabel;
    edGap: TEdit;
    UpDown1: TUpDown;
    Label5: TLabel;
    HotKey1: THotKey;
    btSet: TButton;
    PopupMenu1: TPopupMenu;
    ActionList1: TActionList;
    actOpenLoop: TAction;
    actOpenDrawer: TAction;
    N1: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    actExit: TAction;
    N4: TMenuItem;
    actShow: TAction;
    N5: TMenuItem;
    N6: TMenuItem;
    chkAutoStart: TCheckBox;
    chkQuitMini: TCheckBox;
    Timer2: TTimer;
    Label6: TLabel;
    edDCD: TEdit;
    Label7: TLabel;
    edRI: TEdit;
    procedure ComboComPortDropDown(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure btTestClick(Sender: TObject);
    procedure btOpenClick(Sender: TObject);
    procedure btSetClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure actOpenDrawerUpdate(Sender: TObject);
    procedure actExitExecute(Sender: TObject);
    procedure actShowExecute(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormActivate(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure actOpenLoopUpdate(Sender: TObject);
  private
    { Private declarations }
    Mutex:THandle;
  public
    { Public declarations }
    PopupMenu2: TPopupMenu;
    bMini,bInMini: Boolean;
    ComReadyCount: Cardinal;
    OpenCount: Integer;
    ExePath: string;
    procedure Prompt(const str: string);
    procedure WMHotKey(var Message: TWMChar); message WM_HOTKEY;
    function SetHotKey(const HotKey: TShortCut): Boolean;
    procedure wmTrayNotify(var Msg:TMessage);message WM_TRAYNOTIFY;
    procedure WMQueryEndSession (var Message: TMessage); message WM_QUERYENDSESSION;
  end;

var
  frmDrawTest: TfrmDrawTest;
  Nid:TNotifyIconData;//定义ICON结构

implementation
uses Registry, UniQueryExit;
{$R *.dfm}
{$R uac.res}

procedure TfrmDrawTest.ComboComPortDropDown(Sender: TObject);
var
  i,v: Integer;
  ComReg: TRegistry;
  ComList: TStringList;
  ComStr: string;
begin
  v := ComboComPort.ItemIndex;
  ComList := TStringList.Create;
  ComReg := TRegistry.Create;
  ComboComPort.Clear;
  with ComReg do
  begin
    RootKey := HKEY_LOCAL_MACHINE;
    OpenKey('HARDWARE\DEVICEMAP\SERIALCOMM',false);
    try
      GetValueNames(ComList);
      for i:=0 to COMList.Count-1 do
      begin
        ComStr := ReadString(ComList.Strings[i]);
        if (ComStr <> '') and (CompareText('COM',Copy(ComStr,1,3)) = 0) then
          ComboComPort.Items.Add(ComStr);
      end;
    except
    end;
  end;
  if v < 0 then
    v := ComboComPort.Items.Count - 1;
  if v < ComboComPort.Items.Count then
    ComboComPort.ItemIndex := v;
  ComReg.Free;
  ComList.Free;
end;

procedure TfrmDrawTest.Prompt(const str: string);
begin
  StatusBar1.SimpleText := str;
end;

procedure TfrmDrawTest.Timer1Timer(Sender: TObject);
var
  i: Integer;
  v: Cardinal;
  ComReg: TRegistry;
  ComList: TStringList;
  ComStr,port: string;
  MState: Cardinal;
begin
  port := ComboComPort.Text;
  if port = '' then
  begin
    edDSR.Text := '';
    edCTS.Text := '';
    edDCD.Text := '';
    ComReadyCount := 0;
    Comm1.StopComm;
    Prompt('未指定端口');
    OpenCount := 0;
    Exit;
  end;
  // 检查指定端口是否存在
  ComStr := '';
  ComReg := TRegistry.Create;
  ComList := TStringList.Create;
  with ComReg do
  begin
    RootKey := HKEY_LOCAL_MACHINE;
    OpenKey('HARDWARE\DEVICEMAP\SERIALCOMM',false);
    try
      GetValueNames(ComList);
      for i:=0 to COMList.Count-1 do
      begin
        ComStr := ReadString(ComList.Strings[i]);
        if ComStr = port then break;
      end;
    except
    end;
  end;
  ComReg.Free;
  ComList.Free;
  if ComStr <> port then
  begin
    if ComReadyCount >= 5 then
      Comm1.StopComm;
    edDSR.Text := '';
    edCTS.Text := '';
    edDCD.Text := '';
    ComReadyCount := 0;
    Prompt('串口已拔下');
    OpenCount := 0;
    Caption := '钱箱测试';
    Exit;
  end;
//  Prompt(Format('测四%d',[ComReadyCount]));
  Inc(ComReadyCount);
  if ComReadyCount = 1 then
  begin
    Prompt('串口已插入');
  end;
  if ComReadyCount = 10 then
  begin
    try
      Comm1.CommName := port;
      Comm1.StartComm;
    except
      ComReadyCount := 0;
      Prompt('无法打开串口');
    end;
  end;
  if ComReadyCount > 10 then
  begin
    MState := Comm1.GetModemState;
    if (MState and MS_DSR_ON) = 0 then
    begin
      edDSR.Text := 'OFF';
      edDSR.Font.Color := clRed;
//      Beep;
    end
    else
    begin
      edDSR.Text := 'ON';
      edDSR.Font.Color := clBlack;
    end;
    if (MState and MS_CTS_ON) = 0 then
    begin
      edCTS.Text := 'OFF';
      edCTS.Font.Color := clRed;
//      Beep;
    end
    else
    begin
      edCTS.Text := 'ON';
      edCTS.Font.Color := clBlack;
    end;
    if (MState and MS_RLSD_ON) = 0 then
    begin
      edDCD.Text := 'OFF';
      edDCD.Font.Color := clRed;
//      Beep;
    end
    else
    begin
      edDCD.Text := 'ON';
      edDCD.Font.Color := clBlack;
    end;

    if (MState and MS_RING_ON) = 0 then
    begin
      edRI.Text := 'OFF';
      edRI.Font.Color := clRed;
//      Beep;
    end
    else
    begin
      edRI.Text := 'ON';
      edRI.Font.Color := clBlack;
    end;
  end
  else
  begin
    Exit;
  end;
  v := UpDown1.Position;
  v := ComReadyCount mod v;
  if (v = 12) then
  begin
    Inc(OpenCount);
    Comm1.WriteCommData(#$1b#$70#0#$3c#$ff,5);
    Prompt(Format('开抽屉%d次',[OpenCount]));
    Caption := Format('开抽屉%d次',[OpenCount]);
  end
  else if (v > 12) and (v <= 15) then
  else
  begin
    Prompt('');
  end;
end;

procedure TfrmDrawTest.btTestClick(Sender: TObject);
begin
  if Timer1.Enabled then
  begin
    // 停止检测
    Timer1.Enabled := False;
    (Sender as TAction).Caption := '循环开抽屉';
    ComboComPort.Enabled := True;
    Comm1.StopComm;
    ComReadyCount := 0;
    edDSR.Text := '';
    edCTS.Text := '';
  end
  else
  begin
    ComReadyCount := 0;
    Timer1.Enabled := True;
    (Sender as TAction).Caption := '停止';
    ComboComPort.Enabled := False;
  end;
end;

procedure TfrmDrawTest.btOpenClick(Sender: TObject);
begin
  Comm1.CommName := ComboComPort.Text;
  try
    Comm1.StartComm;
    Sleep(100);
    Comm1.WriteCommData(#$1b#$70#0#$3c#$ff,5);
    StatusBar1.SimpleText := '开抽屉';
    Timer2.Enabled := True;
  finally
    Comm1.StopComm;
  end;
end;

procedure TfrmDrawTest.btSetClick(Sender: TObject);
var
  Reg1: TRegistry;
begin
  Reg1 := TRegistry.Create;
  Reg1.RootKey := HKEY_LOCAL_MACHINE;
  Reg1.OpenKey('SOFTWARE\MAKEN\OPENDRAWER',TRUE);
  if ComboComPort.Text <> '' then
    Reg1.WriteString('PORT',ComboComPort.Text);
  Reg1.WriteInteger('HOT KEY',Hotkey1.HotKey);
  Reg1.WriteBool('CLOST TO TRAY',chkQuitMini.Checked);
  Reg1.RootKey := HKEY_CURRENT_USER;
  Reg1.RootKey := HKEY_LOCAL_MACHINE;
  Reg1.OpenKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Run',TRUE);
  if chkAutoStart.Checked then
    Reg1.WriteString('MAKEN OPEN DRAWER',Application.ExeName + ' start')
  else
    Reg1.DeleteValue('MAKEN OPEN DRAWER');
  Reg1.Free;
  UnRegisterHotKey(handle,0);
  if SetHotKey(HotKey1.HotKey) = False then
    ShowMessage('热键设置错误')
  else
    ShowMessage('设置完成');
end;

function TfrmDrawTest.SetHotKey(const HotKey: TShortCut): Boolean;
var
  Key: Word;
  FunKey: Cardinal;
  Shift: TShiftState;
begin
  ShortCutToKey(HotKey,Key,Shift);
  FunKey :=0;
  if ssCtrl in Shift then
    FunKey := FunKey or MOD_CONTROL;
  if ssAlt in Shift then
    FunKey := FunKey or MOD_ALT;
  if ssShift in Shift then
    FunKey := FunKey or MOD_SHIFT;
  Result := RegisterHotKey(handle,0,FunKey,Key);
end;

procedure TfrmDrawTest.WMHotKey(var Message: TWMChar);
begin
//  ShowMessage('hello');
  if Timer1.Enabled = False then
    btOpenClick(nil);
end;

procedure TfrmDrawTest.FormCreate(Sender: TObject);
var
  Reg1: TRegistry;
  str: string;
  idx: Integer;
  i: Integer;
  bTrayIconOK: BOOLEAN;
begin
  Mutex:=CreateMutex(nil,True,'MAKEN DRAW TEST');
  if GetLastError = ERROR_ALREADY_EXISTS then
  begin
    ReleaseMutex(Mutex);
    ShowMessage('程序已运行');
    Halt;
  end;
  bInMini := False;
  ComboComPortDropDown(nil);
  Reg1 := TRegistry.Create;
  Reg1.RootKey := HKEY_LOCAL_MACHINE;
  Reg1.OpenKey('SOFTWARE\MAKEN\OPENDRAWER',FALSE);
  try
    str := Reg1.ReadString('PORT');
  except
    str := 'COM1';
  end;
  idx := ComboComPort.Items.IndexOf(str);
  if (idx < 0) and (str <> '') then
  begin
    ComboComPort.AddItem(str,nil);
    idx := ComboComPort.Items.Count-1;
  end;
  ComboComPort.ItemIndex := idx;
  try
    Hotkey1.HotKey := Reg1.ReadInteger('HOT KEY');
    chkQuitMini.Checked  := Reg1.ReadBool('CLOST TO TRAY');
  except
    chkQuitMini.Checked := True;
  end;
  Reg1.RootKey := HKEY_CURRENT_USER;
  Reg1.RootKey := HKEY_LOCAL_MACHINE;
  Reg1.OpenKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Run',TRUE);
  str := Reg1.ReadString('MAKEN OPEN DRAWER');
  if Pos(Application.ExeName,str) > 0 then
    chkAutoStart.Checked := True;
  Reg1.Free;
  SetHotKey(Hotkey1.HotKey);

  Nid.cbSize:=sizeof(TNotifyIconData);
  Nid.Wnd:=Handle;
  Nid.uID:=1000;
  Nid.uFlags:=NIF_MESSAGE or NIF_ICON or NIF_TIP;
  Nid.uCallbackMessage:=WM_TRAYNOTIFY;
  Nid.hIcon:=Application.Icon.Handle;
  Nid.szTip:= '钱箱控制';
  bTrayIconOK := False;
  for i:=0 to 60 do
  begin
    if Shell_NotifyIcon(NIM_ADD,@Nid) = TRUE then
    begin
      bTrayIconOK := True;
      break;
    end;
    Sleep(500);
  end;
  if bTrayIconOK = TRUE then
  begin
    if ParamCount >= 1 then
    begin
      if ParamStr(1) = 'start' then
      begin
        bMini := True;
//        bInMini := True;
//        ShowWindow(Application.Handle,SW_SHOWMINIMIZED);
//        ShowWindow(Application.Handle,SW_HIDE);
//        Application.ShowMainForm:=false;
      end;
    end;
  end;
end;

procedure TfrmDrawTest.FormDestroy(Sender: TObject);
begin
  UnRegisterHotKey(handle,0);
  Shell_NotifyIcon(NIM_DELETE,@Nid);
  ReleaseMutex(Mutex);
end;

procedure TfrmDrawTest.wmTrayNotify(var Msg:TMessage);
var
  p:TPoint;
begin
  if(Msg.lparam=WM_LBUTTONDBLCLK) then
  begin
    Application.ShowMainForm := True;
    bInMini := False;
    ShowWindow(Application.Handle,SW_SHOW);
    Application.Restore;
    Show;
  end
  else if(Msg.LParam=WM_RButtonUp) then
  begin
    GetCursorPos(P);//获得鼠标坐标
    PopupMenu1.Popup(P.X, P.Y);//在鼠标光标处显示弹出菜单
  end
  else if (Msg.LParam = WM_QUERYENDSESSION) then
  begin
    Halt;
  end
  else if (Msg.LParam = WM_QUIT) then
    Halt;
end;//自己写的wmTrayNotify函数

procedure TfrmDrawTest.actOpenDrawerUpdate(Sender: TObject);
begin
  if (ComboComPort.ItemIndex >= 0) and (Timer1.Enabled = False) then
    (Sender as TAction).Enabled := True
  else
    (Sender as TAction).Enabled := False;
end;

procedure TfrmDrawTest.actExitExecute(Sender: TObject);
begin
  Halt;
end;

procedure TfrmDrawTest.actShowExecute(Sender: TObject);
begin
  Application.ShowMainForm := True;
  ShowWindow(Application.Handle,SW_SHOW);
  Application.Restore;
  Show;
  bInMini := False;
end;

procedure TfrmDrawTest.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := True;
  if bInMini = TRUE then
  begin
    Exit;
  end;
  if chkQuitMini.Checked = True then
  begin
    ShowWindow(Application.Handle,SW_SHOWMINIMIZED);
    ShowWindow(Application.Handle,SW_HIDE);
    CanClose := False;
    bInMini := TRUE;
  end;
end;

procedure TfrmDrawTest.FormActivate(Sender: TObject);
begin
  if bMini = True then
  begin
    Timer2.Enabled := True;
//    bMini := False;
//    ShowWindow(Application.Handle,SW_SHOWMINIMIZED);
//    ShowWindow(Application.Handle,SW_HIDE);
  end;
end;

procedure TfrmDrawTest.WMQueryEndSession (var Message: TMessage);
begin
  Halt;
end;

procedure TfrmDrawTest.Timer2Timer(Sender: TObject);
begin
  if bMini = True then
  begin
    bMini := False;
//    Application.BringToFront;
    ShowWindow(Application.Handle,SW_SHOWMINIMIZED);
    ShowWindow(Application.Handle,SW_HIDE);
  end;
  StatusBar1.SimpleText := '';
  Timer2.Enabled := False;
end;

procedure TfrmDrawTest.actOpenLoopUpdate(Sender: TObject);
begin
  (Sender as TAction).Enabled := (ComboComPort.ItemIndex >= 0);
end;

end.
