program Toast4DDemo;

uses
  Vcl.Forms,
  MainForm in 'MainForm.pas' {FormMain},
  Toast4D in '..\src\Toast4D.pas',
  Toast4D.Types in '..\src\Toast4D.Types.pas',
  Toast4D.Theme in '..\src\Toast4D.Theme.pas',
  Toast4D.Animate in '..\src\Toast4D.Animate.pas',
  Toast4D.Form in '..\src\Toast4D.Form.pas',
  Toast4D.Manager in '..\src\Toast4D.Manager.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.
