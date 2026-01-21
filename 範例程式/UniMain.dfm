object frmDrawTest: TfrmDrawTest
  Left = 192
  Top = 114
  BorderStyle = bsDialog
  Caption = #38065#31665#25511#21046
  ClientHeight = 212
  ClientWidth = 304
  Color = clBtnFace
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = #23435#20307
  Font.Style = []
  OldCreateOrder = False
  OnActivate = FormActivate
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 12
  object Label1: TLabel
    Left = 16
    Top = 16
    Width = 48
    Height = 12
    Caption = #36873#25321#31471#21475
  end
  object Label2: TLabel
    Left = 24
    Top = 68
    Width = 24
    Height = 12
    Caption = 'DSR:'
  end
  object Label3: TLabel
    Left = 24
    Top = 91
    Width = 24
    Height = 12
    Caption = 'CTS:'
  end
  object Label4: TLabel
    Left = 16
    Top = 45
    Width = 60
    Height = 12
    Caption = #38388#38548'(0.1s)'
  end
  object Label5: TLabel
    Left = 16
    Top = 113
    Width = 48
    Height = 12
    Caption = #28909#38190#35774#32622
  end
  object Label6: TLabel
    Left = 160
    Top = 91
    Width = 24
    Height = 12
    Caption = 'DCD:'
  end
  object Label7: TLabel
    Left = 160
    Top = 70
    Width = 18
    Height = 12
    Caption = 'RI:'
  end
  object ComboComPort: TComboBox
    Left = 78
    Top = 12
    Width = 65
    Height = 20
    Style = csDropDownList
    ItemHeight = 12
    TabOrder = 0
    OnDropDown = ComboComPortDropDown
  end
  object edDSR: TEdit
    Left = 78
    Top = 64
    Width = 65
    Height = 20
    TabOrder = 1
  end
  object edCTS: TEdit
    Left = 78
    Top = 87
    Width = 65
    Height = 20
    TabOrder = 2
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 193
    Width = 304
    Height = 19
    Panels = <>
    SimplePanel = True
  end
  object btTest: TButton
    Left = 193
    Top = 7
    Width = 75
    Height = 25
    Action = actOpenLoop
    TabOrder = 4
  end
  object btOpen: TButton
    Left = 193
    Top = 38
    Width = 75
    Height = 25
    Action = actOpenDrawer
    TabOrder = 5
  end
  object edGap: TEdit
    Left = 77
    Top = 41
    Width = 52
    Height = 20
    TabOrder = 6
    Text = '30'
  end
  object UpDown1: TUpDown
    Left = 129
    Top = 41
    Width = 16
    Height = 20
    Associate = edGap
    Min = 15
    Max = 1000
    Position = 30
    TabOrder = 7
  end
  object HotKey1: THotKey
    Left = 78
    Top = 110
    Width = 99
    Height = 19
    HotKey = 123
    Modifiers = []
    TabOrder = 8
  end
  object btSet: TButton
    Left = 192
    Top = 107
    Width = 75
    Height = 25
    Caption = #35774#32622
    TabOrder = 9
    OnClick = btSetClick
  end
  object chkAutoStart: TCheckBox
    Left = 60
    Top = 137
    Width = 97
    Height = 17
    Caption = #24320#26426#33258#21551#21160
    TabOrder = 10
  end
  object chkQuitMini: TCheckBox
    Left = 62
    Top = 161
    Width = 163
    Height = 17
    Caption = #20851#38381#26102#26368#23567#21270#21040#25176#30424
    Checked = True
    State = cbChecked
    TabOrder = 11
  end
  object edDCD: TEdit
    Left = 191
    Top = 87
    Width = 65
    Height = 20
    TabOrder = 12
  end
  object edRI: TEdit
    Left = 191
    Top = 66
    Width = 65
    Height = 20
    TabOrder = 13
  end
  object Timer1: TTimer
    Enabled = False
    Interval = 100
    OnTimer = Timer1Timer
    Left = 152
    Top = 3
  end
  object Comm1: TComm
    CommName = 'COM2'
    BaudRate = 9600
    ParityCheck = False
    Outx_CtsFlow = False
    Outx_DsrFlow = False
    DtrControl = DtrEnable
    DsrSensitivity = False
    TxContinueOnXoff = True
    Outx_XonXoffFlow = False
    Inx_XonXoffFlow = True
    ReplaceWhenParityError = False
    IgnoreNullChar = False
    RtsControl = RtsEnable
    XonLimit = 500
    XoffLimit = 500
    ByteSize = _8
    Parity = None
    StopBits = _1
    XonChar = #17
    XoffChar = #19
    ReplacedChar = #0
    ReadIntervalTimeout = 100
    ReadTotalTimeoutMultiplier = 0
    ReadTotalTimeoutConstant = 0
    WriteTotalTimeoutMultiplier = 0
    WriteTotalTimeoutConstant = 0
    Left = 152
    Top = 35
  end
  object PopupMenu1: TPopupMenu
    AutoHotkeys = maManual
    Left = 200
    Top = 144
    object N1: TMenuItem
      Action = actOpenLoop
    end
    object N2: TMenuItem
      Action = actOpenDrawer
    end
    object N3: TMenuItem
      Caption = '-'
    end
    object N5: TMenuItem
      Action = actShow
    end
    object N6: TMenuItem
      Caption = '-'
    end
    object N4: TMenuItem
      Action = actExit
    end
  end
  object ActionList1: TActionList
    Left = 232
    Top = 144
    object actOpenLoop: TAction
      Caption = #24490#29615#24320#38065#31665
      OnExecute = btTestClick
      OnUpdate = actOpenLoopUpdate
    end
    object actOpenDrawer: TAction
      Caption = #24320#38065#31665
      OnExecute = btOpenClick
      OnUpdate = actOpenDrawerUpdate
    end
    object actExit: TAction
      Caption = #36864#20986
      OnExecute = actExitExecute
    end
    object actShow: TAction
      Caption = #25171#24320
      OnExecute = actShowExecute
    end
  end
  object Timer2: TTimer
    Enabled = False
    Interval = 200
    OnTimer = Timer2Timer
    Left = 264
    Top = 144
  end
end
