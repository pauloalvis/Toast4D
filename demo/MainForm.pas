unit MainForm;

{
  Toast4D Demo — Formulário principal
  Demonstra todas as funcionalidades da biblioteca Toast4D.
}

interface

uses
  System.SysUtils,
  System.Classes,
  Winapi.Windows,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  Toast4D,
  Toast4D.Types;

type
  TFormMain = class(TForm)
  private
    Panel1        : TPanel;
    LabelTitle    : TLabel;
    LabelSub      : TLabel;

    // Grupo: Tipos
    GrpTypes      : TGroupBox;
    BtnSuccess    : TButton;
    BtnError      : TButton;
    BtnWarning    : TButton;
    BtnInfo       : TButton;

    // Grupo: Posições
    GrpPositions  : TGroupBox;
    BtnTopRight   : TButton;
    BtnTopLeft    : TButton;
    BtnTopCenter  : TButton;
    BtnBottomRight: TButton;
    BtnBottomLeft : TButton;
    BtnBottomCenter: TButton;

    // Grupo: Funcionalidades
    GrpFeatures   : TGroupBox;
    BtnProgress   : TButton;
    BtnNoClose    : TButton;
    BtnLong       : TButton;
    BtnMulti      : TButton;
    BtnNoAutoDismiss: TButton;
    BtnDismissAll : TButton;

    procedure CreateControls;
    procedure ApplyTheme;

    procedure BtnSuccessClick(Sender: TObject);
    procedure BtnErrorClick(Sender: TObject);
    procedure BtnWarningClick(Sender: TObject);
    procedure BtnInfoClick(Sender: TObject);
    procedure BtnPositionClick(Sender: TObject);
    procedure BtnProgressClick(Sender: TObject);
    procedure BtnNoCloseClick(Sender: TObject);
    procedure BtnLongClick(Sender: TObject);
    procedure BtnMultiClick(Sender: TObject);
    procedure BtnNoAutoDismissClick(Sender: TObject);
    procedure BtnDismissAllClick(Sender: TObject);

    function MakeButton(AParent: TWinControl; const ACaption, AHint: string;
                        AColor: TColor; AOnClick: TNotifyEvent): TButton;
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

constructor TFormMain.Create(AOwner: TComponent);
begin
  inherited;
  CreateControls;
  ApplyTheme;

  // Posição padrão global
  TToast.DefaultPosition  := tpTopRight;
  TToast.DefaultDuration  := 4000;
  TToast.ShowProgressBar  := True;
  TToast.ShowCloseButton  := True;
  TToast.ClickToDismiss   := True;
end;

procedure TFormMain.ApplyTheme;
begin
  Color := $001F1F1F;  // Fundo escuro
end;

function TFormMain.MakeButton(AParent: TWinControl; const ACaption, AHint: string;
                               AColor: TColor; AOnClick: TNotifyEvent): TButton;
begin
  Result              := TButton.Create(Self);
  Result.Parent       := AParent;
  Result.Caption      := ACaption;
  Result.Hint         := AHint;
  Result.ShowHint     := True;
  Result.Height       := 36;
  Result.Width        := 148;
  Result.OnClick      := AOnClick;
  Result.Font.Name    := 'Segoe UI';
  Result.Font.Size    := 9;
end;

procedure TFormMain.CreateControls;
const
  GRP_W  = 330;
  GRP_H1 = 120;
  GRP_H2 = 110;
  GRP_H3 = 180;
  COL1   = 20;
  COL2   = 370;
begin

  // ── Header ────────────────────────────────────────────────────────────────
  Panel1             := TPanel.Create(Self);
  Panel1.Parent      := Self;
  Panel1.Align       := alTop;
  Panel1.Height      := 80;
  Panel1.BevelOuter  := bvNone;
  Panel1.Color       := $00442D2D;

  LabelTitle := TLabel.Create(Self);
  LabelTitle.Parent   := Panel1;
  LabelTitle.Caption  := '🍞 Toast4D Demo';
  LabelTitle.Font.Name  := 'Segoe UI';
  LabelTitle.Font.Size  := 18;
  LabelTitle.Font.Style := [fsBold];
  LabelTitle.Font.Color := clWhite;
  LabelTitle.Left := 24;
  LabelTitle.Top  := 14;

  LabelSub := TLabel.Create(Self);
  LabelSub.Parent   := Panel1;
  LabelSub.Caption  := 'Biblioteca de Notificações Toast para Delphi VCL';
  LabelSub.Font.Name  := 'Segoe UI';
  LabelSub.Font.Size  := 9;
  LabelSub.Font.Color := $00CCAAAA;
  LabelSub.Left := 26;
  LabelSub.Top  := 50;

  ClientWidth  := 720;
  ClientHeight := 450;

  // ── Grupo: Tipos ──────────────────────────────────────────────────────────
  GrpTypes := TGroupBox.Create(Self);
  GrpTypes.Parent  := Self;
  GrpTypes.Caption := ' Tipos de Toast ';
  GrpTypes.Left    := COL1;
  GrpTypes.Top     := 100;
  GrpTypes.Width   := GRP_W;
  GrpTypes.Height  := GRP_H1;
  GrpTypes.Font.Color := clWhite;

  BtnSuccess := MakeButton(GrpTypes, '✓  Success', 'Toast de sucesso', 0, BtnSuccessClick);
  BtnSuccess.Left := 10; BtnSuccess.Top := 28;

  BtnError := MakeButton(GrpTypes, '✕  Error', 'Toast de erro', 0, BtnErrorClick);
  BtnError.Left := 168; BtnError.Top := 28;

  BtnWarning := MakeButton(GrpTypes, '⚠  Warning', 'Toast de aviso', 0, BtnWarningClick);
  BtnWarning.Left := 10; BtnWarning.Top := 72;

  BtnInfo := MakeButton(GrpTypes, 'ℹ  Info', 'Toast informativo', 0, BtnInfoClick);
  BtnInfo.Left := 168; BtnInfo.Top := 72;

  // ── Grupo: Posições ───────────────────────────────────────────────────────
  GrpPositions := TGroupBox.Create(Self);
  GrpPositions.Parent  := Self;
  GrpPositions.Caption := ' Posições ';
  GrpPositions.Left    := COL1;
  GrpPositions.Top     := 232;
  GrpPositions.Width   := GRP_W;
  GrpPositions.Height  := 154;
  GrpPositions.Font.Color := clWhite;

  BtnTopLeft   := MakeButton(GrpPositions, '↖ Top Left',    'Toast no canto superior esquerdo', 0, BtnPositionClick);
  BtnTopLeft.Left := 10; BtnTopLeft.Top := 28; BtnTopLeft.Tag := Ord(tpTopLeft);

  BtnTopRight  := MakeButton(GrpPositions, '↗ Top Right',   'Toast no canto superior direito', 0, BtnPositionClick);
  BtnTopRight.Left := 168; BtnTopRight.Top := 28; BtnTopRight.Tag := Ord(tpTopRight);

  BtnTopCenter := MakeButton(GrpPositions, '↑ Top Center',  'Toast no centro superior', 0, BtnPositionClick);
  BtnTopCenter.Left := 10; BtnTopCenter.Top := 72; BtnTopCenter.Tag := Ord(tpTopCenter);

  BtnBottomLeft := MakeButton(GrpPositions, '↙ Bottom Left',  'Toast no canto inferior esquerdo', 0, BtnPositionClick);
  BtnBottomLeft.Left := 168; BtnBottomLeft.Top := 72; BtnBottomLeft.Tag := Ord(tpBottomLeft);

  BtnBottomRight := MakeButton(GrpPositions, '↘ Bottom Right', 'Toast no canto inferior direito', 0, BtnPositionClick);
  BtnBottomRight.Left := 10; BtnBottomRight.Top := 116; BtnBottomRight.Tag := Ord(tpBottomRight);

  BtnBottomCenter := MakeButton(GrpPositions, '↓ Bottom Center', 'Toast no centro inferior', 0, BtnPositionClick);
  BtnBottomCenter.Left := 168; BtnBottomCenter.Top := 116; BtnBottomCenter.Tag := Ord(tpBottomCenter);

  // ── Grupo: Funcionalidades ────────────────────────────────────────────────
  GrpFeatures := TGroupBox.Create(Self);
  GrpFeatures.Parent  := Self;
  GrpFeatures.Caption := ' Funcionalidades ';
  GrpFeatures.Left    := COL2;
  GrpFeatures.Top     := 100;
  GrpFeatures.Width   := GRP_W;
  GrpFeatures.Height  := 286;
  GrpFeatures.Font.Color := clWhite;

  BtnProgress := MakeButton(GrpFeatures, '⏳ Duração Longa', 'Toast com 6 segundos', 0, BtnProgressClick);
  BtnProgress.Left := 10; BtnProgress.Top := 28;

  BtnNoClose := MakeButton(GrpFeatures, '× Sem Fechar', 'Toast sem botão fechar', 0, BtnNoCloseClick);
  BtnNoClose.Left := 168; BtnNoClose.Top := 28;

  BtnLong := MakeButton(GrpFeatures, '⏱ 8 Segundos', 'Toast com 8 segundos de duração', 0, BtnLongClick);
  BtnLong.Left := 10; BtnLong.Top := 72;

  BtnMulti := MakeButton(GrpFeatures, '⊞ Multi (4x)', 'Exibe 4 toasts simultâneos', 0, BtnMultiClick);
  BtnMulti.Left := 168; BtnMulti.Top := 72;

  BtnNoAutoDismiss := MakeButton(GrpFeatures, '∞ Sem Auto-Fechar', 'Toast que não fecha automaticamente', 0, BtnNoAutoDismissClick);
  BtnNoAutoDismiss.Left := 10; BtnNoAutoDismiss.Top := 116;

  BtnDismissAll := MakeButton(GrpFeatures, '✖ Fechar Todos', 'Fecha todos os toasts abertos', 0, BtnDismissAllClick);
  BtnDismissAll.Left := 168; BtnDismissAll.Top := 116;
end;

// ── Tipos ─────────────────────────────────────────────────────────────────────

procedure TFormMain.BtnSuccessClick(Sender: TObject);
begin
  TToast.Success('Operação concluída!', 'O registro foi salvo com sucesso.');
end;

procedure TFormMain.BtnErrorClick(Sender: TObject);
begin
  TToast.Error('Erro inesperado!', 'Falha ao conectar ao servidor de banco de dados.');
end;

procedure TFormMain.BtnWarningClick(Sender: TObject);
begin
  TToast.Warning('Atenção!', 'Sua sessão expirará em 5 minutos.');
end;

procedure TFormMain.BtnInfoClick(Sender: TObject);
begin
  TToast.Info('Dica do sistema', 'Pressione F5 para sincronizar os dados.');
end;

// ── Posições ──────────────────────────────────────────────────────────────────

procedure TFormMain.BtnPositionClick(Sender: TObject);
var
  Opts : TToastOptions;
  Pos  : TToastPosition;
  PosName : string;
const
  Names : array[TToastPosition] of string = (
    'Top Right', 'Top Left', 'Bottom Right',
    'Bottom Left', 'Top Center', 'Bottom Center'
  );
begin
  Pos     := TToastPosition((Sender as TButton).Tag);
  PosName := Names[Pos];

  Opts             := TToastOptions.Default;
  Opts.Title       := 'Posição: ' + PosName;
  Opts.Message     := 'Toast exibido em ' + PosName;
  Opts.ToastType   := ttInfo;
  Opts.Position    := Pos;
  TToast.Show(Opts);
end;

// ── Funcionalidades ───────────────────────────────────────────────────────────

procedure TFormMain.BtnProgressClick(Sender: TObject);
var
  Opts : TToastOptions;
begin
  Opts           := TToastOptions.Default;
  Opts.Title     := 'Duração Longa (6s)';
  Opts.Message   := 'Este toast ficará visível por 6 segundos.';
  Opts.ToastType := ttInfo;
  Opts.Duration  := 6000;
  TToast.Show(Opts);
end;

procedure TFormMain.BtnNoCloseClick(Sender: TObject);
var
  Opts : TToastOptions;
begin
  Opts                 := TToastOptions.Default;
  Opts.Title           := 'Sem Botão Fechar';
  Opts.Message         := 'Clique no toast para fechar.';
  Opts.ToastType       := ttWarning;
  Opts.ShowCloseButton := False;
  Opts.ClickToDismiss  := True;
  TToast.Show(Opts);
end;

procedure TFormMain.BtnLongClick(Sender: TObject);
var
  Opts : TToastOptions;
begin
  Opts           := TToastOptions.Default;
  Opts.Title     := 'Duração de 8 Segundos';
  Opts.Message   := 'Este toast ficará visível por 8 segundos.';
  Opts.ToastType := ttInfo;
  Opts.Duration  := 8000;
  TToast.Show(Opts);
end;

procedure TFormMain.BtnMultiClick(Sender: TObject);
begin
  TToast.Success('Upload completo!', 'arquivo_relatorio.pdf enviado.');
  TToast.Info('Sincronizando...', '3 registros pendentes.');
  TToast.Warning('Backup pendente', 'Último backup há 7 dias.');
  TToast.Error('Token expirado', 'Faça login novamente.');
end;

procedure TFormMain.BtnNoAutoDismissClick(Sender: TObject);
var
  Opts : TToastOptions;
begin
  Opts           := TToastOptions.Default;
  Opts.Title     := 'Sem Auto-Fechar';
  Opts.Message   := 'Este toast fica até você fechar.';
  Opts.ToastType := ttError;
  Opts.Duration  := 0;  // 0 = não fecha automaticamente
  TToast.Show(Opts);
end;

procedure TFormMain.BtnDismissAllClick(Sender: TObject);
begin
  TToast.DismissAll;
end;

end.
