program DrawTest;

uses
  Forms,
  UniMain in 'UniMain.pas' {frmDrawTest};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfrmDrawTest, frmDrawTest);
  Application.Run;
end.
