unit Toast4D.Form;

{
  Toast4D — Form Unit
  TToastForm: o formulário flutuante sem borda que representa um toast.
  Todo o visual é desenhado via Canvas no evento OnPaint.
  Compatível com Delphi 11 Alexandria e superior (VCL).
}

interface

uses
  System.SysUtils,
  System.Classes,
  System.Math,
  Winapi.Windows,
  Winapi.Messages,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.ExtCtrls,
  Toast4D.Types,
  Toast4D.Theme,
  Toast4D.Animate;

type
  TToastDismissEvent = procedure(Sender: TObject) of object;

  /// <summary>
  /// Formulário flutuante sem borda que representa uma notificação toast.
  /// Não instancie diretamente — use TToastManager ou a facade Toast.
  /// </summary>
  TToastForm = class(TForm)
  private
    FOptions       : TToastOptions;
    FTheme         : TToastTheme;
    FAnimator      : TToastAnimator;
    FLifeTimer     : TTimer;       // Controla a duração do toast
    FPaused        : Boolean;      // Mouse sobre o toast → pausa timer
    FDismissing    : Boolean;      // Evita duplo dismiss
    FOnDismiss     : TToastDismissEvent;
    FCloseRect     : TRect;        // Área clicável do botão fechar

    procedure SetupForm;
    procedure DrawBackground;
    procedure DrawIcon;
    procedure DrawTexts;
    procedure DrawCloseButton;
    procedure RoundRect(ACanvas: TCanvas; ARect: TRect; ARadius: Integer);

    // Timers
    procedure OnLifeTimer(Sender: TObject);

    // Animação
    procedure OnSlideInComplete(Sender: TObject);
    procedure OnSlideOutComplete(Sender: TObject);

    // Mouse
    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure WMNCHitTest(var Msg: TWMNCHitTest); message WM_NCHITTEST;

  protected
    procedure Paint; override;
    procedure Click; override;

  public
    constructor CreateToast(AOwner: TComponent; const AOptions: TToastOptions); reintroduce;
    destructor  Destroy; override;

    /// <summary>
    /// Exibe o toast na posição informada com animação de entrada.
    /// </summary>
    procedure ShowAt(ALeft, ATop: Integer);

    /// <summary>
    /// Inicia a animação de saída e libera o form ao final.
    /// </summary>
    procedure Dismiss;

    property Options   : TToastOptions       read FOptions;
    property OnDismiss : TToastDismissEvent  read FOnDismiss write FOnDismiss;
  end;

implementation

uses
  System.UITypes;

{ TToastForm }

constructor TToastForm.CreateToast(AOwner: TComponent; const AOptions: TToastOptions);
begin
  inherited CreateNew(AOwner);
  FOptions    := AOptions;
  FTheme      := GetToastTheme(AOptions.ToastType);
  FDismissing := False;
  FPaused     := False;
  SetupForm;
end;

destructor TToastForm.Destroy;
begin
  if Assigned(FAnimator) then
  begin
    FAnimator.Stop;
    FreeAndNil(FAnimator);
  end;
  if Assigned(FLifeTimer) then
    FreeAndNil(FLifeTimer);
  inherited;
end;

procedure TToastForm.SetupForm;
begin
  BorderStyle    := bsNone;
  FormStyle      := fsStayOnTop;
  AlphaBlend     := True;
  AlphaBlendValue := 0;
  Color          := FTheme.Background;
  Width          := FOptions.MaxWidth;
  Height         := TOAST_MIN_HEIGHT;
  Caption        := '';
  Visible        := False;

  // Calcula altura real com base no texto (estimativa: 2 linhas de mensagem)
  if Length(FOptions.Message) > 60 then
    Height := TOAST_MIN_HEIGHT + 18;
end;

// ── Exibição ────────────────────────────────────────────────────────────────

procedure TToastForm.ShowAt(ALeft, ATop: Integer);
begin
  FAnimator := TToastAnimator.Create(Self, atSlideIn, ALeft, ATop);
  FAnimator.OnComplete := OnSlideInComplete;
  FAnimator.Start;
end;

procedure TToastForm.OnSlideInComplete(Sender: TObject);
begin
  FreeAndNil(FAnimator);

  // Inicia timer de vida
  if FOptions.Duration > 0 then
  begin
    FLifeTimer          := TTimer.Create(nil);
    FLifeTimer.Interval := FOptions.Duration;
    FLifeTimer.OnTimer  := OnLifeTimer;
    FLifeTimer.Enabled  := True;
  end;
end;

// ── Dismiss ─────────────────────────────────────────────────────────────────

procedure TToastForm.Dismiss;
begin
  if FDismissing then Exit;
  FDismissing := True;

  if Assigned(FLifeTimer) then
    FLifeTimer.Enabled := False;

  FAnimator := TToastAnimator.Create(Self, atSlideOut, Left, Top);
  FAnimator.OnComplete := OnSlideOutComplete;
  FAnimator.Start;
end;

procedure TToastForm.OnSlideOutComplete(Sender: TObject);
begin
  FreeAndNil(FAnimator);
  if Assigned(FOnDismiss) then
    FOnDismiss(Self);
  // O manager é responsável por liberar este form
end;

// ── Timers ───────────────────────────────────────────────────────────────────

procedure TToastForm.OnLifeTimer(Sender: TObject);
begin
  if not FPaused then
    Dismiss;
end;


// ── Pintura ──────────────────────────────────────────────────────────────────

procedure TToastForm.Paint;
begin
  DrawBackground;
  DrawIcon;
  DrawTexts;
  if FOptions.ShowCloseButton then
    DrawCloseButton;
end;

procedure TToastForm.RoundRect(ACanvas: TCanvas; ARect: TRect; ARadius: Integer);
begin
  ACanvas.RoundRect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom,
                    ARadius * 2, ARadius * 2);
end;

procedure TToastForm.DrawBackground;
begin
  Canvas.Brush.Color := FTheme.Background;
  Canvas.Brush.Style := bsSolid;
  Canvas.Pen.Color   := FTheme.Background;
  RoundRect(Canvas, ClientRect, TOAST_RADIUS);
end;


procedure TToastForm.DrawIcon;
var
  IconX, IconY : Integer;
begin
  IconX := TOAST_PADDING_H;
  IconY := (Height - TOAST_ICON_SIZE) div 2;

  Canvas.Font.Name   := 'Segoe UI';
  Canvas.Font.Size   := 20;
  Canvas.Font.Style  := [fsBold];
  Canvas.Font.Color  := FTheme.IconColor;
  Canvas.Brush.Style := bsClear;

  Canvas.TextOut(
    IconX + (TOAST_ICON_SIZE - Canvas.TextWidth(FTheme.IconGlyph)) div 2,
    IconY + (TOAST_ICON_SIZE - Canvas.TextHeight(FTheme.IconGlyph)) div 2,
    FTheme.IconGlyph
  );
end;

procedure TToastForm.DrawTexts;
var
  TextX, TitleH, MsgH, ContentH, StartY, MsgY : Integer;
  HasTitle, HasMsg : Boolean;
begin
  TextX    := TOAST_PADDING_H + TOAST_ICON_SIZE + 10;
  HasTitle := FOptions.Title <> '';
  HasMsg   := FOptions.Message <> '';

  Canvas.Brush.Style := bsClear;

  if HasTitle then
  begin
    Canvas.Font.Name  := 'Segoe UI';
    Canvas.Font.Size  := TOAST_FONT_TITLE;
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := FTheme.TitleColor;
    TitleH := Canvas.TextHeight(FOptions.Title);

    Canvas.Font.Name  := 'Segoe UI';
    Canvas.Font.Size  := TOAST_FONT_MESSAGE;
    Canvas.Font.Style := [];
    MsgH := IfThen(HasMsg, Canvas.TextHeight(FOptions.Message) + 4, 0);

    ContentH := TitleH + MsgH;
    StartY   := (Height - ContentH) div 2;

    // Desenha título
    Canvas.Font.Size  := TOAST_FONT_TITLE;
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := FTheme.TitleColor;
    Canvas.TextOut(TextX, StartY, FOptions.Title);

    // Desenha mensagem
    if HasMsg then
    begin
      Canvas.Font.Size  := TOAST_FONT_MESSAGE;
      Canvas.Font.Style := [];
      Canvas.Font.Color := FTheme.MessageColor;
      MsgY := StartY + TitleH + 4;
      Canvas.TextOut(TextX, MsgY, FOptions.Message);
    end;
  end
  else if HasMsg then
  begin
    // Só mensagem, centralizada
    Canvas.Font.Name  := 'Segoe UI';
    Canvas.Font.Size  := TOAST_FONT_TITLE;
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := FTheme.TitleColor;
    StartY := (Height - Canvas.TextHeight(FOptions.Message)) div 2;
    Canvas.TextOut(TextX, StartY, FOptions.Message);
  end;
end;

procedure TToastForm.DrawCloseButton;
const
  BTN_SIZE   = 22;  // Área clicável maior
  BTN_MARGIN = 10;
var
  BtnX, BtnY : Integer;
begin
  BtnX := Width - BTN_SIZE - BTN_MARGIN;
  BtnY := (Height - BTN_SIZE) div 2;  // Centralizado verticalmente
  FCloseRect := Rect(BtnX, BtnY, BtnX + BTN_SIZE, BtnY + BTN_SIZE);

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Name   := 'Segoe UI';
  Canvas.Font.Size   := 13;  // Maior → mais visível
  Canvas.Font.Style  := [];
  Canvas.Font.Color  := FTheme.CloseColor;

  Canvas.TextOut(
    BtnX + (BTN_SIZE - Canvas.TextWidth('×')) div 2,
    BtnY + (BTN_SIZE - Canvas.TextHeight('×')) div 2,
    '×'
  );
end;


// ── Mouse ────────────────────────────────────────────────────────────────────

procedure TToastForm.CMMouseEnter(var Msg: TMessage);
begin
  inherited;
  FPaused := True;
  if Assigned(FLifeTimer) then
    FLifeTimer.Enabled := False;
end;

procedure TToastForm.CMMouseLeave(var Msg: TMessage);
begin
  inherited;
  FPaused := False;
  if Assigned(FLifeTimer) and (not FDismissing) then
  begin
    FLifeTimer.Interval := Max(500, FOptions.Duration);
    FLifeTimer.Enabled  := True;
  end;
end;

procedure TToastForm.WMNCHitTest(var Msg: TWMNCHitTest);
begin
  Msg.Result := HTCLIENT; // Toda a área é cliente (sem barra de título)
end;

procedure TToastForm.Click;
var
  P : TPoint;
begin
  inherited;
  P := ScreenToClient(Mouse.CursorPos);

  // Clique no botão fechar
  if FOptions.ShowCloseButton and PtInRect(FCloseRect, P) then
  begin
    Dismiss;
    Exit;
  end;

  // Clique em qualquer lugar
  if FOptions.ClickToDismiss then
    Dismiss;
end;

end.
